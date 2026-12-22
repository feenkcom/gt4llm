"
I am one turn of a summarized conversation: the reply or assistant message I come from (source) and the messages that hold my tool calls (the reply itself for a chat, the MCP tool messages for an ACP session).

A partial turn starts in the middle of its source, when a summary starts at a message inside it; its label then starts with 'Part of: '.
"
Class {
	#name : #GtLSummarizedTurn,
	#superclass : #Object,
	#instVars : [
		'source',
		'messages',
		'isPartial'
	],
	#category : #'Gt4LlmCore-Summaries'
}

{ #category : #'instance creation' }
GtLSummarizedTurn class >> source: aMessage messages: aMessagesGroup isPartial: aBoolean [
	^ self new
		initializeWithSource: aMessage
			messages: aMessagesGroup
			isPartial: aBoolean;
		yourself
]

{ #category : #accessing }
GtLSummarizedTurn >> agentLabel [
	^ self source summarizedTurnAgentLabel
]

{ #category : #accessing }
GtLSummarizedTurn >> description [
	^ self source summarizedTurnDescription
]

{ #category : #'gt-extensions' }
GtLSummarizedTurn >> gtMessagesFor: aView [
	<gtView>
	^ aView forward
		title: 'Messages';
		priority: 10;
		object: [ self messages ];
		view: #gtMessagesFor:
]

{ #category : #initialization }
GtLSummarizedTurn >> initializeWithSource: aMessage messages: aMessagesGroup isPartial: aBoolean [
	source := aMessage.
	messages := aMessagesGroup.
	isPartial := aBoolean
]

{ #category : #testing }
GtLSummarizedTurn >> isPartial [
	^ isPartial
]

{ #category : #accessing }
GtLSummarizedTurn >> label [
	^ self isPartial
		ifTrue: [ 'Part of: ' , self description ]
		ifFalse: [ self description ]
]

{ #category : #accessing }
GtLSummarizedTurn >> messages [
	^ messages
]

{ #category : #printing }
GtLSummarizedTurn >> printOn: aStream [
	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		nextPutAll: self label;
		nextPut: $)
]

{ #category : #accessing }
GtLSummarizedTurn >> promptText [
	^ self source summarizedTurnPromptText
]

{ #category : #accessing }
GtLSummarizedTurn >> replyText [
	^ self source summarizedTurnReplyText
]

{ #category : #accessing }
GtLSummarizedTurn >> source [
	^ source
]

{ #category : #copying }
GtLSummarizedTurn >> withOnlyMessagesIn: aCollection [
	^ self class
		source: self source
		messages: (self messages select: [ :each | aCollection includes: each ])
		isPartial: self isPartial
]

{ #category : #copying }
GtLSummarizedTurn >> withoutMessagesIn: aCollection [
	^ self class
		source: self source
		messages: (self messages reject: [ :each | aCollection includes: each ])
		isPartial: self isPartial
]
