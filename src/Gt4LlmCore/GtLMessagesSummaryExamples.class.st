Class {
	#name : #GtLMessagesSummaryExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Summarizers'
}

{ #category : #private }
GtLMessagesSummaryExamples >> addTurnTo: aChat withToolsNamed: aCollectionOfNames [
	| userMessage replyMessage |
	userMessage := aChat createUserMessage.
	aChat addMessage: userMessage.
	replyMessage := GtLReplyMessage new
			summarizersRegistry: aChat summarizersRegistry copy;
			userMessage: userMessage;
			yourself.
	aCollectionOfNames
		do: [ :each | replyMessage addToolMessage: (self toolMessageNamed: each) ].
	aChat addMessage: replyMessage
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
	| chat nestedToolMessage messages |
	chat := self chatWithTwoTurns.
	nestedToolMessage := (chat messages items at: 2) executionMessages second.
	messages := chat messagesFrom: nestedToolMessage.
	self assert: messages size equals: 5.
	self assert: messages items first == nestedToolMessage.
	self assert: (messages items at: 3) == (chat messages items at: 3).
	^ messages
]

{ #category : #examples }
GtLMessagesSummaryExamples >> messagesFromSecondUserMessage [
	<gtExample>
	| chat secondUserMessage messages |
	chat := self chatWithTwoTurns.
	secondUserMessage := chat messages items at: 3.
	messages := chat messagesFrom: secondUserMessage.
	self assert: messages size equals: 3.
	self assert: messages items first == secondUserMessage.
	self
		assert: (messages items allButFirst collect: [ :each | each toolCall name ]) asArray
		equals: #('lookupClass' 'methodReferences').
	^ messages
]

{ #category : #examples }
GtLMessagesSummaryExamples >> summaryFromSecondUserMessage [
	<gtExample>
	| chat secondUserMessage summary |
	chat := self chatWithTwoTurns.
	secondUserMessage := chat messages items at: 3.
	summary := chat summaryFromMessage: secondUserMessage.
	self assert: summary startMessage == secondUserMessage.
	self assert: summary messages size equals: 3.
	self assert: (self toolCallsCountIn: summary) equals: 2.
	self
		assert: (self toolCallsCountIn: (chat summaryFromMessage: chat messages items first))
		equals: 5.
	^ summary
]

{ #category : #examples }
GtLMessagesSummaryExamples >> summaryShowsRelevantSummarizerViews [
	<gtExample>
	| summary viewMethods |
	summary := self summaryFromSecondUserMessage.
	self
		assert: (summary gtInspectorTargetModels collect: [ :each | each class ]) asArray
		equals: {GtLToolCallsByTypeSummarizer}.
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

{ #category : #private }
GtLMessagesSummaryExamples >> toolCallsCountIn: aSummary [
	^ (aSummary summarizers
		detect: [ :each | each class = GtLToolCallsByTypeSummarizer ])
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
