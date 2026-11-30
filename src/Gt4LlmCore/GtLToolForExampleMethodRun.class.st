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
	^ 'Execute a gtExample method.

Arguments:
- exampleReference: the example reference of the example to run. '
		, GtLExampleReference encodedStringFormDescription
		, '

ExampleClass is the class that runs the example, as examplesInClassesRun lists it; an inherited example runs on an instance of ExampleClass too, so its overrides of the methods the example uses apply. Like GT runs the examples of a package, ExampleClass must not be a trait or an abstract class (one whose class-side isAbstract answers true): the examples of a trait run in the classes that use it, and the examples of an abstract class, its own and the inherited ones, in its concrete subclasses.

It returns:
- exampleReference: the example reference.
- definingMethodReference: when ExampleClass inherits the example method or the method is provided by a trait, the method that holds its source, to read with getCodeOfMethods; absent otherwise.
- exampleStatus: success, failure, error or skipped.
- and the result:
  1. if it succeeds: 
    - the resulting object as one or more JSON or image entries, each representing a view of the resulting object. Look at all of them to interpret the result.
    - the object id that you can use as reference for other tool calls.
    - the playgroundPageReference: the databaseId and pageUid of the contextual playground page, with snippets and explanations specific to the object. Read it with getLepiterPageContents. It is null when the object has no playground page.
  2. if there is an exception, result.objectDetails has its errorMessage, stackTrace and errorClass, and the other entries are views of the exception. Look at all of them to interpret the result.

An example reference that does not parse answers an error that names the argument, the value and the reason. A method that is not an example answers an errorMessage with the exampleReference and, when ExampleClass does not define it, its definingMethodReference. An example of a trait or of an abstract class is not run and answers an error, without exampleStatus: the exampleReference, the definingMethodReference when another class or trait defines the example method, and an errorMessage that names the same example in one class that runs it, the first by name, while others may run it too, or says that none has the example. An unknown class or method answers an error with the errorMessage "X is not found" and the missingObjectName X, where X is the class name or the reference that is not found.

Example JSON arguments:
{"exampleReference": "GtLPdfFileExamples>>#pdfFileSerialization"}

Example JSON response (without the result):
{"exampleReference": "GtLPdfFileExamples>>#pdfFileSerialization", "exampleStatus": "success"}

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
