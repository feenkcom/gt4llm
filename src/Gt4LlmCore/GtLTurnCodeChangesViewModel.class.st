"
I hold the code changes of one turn for GtLTurnCodeChangesElement, together with what the user chose in it: whether the prompt and the reply are expanded, and the selected tab of the reply. The element can be rebuilt, as a list reuses its elements, and I keep these choices.
"
Class {
	#name : #GtLTurnCodeChangesViewModel,
	#superclass : #Object,
	#instVars : [
		'turnCodeChanges',
		'isPromptExpanded',
		'isReplyExpanded',
		'selectedTabTitle'
	],
	#category : #'Gt4LlmCore-Summaries'
}

{ #category : #'instance creation' }
GtLTurnCodeChangesViewModel class >> forTurnCodeChanges: aTurnCodeChanges [
	^ self new
		turnCodeChanges: aTurnCodeChanges;
		yourself
]

{ #category : #accessing }
GtLTurnCodeChangesViewModel >> changesDescription [
	^ self turn isPartial
		ifTrue: [ self turnCodeChanges codeChangesDescription , ', in part of the turn' ]
		ifFalse: [ self turnCodeChanges codeChangesDescription ]
]

{ #category : #initialization }
GtLTurnCodeChangesViewModel >> initialize [
	super initialize.
	isPromptExpanded := false.
	isReplyExpanded := true
]

{ #category : #accessing }
GtLTurnCodeChangesViewModel >> isPromptExpanded [
	^ isPromptExpanded
]

{ #category : #accessing }
GtLTurnCodeChangesViewModel >> isReplyExpanded [
	^ isReplyExpanded
]

{ #category : #printing }
GtLTurnCodeChangesViewModel >> printOn: aStream [
	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		nextPutAll: self turn label;
		nextPut: $)
]

{ #category : #accessing }
GtLTurnCodeChangesViewModel >> promptExpanded: aBoolean [
	isPromptExpanded := aBoolean
]

{ #category : #accessing }
GtLTurnCodeChangesViewModel >> replyExpanded: aBoolean [
	isReplyExpanded := aBoolean
]

{ #category : #accessing }
GtLTurnCodeChangesViewModel >> selectedTabTitle [
	^ selectedTabTitle
]

{ #category : #accessing }
GtLTurnCodeChangesViewModel >> selectedTabTitle: aString [
	selectedTabTitle := aString
]

{ #category : #accessing }
GtLTurnCodeChangesViewModel >> turn [
	^ self turnCodeChanges turn
]

{ #category : #accessing }
GtLTurnCodeChangesViewModel >> turnCodeChanges [
	^ turnCodeChanges
]

{ #category : #accessing }
GtLTurnCodeChangesViewModel >> turnCodeChanges: aTurnCodeChanges [
	turnCodeChanges := aTurnCodeChanges
]
