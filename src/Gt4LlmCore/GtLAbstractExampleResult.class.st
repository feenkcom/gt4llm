"
I am the outcome of an example that an example tool answers: the GtExampleWithResult and the id of its result in the object storage. I answer its status, as success, failure, error, problem or skipped, and write the properties that the example tools share: the example reference, the defining method reference and the problems of the example definition.

My subclasses are {{gtClass:GtLExampleWithResult}}, answered by exampleMethodRun, and {{gtClass:GtLExampleWithResultStatus}}, one entry of examplesInClassesRun.
"
Class {
	#name : #GtLAbstractExampleResult,
	#superclass : #Object,
	#instVars : [
		'exampleWithResult',
		'objectId'
	],
	#category : #'Gt4LlmCore-Domain Objects'
}

{ #category : #serialization }
GtLAbstractExampleResult >> addExampleReferenceTo: aJsonObject [
	"The example as its class runs it and, only when its class does not define the example method itself, the definingMethodReference: the key is absent otherwise"

	aJsonObject at: 'exampleReference' put: self exampleReference signatureString.
	self definingMethodReference
		ifNotNil: [ :aReference | aJsonObject at: 'definingMethodReference' put: aReference signatureString ].
	^ aJsonObject
]

{ #category : #serialization }
GtLAbstractExampleResult >> addProblemsTo: aJsonObject [
	"The problems of the definition of the example, as GT lists them in its Problems view: the key is absent when there are none"

	self exampleWithResult example hasProblems
		ifTrue: [ aJsonObject at: 'problems' put: self exampleProblemDescriptions ].
	^ aJsonObject
]

{ #category : #accessing }
GtLAbstractExampleResult >> definingMethodReference [
	"The method reference of the superclass or trait method that holds the source of the example method, nil for a method that the class that runs the example defines itself"

	^ self exampleReference
		definingMethodReferenceOf: self exampleWithResult method
]

{ #category : #private }
GtLAbstractExampleResult >> exampleProblemDescriptionOf: aGtExampleProblem [
	(aGtExampleProblem isKindOf: GtExamplePragmaError)
		ifFalse: [ ^ aGtExampleProblem gtDisplayString ].
	^ aGtExampleProblem pragma printString , ': '
		, aGtExampleProblem gtDisplayString
]

{ #category : #accessing }
GtLAbstractExampleResult >> exampleProblemDescriptions [
	| anExample descriptions |
	anExample := self exampleWithResult example.
	descriptions := anExample problems asArray
			collect: [ :each | self exampleProblemDescriptionOf: each ].
	anExample hasValidAfter
		ifFalse: [ descriptions := descriptions copyWith: 'its after method is not valid' ].
	anExample hasValidDependencies
		ifFalse: [ descriptions := descriptions copyWith: 'one of its dependencies is missing' ].
	^ descriptions
]

{ #category : #accessing }
GtLAbstractExampleResult >> exampleReference [
	^ GtLExampleReference fromExample: self exampleWithResult
]

{ #category : #accessing }
GtLAbstractExampleResult >> exampleWithResult [
	^ exampleWithResult
]

{ #category : #accessing }
GtLAbstractExampleResult >> exampleWithResult: anObject [
	self assert: [ anObject isKindOf: GtExampleWithResult ].

	exampleWithResult := anObject
]

{ #category : #'api - testing' }
GtLAbstractExampleResult >> isErrorResult [
	^ self exampleWithResult isError or: [ self isProblemResult ]
]

{ #category : #'api - testing' }
GtLAbstractExampleResult >> isFailureResult [
	^ self exampleWithResult isFailure
]

{ #category : #'api - testing' }
GtLAbstractExampleResult >> isNotRunnableResult [
	^ false
]

{ #category : #'api - testing' }
GtLAbstractExampleResult >> isProblemResult [
	"Like GT, an example that ran without an exception but whose definition has problems, such as an invalid pragma, is not a success"

	^ self exampleWithResult hasResult
		and: [ self exampleWithResult example hasProblems
				and: [ (self exampleWithResult isError or: [ self exampleWithResult isFailure ]) not ] ]
]

{ #category : #'api - testing' }
GtLAbstractExampleResult >> isSkippedResult [
	^ self exampleWithResult isSkipped
]

{ #category : #'api - testing' }
GtLAbstractExampleResult >> isSuccessResult [
	^ self exampleWithResult isSuccess
]

{ #category : #accessing }
GtLAbstractExampleResult >> objectId [
	^ objectId
]

{ #category : #accessing }
GtLAbstractExampleResult >> objectId: anObject [
	objectId := anObject
]

{ #category : #accessing }
GtLAbstractExampleResult >> statusText [
	self isSkippedResult ifTrue: [ ^ 'skipped' ].
	^ self exampleWithResult statusText asString asLowercase
]
