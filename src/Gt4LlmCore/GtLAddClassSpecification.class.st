Class {
	#name : #GtLAddClassSpecification,
	#superclass : #GtLClassTransformationSpecification,
	#instVars : [
		'packageName',
		'superclassName',
		'targetClassName',
		'packageTagName',
		'instanceSlotNames'
	],
	#category : #'Gt4LlmCore-Formats'
}

{ #category : #'as yet unclassified' }
GtLAddClassSpecification class >> isConcrete [
	^ true
]

{ #category : #accessing }
GtLAddClassSpecification class >> jsonSchemaLabel [
	^ 'AddClass'
]

{ #category : #accessing }
GtLAddClassSpecification >> addedClassName [
	^ targetClassName
]

{ #category : #'as yet unclassified' }
GtLAddClassSpecification >> asRefactoringIn: aNamespace [
	^ (GtRBAddClassWithVarsRefactoring
		model: aNamespace
		addClass: targetClassName asSymbol
		superclass: superclassName asSymbol
		subclasses: {}
		package: packageName trimBoth
		tag: (self hasTag ifTrue: [ packageTagName trimBoth ]))
		instanceVariableNames: self trimmedInstanceSlotNames;
		yourself
]

{ #category : #'as yet unclassified' }
GtLAddClassSpecification >> descriptionContainer [
	^ super descriptionContainer
		comment: 'Adds the class targetClassName, a subclass of superclassName, to the package packageName, in the package tag packageTagName when given, with the instance variables instanceSlotNames.'
]

{ #category : #printing }
GtLAddClassSpecification >> gtDisplayOn: aStream [
	aStream
		nextPutAll: 'Add class ';
		nextPutAll: targetClassName asString;
		nextPutAll: ' as subclass of ';
		nextPutAll: superclassName asString.
	self trimmedInstanceSlotNames
		ifNotEmpty: [ :someNames | 
			aStream
				nextPutAll: ' with slots ';
				nextPutAll: (' ' join: someNames) ].
	self hasTag
		ifTrue: [ aStream
				nextPutAll: ' in tag ';
				nextPutAll: packageTagName trimBoth ]
]

{ #category : #validation }
GtLAddClassSpecification >> gtParameterProblems [
	| problems |
	problems := OrderedCollection new.
	targetClassName isEmptyOrNil
		ifTrue: [ problems add: 'Missing new class name' ]
		ifFalse: [ (RBCondition isValidClassName: targetClassName asString) check
				ifFalse: [ problems
						add: targetClassName
								, ' is not a valid class name: it must start with an uppercase letter and contain only letters, digits and underscores' ] ].
	superclassName isEmptyOrNil ifTrue: [ problems add: 'Missing superclass name' ].
	packageName isEmptyOrNil ifTrue: [ problems add: 'Missing package name' ].
	GtLVariableNamesValidator new
		namesIn: instanceSlotNames
		field: 'instanceSlotNames'
		ifError: [ :anError | problems add: anError errorMessage ].
	^ problems collect: [ :each | self parameterProblem: each ] as: Array
]

{ #category : #validation }
GtLAddClassSpecification >> gtPreconditionProblemsAfterAdding: someClassNames [
	"RB reports most of these problems as a failed precondition, so check them first. The superclass may be added by an earlier transformation of the same call"

	| problems superclass |
	problems := OrderedCollection new.
	((Smalltalk globals includesKey: targetClassName asSymbol)
		or: [ someClassNames includes: targetClassName asString ])
		ifTrue: [ problems
				add: targetClassName , ' is already the name of a class or global variable' ].
	superclass := Smalltalk globals at: superclassName asSymbol ifAbsent: [ nil ].
	(superclass isNil
		and: [ (someClassNames includes: superclassName asString) not ])
		ifTrue: [ problems add: 'Class not found: ' , superclassName ].
	superclass == Trait
		ifTrue: [ problems add: 'A class cannot have Trait as superclass' ]
		ifFalse: [ (superclass notNil
				and: [ superclass isBehavior not or: [ superclass isTrait ] ])
				ifTrue: [ problems add: superclassName , ' is not a class' ] ].
	^ problems collect: [ :each | self preconditionProblem: each ] as: Array
]

{ #category : #testing }
GtLAddClassSpecification >> hasTag [
	^ packageTagName notNil and: [ packageTagName trimBoth notEmpty ]
]

{ #category : #accessing }
GtLAddClassSpecification >> instanceSlotNames [
	^ instanceSlotNames
]

{ #category : #accessing }
GtLAddClassSpecification >> instanceSlotNames: aCollection [
	instanceSlotNames := aCollection
]

{ #category : #description }
GtLAddClassSpecification >> instanceSlotNamesDescription [
	<magritteDescription>
	^ MAToManyScalarRelationDescription new
		accessor: #instanceSlotNames;
		classes: {String};
		comment: 'The names of the instance variables of the class.'
]

{ #category : #accessing }
GtLAddClassSpecification >> packageName [
	^ packageName
]

{ #category : #accessing }
GtLAddClassSpecification >> packageName: aString [
	packageName := aString ifNotNil: [ :aName | aName asString trimBoth ]
]

{ #category : #description }
GtLAddClassSpecification >> packageNameDescription [
	<magritteDescription>
	
	 ^ MAStringDescription new
		  accessor: #packageName;
		  beRequired
]

{ #category : #accessing }
GtLAddClassSpecification >> packageTagName [
	^ packageTagName
]

{ #category : #accessing }
GtLAddClassSpecification >> packageTagName: aString [
	packageTagName := aString ifNotNil: [ :aName | aName asString trimBoth ]
]

{ #category : #description }
GtLAddClassSpecification >> packageTagNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #packageTagName;
		comment: 'The package tag of the class, or "" for no tag.'
]

{ #category : #accessing }
GtLAddClassSpecification >> superclassName [
	^ superclassName
]

{ #category : #accessing }
GtLAddClassSpecification >> superclassName: aString [
	superclassName := aString ifNotNil: [ :aName | aName asString trimBoth ]
]

{ #category : #description }
GtLAddClassSpecification >> superclassNameDescription [
	<magritteDescription>
	
	 ^ MAStringDescription new
		  accessor: #superclassName;
		  beRequired
]

{ #category : #accessing }
GtLAddClassSpecification >> targetClassName [
	^ targetClassName
]

{ #category : #accessing }
GtLAddClassSpecification >> targetClassName: aString [
	targetClassName := aString ifNotNil: [ :aName | aName asString trimBoth ]
]

{ #category : #description }
GtLAddClassSpecification >> targetClassNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #targetClassName;
		comment: 'The name of the class to add.';
		beRequired
]

{ #category : #accessing }
GtLAddClassSpecification >> trimmedInstanceSlotNames [
	^ (instanceSlotNames ifNil: [ #() ])
		collect: [ :each | each asString trimBoth ]
		as: Array
]

{ #category : #accessing }
GtLAddClassSpecification >> usedClassNames [
	^ {superclassName} reject: [ :each | each isNil ]
]
