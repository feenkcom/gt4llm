"
I show GtLCodeChangesPerTurnSummarizer on ACP sessions: one entry per prompt turn with code changes, the work of subagents in the turn that delegated it, and summaries that start inside a turn. My tool calls compile temporary methods in my class and I remove them before answering.
"
Class {
	#name : #GtLACPCodeChangesPerTurnExamples,
	#superclass : #Object,
	#category : #'Gt4Llm-ACP-Examples'
}

{ #category : #private }
GtLACPCodeChangesPerTurnExamples >> addCall: aToolMessage to: aSession [
	aSession rootSession mcpServer privateAddToolMessage: aToolMessage.
	self subagentExamples
		update: {'sessionUpdate' -> 'tool_call'.
				'toolCallId' -> aToolMessage toolCall id.
				'title' -> aToolMessage toolCall name.
				'status' -> 'completed'} asDictionary
		for: aSession
]

{ #category : #'examples - session' }
GtLACPCodeChangesPerTurnExamples >> assistantMessageHasNoCodeChangesPerTurn [
	<gtExample>
	| session assistantMessage |
	session := self sessionWithCodeChangesInTwoTurns.
	assistantMessage := session turns first assistantMessage.
	self
		assert: (assistantMessage toolCallsSummarizers
				anySatisfy: [ :each | each class = GtLCodeChangesPerTurnSummarizer ]) not.
	self
		assert: (assistantMessage toolCallsSummarizers
				anySatisfy: [ :each | each class = GtLCodeChangesToolCallsSummarizer ]).
	^ assistantMessage
]

{ #category : #'examples - session' }
GtLACPCodeChangesPerTurnExamples >> codeChangesPerTurnAddUpToCodeChangesOfSession [
	<gtExample>
	| session conversation codeChanges |
	session := self sessionWithCodeChangesInTwoTurns.
	conversation := session summarizedConversation.
	self
		assert: (conversation turns flatCollect: [ :each | each messages items ]) asArray
		equals: session mcpToolMessages items asArray.
	codeChanges := session summarizersRegistry currentSummarizers
			detect: [ :each | each class = GtLCodeChangesToolCallsSummarizer ].
	self
		assert: (self perTurnSummarizerOf: session) codeChangesCount
		equals: codeChanges codeChanges size.
	^ conversation
]

{ #category : #'examples - summary' }
GtLACPCodeChangesPerTurnExamples >> codeChangesPerTurnFromSecondTurn [
	<gtExample>
	| session summary |
	session := self sessionWithCodeChangesInTwoTurns.
	summary := session summaryFromTurn: session turns second item: nil.
	self
		assert: (self labelsAndCountsOf: (self perTurnSummarizerIn: summary summarizers))
		equals: {'Add method two and change method one' -> 2}.
	^ summary
]

{ #category : #'examples - summary' }
GtLACPCodeChangesPerTurnExamples >> codeChangesPerTurnFromToolCall [
	<gtExample>
	| session turn summary summarizer |
	session := self sessionWithCodeChangesInTwoTurns.
	turn := session turns last.
	summary := session summaryFromTurn: turn item: turn toolCalls last.
	summarizer := self perTurnSummarizerIn: summary summarizers.
	self
		assert: (self labelsAndCountsOf: summarizer)
		equals: {'Part of: Add method two and change method one' -> 1}.
	self
		assert: (summarizer turnCodeChanges
				allSatisfy: [ :each | each objectStorage == session objectStorage ]).
	^ summary
]

{ #category : #'examples - session' }
GtLACPCodeChangesPerTurnExamples >> codeChangesPerTurnOfSession [
	<gtExample>
	| session summarizer |
	session := self sessionWithCodeChangesInTwoTurns.
	summarizer := self perTurnSummarizerOf: session.
	self
		assert: (self labelsAndCountsOf: summarizer)
		equals: {'Add method one' -> 1.
				'Add method two and change method one' -> 2}.
	self
		assert: (summarizer turnCodeChanges collect: [ :each | each turn source ]) asArray
		equals: {session turns first assistantMessage.
				session turns last assistantMessage}.
	self assert: summarizer summaryText equals: '3 code changes in 2 turns'.
	^ summarizer
]

{ #category : #private }
GtLACPCodeChangesPerTurnExamples >> compilationMessageWithId: aToolCallId of: aSelector answering: aNumber [
	| tool call |
	tool := GtLMagritteToolForMethodCompilation new.
	call := GtLFunctionToolCall new
			id: aToolCallId;
			name: tool name;
			rawArguments: (Dictionary new
					at: 'methodRequest'
						put: (Dictionary new
								at: 'methodClassName' put: self class name;
								at: 'sourceCode' put: aSelector , ' ^ ' , aNumber printString;
								at: 'protocol' put: 'examples-temp';
								at: 'classSide' put: false;
								yourself);
					yourself);
			yourself.
	tool performToolCall: call inContext: nil.
	^ GtLToolMessage new
		toolCall: call;
		output: call result;
		beFinishedExecutionState;
		yourself
]

{ #category : #'examples - subagents' }
GtLACPCodeChangesPerTurnExamples >> delegatedCodeChangesInParentTurn [
	<gtExample>
	| session turn child |
	session := self summarizerExamples session.
	self removeTemporaryMethods.
	turn := session prompt: 'Delegate method one'.
	child := self subagentExamples
			announce: 'per-turn-worker'
			title: 'Worker'
			in: session.
	self
		addCall: (self
				compilationMessageWithId: 'child-compile-one'
				of: #llmTemporaryAcpPerTurnMethodOne
				answering: 1)
		to: child.
	self subagentExamples idle: child.
	self summarizerExamples finish: turn in: session.
	self removeTemporaryMethods.
	self assert: child turns first parentTurn == turn.
	self
		assert: (self labelsAndCountsOf: (self perTurnSummarizerOf: session))
		equals: {'Delegate method one' -> 1}.
	self
		assert: (self labelsAndCountsOf: (self perTurnSummarizerOf: child))
		equals: {child conversationTitle -> 1}.
	self
		assert: (self perTurnSummarizerOf: child) turnCodeChanges first objectStorage
				== session objectStorage.
	^ session
]

{ #category : #private }
GtLACPCodeChangesPerTurnExamples >> hasObjectLinkButtonIn: anEditor [
	^ (1 to: anEditor text size)
		anySatisfy: [ :index | 
			(anEditor text attributesAt: index)
				anySatisfy: [ :each | each isKindOf: GtCachedTextExpandButtonAttribute ] ]
]

{ #category : #'examples - ui' }
GtLACPCodeChangesPerTurnExamples >> inspectedTurnReplyResolvesObjectLinks [
	"The Reply view of a turn resolves object links also when the turn is inspected on its own, outside the views of its session"

	<gtExample>
	| editor |
	editor := (self turnCodeChangesWithObjectLinkInReply
			gtReplyFor: GtPhlowView empty) asElementDo: [ :anElement | anElement ].
	self assert: (self hasObjectLinkButtonIn: editor).
	^ editor
]

{ #category : #private }
GtLACPCodeChangesPerTurnExamples >> labelsAndCountsOf: aSummarizer [
	^ (aSummarizer turnCodeChanges
		collect: [ :each | each label -> each codeChangesCount ]) asArray
]

{ #category : #'examples - subagents' }
GtLACPCodeChangesPerTurnExamples >> orphanSubagentTurnComesBeforeLaterTurns [
	"A subagent turn that started before any turn of its parent comes first, in the order the turns started"

	<gtExample>
	| session child |
	session := self summarizerExamples session.
	self removeTemporaryMethods.
	child := self subagentExamples
			announce: 'per-turn-early-worker'
			title: 'Early worker'
			in: session.
	self
		addCall: (self
				compilationMessageWithId: 'early-compile-one'
				of: #llmTemporaryAcpPerTurnMethodOne
				answering: 1)
		to: child.
	self subagentExamples idle: child.
	self
		prompt: 'Root task'
		calls: {self
					compilationMessageWithId: 'root-compile-two'
					of: #llmTemporaryAcpPerTurnMethodTwo
					answering: 2}
		in: session.
	self removeTemporaryMethods.
	self assert: child turns first parentTurn isNil.
	self
		assert: (self labelsAndCountsOf: (self perTurnSummarizerOf: session))
		equals: {child conversationTitle -> 1.
				'Root task' -> 1}.
	^ session
]

{ #category : #'examples - subagents' }
GtLACPCodeChangesPerTurnExamples >> orphanSubagentTurnIsOwnTurnOfParent [
	<gtExample>
	| session child summarizer |
	session := self summarizerExamples session.
	self removeTemporaryMethods.
	child := self subagentExamples
			announce: 'per-turn-orphan'
			title: 'Worker'
			in: session.
	self
		addCall: (self
				compilationMessageWithId: 'orphan-compile-one'
				of: #llmTemporaryAcpPerTurnMethodOne
				answering: 1)
		to: child.
	self subagentExamples idle: child.
	self removeTemporaryMethods.
	self assert: session turns isEmpty.
	self assert: child turns first parentTurn isNil.
	summarizer := self perTurnSummarizerOf: session.
	self
		assert: (self labelsAndCountsOf: summarizer)
		equals: {child conversationTitle -> 1}.
	self
		assert: summarizer turnCodeChanges first turn source
				== child turns first assistantMessage.
	self
		assert: (session summarizedConversation turns
				flatCollect: [ :each | each messages items ]) asArray
		equals: session mcpToolMessages items asArray.
	^ session
]

{ #category : #private }
GtLACPCodeChangesPerTurnExamples >> perTurnSummarizerIn: aCollectionOfSummarizers [
	^ aCollectionOfSummarizers
		detect: [ :each | each class = GtLCodeChangesPerTurnSummarizer ]
]

{ #category : #private }
GtLACPCodeChangesPerTurnExamples >> perTurnSummarizerOf: aSession [
	^ self perTurnSummarizerIn: aSession summarizersRegistry currentSummarizers
]

{ #category : #private }
GtLACPCodeChangesPerTurnExamples >> prompt: aString calls: aCollectionOfToolMessages in: aSession [
	| turn |
	turn := aSession prompt: aString.
	aCollectionOfToolMessages do: [ :each | self addCall: each to: aSession ].
	self summarizerExamples finish: turn in: aSession.
	^ turn
]

{ #category : #private }
GtLACPCodeChangesPerTurnExamples >> removeTemporaryMethods [
	self temporarySelectors
		do: [ :each | (self class includesSelector: each) ifTrue: [ self class removeSelector: each ] ]
]

{ #category : #'examples - ui' }
GtLACPCodeChangesPerTurnExamples >> replyTabResolvesObjectLinks [
	"The reply is styled as in the chat, with the object storage of the session for gtObject links"

	<gtExample>
	| scripter editor |
	scripter := BlScripter new
			extent: 800 @ 600;
			element: self turnElementWithObjectLinkInReply;
			yourself.
	scripter pulseUntilReady.
	editor := (scripter element query // #'turn-reply-tabs' // BrEditor) anyOne.
	self assert: (editor text asString beginsWith: 'Value:').
	self assert: (self hasObjectLinkButtonIn: editor).
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #'examples - session' }
GtLACPCodeChangesPerTurnExamples >> sessionWithCodeChangesInTwoTurns [
	<gtExample>
	| session |
	session := self summarizerExamples session.
	self removeTemporaryMethods.
	self
		prompt: 'Add method one'
		calls: {self
					compilationMessageWithId: 'compile-one'
					of: #llmTemporaryAcpPerTurnMethodOne
					answering: 1}
		in: session.
	self
		prompt: 'Look up Object'
		calls: {self summarizerExamples messageWithId: 'lookup'}
		in: session.
	self
		prompt: 'Add method two and change method one'
		calls: {self
					compilationMessageWithId: 'compile-two'
					of: #llmTemporaryAcpPerTurnMethodTwo
					answering: 2.
				self
					compilationMessageWithId: 'change-one'
					of: #llmTemporaryAcpPerTurnMethodOne
					answering: 11}
		in: session.
	self removeTemporaryMethods.
	self assert: session turns size equals: 3.
	self assert: session mcpToolMessages size equals: 4.
	^ session
]

{ #category : #'examples - shared calls' }
GtLACPCodeChangesPerTurnExamples >> sharedToolCallCountsInFirstTurn [
	<gtExample>
	| session message summarizer codeChanges |
	session := self summarizerExamples session.
	self removeTemporaryMethods.
	message := self
			compilationMessageWithId: 'compile-one'
			of: #llmTemporaryAcpPerTurnMethodOne
			answering: 1.
	self
		prompt: 'First'
		calls: {message}
		in: session.
	self
		prompt: 'Second'
		calls: {message.
				self
					compilationMessageWithId: 'compile-two'
					of: #llmTemporaryAcpPerTurnMethodTwo
					answering: 2}
		in: session.
	self removeTemporaryMethods.
	summarizer := self perTurnSummarizerOf: session.
	self
		assert: (self labelsAndCountsOf: summarizer)
		equals: {'First' -> 1.
				'Second' -> 1}.
	codeChanges := session summarizersRegistry currentSummarizers
			detect: [ :each | each class = GtLCodeChangesToolCallsSummarizer ].
	self assert: summarizer codeChangesCount equals: codeChanges codeChanges size.
	^ summarizer
]

{ #category : #private }
GtLACPCodeChangesPerTurnExamples >> subagentExamples [
	^ GtLACPSubagentExamples new
]

{ #category : #'examples - ui' }
GtLACPCodeChangesPerTurnExamples >> subagentTurnElementHasOnlyReplyCard [
	<gtExample>
	| session child element |
	session := self orphanSubagentTurnIsOwnTurnOfParent.
	child := session childSessions first.
	element := GtLTurnCodeChangesElement new
			viewModel: (GtLTurnCodeChangesViewModel
					forTurnCodeChanges: (self perTurnSummarizerOf: session) turnCodeChanges first).
	self assert: (element query // #'turn-prompt-card') isEmpty.
	self
		assert: ((element query // #'turn-sender') all collect: [ :each | each text asString ])
				asArray
		equals: {child conversationTitle}.
	^ element
]

{ #category : #'examples - subagents' }
GtLACPCodeChangesPerTurnExamples >> subagentWorkAfterParentTurnStaysInThatTurn [
	<gtExample>
	| session turn child |
	session := self summarizerExamples session.
	self removeTemporaryMethods.
	turn := self
			prompt: 'Look up Object'
			calls: {self summarizerExamples messageWithId: 'lookup'}
			in: session.
	child := self subagentExamples
			announce: 'per-turn-late-worker'
			title: 'Worker'
			in: session.
	self
		addCall: (self
				compilationMessageWithId: 'late-compile-one'
				of: #llmTemporaryAcpPerTurnMethodOne
				answering: 1)
		to: child.
	self subagentExamples idle: child.
	self removeTemporaryMethods.
	self assert: child turns first parentTurn == turn.
	self
		assert: (self labelsAndCountsOf: (self perTurnSummarizerOf: session))
		equals: {'Look up Object' -> 1}.
	^ session
]

{ #category : #private }
GtLACPCodeChangesPerTurnExamples >> summarizerExamples [
	^ GtLACPSummarizerExamples new
]

{ #category : #'examples - summary' }
GtLACPCodeChangesPerTurnExamples >> summaryOfSessionHasWorkOutsideItsTurns [
	"Summarize from a session holds all its work, as the session's own summarizers do, also the one of a subagent outside the session's turns"

	<gtExample>
	| session summary |
	session := self orphanSubagentTurnComesBeforeLaterTurns.
	summary := session summaryOfSession.
	self assert: summary startItem == session.
	self
		assert: summary messages items asArray
		equals: session mcpToolMessages items asArray.
	self
		assert: (self labelsAndCountsOf: (self perTurnSummarizerIn: summary summarizers))
		equals: (self labelsAndCountsOf: (self perTurnSummarizerOf: session)).
	^ summary
]

{ #category : #private }
GtLACPCodeChangesPerTurnExamples >> temporarySelectors [
	^ #(#llmTemporaryAcpPerTurnMethodOne #llmTemporaryAcpPerTurnMethodTwo)
]

{ #category : #private }
GtLACPCodeChangesPerTurnExamples >> turnCodeChangesWithObjectLinkInReply [
	| session objectId turnCodeChanges |
	session := self summarizerExamples session.
	objectId := session objectStorage addNewObject: 47.
	self
		turnWithCodeChangeReplying: 'Value: {{gtObject:id=' , objectId , '}}.'
		in: session.
	turnCodeChanges := (self perTurnSummarizerOf: session) turnCodeChanges first.
	self assert: turnCodeChanges objectStorage == session objectStorage.
	^ turnCodeChanges
]

{ #category : #'examples - ui' }
GtLACPCodeChangesPerTurnExamples >> turnElementKeepsSelectedReplyTab [
	<gtExample>
	| element rebuilt |
	element := self turnElementWithObjectLinkInReply.
	self assert: element viewModel selectedTabTitle equals: 'Reply'.
	rebuilt := GtLTurnCodeChangesElement new viewModel: element viewModel.
	rebuilt forceLayout.
	self
		assert: (rebuilt query // #'turn-reply-tabs') anyOne viewModel selectedTab tabLabel text
				asString
		equals: 'Reply'.
	^ rebuilt
]

{ #category : #'examples - ui' }
GtLACPCodeChangesPerTurnExamples >> turnElementWithObjectLinkInReply [
	<gtExample>
	| element |
	element := GtLTurnCodeChangesElement new
			viewModel: (GtLTurnCodeChangesViewModel
					forTurnCodeChanges: self turnCodeChangesWithObjectLinkInReply).
	(element query // #'turn-reply-tabs') anyOne selectTabWithLabelString: 'Reply'.
	element forceLayout.
	self assert: element viewModel selectedTabTitle equals: 'Reply'.
	^ element
]

{ #category : #'examples - session' }
GtLACPCodeChangesPerTurnExamples >> turnLabelIsFirstNonBlankLineOfPrompt [
	<gtExample>
	| session turn |
	session := self summarizerExamples session.
	turn := self
			prompt: String cr , '  Look up Object' , String cr , 'and its comment'
			calls: {self summarizerExamples messageWithId: 'lookup'}
			in: session.
	self assert: turn asSummarizedTurn label equals: 'Look up Object'.
	^ turn
]

{ #category : #'examples - session' }
GtLACPCodeChangesPerTurnExamples >> turnOfSessionHasPromptReplyAndAgent [
	<gtExample>
	| session turn summarizedTurn |
	session := self summarizerExamples session.
	turn := self turnWithCodeChangeReplying: 'Method one is added.' in: session.
	summarizedTurn := turn asSummarizedTurn.
	self assert: summarizedTurn promptText equals: 'Add method one'.
	self assert: summarizedTurn replyText equals: 'Method one is added.'.
	self assert: summarizedTurn agentLabel equals: turn assistantMessage chatLabel.
	^ summarizedTurn
]

{ #category : #private }
GtLACPCodeChangesPerTurnExamples >> turnWithCodeChangeReplying: aString in: aSession [
	| turn |
	self removeTemporaryMethods.
	turn := aSession prompt: 'Add method one'.
	self
		addCall: (self
				compilationMessageWithId: 'compile-one'
				of: #llmTemporaryAcpPerTurnMethodOne
				answering: 1)
		to: aSession.
	self subagentExamples reply: aString in: aSession.
	self summarizerExamples finish: turn in: aSession.
	self removeTemporaryMethods.
	^ turn
]

{ #category : #'examples - turns' }
GtLACPCodeChangesPerTurnExamples >> turnsLeaveOutCallsNewerThanTheMessages [
	"A running session can get a tool call after the messages of its conversation are read: the turns, built later, leave it out, so that they still add up to the messages"

	<gtExample>
	| session messages lateMessage turns conversation |
	session := self sessionWithCodeChangesInTwoTurns.
	messages := session mcpToolMessages.
	lateMessage := self summarizerExamples messageWithId: 'late-lookup'.
	self addCall: lateMessage to: session.
	turns := session summarizedPromptTurns
			collect: [ :each | each asSummarizedTurn ].
	self assert: (turns last messages includes: lateMessage).
	conversation := session summarizedConversationOf: messages turns: turns.
	self
		assert: (conversation turns flatCollect: [ :each | each messages items ]) asArray
		equals: messages items asArray.
	self
		assert: (session summarizedConversation turns last messages includes: lateMessage).
	^ conversation
]
