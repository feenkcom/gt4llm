Class {
	#name : #GtLRefactoringToolForMethodSourceExamples,
	#superclass : #GtLAbstractRefactoringMagritteToolExamples,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #examples }
GtLRefactoringToolForMethodSourceExamples >> methodSourceForInstanceMethod [
	<gtExample>
	| tool call targetObject |
	tool := self toolWithExampleMethods.
	call := self
		executeTool: tool
		withArguments: {
			'methodReference' -> 'GtLRefactoringMethodSourceExample>>#example'
		} asDictionary.
	targetObject := call result targetObject.
	self assert: targetObject isGtLlmErrorDomainObject not.
	self assert: targetObject methodName equals: 'example'.
	self assert: targetObject methodClassName equals: 'GtLRefactoringMethodSourceExample'.
	self
		assert: targetObject methodSourceCode
		equals: ('example{1}{2}^ 42'
				format: {Character cr.
						Character tab}).
	^ call
]

{ #category : #examples }
GtLRefactoringToolForMethodSourceExamples >> methodSourceForInvalidReference [
	<gtExample>
	| call |
	call := self
			executeTool: self toolWithExampleMethods
			withArguments: {'methodReference' -> 'GtLRefactoringMethodSourceExample example'} asDictionary.
	self
		assertArgumentsError: call result targetObject
		errorMessage: '@[methodReference] "GtLRefactoringMethodSourceExample example" is not a method reference: >> is missing. Expected: '
				, self expectedMethodReferenceForm.
	^ call
]

{ #category : #examples }
GtLRefactoringToolForMethodSourceExamples >> methodSourceForUnknownMethod [
	<gtExample>
	| tool call |
	tool := self toolWithExampleMethods.
	call := self
		executeTool: tool
		withArguments: {
			'methodReference' -> 'GtLRefactoringMethodSourceExample>>#missing'
		} asDictionary.
	self assert: call result targetObject isGtLlmErrorDomainObject.
	^ call
]

{ #category : #'llm-generated' }
GtLRefactoringToolForMethodSourceExamples >> toolWithExampleMethods [
	| namespace tool exampleClass |
	namespace := GtRBNamespace new.
	namespace defineClass: 'Object subclass: #GtLRefactoringMethodSourceExample
		instanceVariableNames: ''''''
		classVariableNames: ''''''
		package: ''DemoTest''' .
	exampleClass := namespace classNamed: 'GtLRefactoringMethodSourceExample'.
	exampleClass compile: 'example
	^ 42' classified: 'examples'.
	exampleClass classSide compile: 'classExample
	^ 21' classified: 'examples'.
	tool := GtLRefactoringToolForMethodSource new.
	tool model: namespace.
	^ tool
]
