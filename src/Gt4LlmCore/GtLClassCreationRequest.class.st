Class {
	#name : #GtLClassCreationRequest,
	#superclass : #Object,
	#instVars : [
		'targetClassName',
		'superclassName',
		'traitCompositionString',
		'comment',
		'packageName',
		'packageTagName',
		'instanceSlotNames',
		'classSlotNames',
		'classVariableNames'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #accessing }
GtLClassCreationRequest >> classSlotNames [
	^ classSlotNames
]

{ #category : #accessing }
GtLClassCreationRequest >> classSlotNames: aCollection [
	classSlotNames := aCollection
]

{ #category : #'magritte-description' }
GtLClassCreationRequest >> classSlotNamesDescription [
	<magritteDescription>
	^ MAToManyScalarRelationDescription new
		label: 'Class slots';
		accessor: #classSlotNames;
		classes: {String};
		beOptional
]

{ #category : #accessing }
GtLClassCreationRequest >> classVariableNames [
	^ classVariableNames
]

{ #category : #accessing }
GtLClassCreationRequest >> classVariableNames: aCollection [
	classVariableNames := aCollection
]

{ #category : #'magritte-description' }
GtLClassCreationRequest >> classVariableNamesDescription [
	<magritteDescription>
	^ MAToManyScalarRelationDescription new
		label: 'Class variables';
		accessor: #classVariableNames;
		classes: {String};
		beOptional
]

{ #category : #accessing }
GtLClassCreationRequest >> comment [
	^ comment
]

{ #category : #accessing }
GtLClassCreationRequest >> comment: aString [
	comment := aString
]

{ #category : #'magritte - descriptions' }
GtLClassCreationRequest >> commentDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Comment';
		accessor: #comment;
		beOptional
]

{ #category : #accessing }
GtLClassCreationRequest >> instanceSlotNames [
	^ instanceSlotNames
]

{ #category : #accessing }
GtLClassCreationRequest >> instanceSlotNames: aCollection [
	instanceSlotNames := aCollection
]

{ #category : #'magritte-description' }
GtLClassCreationRequest >> instanceSlotNamesDescription [
	<magritteDescription>
	^ MAToManyScalarRelationDescription new
		label: 'Instance slots';
		accessor: #instanceSlotNames;
		classes: {String};
		beOptional
]

{ #category : #testing }
GtLClassCreationRequest >> isErrorDomainObject [
	^false
]

{ #category : #testing }
GtLClassCreationRequest >> isTraitCreationRequest [
	^ false
]

{ #category : #accessing }
GtLClassCreationRequest >> packageName [
	^ packageName
]

{ #category : #accessing }
GtLClassCreationRequest >> packageName: aString [
	packageName := aString
]

{ #category : #'magritte-description' }
GtLClassCreationRequest >> packageNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Package';
		accessor: #packageName;
		beRequired
]

{ #category : #accessing }
GtLClassCreationRequest >> packageTagName [
	^ packageTagName
]

{ #category : #accessing }
GtLClassCreationRequest >> packageTagName: aString [
	packageTagName := aString
]

{ #category : #'magritte-description' }
GtLClassCreationRequest >> packageTagNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Package tag';
		accessor: #packageTagName;
		beOptional
]

{ #category : #printing }
GtLClassCreationRequest >> printOn: aStream [
	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		nextPutAll: (targetClassName ifNil: [ 'unnamed' ]);
		nextPut: $)
]

{ #category : #accessing }
GtLClassCreationRequest >> superclassName [
	^ superclassName
]

{ #category : #accessing }
GtLClassCreationRequest >> superclassName: aString [
	superclassName := aString
]

{ #category : #'magritte-description' }
GtLClassCreationRequest >> superclassNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Superclass name';
		accessor: #superclassName;
		beRequired
]

{ #category : #accessing }
GtLClassCreationRequest >> targetClassName [
	^ targetClassName
]

{ #category : #accessing }
GtLClassCreationRequest >> targetClassName: aString [
	targetClassName := aString
]

{ #category : #'magritte-description' }
GtLClassCreationRequest >> targetClassNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Target class name';
		accessor: #targetClassName;
		beRequired
]

{ #category : #accessing }
GtLClassCreationRequest >> targetNameKey [
	^ 'targetClassName'
]

{ #category : #accessing }
GtLClassCreationRequest >> traitCompositionString [
	^ traitCompositionString
]

{ #category : #accessing }
GtLClassCreationRequest >> traitCompositionString: aString [
	traitCompositionString := aString
]

{ #category : #'magritte - descriptions' }
GtLClassCreationRequest >> traitCompositionStringDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Trait composition';
		accessor: #traitCompositionString;
		beOptional
]
