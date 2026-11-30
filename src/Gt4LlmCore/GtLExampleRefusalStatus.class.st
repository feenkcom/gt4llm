"
I am the status of an example that examplesInClassesRun does not run: an example of a trait runs in a class that uses the trait, and an example of an abstract class in its concrete subclasses ({{gtMethod:GtLExampleReference class>>#refusalOf:}}). I answer the status error and, in errorDetails, the errorMessage of my refusal, a {{gtClass:GtLExampleRunsInOtherClassesDomainObject}}, which exampleMethodRun answers for the same example.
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
	^ true
]

{ #category : #'api - testing' }
GtLExampleRefusalStatus >> isFailureResult [
	^ false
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
	^ (GtLExampleReference addPropertiesOf: self exampleWithResult to: NeoJSONObject new)
		at: 'status' put: self statusText;
		at: 'errorDetails'
			put: (NeoJSONObject new
					at: 'errorMessage' put: refusal errorMessage;
					yourself);
		yourself
]

{ #category : #accessing }
GtLExampleRefusalStatus >> refusal [
	^ refusal
]

{ #category : #accessing }
GtLExampleRefusalStatus >> refusal: anExampleOfTraitDomainObject [
	refusal := anExampleOfTraitDomainObject
]

{ #category : #accessing }
GtLExampleRefusalStatus >> statusText [
	^ 'error'
]
