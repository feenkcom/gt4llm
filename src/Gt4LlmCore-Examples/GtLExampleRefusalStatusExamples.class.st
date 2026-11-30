"
Examples for GtLExampleOfTraitStatus: the status of an example of a trait in the answer of examplesInClassesRun, alone and among other statuses.
"
Class {
	#name : #GtLExampleRefusalStatusExamples,
	#superclass : #GtLDomainObjectExamples,
	#category : #'Gt4LlmCore-Examples-Domain Objects'
}

{ #category : #accessing }
GtLExampleRefusalStatusExamples >> exampleOfTraitNamed: anExampleReferenceString [
	^ GtLExampleOfTraitDomainObjectExamples new exampleOfTraitNamed: anExampleReferenceString
]

{ #category : #examples }
GtLExampleRefusalStatusExamples >> exampleOfTraitStatus [
	"Not run: an error without objectId, whose errorDetails has only the errorMessage of the refusal"

	<gtExample>
	<return: #GtLExampleRefusalStatus>
	| example status |
	example := self
			exampleOfTraitNamed: 'TGtLExampleReferenceUsersTraitFixture>>#usedExample'.
	status := GtLExampleRefusalStatus
			example: example
			refusal: (GtLExampleReference refusalOf: example).
	self assert: status isErrorResult.
	self assert: status isFailureResult not.
	self assert: status isSuccessResult not.
	self assert: status isSkippedResult not.
	self assert: status statusText equals: 'error'.
	self assert: (status refusal isKindOf: GtLExampleOfTraitDomainObject).
	self
		assert: status llmJsonObject
		equals: (NeoJSONObject new
				at: 'exampleReference'
					put: 'TGtLExampleReferenceUsersTraitFixture>>#usedExample';
				at: 'status' put: 'error';
				at: 'errorDetails'
					put: (NeoJSONObject new
							at: 'errorMessage'
								put: 'TGtLExampleReferenceUsersTraitFixture>>#usedExample is an example of a trait: it runs in a class that uses the trait, such as GtLExampleReferenceUsersZFixture>>#usedExample';
							yourself);
				yourself).
	^ status
]

{ #category : #examples }
GtLExampleRefusalStatusExamples >> exampleOfTraitStatusFromAnotherTrait [
	"The same definingMethodReference as the refusal that exampleMethodRun answers"

	<gtExample>
	<return: #GtLExampleRefusalStatus>
	| example status json |
	example := self
			exampleOfTraitNamed: 'TGtLExampleReferenceUsersComposedTraitFixture>>#usedExample'.
	status := GtLExampleRefusalStatus
			example: example
			refusal: (GtLExampleReference refusalOf: example).
	json := status llmJsonObject.
	self
		assert: (json at: 'exampleReference')
		equals: 'TGtLExampleReferenceUsersComposedTraitFixture>>#usedExample'.
	self
		assert: (json at: 'definingMethodReference')
		equals: status refusal definingMethodReference signatureString.
	self
		assert: (json at: 'definingMethodReference')
		equals: 'TGtLExampleReferenceUsersTraitFixture>>#usedExample'.
	self
		assert: ((json at: 'errorDetails') at: 'errorMessage')
		equals: status refusal errorMessage.
	self assert: (json includesKey: 'objectId') not.
	^ status
]

{ #category : #examples }
GtLExampleRefusalStatusExamples >> statusesWithExampleOfTrait [
	"An example of a trait counts as an error"

	<gtExample>
	<return: #GtLExampleWithResultStatuses>
	| domainObject json |
	domainObject := GtLExampleWithResultStatuses new
			exampleWithStatuses: {self exampleOfTraitStatus};
			notFoundClassNames: #().
	self assert: domainObject totalCount equals: 1.
	self assert: domainObject errorResultCount equals: 1.
	self assert: domainObject successResultCount equals: 0.
	self assert: domainObject failureResultCount equals: 0.
	self assert: domainObject skippedCount equals: 0.
	json := domainObject llmJsonObject.
	self assert: (json at: 'errors') equals: 1.
	self assert: (json at: 'details') size equals: 1.
	self
		assert: ((json at: 'details') first at: 'status')
		equals: 'error'.
	^ domainObject
]
