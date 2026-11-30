"
Examples for GtLExampleRefusalStatus: the notRunnable status of an example of a trait in the answer of examplesInClassesRun, alone and among other statuses.
"
Class {
	#name : #GtLExampleRefusalStatusExamples,
	#superclass : #GtLDomainObjectExamples,
	#category : #'Gt4LlmCore-Examples-Domain Objects'
}

{ #category : #accessing }
GtLExampleRefusalStatusExamples >> exampleOfTraitNamed: anExampleReferenceString [
	^ GtLExampleCannotRunInTraitDomainObjectExamples new exampleOfTraitNamed: anExampleReferenceString
]

{ #category : #examples }
GtLExampleRefusalStatusExamples >> exampleOfTraitStatus [
	"Not run: no objectId, and the reason of the refusal instead of errorDetails"

	<gtExample>
	<return: #GtLExampleRefusalStatus>
	| example status |
	example := self
			exampleOfTraitNamed: 'TGtLExampleReferenceUsersTraitFixture>>#usedExample'.
	status := GtLExampleRefusalStatus
			example: example
			refusal: (GtLExampleCannotRunDomainObject refusalOfExample: example).
	self assert: status isNotRunnableResult.
	self assert: status isErrorResult not.
	self assert: status isFailureResult not.
	self assert: status isSuccessResult not.
	self assert: status isSkippedResult not.
	self assert: status statusText equals: 'notRunnable'.
	self assert: (status refusal isKindOf: GtLExampleCannotRunInTraitDomainObject).
	self
		assert: status llmJsonObject
		equals: (NeoJSONObject new
				at: 'exampleReference'
					put: 'TGtLExampleReferenceUsersTraitFixture>>#usedExample';
				at: 'status' put: 'notRunnable';
				at: 'reason'
					put: 'TGtLExampleReferenceUsersTraitFixture>>#usedExample is an example of a trait: it runs in a class that uses the trait, such as GtLExampleReferenceUsersZFixture>>#usedExample';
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
			refusal: (GtLExampleCannotRunDomainObject refusalOfExample: example).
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
	self assert: (json at: 'reason') equals: status refusal errorMessage.
	self assert: (json includesKey: 'objectId') not.
	^ status
]

{ #category : #examples }
GtLExampleRefusalStatusExamples >> statusesWithExampleOfTrait [
	"An example of a trait counts in notRunnable, not in errors"

	<gtExample>
	<return: #GtLExampleWithResultStatuses>
	| domainObject json |
	domainObject := GtLExampleWithResultStatuses new
			exampleWithStatuses: {self exampleOfTraitStatus};
			notFoundClassNames: #().
	self assert: domainObject totalCount equals: 1.
	self assert: domainObject notRunnableCount equals: 1.
	self assert: domainObject errorResultCount equals: 0.
	self assert: domainObject successResultCount equals: 0.
	self assert: domainObject failureResultCount equals: 0.
	self assert: domainObject skippedCount equals: 0.
	self assert: domainObject asExampleExecutionSummary totalCount equals: 1.
	self assert: domainObject asExampleExecutionSummary notRunnableCount equals: 1.
	json := domainObject llmJsonObject.
	self assert: (json at: 'notRunnable') equals: 1.
	self assert: (json at: 'errors') equals: 0.
	self assert: (json at: 'details') size equals: 1.
	self assert: ((json at: 'details') first at: 'status') equals: 'notRunnable'.
	^ domainObject
]
