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
	^ 'Execute multiple gtExample methods gathered from one or more classes and report the aggregated results. The argument `classNames` is mandatory and it must be a non empty array of space separated strings holding class names.

Examples:
- To run just one class, provide an array with one value as the `classNames` value:
```
"classNames": "SomeClassWithExamples"
```

- running multiple classes:
```
"classNames": "SomeClassWithExamples SomeOtherClassWithExamples"]
```'
]

{ #category : #'as yet unclassified' }
GtLToolForExampleClassesRun >> extractExamplesFromClassesFrom: classNames in: examplesSet reportingNotFoundIn: notFound [
	<gsCode: '	classNames do: [ :className |
		| targetClass factory |
		targetClass := GsSession currentSession objectNamed: className asString asSymbol.
		(targetClass notNil and: [ targetClass isBehavior ])
			ifTrue: [
				factory := GtExampleFactory new sourceClass: targetClass.
				factory gtExamplesAllContained do: [ :example | examplesSet add: example ] ]
			ifFalse: [ notFound add: className asString ] ]'>
	classNames
		do: [ :className | 
			Smalltalk globals
				at: className asString asSymbol
				ifPresent: [ :class | 
					| factory |
					factory := GtExampleFactory new.
					factory sourceClass: class.
					factory gtExamplesAllContained do: [ :example | examplesSet add: example ] ]
				ifAbsent: [ notFound add: className asString ] ]
]

{ #category : #'as yet unclassified' }
GtLToolForExampleClassesRun >> extractExamplesFromMethodsFrom: arguments in: examplesSet reportingNotFoundIn: notFound [
	| methodSpecs |
	methodSpecs := (arguments at: 'methods' ifAbsent: [ #() ]) asArray.
	methodSpecs
		do: [ :spec | 
			| className methodName classSide class symbolName targetClass method example |
			(spec respondsTo: #at:)
				ifFalse: [ notFound
						add: (Dictionary
								newFrom: {'type' -> 'method'.
										'reason' -> 'Invalid method specification'.
										'spec' -> spec printString}) ].
			className := spec
					at: 'className'
					ifAbsent: [ notFound
							add: (Dictionary
									newFrom: {'type' -> 'method'.
											'reason' -> 'Missing className in method specification'.
											'spec' -> spec printString}) ].
			methodName := spec
					at: 'methodName'
					ifAbsent: [ notFound
							add: (Dictionary
									newFrom: {'type' -> 'method'.
											'className' -> className asString.
											'reason' -> 'Missing methodName in method specification'}).
						nil ].
			classSide := spec at: 'classSide' ifAbsent: [ false ].
			symbolName := className asString asSymbol.
			class := Smalltalk globals
					at: symbolName
					ifAbsent: [ notFound
							add: (Dictionary
									newFrom: {'type' -> 'method'.
											'className' -> className asString.
											'methodName' -> methodName asString.
											'reason' -> 'Class not found'}).
						nil ].
			class
				ifNotNil: [ targetClass := (classSide = true or: [ classSide asString = 'true' ])
							ifTrue: [ class class ]
							ifFalse: [ class ].
					method := targetClass
							compiledMethodAt: methodName asString asSymbol
							ifAbsent: [ notFound
									add: (Dictionary
											newFrom: {'type' -> 'method'.
													'className' -> className asString.
													'methodName' -> methodName asString.
													'reason' -> 'Method not found'}).
								nil ].
					method
						ifNotNil: [ (method pragmas anySatisfy: [ :pragma | pragma selector = #gtExample ])
								ifFalse: [ notFound
										add: (Dictionary
												newFrom: {'type' -> 'method'.
														'className' -> className asString.
														'methodName' -> methodName asString.
														'reason' -> 'Method is not an example'}) ].
							example := method gtExample.
							example
								ifNil: [ notFound
										add: (Dictionary
												newFrom: {'type' -> 'method'.
														'className' -> className asString.
														'methodName' -> methodName asString.
														'reason' -> 'Could not build example'}) ].
							examplesSet add: example ] ] ]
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

	examples := IdentitySet new.
	notFound := OrderedCollection new.
	self
		extractExamplesFromClassesFrom: classNames
		in: examples
		reportingNotFoundIn: notFound.
	details := OrderedCollection new.
	examples
		do: [ :example | 
			[ | detail exampleWithResult objectId |
			exampleWithResult := example asExampleWithResult.
			exampleWithResult hasNoTestPragma
				ifFalse: [ exampleWithResult run.
					objectId := anExecutionContext objectStorage
							ifNotNil: [ :aStorage | 
								aStorage
									addNewObject: exampleWithResult returnValue
									reason: (GtLStoredObjectExampleMethodReason toolCall: aToolCall) ] ].
			detail := GtLExampleWithResultStatus new
					exampleWithResult: exampleWithResult;
					objectId: objectId.
			details add: detail ] on: Error do: [ :ex | ex return: nil ] ].

	^ GtLExampleWithResultStatuses new
		exampleWithStatuses: details asArray;
		notFoundClassNames: notFound asArray
]
