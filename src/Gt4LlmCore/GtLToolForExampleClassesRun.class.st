Class {
	#name : #GtLToolForExampleClassesRun,
	#superclass : #GtLAbstractMagritteFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #'llm-generated' }
GtLToolForExampleClassesRun >> classNamesDescription [
	<magritteDescription>

	^ MAToManyScalarRelationDescription new
		label: 'Class names';
		accessor: #classNames;
		classes: { String };
		beRequired
]

{ #category : #'llm-generated' }
GtLToolForExampleClassesRun >> description [
	^ 'Run the gtExample methods of one or more classes and report the results. classNames is mandatory: an array of class names, one per string, without " class": the class-side examples are included.

The examples of a class are its instance-side and class-side examples, including the ones it inherits and the ones from its traits. They run on an instance of that class (on the class itself for a class-side example), so its overrides apply.

The examples of a trait or of an abstract class (one whose class-side isAbstract answers true) are not run: they run in the classes that use the trait and in the concrete subclasses; name those to run them. Such an example has the status notRunnable and a reason that names one class that runs it, the first by name, or says that no class has it.

It returns the counts total, successes, failures, errors, skipped and notRunnable (total is their sum; errors counts the error and the problem entries), the notFound class names, and details, with one entry per example, sorted by exampleReference:
- exampleReference: the example in the form exampleMethodRun reads, in the class that ran it, or in the trait or abstract class for a notRunnable example.
- definingMethodReference: present only when the method that holds the source is in another class or trait; read it with getCodeOfMethods.
- status: success, failure, error, problem, skipped (a noTest pragma: not run) or notRunnable. A problem is an example that ran without an exception but whose definition GT finds invalid, such as a pragma that GT cannot apply: it is not a success.
- objectId: the id of the result when the example ran: the returned object, or the exception of a failure or an error; null when skipped or when the result could not be stored; absent for notRunnable.
- errorDetails, for a failure or an error: the errorMessage and errorClass of the exception.
- problems, for any status but notRunnable, when GT finds the definition of the example invalid: one description per problem; they may explain an exception.
- reason, for notRunnable.

Example JSON arguments:
{"classNames": ["GtLPdfFileExamples", "GtLMethodReferenceExamples"]}

Example JSON response:
{"total": 2, "successes": 1, "failures": 1, "errors": 0, "skipped": 0, "notRunnable": 0, "notFound": [], "details": [{"exampleReference": "GtLMethodReferenceExamples>>#differentMethodReferences", "status": "failure", "objectId": "abc124", "errorDetails": {"errorMessage": "AssertionFailure: Assertion failed", "errorClass": "AssertionFailure"}}, {"exampleReference": "GtLPdfFileExamples>>#ensureTempDirectory", "definingMethodReference": "GtLFileReferenceExamples>>#ensureTempDirectory", "status": "success", "objectId": "abc123"}]}'
]

{ #category : #'as yet unclassified' }
GtLToolForExampleClassesRun >> extractExamplesFromClassesFrom: classNames in: anExamplesByReference reportingNotFoundIn: notFound [
	"Each example once, by its example reference, also when its class is listed twice"

	<gsCode: '	classNames do: [ :className |
		| targetClass factory |
		targetClass := GsSession currentSession objectNamed: className asString asSymbol.
		(targetClass notNil and: [ targetClass isBehavior ])
			ifTrue: [
				factory := GtExampleFactory new sourceClass: targetClass.
				factory gtExamplesAllContained do: [ :example |
					anExamplesByReference
						at: (GtLExampleReference fromExample: example)
						ifAbsentPut: [ example ] ] ]
			ifFalse: [ notFound add: className asString ] ]'>
	classNames
		do: [ :className | 
			| aGlobal |
			aGlobal := Smalltalk globals at: className asString asSymbol ifAbsent: [ nil ].
			(aGlobal notNil and: [ aGlobal isBehavior ])
				ifTrue: [ (GtExampleFactory new
						sourceClass: aGlobal;
						gtExamplesAllContained)
						do: [ :example | 
							anExamplesByReference
								at: (GtLExampleReference fromExample: example)
								ifAbsentPut: [ example ] ] ]
				ifFalse: [ notFound add: className asString ] ]
]

{ #category : #'llm-generated' }
GtLToolForExampleClassesRun >> name [
	^ 'examplesInClassesRun'
]

{ #category : #accessing }
GtLToolForExampleClassesRun >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	| arguments classNames examples notFound details |
	arguments := aToolCall arguments ifNil: [ Dictionary new ].
	classNames := arguments at: 'classNames'.

	examples := Dictionary new.
	notFound := OrderedCollection new.
	self
		extractExamplesFromClassesFrom: classNames
		in: examples
		reportingNotFoundIn: notFound.
	details := (examples keys
			asSortedCollection: [ :a :b | a signatureString <= b signatureString ])
			asArray
			collect: [ :aReference | 
				self
					statusOfExample: (examples at: aReference)
					withReference: aReference
					toolCall: aToolCall
					inContext: anExecutionContext ].

	^ GtLExampleWithResultStatuses new
		exampleWithStatuses: details;
		notFoundClassNames: notFound asArray
]

{ #category : #private }
GtLToolForExampleClassesRun >> statusOfExample: aGtExample withReference: anExampleReference toolCall: aToolCall inContext: anExecutionContext [
	"An exception raised outside the example itself, while running or recording it, makes it an error entry, so that each example has an entry"

	| exampleWithResult objectIdOf |
	exampleWithResult := aGtExample asExampleWithResult.
	objectIdOf := [ :anObject | 
		self
			storeObject: anObject
			ofExample: anExampleReference
			toolCall: aToolCall
			inContext: anExecutionContext ].
	^ [ 
		(GtLExampleCannotRunDomainObject refusalOfExample: aGtExample)
			ifNil: [ 
				exampleWithResult hasNoTestPragma ifFalse: [ exampleWithResult run ].
				GtLExampleWithResultStatus
					exampleWithResult: exampleWithResult
					objectId: (exampleWithResult hasResult
						ifTrue: [ objectIdOf value: exampleWithResult returnValue ]) ]
			ifNotNil: [ :aRefusal | 
				GtLExampleRefusalStatus example: aGtExample refusal: aRefusal ] ]
		on: Error
		do: [ :anError | 
			| aFrozenError |
			aFrozenError := GtSystemUtility freeze: anError.
			exampleWithResult
				result: (GtExampleResult new
						example: aGtExample;
						exampleException: aFrozenError;
						yourself).
			GtLExampleWithResultStatus
				exampleWithResult: exampleWithResult
				objectId: ([ objectIdOf value: aFrozenError ] on: Error do: [ :aStoreError | nil ]) ]
]

{ #category : #private }
GtLToolForExampleClassesRun >> storeObject: anObject ofExample: anExampleReference toolCall: aToolCall inContext: anExecutionContext [
	^ anExecutionContext objectStorage
		ifNotNil: [ :aStorage | 
			aStorage
				addNewObject: anObject
				reason: (GtLStoredObjectExampleMethodReason
						toolCall: aToolCall
						exampleReference: anExampleReference) ]
]
