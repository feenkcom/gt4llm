"
I show summaries of the MCP tool calls of an ACP session from a starting turn, message or tool call on: {{gtMethod:GtLACPSession>>#summaryFromTurn:item:}}, the hamburger of the chat messages and the 'Summarize from here' item of the conversation tree.
"
Class {
	#name : #GtLACPMessagesSummaryExamples,
	#superclass : #Object,
	#category : #'Gt4Llm-ACP-Examples'
}

{ #category : #private }
GtLACPMessagesSummaryExamples >> assertActionsButtonOfFirstPromptIs: aVisibility in: aScripter [
	aScripter
		assertStep: [ :aStep | 
			aStep
				label: 'The actions button of the first prompt is ' , aVisibility printString;
				// #'acp-message-1';
				// #'acp-message-actions';
				satisfies: [ :aButton | aButton visibility = aVisibility ] ]
]

{ #category : #private }
GtLACPMessagesSummaryExamples >> assertNoRenderingErrorsIn: aScripter [
	aScripter assert
		label: 'No rendering errors';
		elementsWithoutErrorHandlerErrors;
		play
]

{ #category : #private }
GtLACPMessagesSummaryExamples >> call: anId in: aTurn [
	^ aTurn allToolCalls detect: [ :each | each id = anId ]
]

{ #category : #'examples - summaries' }
GtLACPMessagesSummaryExamples >> callWithoutRecordedPositionIsKept [
	"Turns restored without work updates only know their own calls from the activity; a delegated call has no position and is kept."

	<gtExample>
	| turn |
	turn := self sessionWithDelegation turns first.
	turn instVarNamed: #workUpdates put: OrderedCollection new.
	turn activity copy
		do: [ :each | (each isKindOf: GtLACPToolCall) ifTrue: [ turn workUpdates add: each ] ].
	self
		assert: (self idsIn: (turn summaryFrom: (self call: 'b' in: turn)))
		equals: #('b' 'k1' 'k2' 'c').
	^ turn
]

{ #category : #'examples - subagents' }
GtLACPMessagesSummaryExamples >> childTurnCoversChildSessionOnly [
	<gtExample>
	| session worker summary |
	session := self sessionWithDelegation.
	worker := session childSessions first.
	summary := worker turns first summaryFrom: nil.
	self assert: (self idsIn: summary) equals: #('k1' 'k2').
	self assert: summary objectStorage == worker objectStorage.
	^ summary
]

{ #category : #'examples - scripter' }
GtLACPMessagesSummaryExamples >> conversationTreeOnTwoTurns [
	<gtExample>
	| session scripter |
	session := self sessionWithTwoTurns.
	scripter := self
			scripterInPagerOn: (GtLACPSessionGroup withAll: {session}) gtDefaultInspectorTool
			model: session.
	scripter inspectorStep
		clickOnTabWithName: 'Conversation tree';
		assertSelectedTabWithName: 'Conversation tree';
		play.
	^ scripter
]

{ #category : #'examples - scripter' }
GtLACPMessagesSummaryExamples >> conversationTreeOnTwoTurns_summarizeFromSecondTurn [
	<gtExample>
	| scripter session |
	scripter := self conversationTreeOnTwoTurns.
	session := scripter model.
	scripter menuStep
		label: 'Open the context menu of the second turn';
		openContextMenu;
		onPhlowCellWithString: 'Turn 2: Second';
		play.
	scripter menuStep
		clickMenuItemWithLabel: 'Summarize from here';
		onMenuContainer;
		play.
	scripter inspectorStep
		label: 'The summary opens on the right';
		onPagerPaneWithIndex: 2;
		assertInspectedObjectSatisfies: [ :aSummary | 
				aSummary startItem == session turns second
					and: [ (self idsIn: aSummary) = #('c') ] ]
			description: [ 'Summary of the MCP calls of the second turn' ];
		play.
	self assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #'examples - ui' }
GtLACPMessagesSummaryExamples >> conversationTreeSummarizesFromHere [
	<gtExample>
	| session action cache sessionNode turnNode itemNodes callNode orphanNode |
	session := self sessionWithTwoTurns.
	action := self summarizeContextActionIn: session.
	cache := IdentityDictionary new.
	sessionNode := session asConversationTreeNode.
	turnNode := (sessionNode childrenIn: cache)
			detect: [ :each | each object == session turns first ].
	itemNodes := turnNode childrenIn: cache.
	callNode := itemNodes
			detect: [ :each | each object == (self call: 'b' in: session turns first) ].
	orphanNode := session turns first userMessages first asConversationTreeNode.
	{sessionNode.
		turnNode.
		callNode}
		do: [ :each | self assert: (action shouldShowContextActionOn: each viewSelection: 1) ].
	self
		assert: (action shouldShowContextActionOn: orphanNode viewSelection: 1) not.
	self assert: (self idsIn: sessionNode summaryFromHere) equals: #('a' 'b' 'c').
	self assert: (self idsIn: turnNode summaryFromHere) equals: #('a' 'b' 'c').
	self assert: (self idsIn: callNode summaryFromHere) equals: #('b' 'c').
	^ callNode summaryFromHere
]

{ #category : #private }
GtLACPMessagesSummaryExamples >> fixtures [
	^ GtLACPSummarizerExamples new
]

{ #category : #private }
GtLACPMessagesSummaryExamples >> idsIn: aSummary [
	^ (aSummary messages collect: [ :each | each toolCall id ]) asArray
]

{ #category : #'examples - subagents' }
GtLACPMessagesSummaryExamples >> incomingInterSessionMessageStart [
	"The worker's result arrives after the agent message 'Asked': the range starts right after that message, so the worker call k and the later root call b count, the earlier a does not."

	<gtExample>
	| session turn worker result summary |
	session := self fixtures session.
	turn := session prompt: 'Delegate'.
	self mcpCall: 'a' in: session.
	self subagents reply: 'Asked' in: session.
	worker := self subagents
			announce: 'worker'
			title: 'Worker'
			in: session.
	self subagents
		task: 'Look up'
		from: session
		to: worker
		id: 'task'.
	self mcpCall: 'k' in: worker.
	self subagents
		task: 'Found it'
		from: worker
		to: session
		id: 'result'.
	self mcpCall: 'b' in: session.
	self subagents idle: worker.
	self fixtures finish: turn in: session.
	result := turn messages
			detect: [ :each | (each isKindOf: GtLACPInterSessionMessage) and: [ each text = 'Found it' ] ].
	self assert: (turn activity identityIncludes: result) not.
	summary := turn summaryFrom: result.
	self assert: (self idsIn: summary) equals: #('b' 'k').
	^ summary
]

{ #category : #private }
GtLACPMessagesSummaryExamples >> mcpCall: anId in: aSession [
	^ self subagents mcpToolCallWithId: anId in: aSession
]

{ #category : #'examples - ui' }
GtLACPMessagesSummaryExamples >> messageWithoutTurnHasNoActionsButton [
	"A message element built outside the chat has no turn, so no actions; hovering still shows the inspect button."

	<gtExample>
	| element header |
	element := self sessionWithTwoTurns turns first userMessages first asElement.
	self assert: element viewModel turn isNil.
	header := element childNamed: #'acp-message-header'.
	self
		assert: (header
				childNamed: #'acp-message-actions'
				ifFound: [ :each | true ]
				ifNone: [ false ]) not.
	element showHoverDetails.
	self
		assert: (header childNamed: #'acp-inspect') visibility
		equals: BlVisibility visible.
	^ element
]

{ #category : #'examples - subagents' }
GtLACPMessagesSummaryExamples >> midTurnStartWithDelegatedCalls [
	"Only the worker call made after b is counted; own calls come before delegated ones, as in allToolCalls."

	<gtExample>
	| turn summary |
	turn := self sessionWithDelegation turns first.
	summary := turn summaryFrom: (self call: 'b' in: turn).
	self assert: (self idsIn: summary) equals: #('b' 'k2' 'c').
	^ summary
]

{ #category : #'examples - subagents' }
GtLACPMessagesSummaryExamples >> nestedSubagentCountedFromRootTurn [
	<gtExample>
	| session turn reviewer researcher summary |
	session := self fixtures session.
	turn := session prompt: 'Review'.
	reviewer := self subagents
			announce: 'reviewer'
			title: 'Reviewer'
			in: session.
	researcher := self subagents
			announce: 'researcher'
			title: 'Researcher'
			in: reviewer.
	self mcpCall: 'r' in: reviewer.
	self mcpCall: 'g' in: researcher.
	self subagents idle: researcher.
	self subagents idle: reviewer.
	self fixtures finish: turn in: session.
	summary := turn summaryFrom: nil.
	self assert: (self idsIn: summary) equals: #('r' 'g').
	self
		assert: (self idsIn: (turn summaryFrom: (self call: 'g' in: turn)))
		equals: #('g').
	^ summary
]

{ #category : #'examples - subagents' }
GtLACPMessagesSummaryExamples >> outgoingInterSessionMessageStart [
	"The task message is not a recorded work update: the range starts right after the call a, before it, so the worker calls after the task count."

	<gtExample>
	| turn task summary |
	turn := self sessionWithDelegation turns first.
	task := turn activity
			detect: [ :each | each isKindOf: GtLACPInterSessionMessage ].
	summary := turn summaryFrom: task.
	self assert: (self idsIn: summary) equals: #('b' 'k1' 'k2' 'c').
	^ summary
]

{ #category : #private }
GtLACPMessagesSummaryExamples >> scripterInPagerOn: aTool model: aSession [
	^ BlScripter new
		extent: 1400 @ 900;
		model: aSession;
		element: (GtPagerSettings usedPager createWrappedOn: aTool);
		yourself
]

{ #category : #'examples - scripter' }
GtLACPMessagesSummaryExamples >> sessionToolOnTwoTurns [
	<gtExample>
	| session scripter |
	session := self sessionWithTwoTurns.
	scripter := self
			scripterInPagerOn: (GtLACPSessionTool forSession: session)
			model: session.
	self assertActionsButtonOfFirstPromptIs: BlVisibility hidden in: scripter.
	^ scripter
]

{ #category : #'examples - scripter' }
GtLACPMessagesSummaryExamples >> sessionToolOnTwoTurns_hoverFirstPrompt [
	<gtExample>
	| scripter |
	scripter := self sessionToolOnTwoTurns.
	scripter
		mouseMoveOverStep: [ :aStep | 
			aStep
				label: 'Hover the first prompt';
				// #'acp-message-1' ].
	self assertActionsButtonOfFirstPromptIs: BlVisibility visible in: scripter.
	^ scripter
]

{ #category : #'examples - scripter' }
GtLACPMessagesSummaryExamples >> sessionToolOnTwoTurns_hoverFirstThenSecondPrompt [
	<gtExample>
	| scripter |
	scripter := self sessionToolOnTwoTurns_hoverFirstPrompt.
	scripter
		mouseMoveOverStep: [ :aStep | 
			aStep
				label: 'Hover the second prompt';
				// #'acp-message-3' ].
	self assertActionsButtonOfFirstPromptIs: BlVisibility hidden in: scripter.
	^ scripter
]

{ #category : #'examples - scripter' }
GtLACPMessagesSummaryExamples >> sessionToolOnTwoTurns_summarizeFromFirstPrompt [
	<gtExample>
	| scripter session |
	scripter := self sessionToolOnTwoTurns_hoverFirstPrompt.
	session := scripter model.
	scripter menuStep
		label: 'Open the message actions';
		// #'acp-message-1';
		openDropdownWithId: #'acp-message-actions';
		play.
	scripter menuStep
		assertMenuItemWithLabelExists: 'Summarize from this message';
		onMenuContainer;
		play.
	scripter menuStep
		clickMenuItemWithLabel: 'Summarize from this message';
		onMenuContainer;
		play.
	scripter inspectorStep
		label: 'The summary opens on the right';
		onPagerPaneWithIndex: 2;
		assertInspectedObjectSatisfies: [ :aSummary | 
				aSummary startItem == session turns first
					and: [ (self idsIn: aSummary) = #('a' 'b' 'c') ] ]
			description: [ 'Summary of all MCP calls from the first turn on' ];
		play.
	self assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #'examples - sessions' }
GtLACPMessagesSummaryExamples >> sessionWithDelegation [
	"The first root turn: call a, a task sent to a worker, the worker call k1, the root call b, the worker call k2. The second root turn has the call c."

	<gtExample>
	| session first second worker |
	session := self fixtures session.
	first := session prompt: 'Delegate'.
	self mcpCall: 'a' in: session.
	worker := self subagents
			announce: 'worker'
			title: 'Worker'
			in: session.
	self subagents
		task: 'Look up'
		from: session
		to: worker
		id: 'task'.
	self mcpCall: 'k1' in: worker.
	self mcpCall: 'b' in: session.
	self mcpCall: 'k2' in: worker.
	self subagents idle: worker.
	self fixtures finish: first in: session.
	second := session prompt: 'Continue'.
	self mcpCall: 'c' in: session.
	self fixtures finish: second in: session.
	self
		assert: (first allToolCalls collect: #id) asArray
		equals: #('a' 'b' 'k1' 'k2').
	^ session
]

{ #category : #'examples - sessions' }
GtLACPMessagesSummaryExamples >> sessionWithTwoTurns [
	"The first turn has the MCP calls a and b, an agent message between them and a call x that the MCP server does not know; the second turn has the MCP call c."

	<gtExample>
	| session first second |
	session := self fixtures session.
	first := session prompt: 'First'.
	self mcpCall: 'a' in: session.
	self subagents reply: 'Working' in: session.
	self mcpCall: 'b' in: session.
	self fixtures addCallWithId: 'x' to: session.
	self fixtures finish: first in: session.
	second := session prompt: 'Second'.
	self mcpCall: 'c' in: session.
	self fixtures finish: second in: session.
	self assert: session turns size equals: 2.
	self assert: (first allToolCalls collect: #id) asArray equals: #('a' 'b' 'x').
	^ session
]

{ #category : #'examples - summaries' }
GtLACPMessagesSummaryExamples >> startAfterLastCallGivesLaterTurnsOnly [
	<gtExample>
	| turn summary |
	turn := self sessionWithTwoTurns turns first.
	summary := turn summaryFrom: (self call: 'x' in: turn).
	self assert: (self idsIn: summary) equals: #('c').
	^ summary
]

{ #category : #private }
GtLACPMessagesSummaryExamples >> subagents [
	^ GtLACPSubagentExamples new
]

{ #category : #private }
GtLACPMessagesSummaryExamples >> summarizeContextActionIn: aSession [
	^ ((GtLACPSessionGroup withAll: {aSession})
		gtConversationTreeFor: GtPhlowView empty) contextMenuActions
		detect: [ :each | each label asString = 'Summarize from here' ]
]

{ #category : #'examples - summaries' }
GtLACPMessagesSummaryExamples >> summaryFromAgentMessage [
	<gtExample>
	| turn message summary |
	turn := self sessionWithTwoTurns turns first.
	message := turn activity
			detect: [ :each | each isKindOf: GtLACPConversationMessage ].
	summary := turn summaryFrom: message.
	self assert: (self idsIn: summary) equals: #('b' 'c').
	^ summary
]

{ #category : #'examples - summaries' }
GtLACPMessagesSummaryExamples >> summaryFromSecondTurn [
	<gtExample>
	| session turn summary |
	session := self sessionWithTwoTurns.
	turn := session turns second.
	summary := turn summaryFrom: nil.
	self assert: (self idsIn: summary) equals: #('c').
	self assert: summary startItem == turn.
	self assert: summary objectStorage == session objectStorage.
	self assert: (summary summarizers anySatisfy: [ :each | each isRelevant ]).
	^ summary
]

{ #category : #'examples - summaries' }
GtLACPMessagesSummaryExamples >> summaryFromToolCallMidTurn [
	<gtExample>
	| turn summary |
	turn := self sessionWithTwoTurns turns first.
	summary := turn summaryFrom: (self call: 'b' in: turn).
	self assert: (self idsIn: summary) equals: #('b' 'c').
	self assert: summary startItem == (self call: 'b' in: turn).
	^ summary
]

{ #category : #'examples - summaries' }
GtLACPMessagesSummaryExamples >> summaryLeavesSessionRegistryUntouched [
	<gtExample>
	| session registry summarizers summary |
	session := self sessionWithTwoTurns.
	registry := session summarizersRegistry.
	summarizers := registry currentSummarizers.
	summary := session turns second summaryFrom: nil.
	self assert: session summarizersRegistry == registry.
	self assert: registry currentSummarizers == summarizers.
	self
		assert: (summary summarizers items
				anySatisfy: [ :each | summarizers items includes: each ]) not.
	^ summary
]

{ #category : #'examples - ui' }
GtLACPMessagesSummaryExamples >> turnActionsMenuHasSummarizeAction [
	<gtExample>
	| turn |
	turn := self sessionWithTwoTurns turns first.
	self
		assert: ((GtLACPChatMessageActionTarget actionsForObject: turn)
				anySatisfy: [ :each | each definingMethod selector = #gtSummarizeFromTurnFor: ]).
	self
		assert: ((GtPhlowObjectActionTarget actionsForObject: turn)
				anySatisfy: [ :each | each definingMethod selector = #gtSummarizeFromTurnFor: ])
				not.
	^ turn
]

{ #category : #'examples - summaries' }
GtLACPMessagesSummaryExamples >> turnOfAnotherSessionGivesNoCalls [
	<gtExample>
	| session otherTurn |
	session := self sessionWithTwoTurns.
	otherTurn := self sessionWithTwoTurns turns first.
	self assert: (session toolCallsFromTurn: otherTurn item: nil) isEmpty.
	self assert: (session summaryFromTurn: otherTurn item: nil) messages isEmpty.
	^ session
]

{ #category : #'examples - summaries' }
GtLACPMessagesSummaryExamples >> wholeTurnStartsGiveSameRange [
	"The turn, its user message and its assistant message start at the beginning of the turn. The call x has no MCP message, so it is not summarized."

	<gtExample>
	| session turn summary |
	session := self sessionWithTwoTurns.
	turn := session turns first.
	summary := turn summaryFrom: turn userMessages first.
	self assert: (self idsIn: summary) equals: #('a' 'b' 'c').
	self assert: summary startItem == turn userMessages first.
	self assert: (self idsIn: (turn summaryFrom: nil)) equals: #('a' 'b' 'c').
	self
		assert: (self idsIn: (turn summaryFrom: turn assistantMessage))
		equals: #('a' 'b' 'c').
	^ summary
]
