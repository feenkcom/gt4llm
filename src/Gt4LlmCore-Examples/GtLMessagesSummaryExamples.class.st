"
I show summaries of a GtLChat from a starting message on: GtLChat>>#messagesFrom:, GtLChat>>#summaryFromMessage:, the hamburger of the chat messages and the 'Summarize from this message' item of the Messages view.
"
Class {
	#name : #GtLMessagesSummaryExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples-Summarizers'
}

{ #category : #private }
GtLMessagesSummaryExamples >> addTurnTo: aChat withToolsNamed: aCollectionOfNames [
	| userMessage replyMessage |
	userMessage := aChat createUserMessage.
	userMessage
		addInputMagritteObject: (GtLMarkdown new content: 'Use ' , (', ' join: aCollectionOfNames))
		named: 'Markdown'.
	aChat addMessage: userMessage.
	replyMessage := GtLReplyMessage new
			summarizersRegistry: aChat summarizersRegistry copy;
			userMessage: userMessage;
			yourself.
	aCollectionOfNames
		do: [ :each | replyMessage addToolMessage: (self toolMessageNamed: each) ].
	aChat addMessage: replyMessage
]

{ #category : #private }
GtLMessagesSummaryExamples >> assertNoRenderingErrorsIn: aScripter [
	aScripter assert
		label: 'No rendering errors';
		elementsWithoutErrorHandlerErrors;
		play
]

{ #category : #private }
GtLMessagesSummaryExamples >> assertToolbarOfSecondPromptIs: aVisibility in: aScripter [
	aScripter
		assertStep: [ :aStep | 
			aStep
				label: 'The toolbar of the second prompt is ' , aVisibility printString;
				// (GtLMessageElementId indexed: 3);
				// #'chat--message-toolbar';
				satisfies: [ :aToolbar | aToolbar visibility = aVisibility ] ]
]

{ #category : #'examples - scripter' }
GtLMessagesSummaryExamples >> chatToolOnTwoTurns [
	<gtExample>
	| chat scripter |
	chat := self chatWithTwoTurns.
	scripter := self scripterInPagerOn: (GtPhlowChatTool forChat: chat) model: chat.
	self assertToolbarOfSecondPromptIs: BlVisibility hidden in: scripter.
	^ scripter
]

{ #category : #'examples - scripter' }
GtLMessagesSummaryExamples >> chatToolOnTwoTurns_hoverSecondPrompt [
	<gtExample>
	| scripter |
	scripter := self chatToolOnTwoTurns.
	scripter
		mouseMoveOverStep: [ :aStep | 
			aStep
				label: 'Hover the second prompt';
				// (GtLMessageElementId indexed: 3) ].
	self assertToolbarOfSecondPromptIs: BlVisibility visible in: scripter.
	^ scripter
]

{ #category : #'examples - scripter' }
GtLMessagesSummaryExamples >> chatToolOnTwoTurns_summarizeFromSecondPrompt [
	<gtExample>
	| scripter chat |
	scripter := self chatToolOnTwoTurns_hoverSecondPrompt.
	chat := scripter model.
	scripter menuStep
		label: 'Open the message actions';
		// (GtLMessageElementId indexed: 3);
		openDropdownWithId: #'chat--message-actions';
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
				aSummary startItem == (chat messages items at: 3)
					and: [ aSummary messages items asArray
							= (chat messages items copyFrom: 3 to: 4) asArray ] ]
			description: [ 'Summary from the second prompt on' ];
		play.
	self assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLMessagesSummaryExamples >> chatWithTwoTurns [
	<gtExample>
	| chat |
	chat := GtLChat new.
	chat addDefaultSummarizerSpecifications.
	self
		addTurnTo: chat
		withToolsNamed: #('lookupClass' 'getCodeOfMethods' 'classReferences').
	self addTurnTo: chat withToolsNamed: #('lookupClass' 'methodReferences').
	self assert: chat messages size equals: 4.
	^ chat
]

{ #category : #examples }
GtLMessagesSummaryExamples >> messageActionsMenuHasSummarizeAction [
	<gtExample>
	| message menuSelectors |
	message := self chatWithTwoTurns messages items first.
	menuSelectors := (GtLChatMessageActionTarget actionsForObject: message)
			collect: [ :each | each definingMethod selector ].
	self assert: (menuSelectors includes: #gtSummarizeFromMessageFor:).
	self
		assert: ((GtPhlowObjectActionTarget actionsForObject: message)
				anySatisfy: [ :each | each definingMethod selector = #gtSummarizeFromMessageFor: ])
				not.
	self
		assert: (self toolbarActionsDropdownOf: message) class
		equals: GtPhlowDropdownAction.
	^ message
]

{ #category : #examples }
GtLMessagesSummaryExamples >> messageWithoutChatHasNoActionsMenu [
	<gtExample>
	| message |
	message := self toolMessageNamed: 'lookupClass'.
	self assert: (GtLChatMessageActionTarget actionsForObject: message) isEmpty.
	self
		assert: (self toolbarActionsDropdownOf: message) class
		equals: GtPhlowNoAction.
	^ message
]

{ #category : #examples }
GtLMessagesSummaryExamples >> messagesFromMessageOfAnotherChat [
	<gtExample>
	| messages |
	messages := self chatWithTwoTurns
			messagesFrom: (self chatWithTwoTurns messages items at: 3).
	self assert: messages isEmpty.
	^ messages
]

{ #category : #examples }
GtLMessagesSummaryExamples >> messagesFromNestedToolMessage [
	<gtExample>
	| chat firstReplyMessages messages |
	chat := self chatWithTwoTurns.
	firstReplyMessages := (chat messages items at: 2) executionMessages.
	messages := chat messagesFrom: firstReplyMessages second.
	self
		assert: messages items asArray
		equals: (firstReplyMessages allButFirst , (chat messages items copyFrom: 3 to: 4))
				asArray.
	^ messages
]

{ #category : #examples }
GtLMessagesSummaryExamples >> messagesFromReply [
	<gtExample>
	| chat messages |
	chat := self chatWithTwoTurns.
	messages := chat messagesFrom: (chat messages items at: 2).
	self
		assert: messages items asArray
		equals: (chat messages items copyFrom: 2 to: 4) asArray.
	^ messages
]

{ #category : #examples }
GtLMessagesSummaryExamples >> messagesFromSecondUserMessage [
	<gtExample>
	| chat messages |
	chat := self chatWithTwoTurns.
	messages := chat messagesFrom: (chat messages items at: 3).
	self
		assert: messages items asArray
		equals: (chat messages items copyFrom: 3 to: 4) asArray.
	^ messages
]

{ #category : #'examples - scripter' }
GtLMessagesSummaryExamples >> messagesViewOnTwoTurns [
	<gtExample>
	| chat scripter |
	chat := self chatWithTwoTurns.
	scripter := self
			scripterInPagerOn: (GtInspectorTool forObject: chat)
			model: chat.
	scripter inspectorStep
		clickOnTabWithName: 'Messages';
		assertSelectedTabWithName: 'Messages';
		play.
	^ scripter
]

{ #category : #'examples - scripter' }
GtLMessagesSummaryExamples >> messagesViewOnTwoTurns_summarizeFromNestedToolMessage [
	"A nested start cuts its reply: the summary has the rest of the first reply and the whole second turn.
	A reply row shows the text of its last tool message, so the middle tool of the first reply is the one nested row with a unique text."

	<gtExample>
	| scripter chat nestedMessage |
	scripter := self messagesViewOnTwoTurns.
	chat := scripter model.
	nestedMessage := (chat messages items at: 2) executionMessages second.
	scripter menuStep
		label: 'Open the context menu of the nested getCodeOfMethods message';
		openContextMenu;
		onPhlowCellWithString: 'getCodeOfMethods(Object)';
		play.
	scripter menuStep
		clickMenuItemWithLabel: 'Summarize from this message';
		onMenuContainer;
		play.
	scripter inspectorStep
		label: 'The summary opens on the right';
		onPagerPaneWithIndex: 2;
		assertInspectedObjectSatisfies: [ :aSummary | 
				aSummary startItem == nestedMessage
					and: [ (self toolCallsCountIn: aSummary) = 4 ] ]
			description: [ 'Summary from the nested message on, with its 4 tool calls' ];
		play.
	self assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #private }
GtLMessagesSummaryExamples >> scripterInPagerOn: aTool model: aChat [
	^ BlScripter new
		extent: 1400 @ 900;
		model: aChat;
		element: (GtPagerSettings usedPager createWrappedOn: aTool);
		yourself
]

{ #category : #examples }
GtLMessagesSummaryExamples >> summaryFromReplyCountsItsToolCalls [
	<gtExample>
	| chat summary |
	chat := self chatWithTwoTurns.
	summary := chat summaryFromMessage: (chat messages items at: 2).
	self assert: (self toolCallsCountIn: summary) equals: 5.
	^ summary
]

{ #category : #examples }
GtLMessagesSummaryExamples >> summaryFromSecondUserMessage [
	<gtExample>
	| chat secondUserMessage summary |
	chat := self chatWithTwoTurns.
	secondUserMessage := chat messages items at: 3.
	summary := chat summaryFromMessage: secondUserMessage.
	self assert: summary startItem == secondUserMessage.
	self assert: summary objectStorage == chat objectStorage.
	self assert: summary messages size equals: 2.
	self assert: (self toolCallsCountIn: summary) equals: 2.
	^ summary
]

{ #category : #examples }
GtLMessagesSummaryExamples >> summaryShowsRelevantSummarizerViews [
	<gtExample>
	| summary viewMethods |
	summary := self summaryFromSecondUserMessage.
	self assert: summary gtInspectorTargetModels size equals: 1.
	self
		assert: (summary gtInspectorTargetModels first isKindOf: GtLToolCallsByTypeSummarizer).
	viewMethods := (summary gtViewsInContext: GtPhlowContext new)
			collect: [ :each | each definingMethod methodClass -> each definingMethod selector ].
	self
		assert: (viewMethods includes: GtLToolCallsByTypeSummarizer -> #gtGroupedToolsFor:).
	self assert: (viewMethods includes: GtLMessagesSummary -> #gtSummarizersFor:).
	self assert: (viewMethods includes: GtLMessagesSummary -> #gtMessagesFor:).
	^ summary
]

{ #category : #examples }
GtLMessagesSummaryExamples >> summaryUsesChatSpecifications [
	<gtExample>
	| chat summary |
	chat := GtLChat new.
	chat summarizersRegistry
		addSpecification: (GtLToolCallSummarizerSpecification
				forSummarizerClass: GtLToolCallsByTypeSummarizer).
	self addTurnTo: chat withToolsNamed: #('lookupClass').
	summary := chat summaryFromMessage: chat messages items first.
	self assert: summary summarizers size equals: 1.
	self
		assert: summary summarizers first class
		equals: GtLToolCallsByTypeSummarizer.
	self assert: chat summarizersRegistry currentSummarizers isEmpty.
	^ summary
]

{ #category : #examples }
GtLMessagesSummaryExamples >> summaryViewsLeaveGivenContextUnchanged [
	"The summarizer views get their own context with the chat's object storage, like GtLChatMessage>>#gtViewsInContext:."

	<gtExample>
	| summary context |
	summary := self summaryFromSecondUserMessage.
	context := GtPhlowContext new.
	summary gtViewsInContext: context.
	self assert: context objectRegistry ~~ summary objectStorage.
	^ summary
]

{ #category : #private }
GtLMessagesSummaryExamples >> toolCallsCountIn: aSummary [
	^ (aSummary summarizers summarizerKindOf: GtLToolCallsByTypeSummarizer)
		originalToolCalls size
]

{ #category : #private }
GtLMessagesSummaryExamples >> toolMessageNamed: aName [
	^ GtLToolMessage new
		toolCall: (GtLFunctionToolCall new
				name: aName;
				arguments: (Dictionary new
						at: 'className' put: 'Object';
						yourself);
				yourself);
		yourself
]

{ #category : #private }
GtLMessagesSummaryExamples >> toolbarActionsDropdownOf: aMessage [
	^ (GtPhlowActionsCollector new
		pragmaName: #gtLlmAction;
		fromObject: aMessage;
		collect)
		detect: [ :each | each definingMethod selector = #gtMessageActionsDropdownFor: ]
]
