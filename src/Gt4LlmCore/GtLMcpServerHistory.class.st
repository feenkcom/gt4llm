"
I am the history of the tool messages of an MCP server: the messages in the order they were added, and an index of them by the id of their tool call. A chat uses the index to find the tool message of a tool call its agent made (see {{gtMethod:GtLACPToolCall>>#mcpToolMessageIn:}}).

The messages and the index change together, in one lock: each message I add is indexed by its tool call id ({{gtMethod:GtLMcpServerHistory>>#add:}}), and {{gtMethod:GtLMcpServerHistory>>#removeAll}} forgets the ids. For one tool call id, the first message I got stays ({{gtMethod:GtLMcpServerHistory>>#toolMessageWithToolCallId:}}). A message without a tool call id is kept but not indexed; {{gtMethod:GtLMcpServerHistory>>#gtMessagesWithoutToolCallIdFor:}} lists them. I never announce; my server announces after my lock is released.
"
Class {
	#name : #GtLMcpServerHistory,
	#superclass : #Object,
	#instVars : [
		'messages',
		'toolMessagesByToolCallId'
	],
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #'instance creation' }
GtLMcpServerHistory class >> onMessages: anAsyncMutex [
	"A history of the tool messages that anAsyncMutex holds in an OrderedCollection, keeping that lock"

	^ self basicNew
		initializeWithMessages: anAsyncMutex;
		yourself
]

{ #category : #adding }
GtLMcpServerHistory >> add: aToolMessage [
	"Add aToolMessage and index it by the id of its tool call"

	messages
		lock: [ :aCollection | 
			self
				privateIndex: aToolMessage
				in: (self privateToolMessagesByToolCallIdIn: aCollection).
			aCollection add: aToolMessage ].
	^ aToolMessage
]

{ #category : #'gt - extensions' }
GtLMcpServerHistory >> gtMessagesFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Tool messages';
		priority: 10;
		items: [ self snapshot reverse ];
		column: 'Tool call id'
			text: [ :each | (each toolCall ifNotNil: [ :aToolCall | aToolCall id ]) ifNil: [ '' ] ]
			width: 220;
		column: 'Summary' text: [ :each | each contentOneLineSummary ];
		column: 'Created'
			text: [ :each | each createdAt printString ]
			width: 130;
		actionUpdateButton
]

{ #category : #'gt - extensions' }
GtLMcpServerHistory >> gtMessagesWithoutToolCallIdFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Without tool call id';
		priority: 11;
		items: [ self snapshot reverse
				select: [ :each | (each toolCall ifNotNil: [ :aToolCall | aToolCall id ]) isNil ] ];
		column: 'Summary' text: [ :each | each contentOneLineSummary ];
		column: 'Created'
			text: [ :each | each createdAt printString ]
			width: 130;
		actionUpdateButton
]

{ #category : #initialization }
GtLMcpServerHistory >> initialize [
	super initialize.
	self initializeWithMessages: (AsyncMutex for: OrderedCollection new)
]

{ #category : #initialization }
GtLMcpServerHistory >> initializeWithMessages: anAsyncMutex [
	messages := anAsyncMutex
]

{ #category : #private }
GtLMcpServerHistory >> privateIndex: aToolMessage in: anIndex [
	"The first message of a tool call id stays, as in a search of my messages from the start"

	aToolMessage toolCall
		ifNotNil: [ :aToolCall | 
			aToolCall id
				ifNotNil: [ :aToolCallId | anIndex at: aToolCallId ifAbsentPut: [ aToolMessage ] ] ]
]

{ #category : #private }
GtLMcpServerHistory >> privateToolMessagesByToolCallIdIn: aCollection [
	"Sent with my lock held. Built from my messages when first needed, so that a history made with #onMessages: indexes the messages it got"

	^ toolMessagesByToolCallId
		ifNil: [ | anIndex |
			anIndex := Dictionary new.
			aCollection do: [ :each | self privateIndex: each in: anIndex ].
			toolMessagesByToolCallId := anIndex ]
]

{ #category : #removing }
GtLMcpServerHistory >> removeAll [
	"Remove all my messages and forget their ids; answer the removed messages"

	^ messages
		lock: [ :aCollection | 
			| removedMessages |
			removedMessages := aCollection asArray.
			aCollection removeAll.
			toolMessagesByToolCallId := nil.
			removedMessages ]
]

{ #category : #accessing }
GtLMcpServerHistory >> snapshot [
	"My messages, in the order they were added"

	^ messages lock: [ :aCollection | aCollection asArray ]
]

{ #category : #accessing }
GtLMcpServerHistory >> toolMessageWithToolCallId: aToolCallId [
	"The first of my messages whose tool call has aToolCallId, or nil"

	aToolCallId ifNil: [ ^ nil ].
	^ messages
		lock: [ :aCollection | 
			(self privateToolMessagesByToolCallIdIn: aCollection)
				at: aToolCallId
				ifAbsent: [ nil ] ]
]
