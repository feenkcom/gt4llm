"
I hold the messages of a chat starting from a given message, including it, together with the tool call summarizers built for them.
"
Class {
	#name : #GtLMessagesSummary,
	#superclass : #Object,
	#instVars : [
		'startMessage',
		'messages',
		'summarizers'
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
		priority: 20;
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
	^ aView columnedList
		title: 'Summarizers';
		priority: 30;
		items: [ summarizers ];
		column: 'Summary' text: [ :each | each title ];
		column: 'Details' text: [ :each | each summaryText ];
		column: 'Has data'
			text: [ :each | each hasSummaryData ifTrue: [ 'yes' ] ifFalse: [ 'no' ] ]
			width: 100
]

{ #category : #'gt - extensions' }
GtLMessagesSummary >> gtViewsInContext: aPhlowContext [
	| collectedViews |
	collectedViews := Array
			streamContents: [ :aStream | 
				aStream nextPutAll: (super gtViewsInContext: aPhlowContext).
				self gtInspectorTargetModels
					do: [ :eachTargetModel | 
						aStream
							nextPutAll: (GtPhlowViewsCollector new
									fromObject: eachTargetModel;
									pragmaNames: GtLSettings messageViewPragmaNames;
									context: aPhlowContext;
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
GtLMessagesSummary >> startMessage [
	^ startMessage
]

{ #category : #accessing }
GtLMessagesSummary >> startMessage: aMessage [
	startMessage := aMessage
]

{ #category : #accessing }
GtLMessagesSummary >> summarizers [
	^ summarizers
]

{ #category : #accessing }
GtLMessagesSummary >> summarizers: aSummarizersGroup [
	summarizers := aSummarizersGroup
]
