Class {
	#name : #GtLTraitCreationRequest,
	#superclass : #Object,
	#instVars : [
		'targetTraitName',
		'traitCompositionString',
		'comment',
		'packageName',
		'packageTagName',
		'instanceSlotNames',
		'classSlotNames'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #accessing }
GtLTraitCreationRequest >> classSlotNames [
	^ classSlotNames
]

{ #category : #accessing }
GtLTraitCreationRequest >> classSlotNames: aCollection [
	classSlotNames := aCollection
]

{ #category : #'magritte-description' }
GtLTraitCreationRequest >> classSlotNamesDescription [
	<magritteDescription>
	^ MAToManyScalarRelationDescription new
		label: 'Class slots';
		accessor: #classSlotNames;
		classes: {String};
		beOptional
]

{ #category : #accessing }
GtLTraitCreationRequest >> classVariableNames [
	"A trait has no class variables, so its request has no field for them"

	^ #()
]

{ #category : #accessing }
GtLTraitCreationRequest >> comment [
	^ comment
]

{ #category : #accessing }
GtLTraitCreationRequest >> comment: aString [
	comment := aString
]

{ #category : #'magritte - descriptions' }
GtLTraitCreationRequest >> commentDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Comment';
		accessor: #comment;
		beOptional
]

{ #category : #accessing }
GtLTraitCreationRequest >> instanceSlotNames [
	^ instanceSlotNames
]

{ #category : #accessing }
GtLTraitCreationRequest >> instanceSlotNames: aCollection [
	instanceSlotNames := aCollection
]

{ #category : #'magritte-description' }
GtLTraitCreationRequest >> instanceSlotNamesDescription [
	<magritteDescription>
	^ MAToManyScalarRelationDescription new
		label: 'Instance slots';
		accessor: #instanceSlotNames;
		classes: {String};
		beOptional
]

{ #category : #testing }
GtLTraitCreationRequest >> isErrorDomainObject [
	^false
]

{ #category : #testing }
GtLTraitCreationRequest >> isTraitCreationRequest [
	^ true
]

{ #category : #accessing }
GtLTraitCreationRequest >> packageName [
	^ packageName
]

{ #category : #accessing }
GtLTraitCreationRequest >> packageName: aString [
	packageName := aString
]

{ #category : #'magritte-description' }
GtLTraitCreationRequest >> packageNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Package';
		accessor: #packageName;
		beRequired
]

{ #category : #accessing }
GtLTraitCreationRequest >> packageTagName [
	^ packageTagName
]

{ #category : #accessing }
GtLTraitCreationRequest >> packageTagName: aString [
	packageTagName := aString
]

{ #category : #'magritte-description' }
GtLTraitCreationRequest >> packageTagNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Package tag';
		accessor: #packageTagName;
		beOptional
]

{ #category : #printing }
GtLTraitCreationRequest >> printOn: aStream [
	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		nextPutAll: (targetTraitName ifNil: [ 'unnamed' ]);
		nextPut: $)
]

{ #category : #accessing }
GtLTraitCreationRequest >> superclassName [
	^ Trait name
]

{ #category : #accessing }
GtLTraitCreationRequest >> targetClassName [
	^ self targetTraitName
]

{ #category : #accessing }
GtLTraitCreationRequest >> targetNameKey [
	^ 'targetTraitName'
]

{ #category : #accessing }
GtLTraitCreationRequest >> targetTraitName [
	^ targetTraitName
]

{ #category : #accessing }
GtLTraitCreationRequest >> targetTraitName: anObject [
	targetTraitName := anObject
]

{ #category : #'magritte-description' }
GtLTraitCreationRequest >> targetTraitNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Target trait name';
		accessor: #targetTraitName;
		beRequired
]

{ #category : #accessing }
GtLTraitCreationRequest >> traitCompositionString [
	^ traitCompositionString
]

{ #category : #accessing }
GtLTraitCreationRequest >> traitCompositionString: aString [
	traitCompositionString := aString
]

{ #category : #'magritte - descriptions' }
GtLTraitCreationRequest >> traitCompositionStringDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Trait composition';
		accessor: #traitCompositionString;
		beOptional
]
