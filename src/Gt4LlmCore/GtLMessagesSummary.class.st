"
I hold the messages from a starting item on (a chat message, or an ACP turn, message or tool call), including it, together with the tool call summarizers built for them. For a chat they are the chat messages (user, reply and nested tool messages); for an ACP session they are the MCP tool messages of its tool calls. I show the views of the relevant summarizers, like GtLReplyMessage. See GtLChat>>#summaryFromMessage: and GtLACPSession>>#summaryFromTurn:item:.
"
Class {
	#name : #GtLMessagesSummary,
	#superclass : #Object,
	#instVars : [
		'startItem',
		'messages',
		'summarizers',
		'objectStorage'
	],
	#category : #'Gt4LlmCore-Summaries'
}

{ #category : #'gt - extensions' }
GtLMessagesSummary >> gtInspectorTargetModels [
	summarizers ifNil: [ ^ #() ].
	^ summarizers select: [ :each | each isRelevant ]
]

{ #category : #'gt - extensions' }
GtLMessagesSummary >> gtMessagesFor: aView [
	<gtView>
	messages ifNil: [ ^ aView empty ].
	^ aView columnedList
		title: 'Messages';
		priority: 50;
		items: [ messages ];
		column: 'Role'
			text: [ :each | each roleLabel ]
			width: 70;
		column: 'Content' text: [ :each | each contentOneLineSummary ];
		column: 'Created'
			text: [ :each | each createdAt asStringYMDHMS ]
			width: 120
]

{ #category : #'gt - extensions' }
GtLMessagesSummary >> gtSummarizersFor: aView [
	<gtView>
	summarizers ifNil: [ ^ aView empty ].
	^ aView forward
		title: 'Summarizers';
		priority: 55;
		object: [ summarizers ];
		view: #gItemsFor:
]

{ #category : #'gt - extensions' }
GtLMessagesSummary >> gtViewsInContext: aPhlowContext [
	| collectedViews summarizersContext |
	summarizersContext := objectStorage
			ifNil: [ aPhlowContext ]
			ifNotNil: [ GtPhlowContext new objectRegistry: objectStorage ].
	collectedViews := Array
			streamContents: [ :aStream | 
				aStream nextPutAll: (super gtViewsInContext: aPhlowContext).
				self gtInspectorTargetModels
					do: [ :eachTargetModel | 
						aStream
							nextPutAll: (GtPhlowViewsCollector new
									fromObject: eachTargetModel;
									pragmaNames: GtLSettings messageViewPragmaNames;
									context: summarizersContext;
									collect) ] ].
	GtPhlowUtility sortByPriority: collectedViews.
	^ collectedViews
]

{ #category : #accessing }
GtLMessagesSummary >> messages [
	^ messages
]

{ #category : #accessing }
GtLMessagesSummary >> messages: aMessagesGroup [
	messages := aMessagesGroup
]

{ #category : #accessing }
GtLMessagesSummary >> objectStorage [
	^ objectStorage
]

{ #category : #accessing }
GtLMessagesSummary >> objectStorage: anObjectStorage [
	objectStorage := anObjectStorage
]

{ #category : #printing }
GtLMessagesSummary >> printOn: aStream [
	super printOn: aStream.
	messages ifNil: [ ^ self ].
	aStream
		nextPutAll: ' [';
		print: messages size;
		nextPutAll: ' messages]'
]

{ #category : #accessing }
GtLMessagesSummary >> startItem [
	^ startItem
]

{ #category : #accessing }
GtLMessagesSummary >> startItem: anObject [
	startItem := anObject
]

{ #category : #accessing }
GtLMessagesSummary >> summarizers [
	^ summarizers
]

{ #category : #accessing }
GtLMessagesSummary >> summarizers: aSummarizersGroup [
	summarizers := aSummarizersGroup
]
