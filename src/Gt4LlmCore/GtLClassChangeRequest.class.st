Class {
	#name : #GtLClassChangeRequest,
	#superclass : #Object,
	#instVars : [
		'targetClassName',
		'superclassName',
		'instanceVariables',
		'classVariables',
		'classInstanceVariables',
		'traitCompositionString',
		'packageName',
		'packageTagName'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #accessing }
GtLClassChangeRequest >> classInstanceVariables [
	^ classInstanceVariables
]

{ #category : #accessing }
GtLClassChangeRequest >> classInstanceVariables: aStringOrCollection [
	classInstanceVariables := aStringOrCollection
]

{ #category : #magritte }
GtLClassChangeRequest >> classInstanceVariablesDescription [
	<magritteDescription>
	^ MAToManyScalarRelationDescription new
		label: 'Class instance variables';
		accessor: #classInstanceVariables;
		classes: {String};
		beOptional
]

{ #category : #accessing }
GtLClassChangeRequest >> classVariables [
	^ classVariables
]

{ #category : #accessing }
GtLClassChangeRequest >> classVariables: aStringOrCollection [
	classVariables := aStringOrCollection
]

{ #category : #magritte }
GtLClassChangeRequest >> classVariablesDescription [
	<magritteDescription>
	^ MAToManyScalarRelationDescription new
		label: 'Class variables';
		accessor: #classVariables;
		classes: { String };
		beOptional
]

{ #category : #accessing }
GtLClassChangeRequest >> instanceVariables [
	^ instanceVariables
]

{ #category : #accessing }
GtLClassChangeRequest >> instanceVariables: aStringOrCollection [
	instanceVariables := aStringOrCollection
]

{ #category : #magritte }
GtLClassChangeRequest >> instanceVariablesDescription [
	<magritteDescription>
	^ MAToManyScalarRelationDescription new
		label: 'Instance variables';
		accessor: #instanceVariables;
		classes: { String };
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
			instanceVariables
				ifNotNil: [ :ivars | 
					aStream
						nextPutAll: ' ivars: ';
						nextPutAll: ivars asArray asString ].
			classVariables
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
