"
I am the PushUpMethod transformation: I move methodToPushUp from its class to the superclass targetClassName.
"
Class {
	#name : #GtLPushUpMethodSpecification,
	#superclass : #GtLExistingMethodTransformationSpecification,
	#instVars : [
		'targetClassName'
	],
	#category : #'Gt4LlmCore-Formats'
}

{ #category : #testing }
GtLPushUpMethodSpecification class >> isConcrete [
	^ true
]

{ #category : #accessing }
GtLPushUpMethodSpecification class >> jsonSchemaLabel [
	^ 'PushUpMethod'
]

{ #category : #'as yet unclassified' }
GtLPushUpMethodSpecification >> asRefactoringIn: aNamespace [
	"A class-side method moves to the class side of the target"

	^ GtPushUpMethodRefactoring
		model: aNamespace
		pullUp: {methodReference methodName asSymbol}
		from: self behaviorName asSymbol
		to: (self behaviorNameOf: targetClassName) asSymbol
]

{ #category : #'as yet unclassified' }
GtLPushUpMethodSpecification >> descriptionContainer [
	^ super descriptionContainer
		comment: 'Moves the method methodToPushUp from its class to targetClassName, a direct or indirect superclass; a class-side method moves to the class side of targetClassName. Equivalent copies of the method in sibling subclasses are removed too.'
]

{ #category : #printing }
GtLPushUpMethodSpecification >> gtDisplayOn: aStream [
	aStream
		nextPutAll: 'Push up method ';
		nextPutAll: self displayedMethodName;
		nextPutAll: ' from ';
		nextPutAll: self displayedBehaviorName.
	targetClassName
		ifNotNil: [ :aClassName | 
			aStream
				nextPutAll: ' to ';
				nextPutAll: (self behaviorNameOf: aClassName) ]
]

{ #category : #validation }
GtLPushUpMethodSpecification >> gtParameterProblems [
	^ super gtParameterProblems , (self parameterProblemsWithClassName: targetClassName)
]

{ #category : #validation }
GtLPushUpMethodSpecification >> gtPreconditionProblems [
	"An unknown target class is named also when the method has a problem"

	| aProblems |
	aProblems := super gtPreconditionProblems
			, (self preconditionProblemsWithClassNamed: targetClassName).
	aProblems ifNotEmpty: [ ^ aProblems ].
	^ self preconditionProblemsWithTarget
]

{ #category : #accessing }
GtLPushUpMethodSpecification >> methodToPushUp [
	^ methodReference
]

{ #category : #accessing }
GtLPushUpMethodSpecification >> methodToPushUp: aMethodReference [
	methodReference := aMethodReference
]

{ #category : #magritte }
GtLPushUpMethodSpecification >> methodToPushUpDescription [
	<magritteDescription>
	^ GtLStringEncodedValueDescription new
		label: 'Method to push up';
		accessor: #methodToPushUp;
		valueClass: GtLMethodReference;
		comment: 'The method reference of the method to push up, defined by its class or trait itself.';
		beRequired
]

{ #category : #validation }
GtLPushUpMethodSpecification >> preconditionProblemsWithTarget [
	"Both classes and the method exist"

	| aClass aTarget |
	aClass := Smalltalk globals classNamed: self methodClassName.
	aClass isTrait
		ifTrue: [ ^ {self
					preconditionProblem: ('{1} is a method of the trait {2}: only a method of a class can be pushed up'
							format: {methodReference signatureString.
									aClass name})} ].
	aTarget := Smalltalk globals classNamed: targetClassName.
	^ (aClass allSuperclasses includes: aTarget)
		ifTrue: [ #() ]
		ifFalse: [ {self
					preconditionProblem: ('targetClassName {1} is not a superclass of {2}, the class of methodToPushUp'
							format: {targetClassName.
									aClass name})} ]
]

{ #category : #accessing }
GtLPushUpMethodSpecification >> targetClassName [
	^ targetClassName
]

{ #category : #accessing }
GtLPushUpMethodSpecification >> targetClassName: anObject [
	targetClassName := anObject
]

{ #category : #description }
GtLPushUpMethodSpecification >> targetClassNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #targetClassName;
		comment: 'The superclass to move the method to, without " class": the method reference of methodToPushUp tells the side.';
		beRequired
]

{ #category : #accessing }
GtLPushUpMethodSpecification >> usedClassNames [
	^ super usedClassNames , ({targetClassName} reject: [ :each | each isNil ])
]
