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
	^ 'Execute the gtExample methods of one or more classes and report the aggregated results. classNames is mandatory: an array of class names, one per string, without " class". The examples of a class include its instance-side and class-side examples, the ones it inherits and the ones provided by a trait; they run on an instance of that class (on the class itself for a class-side example), so its overrides of the methods they use apply.

Like GT runs the examples of a package, a trait or an abstract class (one whose class-side isAbstract answers true) in classNames is not run: the examples of a trait run in the classes that use it, and the examples of an abstract class, its own and the inherited ones, in its concrete subclasses, so name those instead. Each example that is not run has the status error, no objectId and, in errorDetails, no errorClass and the errorMessage that exampleMethodRun answers: it names the same example in one class that runs it, the first by name, while others may run it too, or says that none has the example. It counts in total and errors.

It returns the counts total, successes, failures, errors and skips, the notFound class names, and details, with one entry per example:
- exampleReference: the example reference, in the form exampleMethodRun reads, of the class that ran the example, or of the trait or abstract class for an example that is not run.
- definingMethodReference: when that class inherits the example method or the method is provided by a trait, the method that holds its source, to read with getCodeOfMethods; absent otherwise.
- status: success, failure, error or skipped.
- objectId: the id of the result, when the example ran; null for a skipped example, absent for an example that is not run.
- errorDetails, for a failure or an error: errorMessage and, when the example ran, errorClass.

Example JSON arguments:
{"classNames": ["GtLPdfFileExamples", "GtLMethodReferenceExamples"]}

Example JSON response:
{"total": 2, "skips": 0, "notFound": [], "details": [{"exampleReference": "GtLPdfFileExamples>>#ensureTempDirectory", "definingMethodReference": "GtLFileReferenceExamples>>#ensureTempDirectory", "status": "success", "objectId": "abc123"}, {"exampleReference": "GtLMethodReferenceExamples>>#differentMethodReferences", "status": "failure", "objectId": "abc124", "errorDetails": {"errorMessage": "Assertion failed", "errorClass": "AssertionFailure"}}], "failures": 1, "errors": 0, "successes": 1}'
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

{ #category : #'as yet unclassified' }
GtLToolForExampleClassesRun >> extractExamplesFromPackagesFrom: arguments in: examplesSet reportingNotFoundIn: notFound [
	| packageNames |
	packageNames := (arguments at: 'packageNames' ifAbsent: [ #() ]) asArray.
	packageNames
		do: [ :packageName | 
			| package |
			package := self packageOrganizer
					packageNamed: packageName asString
					ifAbsent: [ notFound
							add: (Dictionary
									newFrom: {'type' -> 'package'.
											'name' -> packageName asString.
											'reason' -> 'Package not found'}).
						nil ].
			package
				ifNotNil: [ package gtExamplesAllContained do: [ :example | examplesSet add: example ] ] ]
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
	details := OrderedCollection new.
	examples
		keysAndValuesDo: [ :aReference :example | 
			(GtLExampleReference refusalOf: example)
				ifNotNil: [ :aRefusal | details add: (GtLExampleRefusalStatus example: example refusal: aRefusal) ]
				ifNil: [ [ | detail exampleWithResult objectId |
					exampleWithResult := example asExampleWithResult.
					exampleWithResult hasNoTestPragma
						ifFalse: [ exampleWithResult run.
							objectId := anExecutionContext objectStorage
									ifNotNil: [ :aStorage | 
										aStorage
											addNewObject: exampleWithResult returnValue
											reason: (GtLStoredObjectExampleMethodReason
													toolCall: aToolCall
													exampleReference: aReference) ] ].
					detail := GtLExampleWithResultStatus new
							exampleWithResult: exampleWithResult;
							objectId: objectId.
					details add: detail ] on: Error do: [ :ex | ex return: nil ] ] ].

	^ GtLExampleWithResultStatuses new
		exampleWithStatuses: details asArray;
		notFoundClassNames: notFound asArray
]
