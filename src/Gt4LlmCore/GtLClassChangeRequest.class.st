Class {
	#name : #GtLClassChangeRequest,
	#superclass : #Object,
	#instVars : [
		'targetClassName',
		'superclassName',
		'traitCompositionString',
		'packageName',
		'packageTagName',
		'instanceSlotNames',
		'classSlotNames',
		'classVariableNames'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #accessing }
GtLClassChangeRequest >> classSlotNames [
	^ classSlotNames
]

{ #category : #accessing }
GtLClassChangeRequest >> classSlotNames: aCollection [
	classSlotNames := aCollection
]

{ #category : #magritte }
GtLClassChangeRequest >> classSlotNamesDescription [
	<magritteDescription>
	^ MAToManyScalarRelationDescription new
		label: 'Class slots';
		accessor: #classSlotNames;
		classes: {String};
		beOptional
]

{ #category : #accessing }
GtLClassChangeRequest >> classVariableNames [
	^ classVariableNames
]

{ #category : #accessing }
GtLClassChangeRequest >> classVariableNames: aCollection [
	classVariableNames := aCollection
]

{ #category : #magritte }
GtLClassChangeRequest >> classVariableNamesDescription [
	<magritteDescription>
	^ MAToManyScalarRelationDescription new
		label: 'Class variables';
		accessor: #classVariableNames;
		classes: {String};
		beOptional
]

{ #category : #accessing }
GtLClassChangeRequest >> instanceSlotNames [
	^ instanceSlotNames
]

{ #category : #accessing }
GtLClassChangeRequest >> instanceSlotNames: aCollection [
	instanceSlotNames := aCollection
]

{ #category : #magritte }
GtLClassChangeRequest >> instanceSlotNamesDescription [
	<magritteDescription>
	^ MAToManyScalarRelationDescription new
		label: 'Instance slots';
		accessor: #instanceSlotNames;
		classes: {String};
		beOptional
]

{ #category : #accessing }
GtLClassChangeRequest >> packageName [
	^ packageName
]

{ #category : #accessing }
GtLClassChangeRequest >> packageName: aString [
	packageName := aString
]

{ #category : #magritte }
GtLClassChangeRequest >> packageNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Package';
		accessor: #packageName;
		beOptional
]

{ #category : #accessing }
GtLClassChangeRequest >> packageTagName [
	^ packageTagName
]

{ #category : #accessing }
GtLClassChangeRequest >> packageTagName: aString [
	packageTagName := aString
]

{ #category : #magritte }
GtLClassChangeRequest >> packageTagNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Package tag';
		accessor: #packageTagName;
		beOptional
]

{ #category : #printing }
GtLClassChangeRequest >> printOn: aStream [
	super printOn: aStream.
	aStream
		parenthesize: [ aStream nextPutAll: (targetClassName ifNil: [ 'unnamed' ]).
			superclassName
				ifNotNil: [ aStream
						nextPutAll: ' < ';
						nextPutAll: superclassName ].
			instanceSlotNames
				ifNotNil: [ :ivars | 
					aStream
						nextPutAll: ' ivars: ';
						nextPutAll: ivars asArray asString ].
			classVariableNames
				ifNotNil: [ :cvars | 
					aStream
						nextPutAll: ' cvars: ';
						nextPutAll: cvars asArray asString ].
			packageName
				ifNotNil: [ aStream
						nextPutAll: ' in ';
						nextPutAll: packageName ] ]
]

{ #category : #accessing }
GtLClassChangeRequest >> superclassName [
	^ superclassName
]

{ #category : #accessing }
GtLClassChangeRequest >> superclassName: aString [
	superclassName := aString
]

{ #category : #magritte }
GtLClassChangeRequest >> superclassNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Superclass name';
		accessor: #superclassName;
		beOptional
]

{ #category : #accessing }
GtLClassChangeRequest >> targetClassName [
	^ targetClassName
]

{ #category : #accessing }
GtLClassChangeRequest >> targetClassName: aString [
	targetClassName := aString
]

{ #category : #magritte }
GtLClassChangeRequest >> targetClassNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Target class name';
		accessor: #targetClassName;
		beRequired
]

{ #category : #accessing }
GtLClassChangeRequest >> traitCompositionString [
	^ traitCompositionString
]

{ #category : #accessing }
GtLClassChangeRequest >> traitCompositionString: aString [
	traitCompositionString := aString
]

{ #category : #magritte }
GtLClassChangeRequest >> traitCompositionStringDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Trait composition';
		accessor: #traitCompositionString;
		beOptional
]
