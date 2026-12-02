"
I am the abstract superclass of the transformations of a method that exists: RemoveMethod, PushUpMethod, RenameMethod and PushDownMethod. I hold the method as one {{gtClass:GtLMethodReference}}, which my subclasses set and answer under the name of their field (#methodToRemove, #methodToPushUp, ...); #methodClassName and #classSide are answered from it.

The method must be defined in the class itself, as for the method tools ({{gtMethod:GtLExistingMethodTransformationSpecification>>#gtPreconditionProblems}}): a transformation of an inherited method or of a copy provided by a trait would not change the class.
"
Class {
	#name : #GtLExistingMethodTransformationSpecification,
	#superclass : #GtLMethodTransformationSpecification,
	#instVars : [
		'methodReference'
	],
	#category : #'Gt4LlmCore-Formats'
}

{ #category : #accessing }
GtLExistingMethodTransformationSpecification >> classSide [
	^ methodReference notNil and: [ methodReference isClassSide ]
]

{ #category : #validation }
GtLExistingMethodTransformationSpecification >> classSideHint [
	^ 'give the side in the method reference, such as Foo class>>#bar'
]

{ #category : #printing }
GtLExistingMethodTransformationSpecification >> displayedBehaviorName [
	^ methodReference ifNil: [ '<class>' ] ifNotNil: [ self behaviorName ]
]

{ #category : #printing }
GtLExistingMethodTransformationSpecification >> displayedMethodName [
	^ (methodReference ifNil: [ '<selector>' ] ifNotNil: [ methodReference methodName ]) asString
]

{ #category : #validation }
GtLExistingMethodTransformationSpecification >> gtParameterProblems [
	methodReference ifNil: [ ^ {self parameterProblem: 'Missing method reference'} ].
	^ (self parameterProblemsWithClassName: self methodClassName)
		, (methodReference methodName isEmptyOrNil
				ifTrue: [ {self parameterProblem: 'Missing method name'} ]
				ifFalse: [ #() ])
]

{ #category : #validation }
GtLExistingMethodTransformationSpecification >> gtPreconditionProblems [
	(self preconditionProblemsWithClassNamed: self methodClassName)
		ifNotEmpty: [ :someProblems | ^ someProblems ].
	^ methodReference
		compiledMethodIfPresent: [ :aMethod | #() ]
		ifMissing: [ :anError | {self preconditionProblem: anError errorMessage} ]
]

{ #category : #accessing }
GtLExistingMethodTransformationSpecification >> methodClassName [
	^ methodReference ifNotNil: [ :aReference | aReference methodClassName ]
]

{ #category : #accessing }
GtLExistingMethodTransformationSpecification >> methodReference [
	^ methodReference
]

{ #category : #accessing }
GtLExistingMethodTransformationSpecification >> methodReference: aMethodReference [
	methodReference := aMethodReference
]
