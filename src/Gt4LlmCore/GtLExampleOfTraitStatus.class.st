"
I am the status of an example of a trait in the answer of examplesInClassesRun: the example is not run, because a trait's examples run in a class that uses the trait. I answer the status error and, in errorDetails, the errorMessage of {{gtClass:GtLExampleOfTraitDomainObject}}, which exampleMethodRun answers for the same example.
"
Class {
	#name : #GtLExampleOfTraitStatus,
	#superclass : #GtLExampleWithResultStatus,
	#instVars : [
		'refusal'
	],
	#category : #'Gt4LlmCore-Domain Objects'
}

{ #category : #'instance creation' }
GtLExampleOfTraitStatus class >> example: aGtExample [
	^ self new
		exampleWithResult: aGtExample asExampleWithResult;
		refusal: (GtLExampleOfTraitDomainObject example: aGtExample);
		yourself
]

{ #category : #'api - testing' }
GtLExampleOfTraitStatus >> isErrorResult [
	^ true
]

{ #category : #'api - testing' }
GtLExampleOfTraitStatus >> isFailureResult [
	^ false
]

{ #category : #'api - testing' }
GtLExampleOfTraitStatus >> isSkippedResult [
	^ false
]

{ #category : #'api - testing' }
GtLExampleOfTraitStatus >> isSuccessResult [
	^ false
]

{ #category : #serialization }
GtLExampleOfTraitStatus >> llmJsonObject [
	^ (GtLExampleReference addPropertiesOf: self exampleWithResult to: NeoJSONObject new)
		at: 'status' put: self statusText;
		at: 'errorDetails'
			put: (NeoJSONObject new
					at: 'errorMessage' put: refusal errorMessage;
					yourself);
		yourself
]

{ #category : #accessing }
GtLExampleOfTraitStatus >> refusal [
	^ refusal
]

{ #category : #accessing }
GtLExampleOfTraitStatus >> refusal: anExampleOfTraitDomainObject [
	refusal := anExampleOfTraitDomainObject
]

{ #category : #accessing }
GtLExampleOfTraitStatus >> statusText [
	^ 'error'
]
