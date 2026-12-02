"
Examples for GtLExampleWithResultStatusesDomainObject domain object and data views.
"
Class {
	#name : #GtLExampleWithResultStatusesExamples,
	#superclass : #GtLDomainObjectExamples,
	#category : #'Gt4LlmCore-Examples-Domain Objects'
}

{ #category : #assertions }
GtLExampleWithResultStatusesExamples >> assertDetailJson: detailJson hasClassName: className selector: selector status: status objectId: objectId [
	"Assert the JSON detail structure from llmJsonObject details: the example is named by its example reference"
	
	self assert: (detailJson at: 'exampleReference') equals: className , '>>#' , selector.
	self assert: (detailJson includesKey: 'className') not.
	self assert: (detailJson at: 'status') equals: status.
	self assert: (detailJson at: 'objectId') equals: objectId
]

{ #category : #assertions }
GtLExampleWithResultStatusesExamples >> assertExampleStatus: anExampleStatus hasClassName: aClassName selector: aSelector status: aStatusText objectId: expectedObjectId [
	"Assert the properties from llmJsonObject."
	
	self assert: anExampleStatus exampleWithResult methodClass name asString equals: aClassName.
	self assert: anExampleStatus exampleWithResult selector asString equals: aSelector.
	self assert: anExampleStatus statusText equals: aStatusText.
	self assert: anExampleStatus objectId equals: expectedObjectId.
]

{ #category : #assertions }
GtLExampleWithResultStatusesExamples >> assertExampleStatus: anExampleStatus isSuccess: isSuccess isFailure: isFailure isError: isError isSkipped: isSkipped [
	"Assert the boolean state flags of an example status."
	
	self assert: anExampleStatus isSuccessResult equals: isSuccess.
	self assert: anExampleStatus isFailureResult equals: isFailure.
	self assert: anExampleStatus isErrorResult equals: isError.
	self assert: anExampleStatus isSkippedResult equals: isSkipped.
]

{ #category : #assertions }
GtLExampleWithResultStatusesExamples >> assertLlmJsonObject: jsonData hasTotal: totalCount successes: successCount failures: failureCount errors: errorCount skipped: skippedCount notFound: notFoundClassNames detailsCount: detailsCount [
	"Assert the JSON object representation."
	
	self assert: (jsonData at: 'total') equals: totalCount.
	self assert: (jsonData at: 'successes') equals: successCount.
	self assert: (jsonData at: 'failures') equals: failureCount.
	self assert: (jsonData at: 'errors') equals: errorCount.
	self assert: (jsonData at: 'skipped') equals: skippedCount.
	self assert: (jsonData at: 'notFound') equals: notFoundClassNames.
	self assert: (jsonData at: 'details') size equals: detailsCount.
]

{ #category : #assertions }
GtLExampleWithResultStatusesExamples >> assertStatusesDomainObject: aDomainObject total: totalCount skipped: skippedCount success: successCount failure: failureCount error: errorCount notFound: notFoundClassNames [
	"Assert all counts and properties on a GtLExampleWithResultStatusesDomainObject; the examples that are not counted otherwise are notRunnable"

	self assert: (aDomainObject isKindOf: GtLExampleWithResultStatuses).
	self assert: aDomainObject totalCount equals: totalCount.
	self assert: aDomainObject skippedCount equals: skippedCount.
	self assert: aDomainObject successResultCount equals: successCount.
	self assert: aDomainObject failureResultCount equals: failureCount.
	self assert: aDomainObject errorResultCount equals: errorCount.
	self
		assert: aDomainObject notRunnableCount
		equals: totalCount - skippedCount - successCount - failureCount - errorCount.
	self assert: aDomainObject exampleWithStatuses size equals: totalCount.
	self assert: aDomainObject notFoundClassNames equals: notFoundClassNames
]

{ #category : #private }
GtLExampleWithResultStatusesExamples >> createExampleStatusFor: aCompiledMethod withObjectId: anObjectIdOrNil [
	"Create an example status domain object for the given method."
	^ GtLExampleWithResultStatus new
		exampleWithResult: (self runExampleMethod: aCompiledMethod);
		objectId: anObjectIdOrNil
]

{ #category : #private }
GtLExampleWithResultStatusesExamples >> createSkippedExampleStatusFor: aCompiledMethod withObjectId: anObjectIdOrNil [
	"Create an example status domain object for a skipped example (not run)."
	| example |
	example := aCompiledMethod gtExample asExampleWithResult.
	"Don't run the example - it will be in skipped state"
	^ GtLExampleWithResultStatus new
		exampleWithResult: example;
		objectId: anObjectIdOrNil
]

{ #category : #examples }
GtLExampleWithResultStatusesExamples >> domainObjectDataViews [
	<gtExample>
	<return: #GtLExampleWithResultStatuses>
	| domainObject compositeView dataBlock jsonData |
	
	domainObject := self domainObjectWithMixedStatuses.
	
	compositeView := domainObject llmDataViewsFor: GtLDataView new.
	self assert: compositeView dataViews size equals: 1.
	
	dataBlock := compositeView serializeToLlmPrimiteData.
	self assertDataBlockHasOnlyJsonData: dataBlock.
	
	jsonData := dataBlock compositeJsonData.
	self assert: (jsonData at: 'total') equals: 4.
	self assert: (jsonData at: 'details') size equals: 4.
	
	^ domainObject
]

{ #category : #examples }
GtLExampleWithResultStatusesExamples >> domainObjectWithEmptyStatuses [
	<gtExample>
	<return: #GtLExampleWithResultStatuses>
	| domainObject |
	
	domainObject := GtLExampleWithResultStatuses new
		exampleWithStatuses: #();
		notFoundClassNames: #().
	
	self 
		assertStatusesDomainObject: domainObject 
		total: 0 
		skipped: 0 
		success: 0 
		failure: 0 
		error: 0 
		notFound: #().
	
	^ domainObject
]

{ #category : #examples }
GtLExampleWithResultStatusesExamples >> domainObjectWithErrorExample [
	<gtExample>
	<return: #GtLExampleWithResultStatuses>
	| domainObject errorStatus jsonData |
	
	errorStatus := self createExampleStatusFor: (GtLExampleRunDummyExamples >> #errorExample) withObjectId: nil.
	
	domainObject := GtLExampleWithResultStatuses new
		exampleWithStatuses: { errorStatus };
		notFoundClassNames: #().
	
	self 
		assertStatusesDomainObject: domainObject 
		total: 1 
		skipped: 0 
		success: 0 
		failure: 0 
		error: 1 
		notFound: #().
	
	self 
		assertExampleStatus: errorStatus 
		isSuccess: false 
		isFailure: false 
		isError: true 
		isSkipped: false.
	
	self 
		assertExampleStatus: errorStatus 
		hasClassName: 'GtLExampleRunDummyExamples' 
		selector: 'errorExample' 
		status: 'error' 
		objectId: nil.
	
	jsonData := domainObject llmJsonObject.
	self 
		assertLlmJsonObject: jsonData 
		hasTotal: 1 
		successes: 0 
		failures: 0 
		errors: 1 
		skipped: 0 
		notFound: #() 
		detailsCount: 1.
	
	^ domainObject
]

{ #category : #examples }
GtLExampleWithResultStatusesExamples >> domainObjectWithFailingExample [
	<gtExample>
	<return: #GtLExampleWithResultStatuses>
	| domainObject failureStatus jsonData |
	
	failureStatus := self createExampleStatusFor: (GtLExampleRunDummyExamples >> #failingExample) withObjectId: nil.
	
	domainObject := GtLExampleWithResultStatuses new
		exampleWithStatuses: { failureStatus };
		notFoundClassNames: #().
	
	self 
		assertStatusesDomainObject: domainObject 
		total: 1 
		skipped: 0 
		success: 0 
		failure: 1 
		error: 0 
		notFound: #().
	
	self 
		assertExampleStatus: failureStatus 
		isSuccess: false 
		isFailure: true 
		isError: false 
		isSkipped: false.
	
	self 
		assertExampleStatus: failureStatus 
		hasClassName: 'GtLExampleRunDummyExamples' 
		selector: 'failingExample' 
		status: 'failure' 
		objectId: nil.
	
	jsonData := domainObject llmJsonObject.
	self 
		assertLlmJsonObject: jsonData 
		hasTotal: 1 
		successes: 0 
		failures: 1 
		errors: 0 
		skipped: 0 
		notFound: #() 
		detailsCount: 1.
	
	^ domainObject
]

{ #category : #examples }
GtLExampleWithResultStatusesExamples >> domainObjectWithMixedStatuses [
	<gtExample>
	<return: #GtLExampleWithResultStatuses>
	| domainObject successStatus failureStatus errorStatus skippedStatus jsonData |
	
	successStatus := self createExampleStatusFor: (GtLExampleRunDummyExamples >> #successfulExample) withObjectId: 'success-id'.
	failureStatus := self createExampleStatusFor: (GtLExampleRunDummyExamples >> #failingExample) withObjectId: nil.
	errorStatus := self createExampleStatusFor: (GtLExampleRunDummyExamples >> #errorExample) withObjectId: nil.
	skippedStatus := self createSkippedExampleStatusFor: (GtLExampleRunDummyExamples >> #successfulExampleWithObjectWithADataJsonView) withObjectId: nil.
	
	domainObject := GtLExampleWithResultStatuses new
		exampleWithStatuses: { successStatus. failureStatus. errorStatus. skippedStatus };
		notFoundClassNames: #().
	
	self 
		assertStatusesDomainObject: domainObject 
		total: 4 
		skipped: 1 
		success: 1 
		failure: 1 
		error: 1 
		notFound: #().
	
	"Verify individual statuses"
	self assertExampleStatus: successStatus isSuccess: true isFailure: false isError: false isSkipped: false.
	self assertExampleStatus: failureStatus isSuccess: false isFailure: true isError: false isSkipped: false.
	self assertExampleStatus: errorStatus isSuccess: false isFailure: false isError: true isSkipped: false.
	self assertExampleStatus: skippedStatus isSuccess: false isFailure: false isError: false isSkipped: true.
	
	jsonData := domainObject llmJsonObject.
	self 
		assertLlmJsonObject: jsonData 
		hasTotal: 4 
		successes: 1 
		failures: 1 
		errors: 1 
		skipped: 1 
		notFound: #() 
		detailsCount: 4.
	
	^ domainObject
]

{ #category : #examples }
GtLExampleWithResultStatusesExamples >> domainObjectWithNotFoundClasses [
	<gtExample>
	<return: #GtLExampleWithResultStatuses>
	| domainObject successStatus jsonData notFoundClasses |
	
	successStatus := self createExampleStatusFor: (GtLExampleRunDummyExamples >> #successfulExample) withObjectId: 'test-id'.
	notFoundClasses := #('NonExistentClass1' 'NonExistentClass2').
	
	domainObject := GtLExampleWithResultStatuses new
		exampleWithStatuses: { successStatus };
		notFoundClassNames: notFoundClasses.
	
	self 
		assertStatusesDomainObject: domainObject 
		total: 1 
		skipped: 0 
		success: 1 
		failure: 0 
		error: 0 
		notFound: notFoundClasses.
	
	jsonData := domainObject llmJsonObject.
	self 
		assertLlmJsonObject: jsonData 
		hasTotal: 1 
		successes: 1 
		failures: 0 
		errors: 0 
		skipped: 0 
		notFound: notFoundClasses 
		detailsCount: 1.
	
	^ domainObject
]

{ #category : #examples }
GtLExampleWithResultStatusesExamples >> domainObjectWithProblemAndErrorExample [
	"An example with problems that also raises an exception is an error: it has errorDetails and lists its problems, which may explain the exception"

	<gtExample>
	<return: #GtLExampleWithResultStatuses>
	| domainObject status detail |
	status := self
			createExampleStatusFor: GtLExampleRunProblemDummyExamples >> #problemWithErrorExample
			withObjectId: nil.
	self assert: status isProblemResult not.
	domainObject := GtLExampleWithResultStatuses new
			exampleWithStatuses: {status};
			notFoundClassNames: #().
	self
		assertStatusesDomainObject: domainObject
		total: 1
		skipped: 0
		success: 0
		failure: 0
		error: 1
		notFound: #().
	detail := domainObject llmJsonObject details first.
	self assert: (detail at: 'status') equals: 'error'.
	self
		assert: (detail at: 'errorDetails')
		equals: (NeoJSONObject new
				at: 'errorMessage' put: 'Error: Intentional example error';
				at: 'errorClass' put: 'Error';
				yourself).
	self
		assert: ((detail at: 'problems') first beginsWith: '<after: nil>: GtExamplePragmaError').
	^ domainObject
]

{ #category : #examples }
GtLExampleWithResultStatusesExamples >> domainObjectWithProblemExample [
	"Like GT, an example whose definition has problems is not a success even when it runs without an exception: its status is problem, it counts in errors and it lists the problems instead of errorDetails"

	<gtExample>
	<return: #GtLExampleWithResultStatuses>
	| domainObject status json detail |
	status := self
			createExampleStatusFor: GtLExampleRunProblemDummyExamples >> #problemExample
			withObjectId: 'problem-id'.
	self assert: status isProblemResult.
	self
		assertExampleStatus: status
		isSuccess: false
		isFailure: false
		isError: true
		isSkipped: false.
	domainObject := GtLExampleWithResultStatuses new
			exampleWithStatuses: {status};
			notFoundClassNames: #().
	self
		assertStatusesDomainObject: domainObject
		total: 1
		skipped: 0
		success: 0
		failure: 0
		error: 1
		notFound: #().
	json := domainObject llmJsonObject.
	self assert: (json at: 'errors') equals: 1.
	detail := (json at: 'details') first.
	self
		assert: detail keys asSet
		equals: #('exampleReference' 'status' 'objectId' 'problems') asSet.
	self assert: (detail at: 'status') equals: 'problem'.
	self assert: (detail at: 'objectId') equals: 'problem-id'.
	self assert: (detail at: 'problems') size equals: 1.
	self
		assert: ((detail at: 'problems') first beginsWith: '<after: nil>: GtExamplePragmaError').
	^ domainObject
]

{ #category : #examples }
GtLExampleWithResultStatusesExamples >> domainObjectWithSkippedExample [
	<gtExample>
	<return: #GtLExampleWithResultStatuses>
	| domainObject skippedStatus jsonData |
	
	skippedStatus := self createSkippedExampleStatusFor: (GtLExampleRunDummyExamples >> #successfulExample) withObjectId: nil.
	
	domainObject := GtLExampleWithResultStatuses new
		exampleWithStatuses: { skippedStatus };
		notFoundClassNames: #().
	
	self 
		assertStatusesDomainObject: domainObject 
		total: 1 
		skipped: 1 
		success: 0 
		failure: 0 
		error: 0 
		notFound: #().
	
	self 
		assertExampleStatus: skippedStatus 
		isSuccess: false 
		isFailure: false 
		isError: false 
		isSkipped: true.
	
	self 
		assertExampleStatus: skippedStatus 
		hasClassName: 'GtLExampleRunDummyExamples' 
		selector: 'successfulExample' 
		status: 'skipped' 
		objectId: nil.
	
	jsonData := domainObject llmJsonObject.
	self 
		assertLlmJsonObject: jsonData 
		hasTotal: 1 
		successes: 0 
		failures: 0 
		errors: 0 
		skipped: 1 
		notFound: #() 
		detailsCount: 1.
	
	^ domainObject
]

{ #category : #examples }
GtLExampleWithResultStatusesExamples >> domainObjectWithSuccessfulExample [
	<gtExample>
	<return: #GtLExampleWithResultStatuses>
	| domainObject successStatus jsonData |
	successStatus := self
			createExampleStatusFor: GtLExampleRunDummyExamples >> #successfulExample
			withObjectId: 'test-obj-id'.

	domainObject := GtLExampleWithResultStatuses new
			exampleWithStatuses: {successStatus};
			notFoundClassNames: #().	"createExampleStatusFor:withObjectId: runs the example, so it is a success although it has a noTest pragma"
	self
		assertStatusesDomainObject: domainObject
		total: 1
		skipped: 0
		success: 1
		failure: 0
		error: 0
		notFound: #().

	self
		assertExampleStatus: successStatus
		isSuccess: true
		isFailure: false
		isError: false
		isSkipped: false.

	self
		assertExampleStatus: successStatus
		hasClassName: 'GtLExampleRunDummyExamples'
		selector: 'successfulExample'
		status: 'success'
		objectId: 'test-obj-id'.

	jsonData := domainObject llmJsonObject.
	self
		assertLlmJsonObject: jsonData
		hasTotal: 1
		successes: 1
		failures: 0
		errors: 0
		skipped: 0
		notFound: #()
		detailsCount: 1.

	^ domainObject
]

{ #category : #private }
GtLExampleWithResultStatusesExamples >> findExampleStatusFor: aSelector in: aDomainObject [
	"Find an example status by selector in the domain object."
	^ aDomainObject exampleWithStatuses 
		detect: [ :es | es exampleWithResult example method selector = aSelector ]
]

{ #category : #'examples - json' }
GtLExampleWithResultStatusesExamples >> jsonSerializationForEmptyStatuses [
	<gtExample>
	<return: #NeoJSONObject>
	| domainObject jsonData expectedJson |
	
	domainObject := self domainObjectWithEmptyStatuses.
	jsonData := domainObject llmJsonObject.
	
	expectedJson := NeoJSONObject new
		at: 'total' put: 0;
		at: 'successes' put: 0;
		at: 'failures' put: 0;
		at: 'errors' put: 0;
		at: 'skipped' put: 0;
		at: 'notRunnable' put: 0;
		at: 'notFound' put: #();
		at: 'details' put: #();
		yourself.
	
	self assert: jsonData equals: expectedJson.
	
	^ jsonData
]

{ #category : #'examples - json serialization' }
GtLExampleWithResultStatusesExamples >> jsonSerializationForErrorExample [
	<gtExample>
	<return: #NeoJSONObject>
	| domainObject jsonData expectedJson expectedDetail errorDetails |
	
	domainObject := self domainObjectWithErrorExample.
	jsonData := domainObject llmJsonObject.
	
	errorDetails := NeoJSONObject new
		at: 'errorMessage' put: 'Error: Intentional example error';
		at: 'errorClass' put: 'Error';
		yourself.
	
	expectedDetail := NeoJSONObject new
		at: 'exampleReference' put: 'GtLExampleRunDummyExamples>>#errorExample';
		at: 'status' put: 'error';
		at: 'objectId' put: nil;
		at: 'errorDetails' put: errorDetails;
		yourself.
	
	expectedJson := NeoJSONObject new
		at: 'total' put: 1;
		at: 'successes' put: 0;
		at: 'failures' put: 0;
		at: 'errors' put: 1;
		at: 'skipped' put: 0;
		at: 'notRunnable' put: 0;
		at: 'notFound' put: #();
		at: 'details' put: { expectedDetail };
		yourself.
	
	self assert: jsonData equals: expectedJson.
	
	^ jsonData
]

{ #category : #'examples - json serialization' }
GtLExampleWithResultStatusesExamples >> jsonSerializationForFailingExample [
	<gtExample>
	<return: #NeoJSONObject>
	| domainObject jsonData expectedJson expectedDetail errorDetails |
	
	domainObject := self domainObjectWithFailingExample.
	jsonData := domainObject llmJsonObject.
	
	errorDetails := NeoJSONObject new
		at: 'errorMessage' put: 'AssertionFailure: Assertion failed';
		at: 'errorClass' put: 'AssertionFailure';
		yourself.
	
	expectedDetail := NeoJSONObject new
		at: 'exampleReference' put: 'GtLExampleRunDummyExamples>>#failingExample';
		at: 'status' put: 'failure';
		at: 'objectId' put: nil;
		at: 'errorDetails' put: errorDetails;
		yourself.
	
	expectedJson := NeoJSONObject new
		at: 'total' put: 1;
		at: 'successes' put: 0;
		at: 'failures' put: 1;
		at: 'errors' put: 0;
		at: 'skipped' put: 0;
		at: 'notRunnable' put: 0;
		at: 'notFound' put: #();
		at: 'details' put: { expectedDetail };
		yourself.
	
	self assert: jsonData equals: expectedJson.
	
	^ jsonData
]

{ #category : #'examples - json serialization' }
GtLExampleWithResultStatusesExamples >> jsonSerializationForMixedStatuses [
	<gtExample>
	<return: #NeoJSONObject>
	| domainObject jsonData expectedJson successDetail failureDetail errorDetail skippedDetail failureErrorDetails errorErrorDetails |
	
	domainObject := self domainObjectWithMixedStatuses.
	jsonData := domainObject llmJsonObject.
	
	successDetail := NeoJSONObject new
		at: 'exampleReference' put: 'GtLExampleRunDummyExamples>>#successfulExample';
		at: 'status' put: 'success';
		at: 'objectId' put: 'success-id';
		yourself.
	
	failureErrorDetails := NeoJSONObject new
		at: 'errorMessage' put: 'AssertionFailure: Assertion failed';
		at: 'errorClass' put: 'AssertionFailure';
		yourself.
	
	failureDetail := NeoJSONObject new
		at: 'exampleReference' put: 'GtLExampleRunDummyExamples>>#failingExample';
		at: 'status' put: 'failure';
		at: 'objectId' put: nil;
		at: 'errorDetails' put: failureErrorDetails;
		yourself.
	
	errorErrorDetails := NeoJSONObject new
		at: 'errorMessage' put: 'Error: Intentional example error';
		at: 'errorClass' put: 'Error';
		yourself.
	
	errorDetail := NeoJSONObject new
		at: 'exampleReference' put: 'GtLExampleRunDummyExamples>>#errorExample';
		at: 'status' put: 'error';
		at: 'objectId' put: nil;
		at: 'errorDetails' put: errorErrorDetails;
		yourself.
	
	skippedDetail := NeoJSONObject new
		at: 'exampleReference' put: 'GtLExampleRunDummyExamples>>#successfulExampleWithObjectWithADataJsonView';
		at: 'status' put: 'skipped';
		at: 'objectId' put: nil;
		yourself.
	
	expectedJson := NeoJSONObject new
		at: 'total' put: 4;
		at: 'successes' put: 1;
		at: 'failures' put: 1;
		at: 'errors' put: 1;
		at: 'skipped' put: 1;
		at: 'notRunnable' put: 0;
		at: 'notFound' put: #();
		at: 'details' put: { successDetail. failureDetail. errorDetail. skippedDetail };
		yourself.
	
	self assert: jsonData equals: expectedJson.
	
	^ jsonData
]

{ #category : #'examples - json serialization' }
GtLExampleWithResultStatusesExamples >> jsonSerializationForNotFoundClasses [
	<gtExample>
	<return: #NeoJSONObject>
	| domainObject jsonData expectedJson expectedDetail |
	
	domainObject := self domainObjectWithNotFoundClasses.
	jsonData := domainObject llmJsonObject.
	
	expectedDetail := NeoJSONObject new
		at: 'exampleReference' put: 'GtLExampleRunDummyExamples>>#successfulExample';
		at: 'status' put: 'success';
		at: 'objectId' put: 'test-id';
		yourself.
	
	expectedJson := NeoJSONObject new
		at: 'total' put: 1;
		at: 'successes' put: 1;
		at: 'failures' put: 0;
		at: 'errors' put: 0;
		at: 'skipped' put: 0;
		at: 'notRunnable' put: 0;
		at: 'notFound' put: #('NonExistentClass1' 'NonExistentClass2');
		at: 'details' put: { expectedDetail };
		yourself.
	
	self assert: jsonData equals: expectedJson.
	
	^ jsonData
]

{ #category : #'examples - json serialization' }
GtLExampleWithResultStatusesExamples >> jsonSerializationForSkippedExample [
	<gtExample>
	<return: #NeoJSONObject>
	| domainObject jsonData expectedJson expectedDetail |
	
	domainObject := self domainObjectWithSkippedExample.
	jsonData := domainObject llmJsonObject.
	
	expectedDetail := NeoJSONObject new
		at: 'exampleReference' put: 'GtLExampleRunDummyExamples>>#successfulExample';
		at: 'status' put: 'skipped';
		at: 'objectId' put: nil;
		yourself.
	
	expectedJson := NeoJSONObject new
		at: 'total' put: 1;
		at: 'successes' put: 0;
		at: 'failures' put: 0;
		at: 'errors' put: 0;
		at: 'skipped' put: 1;
		at: 'notRunnable' put: 0;
		at: 'notFound' put: #();
		at: 'details' put: { expectedDetail };
		yourself.
	
	self assert: jsonData equals: expectedJson.
	
	^ jsonData
]

{ #category : #'examples - json serialization' }
GtLExampleWithResultStatusesExamples >> jsonSerializationForSuccessfulExample [
	<gtExample>
	<return: #NeoJSONObject>
	| domainObject jsonData expectedJson expectedDetail |
	
	domainObject := self domainObjectWithSuccessfulExample.
	jsonData := domainObject llmJsonObject.
	
	expectedDetail := NeoJSONObject new
		at: 'exampleReference' put: 'GtLExampleRunDummyExamples>>#successfulExample';
		at: 'status' put: 'success';
		at: 'objectId' put: 'test-obj-id';
		yourself.
	
	expectedJson := NeoJSONObject new
		at: 'total' put: 1;
		at: 'successes' put: 1;
		at: 'failures' put: 0;
		at: 'errors' put: 0;
		at: 'skipped' put: 0;
		at: 'notRunnable' put: 0;
		at: 'notFound' put: #();
		at: 'details' put: { expectedDetail };
		yourself.
	
	self assert: jsonData equals: expectedJson.
	
	^ jsonData
]

{ #category : #private }
GtLExampleWithResultStatusesExamples >> runExampleMethod: aCompiledMethod [
	"Run the given example method and return the example with result."
	| example |
	example := aCompiledMethod gtExample asExampleWithResult.
	example run.
	^ example
]

{ #category : #'examples - searching' }
GtLExampleWithResultStatusesExamples >> searchEmptyExamples [
	<gtExample>
	| statuses search results |
	statuses := self domainObjectWithEmptyStatuses.
	search := statuses gtSearchExamplesFor: GtSpotterSearch new.
	results := (search asStreamFor: (GtSpotterContext new searchQuery: 'example'))
			toArray wait.
	self assert: results isEmpty.
	^ statuses
]

{ #category : #'examples - searching' }
GtLExampleWithResultStatusesExamples >> searchExamplesByClassName [
	<gtExample>
	| statuses search results |
	statuses := self domainObjectWithMixedStatuses.
	search := statuses gtSearchExamplesFor: GtSpotterSearch new.
	results := (search
			asStreamFor: (GtSpotterContext new searchQuery: 'GtLExampleRunDummyExamples'))
			toArray wait.
	self assert: results size equals: statuses totalCount.
	self
		assert: (results
				allSatisfy: [ :each | statuses exampleWithStatuses identityIncludes: each ]).
	^ statuses
]

{ #category : #'examples - searching' }
GtLExampleWithResultStatusesExamples >> searchExamplesByName [
	<gtExample>
	| statuses search results |
	statuses := self domainObjectWithMixedStatuses.
	self assert: (GtSpotterSearchPragmasFuture hasSpotterSearch: statuses).
	search := statuses gtSearchExamplesFor: GtSpotterSearch new.
	results := (search
			asStreamFor: (GtSpotterContext new
					searchQuery: 'successfulExampleWithObjectWithADataJsonView')) toArray wait.
	self assert: results size equals: 1.
	self assert: results first == statuses skippedResults first.
	self
		assert: (search itemNameFor: results first)
		equals: 'GtLExampleRunDummyExamples>>#successfulExampleWithObjectWithADataJsonView'.
	^ statuses
]

{ #category : #'examples - searching' }
GtLExampleWithResultStatusesExamples >> searchExamplesWithoutMatches [
	<gtExample>
	| statuses search results |
	statuses := self domainObjectWithMixedStatuses.
	search := statuses gtSearchExamplesFor: GtSpotterSearch new.
	results := (search
			asStreamFor: (GtSpotterContext new searchQuery: 'noSuchExampleName')) toArray
			wait.
	self assert: results isEmpty.
	^ statuses
]
