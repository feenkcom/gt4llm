Class {
	#name : #GtLAddClassSpecification,
	#superclass : #GtLClassTransformationSpecification,
	#instVars : [
		'packageName',
		'superclassName',
		'targetClassName',
		'instanceVariables',
		'packageTagName'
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
		instanceVariableNames: self instanceVariableNameList;
		yourself
]

{ #category : #accessing }
GtLAddClassSpecification >> category [
	"RB takes the package and the tag of the new class as one category, Package-Tag"

	^ self hasTag
		ifTrue: [ packageName trimBoth , '-' , packageTagName trimBoth ]
		ifFalse: [ packageName trimBoth ]
]

{ #category : #'as yet unclassified' }
GtLAddClassSpecification >> descriptionContainer [
	^ super descriptionContainer
		comment: 'Adds the class targetClassName, a subclass of superclassName, to the package packageName, in the package tag packageTagName when given. instanceVariables are its instance variable names, separated by spaces.'
]

{ #category : #printing }
GtLAddClassSpecification >> gtDisplayOn: aStream [
	aStream
		nextPutAll: 'Add class ';
		nextPutAll: targetClassName asString;
		nextPutAll: ' as subclass of ';
		nextPutAll: superclassName asString.
	self instanceVariableNameList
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
	(packageName isNil or: [ packageName trimBoth isEmpty ])
		ifTrue: [ problems add: 'Missing package name' ].
	^ problems collect: [ :each | self parameterProblem: each ] as: Array
]

{ #category : #validation }
GtLAddClassSpecification >> gtPreconditionProblemsAfterAdding: someClassNames [
	"RB reports most of these problems as a failed precondition, so check them first. The superclass may be added by an earlier transformation of the same call"

	| problems |
	problems := OrderedCollection new.
	((Smalltalk globals includesKey: targetClassName asSymbol)
		or: [ someClassNames includes: targetClassName asString ])
		ifTrue: [ problems
				add: targetClassName , ' is already the name of a class or global variable' ].
	((Smalltalk globals classNamed: superclassName) isNil
		and: [ (someClassNames includes: superclassName asString) not ])
		ifTrue: [ problems add: 'Class not found: ' , superclassName ].
	^ problems collect: [ :each | self preconditionProblem: each ] as: Array
]

{ #category : #testing }
GtLAddClassSpecification >> hasTag [
	^ packageTagName notNil and: [ packageTagName trimBoth notEmpty ]
]

{ #category : #accessing }
GtLAddClassSpecification >> instanceVariableNameList [
	"The instance variable names are optional and separated by any whitespace"

	^ instanceVariables
		ifNil: [ #() ]
		ifNotNil: [ :aString | aString substrings asArray ]
]

{ #category : #accessing }
GtLAddClassSpecification >> instanceVariables [
	^ instanceVariables
]

{ #category : #accessing }
GtLAddClassSpecification >> instanceVariables: aString [
	instanceVariables := aString
]

{ #category : #description }
GtLAddClassSpecification >> instanceVariablesDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #instanceVariables;
		comment: 'The instance variable names, separated by spaces.'
]

{ #category : #accessing }
GtLAddClassSpecification >> packageName [
	^ packageName
]

{ #category : #accessing }
GtLAddClassSpecification >> packageName: anObject [
	packageName := anObject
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
	packageTagName := aString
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
GtLAddClassSpecification >> superclassName: anObject [
	superclassName := anObject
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
	targetClassName := aString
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
GtLAddClassSpecification >> usedClassNames [
	^ {superclassName} reject: [ :each | each isNil ]
]
