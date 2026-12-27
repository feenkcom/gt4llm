"
I show GtLCodeChangesPerTurnSummarizer: the code changes of a chat or of a summary of messages, grouped by turn. My chats compile temporary methods in my class and remove them before answering.
"
Class {
	#name : #GtLCodeChangesPerTurnSummarizerExamples,
	#superclass : #GtLToolCallsSummarizerExamplesBase,
	#category : #'Gt4LlmCore-Examples-Summarizers'
}

{ #category : #private }
GtLCodeChangesPerTurnSummarizerExamples >> addReplyTo: aChat prompt: aString toolMessages: aCollectionOfToolMessages [
	| userMessage replyMessage |
	userMessage := GtLModelUserMessage new.
	userMessage
		addInputMagritteObject: (GtLMarkdown new content: aString)
		named: 'Markdown'.
	aChat addMessage: userMessage.
	replyMessage := GtLReplyMessage new
			summarizersRegistry: aChat summarizersRegistry copy;
			userMessage: userMessage;
			yourself.
	aCollectionOfToolMessages do: [ :each | replyMessage addToolMessage: each ].
	aChat addMessage: replyMessage.
	^ replyMessage
]

{ #category : #'examples - views' }
GtLCodeChangesPerTurnSummarizerExamples >> chatKeepsSelectedPerTurnTabAfterSummarizersUpdate [
	"When the summarizers of a chat are rebuilt, its inspector shows the code changes per turn tab once, still selected"

	<gtExample>
	| chat scripter |
	chat := self chatWithCodeChangesInTwoReplies.
	scripter := GtLMessagesSummaryExamples new
			scripterInPagerOn: (GtInspectorTool forObject: chat)
			model: chat.
	scripter inspectorStep
		clickOnTabWithName: 'Changes per turn';
		assertSelectedTabWithName: 'Changes per turn';
		play.
	chat updateToolSummarizers.
	chat updateToolSummarizers.
	scripter pulse.
	self
		assert: (scripter element
				allChildrenBreadthFirstSelect: [ :each | (each isKindOf: BrTab) and: [ each label asString = 'Changes per turn' ] ])
				size
		equals: 1.
	scripter inspectorStep
		assertSelectedTabWithName: 'Changes per turn';
		play.
	^ scripter
]

{ #category : #'examples - chat' }
GtLCodeChangesPerTurnSummarizerExamples >> chatWithCodeChangesInTwoReplies [
	<gtExample>
	| chat |
	chat := GtLChat new.
	chat addDefaultSummarizerSpecifications.
	self removeTemporaryMethods.
	self
		addReplyTo: chat
		prompt: 'Add method one'
		toolMessages: {self
					compilationMessageOf: #llmTemporaryPerTurnMethodOne
					answering: 1}.
	self
		addReplyTo: chat
		prompt: 'Look up Object'
		toolMessages: {self lookupClassMessage}.
	self
		addReplyTo: chat
		prompt: 'Add method two and change method one'
		toolMessages: {self lookupClassMessage.
				self compilationMessageOf: #llmTemporaryPerTurnMethodTwo answering: 2.
				self compilationMessageOf: #llmTemporaryPerTurnMethodOne answering: 11}.
	self removeTemporaryMethods.
	chat updateToolSummarizers.
	self assert: chat messages size equals: 6.
	^ chat
]

{ #category : #'examples - chat' }
GtLCodeChangesPerTurnSummarizerExamples >> codeChangesPerTurnAddUpToCodeChangesOfChat [
	<gtExample>
	| chat conversation perTurn codeChanges |
	chat := self chatWithCodeChangesInTwoReplies.
	conversation := chat summarizedConversation.
	self
		assert: (conversation turns flatCollect: [ :each | self toolCallsOf: each messages ])
				asArray
		equals: (self toolCallsOf: conversation messages).
	perTurn := self
			perTurnSummarizerIn: chat summarizersRegistry currentSummarizers.
	codeChanges := chat summarizersRegistry currentSummarizers
			summarizerKindOf: GtLCodeChangesToolCallsSummarizer.
	self assert: perTurn codeChangesCount equals: codeChanges codeChanges size.
	^ perTurn
]

{ #category : #'examples - summary' }
GtLCodeChangesPerTurnSummarizerExamples >> codeChangesPerTurnFromNestedToolMessage [
	<gtExample>
	| chat lastReply changeOfMethodOne summary summarizer turnChanges |
	chat := self chatWithCodeChangesInTwoReplies.
	lastReply := chat messages items last.
	changeOfMethodOne := lastReply executionMessages third.
	summary := chat summaryFromMessage: changeOfMethodOne.
	summarizer := self perTurnSummarizerIn: summary summarizers.
	self assert: summarizer turnCodeChanges size equals: 1.
	turnChanges := summarizer turnCodeChanges first.
	self assert: turnChanges turn isPartial.
	self assert: turnChanges turn source == lastReply.
	self
		assert: turnChanges label
		equals: 'Part of: Add method two and change method one'.
	self assert: turnChanges codeChangesCount equals: 1.
	self assert: turnChanges objectStorage == chat objectStorage.
	^ summarizer
]

{ #category : #'examples - summary' }
GtLCodeChangesPerTurnSummarizerExamples >> codeChangesPerTurnFromSecondUserMessage [
	<gtExample>
	| chat summary summarizer |
	chat := self chatWithCodeChangesInTwoReplies.
	summary := chat summaryFromMessage: chat messages items third.
	summarizer := self perTurnSummarizerIn: summary summarizers.
	self
		assert: (summarizer turnCodeChanges collect: [ :each | each label ]) asArray
		equals: #('Add method two and change method one').
	self assert: summarizer turnCodeChanges first turn isPartial not.
	self assert: summarizer summaryText equals: '2 code changes in 1 turn'.
	^ summarizer
]

{ #category : #'examples - chat' }
GtLCodeChangesPerTurnSummarizerExamples >> codeChangesPerTurnOfChat [
	<gtExample>
	| chat summarizer |
	chat := self chatWithCodeChangesInTwoReplies.
	summarizer := self
			perTurnSummarizerIn: chat summarizersRegistry currentSummarizers.
	self
		assert: (summarizer turnCodeChanges collect: [ :each | each label ]) asArray
		equals: #('Add method one' 'Add method two and change method one').
	self
		assert: (summarizer turnCodeChanges collect: [ :each | each codeChangesCount ]) asArray
		equals: #(1 2).
	self
		assert: (summarizer turnCodeChanges collect: [ :each | each turn source ]) asArray
		equals: {chat messages items second.
				chat messages items sixth}.
	self assert: summarizer summaryText equals: '3 code changes in 2 turns'.
	self assert: (chat gtInspectorTargetModels includes: summarizer).
	^ summarizer
]

{ #category : #'examples - applicability' }
GtLCodeChangesPerTurnSummarizerExamples >> codeChangesPerTurnOnlyForConversations [
	<gtExample>
	| chat reply chatSummarizerClasses |
	chat := self chatWithCodeChangesInTwoReplies.
	reply := chat messages items second.
	self
		assert: (self hasPerTurnSummarizerIn: chat summarizersRegistry currentSummarizers).
	self assert: (self hasPerTurnSummarizerIn: reply toolCallsSummarizers) not.
	self
		assert: (self hasPerTurnSummarizerIn: chat messages toolCallsSummarizers) not.
	self
		assert: (self
				hasPerTurnSummarizerIn: (GtLFunctionToolCallGroup withAll: (self toolCallsOf: chat messages))
						toolCallsSummarizers) not.
	chatSummarizerClasses := chat summarizersRegistry currentSummarizers items
			collect: [ :each | each class ].
	self
		assert: (reply toolCallsSummarizers items collect: [ :each | each class ]) asArray
		equals: (chatSummarizerClasses
				reject: [ :each | each includesBehavior: GtLCodeChangesPerTurnSummarizer ])
				asArray.
	^ chat
]

{ #category : #'examples - ui' }
GtLCodeChangesPerTurnSummarizerExamples >> codeChangesPerTurnViewShowsOneElementPerTurn [
	<gtExample>
	| summarizer scripter |
	summarizer := self codeChangesPerTurnOfChat.
	scripter := BlScripter new
			extent: 900 @ 900;
			model: summarizer;
			element: ((summarizer gtCodeChangesPerTurnFor: GtPhlowView empty)
					asElementDo: [ :anElement | anElement ]);
			yourself.
	scripter pulseUntilReady.
	scripter
		assertStep: [ :step | 
			step
				label: 'One element per turn with code changes';
				satisfies: [ :anElement | 
					((anElement query // GtLTurnCodeChangesElement) all
						collect: [ :each | each viewModel turnCodeChanges ]) asArray
						= summarizer turnCodeChanges asArray ] ].
	scripter assert
		label: 'No rendering errors';
		elementsWithoutErrorHandlerErrors;
		play.
	^ scripter
]

{ #category : #'examples - applicability' }
GtLCodeChangesPerTurnSummarizerExamples >> codeChangesPerTurnWithoutCodeChanges [
	<gtExample>
	| chat summarizer |
	chat := GtLChat new.
	chat addDefaultSummarizerSpecifications.
	self
		addReplyTo: chat
		prompt: 'Look up Object'
		toolMessages: {self lookupClassMessage}.
	chat updateToolSummarizers.
	summarizer := self
			perTurnSummarizerIn: chat summarizersRegistry currentSummarizers.
	self assert: summarizer turnCodeChanges isEmpty.
	self assert: summarizer isRelevant not.
	self assert: summarizer summaryText equals: 'No code changes'.
	self assert: (chat gtInspectorTargetModels includes: summarizer) not.
	^ summarizer
]

{ #category : #private }
GtLCodeChangesPerTurnSummarizerExamples >> compilationMessageOf: aSelector answering: aNumber [
	^ self
		toolMessageFrom: (self
				performMethodCompilationFor: self class
				selector: aSelector
				source: aSelector , ' ^ ' , aNumber printString
				protocol: 'examples-temp')
]

{ #category : #'examples - conversation' }
GtLCodeChangesPerTurnSummarizerExamples >> conversationKeepsSharedMessageInFirstTurn [
	<gtExample>
	| chat firstReply secondReply first shared second conversation |
	chat := GtLChat new.
	first := self lookupClassMessage.
	shared := self lookupClassMessage.
	second := self lookupClassMessage.
	firstReply := self
			addReplyTo: chat
			prompt: 'First'
			toolMessages: {first.
					shared}.
	secondReply := self
			addReplyTo: chat
			prompt: 'Second'
			toolMessages: {second}.
	conversation := GtLSummarizedConversation
			messages: (GtLMessagesGroup
					withAll: {first.
							shared.
							second})
			turns: {GtLSummarizedTurn
						source: firstReply
						messages: (GtLMessagesGroup
								withAll: {first.
										shared})
						isPartial: false.
					GtLSummarizedTurn
						source: secondReply
						messages: (GtLMessagesGroup
								withAll: {shared.
										second})
						isPartial: true}
			objectStorage: chat objectStorage.
	self
		assert: (conversation turns collect: [ :each | each messages items asArray ]) asArray
		equals: {{first.
					shared}.
				{second}}.
	self
		assert: (conversation turns collect: [ :each | each label ]) asArray
		equals: #('First' 'Part of: Second').
	^ conversation
]

{ #category : #private }
GtLCodeChangesPerTurnSummarizerExamples >> hasObjectLinkButtonIn: anEditor [
	^ (1 to: anEditor text size)
		anySatisfy: [ :index | 
			(anEditor text attributesAt: index)
				anySatisfy: [ :each | each isKindOf: GtCachedTextExpandButtonAttribute ] ]
]

{ #category : #private }
GtLCodeChangesPerTurnSummarizerExamples >> hasPerTurnSummarizerIn: aCollectionOfSummarizers [
	^ aCollectionOfSummarizers
		anySatisfy: [ :each | each isKindOf: GtLCodeChangesPerTurnSummarizer ]
]

{ #category : #private }
GtLCodeChangesPerTurnSummarizerExamples >> labelTextsIn: aCard id: anId [
	^ ((aCard query // anId) all collect: [ :each | each text asString ]) asArray
]

{ #category : #private }
GtLCodeChangesPerTurnSummarizerExamples >> lastTurnElementOfChat [
	| summarizer element |
	summarizer := self codeChangesPerTurnOfChat.
	element := GtLTurnCodeChangesElement new
			viewModel: (GtLTurnCodeChangesViewModel forTurnCodeChanges: summarizer turnCodeChanges last).
	element forceLayout.
	^ element
]

{ #category : #private }
GtLCodeChangesPerTurnSummarizerExamples >> lookupClassMessage [
	^ GtLToolMessage new
		toolCall: (GtLFunctionToolCall new
				name: 'lookupClass';
				arguments: (Dictionary new
						at: 'className' put: 'Object';
						yourself);
				yourself);
		yourself
]

{ #category : #'examples - ui' }
GtLCodeChangesPerTurnSummarizerExamples >> partialTurnElementSaysWhereChangesStart [
	<gtExample>
	| summarizer element |
	summarizer := self codeChangesPerTurnFromNestedToolMessage.
	element := GtLTurnCodeChangesElement new
			viewModel: (GtLTurnCodeChangesViewModel
					forTurnCodeChanges: summarizer turnCodeChanges first).
	self
		assert: (self labelTextsIn: (element childNamed: #'turn-reply-card') id: #'turn-details')
		equals: #('1 code change, in part of the turn').
	^ element
]

{ #category : #private }
GtLCodeChangesPerTurnSummarizerExamples >> perTurnSummarizerIn: aSummarizersGroup [
	^ aSummarizersGroup summarizerKindOf: GtLCodeChangesPerTurnSummarizer
]

{ #category : #private }
GtLCodeChangesPerTurnSummarizerExamples >> promptExpanderIn: aTurnElement [
	^ (aTurnElement childNamed: #'turn-prompt-card') childNamed: #'turn-prompt'
]

{ #category : #private }
GtLCodeChangesPerTurnSummarizerExamples >> removeTemporaryMethods [
	self temporarySelectors
		do: [ :each | self removeSelector: each fromClass: self class ]
]

{ #category : #private }
GtLCodeChangesPerTurnSummarizerExamples >> replyExpanderIn: aTurnElement [
	^ (aTurnElement childNamed: #'turn-reply-card') childNamed: #'turn-reply'
]

{ #category : #private }
GtLCodeChangesPerTurnSummarizerExamples >> replyTabsIn: aTurnElement [
	^ (aTurnElement query // #'turn-reply-tabs') anyOne
]

{ #category : #private }
GtLCodeChangesPerTurnSummarizerExamples >> temporarySelectors [
	^ #(#llmTemporaryPerTurnMethodOne #llmTemporaryPerTurnMethodTwo)
]

{ #category : #private }
GtLCodeChangesPerTurnSummarizerExamples >> toolCallsOf: aMessagesGroup [
	^ (GtLToolCallsByTypeSummarizer forMessages: aMessagesGroup) originalToolCalls
		asArray
]

{ #category : #'examples - ui' }
GtLCodeChangesPerTurnSummarizerExamples >> turnElementKeepsChoicesInViewModel [
	<gtExample>
	| element viewModel rebuilt |
	element := self lastTurnElementOfChat.
	viewModel := element viewModel.
	(self promptExpanderIn: element) expand.
	(self replyExpanderIn: element) collapse.
	self assert: viewModel isPromptExpanded.
	self assert: viewModel isReplyExpanded not.
	rebuilt := GtLTurnCodeChangesElement new viewModel: viewModel.
	rebuilt forceLayout.
	self assert: (self promptExpanderIn: rebuilt) isExpanded.
	self assert: (self replyExpanderIn: rebuilt) isExpanded not.
	^ rebuilt
]

{ #category : #'examples - ui' }
GtLCodeChangesPerTurnSummarizerExamples >> turnElementShowsPromptAndReplyCards [
	<gtExample>
	| element |
	element := self lastTurnElementOfChat.
	self
		assert: (self labelTextsIn: element id: #'turn-sender')
		equals: #('You' 'Assistant').
	self
		assert: (self labelTextsIn: (element childNamed: #'turn-reply-card') id: #'turn-details')
		equals: #('2 code changes').
	self assert: (self promptExpanderIn: element) isExpanded not.
	self assert: (self replyExpanderIn: element) isExpanded.
	self
		assert: (self replyTabsIn: element) viewModel selectedTab tabLabel text asString
		equals: 'Changes by package'.
	^ element
]

{ #category : #'examples - chat' }
GtLCodeChangesPerTurnSummarizerExamples >> turnLabelOfChatIsFirstNonBlankLineOfPrompt [
	<gtExample>
	| chat reply |
	chat := GtLChat new.
	reply := self
			addReplyTo: chat
			prompt: String cr , '   ' , String cr , '  Add method one' , String cr
					, 'and its example'
			toolMessages: #().
	self assert: reply asSummarizedTurn label equals: 'Add method one'.
	self assert: GtLReplyMessage new asSummarizedTurn label equals: 'Assistant'.
	^ reply
]

{ #category : #'examples - chat' }
GtLCodeChangesPerTurnSummarizerExamples >> turnOfChatHasPromptAndAgent [
	<gtExample>
	| turn |
	turn := self chatWithCodeChangesInTwoReplies summarizedConversation turns first.
	self assert: turn promptText equals: 'Add method one'.
	self assert: turn agentLabel equals: 'Assistant'.
	self assert: turn replyText isEmpty.
	^ turn
]

{ #category : #'examples - turns' }
GtLCodeChangesPerTurnSummarizerExamples >> turnOfStringPromptHasItsText [
	"A prompt sent as a plain string, as GtLChat>>#sendString: does, shows its text, not the summary of the wrapped object"

	<gtExample>
	| message turn |
	message := GtLModelUserMessage new
			string: 'Add method one';
			yourself.
	turn := (GtLReplyMessage new
			userMessage: message;
			yourself) asSummarizedTurn.
	self assert: turn promptText equals: 'Add method one'.
	self assert: turn label equals: 'Add method one'.
	^ turn
]

{ #category : #'examples - ui' }
GtLCodeChangesPerTurnSummarizerExamples >> turnPromptResolvesObjectLinksOfChat [
	"A turn styles its texts with the object storage of its conversation, so object links resolve wherever the turn is shown"

	<gtExample>
	| chat objectId turnCodeChanges scripter editors |
	chat := GtLChat new.
	chat addDefaultSummarizerSpecifications.
	objectId := chat objectStorage addNewObject: 47.
	self removeTemporaryMethods.
	self
		addReplyTo: chat
		prompt: 'Add method one for {{gtObject:id=' , objectId , '}}'
		toolMessages: {self
					compilationMessageOf: #llmTemporaryPerTurnMethodOne
					answering: 1}.
	self removeTemporaryMethods.
	chat updateToolSummarizers.
	turnCodeChanges := (self
			perTurnSummarizerIn: chat summarizersRegistry currentSummarizers)
			turnCodeChanges first.
	scripter := BlScripter new
			extent: 800 @ 600;
			element: (GtLTurnCodeChangesElement new
					viewModel: (GtLTurnCodeChangesViewModel forTurnCodeChanges: turnCodeChanges));
			yourself.
	scripter pulseUntilReady.
	(self promptExpanderIn: scripter element) expand.
	scripter pulseUntilReady.
	editors := ((self promptExpanderIn: scripter element) query // BrEditor) all.
	self assert: (editors anySatisfy: [ :each | self hasObjectLinkButtonIn: each ]).
	scripter assert
		label: 'No rendering errors';
		elementsWithoutErrorHandlerErrors;
		play.
	^ scripter
]

{ #category : #'examples - ui' }
GtLCodeChangesPerTurnSummarizerExamples >> turnWithLongPromptExpands [
	"A long text in a card lays out without errors; it failed with 'Position is out of bounds!' from about 600 lines"

	<gtExample>
	| chat summarizer scripter |
	chat := GtLChat new.
	chat addDefaultSummarizerSpecifications.
	self removeTemporaryMethods.
	self
		addReplyTo: chat
		prompt: (String cr
				join: ((1 to: 1000) collect: [ :index | 'Line ' , index printString ]))
		toolMessages: {self
					compilationMessageOf: #llmTemporaryPerTurnMethodOne
					answering: 1}.
	self removeTemporaryMethods.
	chat updateToolSummarizers.
	summarizer := self
			perTurnSummarizerIn: chat summarizersRegistry currentSummarizers.
	scripter := BlScripter new
			extent: 800 @ 600;
			element: ((summarizer gtCodeChangesPerTurnFor: GtPhlowView empty)
					asElementDo: [ :anElement | anElement ]);
			yourself.
	scripter pulseUntilReady.
	(self
		promptExpanderIn: (scripter element query // GtLTurnCodeChangesElement) anyOne)
		expand.
	scripter pulseUntilReady.
	scripter assert
		label: 'No rendering errors';
		elementsWithoutErrorHandlerErrors;
		play.
	^ scripter
]

{ #category : #'examples - ui' }
GtLCodeChangesPerTurnSummarizerExamples >> turnWithoutReplyTextHasNoReplyTab [
	"The replies of this chat have no final message, as when a reply stops after its tool calls"

	<gtExample>
	| element |
	element := self lastTurnElementOfChat.
	self assert: element viewModel turn replyText isEmpty.
	self
		assert: ((self replyTabsIn: element) viewModel tabs
				collect: [ :each | each tabLabel text asString ]) asArray
		equals: #('Changes by package').
	^ element
]

{ #category : #examples }
GtLCodeChangesPerTurnSummarizerExamples >> turnsSkipAnInactiveCodeChangesSpecification [
	"An inactive code changes specification is not used per turn, as it builds no summary for the whole conversation either"

	<gtExample>
	| chat inactive registry summarizers perTurn |
	chat := self chatWithCodeChangesInTwoReplies.
	inactive := GtLCodeChangesToolCallsSummarizer asSpecification.
	inactive instVarNamed: #isActive put: false.
	registry := GtLToolCallSummarizersRegistry new
			addSpecification: GtLCodeChangesPerTurnSummarizer asSpecification;
			addSpecification: inactive;
			yourself.
	summarizers := registry summarizersForConversation: chat summarizedConversation.
	self
		assert: (summarizers
				anySatisfy: [ :each | each isKindOf: GtLCodeChangesToolCallsSummarizer ])
				not.
	perTurn := self perTurnSummarizerIn: summarizers.
	self
		assert: (perTurn turnCodeChanges collect: [ :each | each codeChangesCount ]) asArray
		equals: #(1 2).
	self
		assert: (perTurn turnCodeChanges
				noneSatisfy: [ :each | each codeChangesSummarizer summarizerSpecification == inactive ]).
	^ perTurn
]

{ #category : #examples }
GtLCodeChangesPerTurnSummarizerExamples >> turnsUseTheCodeChangesSpecificationOfTheChat [
	"The turns are summarized by the code changes specification of the chat's registry, so a subclass replacing the summarizer is used per turn too"

	<gtExample>
	| chat specification perTurn |
	chat := self chatWithCodeChangesInTwoReplies.
	specification := chat summarizersRegistry specifications
			specificationKindOf: GtLCodeChangesToolCallsSummarizer
			ifNone: [ nil ].
	perTurn := self
			perTurnSummarizerIn: chat summarizersRegistry currentSummarizers.
	self assert: perTurn turnCodeChanges size equals: 2.
	self
		assert: (perTurn turnCodeChanges
				allSatisfy: [ :each | each codeChangesSummarizer summarizerSpecification == specification ]).
	^ perTurn
]

{ #category : #examples }
GtLCodeChangesPerTurnSummarizerExamples >> turnsWithoutCodeChangesSpecificationUseTheDefaultOne [
	"A registry without a code changes specification falls back to the default one"

	<gtExample>
	| chat registry perTurn |
	chat := self chatWithCodeChangesInTwoReplies.
	registry := GtLToolCallSummarizersRegistry new
			addSpecification: GtLCodeChangesPerTurnSummarizer asSpecification;
			yourself.
	perTurn := self
			perTurnSummarizerIn: (registry summarizersForConversation: chat summarizedConversation).
	self
		assert: (perTurn turnCodeChanges collect: [ :each | each codeChangesCount ]) asArray
		equals: #(1 2).
	self
		assert: (perTurn turnCodeChanges
				allSatisfy: [ :each | 
					each codeChangesSummarizer summarizerSpecification summarizerClassName
						= (GtLToolCallSummarizersRegistry defaultSpecifications
								specificationKindOf: GtLCodeChangesToolCallsSummarizer
								ifNone: [ nil ]) summarizerClassName ]).
	^ perTurn
]

{ #category : #'examples - turns' }
GtLCodeChangesPerTurnSummarizerExamples >> userMessageWithoutContentHasEmptyPrompt [
	"A user message without inputs has an empty prompt, so a turn of it has the agent as label"

	<gtExample>
	| message reply |
	message := GtLModelUserMessage new.
	self assert: message contentText equals: ''.
	self assert: message promptText equals: ''.
	reply := GtLReplyMessage new
			userMessage: message;
			yourself.
	self
		assert: reply asSummarizedTurn label
		equals: reply summarizedTurnAgentLabel.
	^ message
]
