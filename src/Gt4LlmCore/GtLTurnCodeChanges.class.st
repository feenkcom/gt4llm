"
I am the code changes of one turn of a summarized conversation, summarized over the messages of the turn by the summarizer of a code changes specification: a {{gtClass:GtLCodeChangesToolCallsSummarizer}} or a subclass replacing it.

objectStorage is the one of the conversation: the object links in the prompt and the reply refer to its objects.

In the views of {{gtClass:GtLCodeChangesPerTurnSummarizer}} I am the parent node of the package change histories of the turn.
"
Class {
	#name : #GtLTurnCodeChanges,
	#superclass : #Object,
	#instVars : [
		'turn',
		'objectStorage',
		'codeChangesSummarizer',
		'packageChangeHistories'
	],
	#category : #'Gt4LlmCore-Summaries'
}

{ #category : #'instance creation' }
GtLTurnCodeChanges class >> forTurn: aSummarizedTurn objectStorage: anObjectStorage codeChangesSpecification: aSpecification [
	^ self new
		initializeWithTurn: aSummarizedTurn
			objectStorage: anObjectStorage
			codeChangesSpecification: aSpecification;
		yourself
]

{ #category : #accessing }
GtLTurnCodeChanges >> codeChangesCount [
	^ self codeChangesSummarizer codeChanges size
]

{ #category : #accessing }
GtLTurnCodeChanges >> codeChangesDescription [
	| changesCount |
	changesCount := self codeChangesCount.
	^ changesCount printString , ' '
		, ('code change' asPluralBasedOn: changesCount)
]

{ #category : #accessing }
GtLTurnCodeChanges >> codeChangesSummarizer [
	^ codeChangesSummarizer
]

{ #category : #views }
GtLTurnCodeChanges >> gtMessagesFor: aView [
	<gtView>
	^ aView forward
		title: 'Messages';
		priority: 30;
		object: [ self turn messages ];
		view: #gtMessagesFor:
]

{ #category : #views }
GtLTurnCodeChanges >> gtPackageChangeHistoriesFor: aView [
	<gtView>
	^ aView forward
		title: 'Changes by package';
		priority: 10;
		object: [ self codeChangesSummarizer ];
		view: #gtPackageChangeHistoriesFor:
]

{ #category : #views }
GtLTurnCodeChanges >> gtReplyFor: aView [
	<gtView>
	self turn replyText trimBoth ifEmpty: [ ^ aView empty ].
	^ aView explicit
		title: 'Reply';
		priority: 20;
		stencil: [ GtLTurnCodeChangesElement
				newTextElementFor: self turn replyText
				objectStorage: self objectStorage ]
]

{ #category : #views }
GtLTurnCodeChanges >> gtViewChangeDescriptionElement [
	^ GtLLabeledChangeDescriptionElement new updateForString: self label
]

{ #category : #views }
GtLTurnCodeChanges >> gtViewChangeHistoryChildren [
	^ self packageChangeHistories items
]

{ #category : #views }
GtLTurnCodeChanges >> gtViewChangeIcon [
	^ BrGlamorousVectorIcons chat
]

{ #category : #testing }
GtLTurnCodeChanges >> hasCodeChanges [
	^ self codeChangesSummarizer hasSummaryData
]

{ #category : #initialization }
GtLTurnCodeChanges >> initializeWithTurn: aSummarizedTurn objectStorage: anObjectStorage codeChangesSpecification: aSpecification [
	turn := aSummarizedTurn.
	objectStorage := anObjectStorage.
	codeChangesSummarizer := aSpecification
			buildForMessages: aSummarizedTurn messages
]

{ #category : #accessing }
GtLTurnCodeChanges >> label [
	^ self turn label
]

{ #category : #accessing }
GtLTurnCodeChanges >> objectStorage [
	^ objectStorage
]

{ #category : #accessing }
GtLTurnCodeChanges >> packageChangeHistories [
	^ packageChangeHistories
		ifNil: [ packageChangeHistories := self codeChangesSummarizer packageChangeHistories ]
]

{ #category : #printing }
GtLTurnCodeChanges >> printOn: aStream [
	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		nextPutAll: self codeChangesDescription;
		nextPutAll: ': ';
		nextPutAll: self label;
		nextPut: $)
]

{ #category : #accessing }
GtLTurnCodeChanges >> turn [
	^ turn
]
