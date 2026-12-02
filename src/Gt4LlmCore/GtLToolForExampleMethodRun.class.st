"
Magritte-based tool for executing a gtExample method and reporting the result.
"
Class {
	#name : #GtLToolForExampleMethodRun,
	#superclass : #GtLAbstractMagritteFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #accessing }
GtLToolForExampleMethodRun >> description [
	^ 'Run one gtExample method, also one with a noTest pragma.

Arguments:
- exampleReference: the example to run. '
		, GtLExampleReference encodedStringFormDescription
		, '

ExampleClass is the class that runs the example, as examplesInClassesRun lists it; an inherited example runs on an instance of ExampleClass, so its overrides apply. ExampleClass must not be a trait or an abstract class (one whose class-side isAbstract answers true): their examples run in the classes that use the trait and in the concrete subclasses.

It returns:
- exampleReference: the example reference.
- definingMethodReference: present only when the method that holds the source is in another class or trait; read it with getCodeOfMethods.
- exampleStatus: success, failure, error or problem. A problem is an example that ran without an exception but whose definition GT finds invalid, such as a pragma that GT cannot apply: it is not a success.
- problems, when GT finds the definition of the example invalid: one description per problem; they may explain an exception.
- result:
  1. when no exception was raised: the returned object as one or more JSON or image entries, each a view of the object (look at all of them); its objectId, to use in other tool calls; and the playgroundPageReference, the databaseId and pageUid of a playground page with snippets and explanations specific to the object, to read with getLepiterPageContents, or null when it has none.
  2. when an exception was raised: result.objectDetails has its errorMessage, stackTrace and errorClass, and the other entries are views of the exception.

Without running the example, it answers an error, without exampleStatus, for:
- an example reference that does not parse: the argument, the value and the reason.
- a method that is not an example: an errorMessage with the exampleReference and, when the method is in another class or trait, its definingMethodReference.
- an example of a trait or an abstract class: the exampleReference, the definingMethodReference when the method is in another class or trait, and an errorMessage that names one class that runs the example, the first by name, or says that no class has it.
- an unknown class or method: the errorMessage "X is not found" and the missingObjectName X, the class name or the reference that is not found.

Example JSON arguments:
{"exampleReference": "GtLPdfFileExamples>>#ensureTempDirectory"}

Example JSON response for an inherited example method (without the result):
{"exampleReference": "GtLPdfFileExamples>>#ensureTempDirectory", "definingMethodReference": "GtLFileReferenceExamples>>#ensureTempDirectory", "exampleStatus": "success"}'
]

{ #category : #magritte }
GtLToolForExampleMethodRun >> exampleReferenceDescription [
	<magritteDescription>
	^ GtLStringEncodedValueDescription new
		accessor: #exampleReference;
		valueClass: GtLExampleReference;
		comment: 'The example reference of the example to run.';
		beRequired
]

{ #category : #accessing }
GtLToolForExampleMethodRun >> name [
	^ 'exampleMethodRun'
]

{ #category : #execution }
GtLToolForExampleMethodRun >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	"The example is looked up from the class that runs it, which may inherit its method"

	^ (aToolCall arguments at: 'exampleReference')
		exampleIfPresent: [ :anExample | 
			self 
				runExample: anExample 
				inContext: anExecutionContext 
				toolCall: aToolCall ]
		ifMissing: [ :anErrorResult | anErrorResult ]
]

{ #category : #private }
GtLToolForExampleMethodRun >> runExample: aGtExample inContext: anExecutionContext toolCall: aToolCall [
	^ self
		runExample: aGtExample
		inContext: anExecutionContext
		toolCall: aToolCall
		ifError: [ :anError | anError ]
]

{ #category : #private }
GtLToolForExampleMethodRun >> runExample: aGtExample inContext: anExecutionContext toolCall: aToolCall ifError: anErrorBlock [
	"aGtExample runs in its receiver class, which may inherit its method"

	| example exampleResult objectId |
	example := aGtExample asExampleWithResult.
	[ exampleResult := example run ]
		on: Error
		do: [ :ex | 
			^ anErrorBlock
				cull: (GtLExceptionDomainObject new
						freeze: ex;
						description: ('Example execution failed: {1}'
								format: {(GtLExampleReference fromExample: aGtExample) signatureString})) ].
	objectId := anExecutionContext objectStorage
			ifNotNil: [ :aStorage | 
				aStorage
					addNewObject: exampleResult returnValue
					reason: (GtLStoredObjectExampleMethodReason
							toolCall: aToolCall
							exampleReference: (GtLExampleReference fromExample: aGtExample)) ].
	^ GtLExampleWithResult new
		exampleWithResult: example;
		objectId: objectId;
		updatePlaygroundPageReferenceForDatabase: anExecutionContext lepiterDatabase;
		yourself
]
