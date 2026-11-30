"
I am an examples-only visitor that knows only string and to-many scalar relation descriptions. I show that a visitor that does not know {{gtClass:GtLStringEncodedValueDescription}} and {{gtClass:GtLStringEncodedValuesDescription}} still visits them, as a string and as a to-many scalar relation (see {{gtClass:GtLStringEncodedValueExamples}}).
"
Class {
	#name : #GtLExampleDescriptionKindVisitor,
	#superclass : #MAVisitor,
	#instVars : [
		'visitedKinds'
	],
	#category : #'Gt4LlmCore-Examples-Magritte'
}

{ #category : #visiting }
GtLExampleDescriptionKindVisitor >> visitContainer: aContainer [
	aContainer children do: [ :each | self visit: each ]
]

{ #category : #visiting }
GtLExampleDescriptionKindVisitor >> visitStringDescription: aDescription [
	self visitedKinds add: aDescription accessor readSelector -> #string
]

{ #category : #visiting }
GtLExampleDescriptionKindVisitor >> visitToManyScalarRelationDescription: aDescription [
	self visitedKinds add: aDescription accessor readSelector -> #toManyScalar
]

{ #category : #accessing }
GtLExampleDescriptionKindVisitor >> visitedKinds [
	^ visitedKinds ifNil: [ visitedKinds := OrderedCollection new ]
]
