"
I summarize a collection of tool calls extracted from chat messages: the tool calls of a group of tool calls, or the ones of a group of messages. My subclasses extract specific summary data and expose views for it.
"
Class {
	#name : #GtLToolCallsSummarizer,
	#superclass : #GtLAbstractInteractionSummarizer,
	#instVars : [
		'originalToolCalls'
	],
	#category : #'Gt4LlmCore-Summaries'
}

{ #category : #'instance creation' }
GtLToolCallsSummarizer class >> currentSummarizers [
	^ (self allSubclasses reject: [ :each |
			each isAbstract or: [ each isActive  not ] ])
		collect: [ :each | each new ]
]

{ #category : #'instance creation' }
GtLToolCallsSummarizer class >> forMessages: aCollection [
	^ self new
		initializeWithMessages: aCollection;
		yourself
]

{ #category : #testing }
GtLToolCallsSummarizer class >> isAbstract [
	^ self name = #GtLToolCallsSummarizer
]

{ #category : #testing }
GtLToolCallsSummarizer class >> isApplicableToMessages: aMessagesGroup [
	^ true
]

{ #category : #testing }
GtLToolCallsSummarizer class >> isApplicableToToolCalls: aToolCallsGroup [
	^ true
]

{ #category : #views }
GtLToolCallsSummarizer >> gtViewRelevantToolCallsFor: aView [
	<gtView>
	
	^ aView forward
		title: 'Relevant calls';
		priority: 55;
		object: [ self relevantToolCalls ];
		view: #gtItemsFor:
]

{ #category : #testing }
GtLToolCallsSummarizer >> hasSummaryData [
	^ self relevantToolCalls notEmpty
]

{ #category : #initialization }
GtLToolCallsSummarizer >> initializeWithConversation: aSummarizedConversation [
	self initializeWithMessages: aSummarizedConversation messages
]

{ #category : #initialization }
GtLToolCallsSummarizer >> initializeWithMessages: aMessageGroup [
	self initializeWithToolCalls: (self toolCallsFromMessages: aMessageGroup)
]

{ #category : #initialization }
GtLToolCallsSummarizer >> initializeWithToolCalls: aToolCallGroup [
	self originalToolCalls: aToolCallGroup
]

{ #category : #accessing }
GtLToolCallsSummarizer >> originalToolCalls [
	^ originalToolCalls ifNil: [ #() ]
]

{ #category : #accessing }
GtLToolCallsSummarizer >> originalToolCalls: aCollection [
	originalToolCalls := aCollection
]

{ #category : #accessing }
GtLToolCallsSummarizer >> relevantToolCalls [
	^ #()
]

{ #category : #enumerating }
GtLToolCallsSummarizer >> toolCallsDo: aBlock [
	self originalToolCalls do: aBlock
]

{ #category : #private }
GtLToolCallsSummarizer >> toolCallsFromMessages: aMessageGroup [
	| toolCalls |
	toolCalls := GtLFunctionToolCallGroup new.
	aMessageGroup do: [ :aMessage |
		aMessage messagesDo: [ :currentMessage |
			currentMessage isToolMessage ifTrue: [ toolCalls add: currentMessage toolCall ] ] ].
	^ toolCalls
]

{ #category : #enumerating }
GtLToolCallsSummarizer >> toolCallsSelect: aBlock [
	^ self originalToolCalls select: aBlock
]
