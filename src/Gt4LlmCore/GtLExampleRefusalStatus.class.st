"
I am the status of an example that examplesInClassesRun does not run: an example of a trait runs in a class that uses the trait, and an example of an abstract class in its concrete subclasses ({{gtMethod:GtLExampleCannotRunDomainObject class>>#refusalOfExample:}}). I answer the status notRunnable, which is counted apart from errors, and, as reason, the errorMessage of my refusal, a {{gtClass:GtLExampleCannotRunDomainObject}}, which exampleMethodRun answers for the same example.
"
Class {
	#name : #GtLExampleRefusalStatus,
	#superclass : #GtLExampleWithResultStatus,
	#instVars : [
		'refusal'
	],
	#category : #'Gt4LlmCore-Domain Objects'
}

{ #category : #'instance creation' }
GtLExampleRefusalStatus class >> example: aGtExample refusal: aRefusal [
	^ self new
		exampleWithResult: aGtExample asExampleWithResult;
		refusal: aRefusal;
		yourself
]

{ #category : #'api - testing' }
GtLExampleRefusalStatus >> isErrorResult [
	^ false
]

{ #category : #'api - testing' }
GtLExampleRefusalStatus >> isFailureResult [
	^ false
]

{ #category : #'api - testing' }
GtLExampleRefusalStatus >> isNotRunnableResult [
	^ true
]

{ #category : #'api - testing' }
GtLExampleRefusalStatus >> isSkippedResult [
	^ false
]

{ #category : #'api - testing' }
GtLExampleRefusalStatus >> isSuccessResult [
	^ false
]

{ #category : #serialization }
GtLExampleRefusalStatus >> llmJsonObject [
	^ (self addExampleReferenceTo: NeoJSONObject new)
		at: 'status' put: self statusText;
		at: 'reason' put: refusal errorMessage;
		yourself
]

{ #category : #accessing }
GtLExampleRefusalStatus >> refusal [
	^ refusal
]

{ #category : #accessing }
GtLExampleRefusalStatus >> refusal: aRefusal [
	refusal := aRefusal
]

{ #category : #accessing }
GtLExampleRefusalStatus >> statusText [
	^ 'notRunnable'
]
