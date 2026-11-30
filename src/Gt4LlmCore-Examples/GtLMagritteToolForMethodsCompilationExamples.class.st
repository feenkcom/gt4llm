"
Examples for GtLMagritteToolForMethodsCompilation.
"
Class {
	#name : #GtLMagritteToolForMethodsCompilationExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #examples }
GtLMagritteToolForMethodsCompilationExamples >> compileInstanceSideMethods [
	<gtExample>
	| call targetClass selectorOne selectorTwo |
	targetClass := GtLMagritteToolForMethodsCompilationExamples.
	selectorOne := #gtMagritteCompiledExampleInstanceOne.
	selectorTwo := #gtMagritteCompiledExampleInstanceTwo.
	(targetClass includesSelector: selectorOne)
		ifTrue: [ targetClass removeSelector: selectorOne ].
	(targetClass includesSelector: selectorTwo)
		ifTrue: [ targetClass removeSelector: selectorTwo ].
	[ | compilationResult methodCompilationResults |
	call := self
			executeTool: GtLMagritteToolForMethodsCompilation new
			withArguments: {'methods'
						-> {{'methodClassName' -> 'GtLMagritteToolForMethodsCompilationExamples'.
									'sourceCode' -> 'gtMagritteCompiledExampleInstanceOne ^ 1'.
									'protocol' -> 'examples'.
									'classSide' -> false} asDictionary.
								{'methodClassName' -> 'GtLMagritteToolForMethodsCompilationExamples'.
									'sourceCode' -> 'gtMagritteCompiledExampleInstanceTwo ^ 2'.
									'protocol' -> 'examples'.
									'classSide' -> false} asDictionary}} asDictionary.
	self assert: (targetClass includesSelector: selectorOne).
	self assert: (targetClass includesSelector: selectorTwo).
	compilationResult := call result targetObject.
	methodCompilationResults := compilationResult methodCompilationResults.
	self assert: (compilationResult isKindOf: GtLMethodsCompilationResult).
	self assert: methodCompilationResults size equals: 2.
	self assert: methodCompilationResults first status equals: 'compiled'.
	self assert: methodCompilationResults second status equals: 'compiled'.
	self assert: methodCompilationResults first oldMethod isNil.
	self assert: methodCompilationResults second oldMethod isNil.
	self
		assert: methodCompilationResults first newMethod sourceCode
		equals: (RBParser parseMethod: 'gtMagritteCompiledExampleInstanceOne ^ 1') formattedCode.
	self
		assert: methodCompilationResults second newMethod sourceCode
		equals: (RBParser parseMethod: 'gtMagritteCompiledExampleInstanceTwo ^ 2') formattedCode ]
		ensure: [ (targetClass includesSelector: selectorOne)
				ifTrue: [ targetClass removeSelector: selectorOne ].
			(targetClass includesSelector: selectorTwo)
				ifTrue: [ targetClass removeSelector: selectorTwo ] ].
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodsCompilationExamples >> compileInstanceSideMethodsWithExistingSources [
	<gsCode: '	<gtExample>
	| call targetClass selectorOne selectorTwo sourceBeforeOne sourceBeforeTwo |
	targetClass := GtLMagritteToolForMethodsCompilationExamples.
	selectorOne := #gtMagritteCompiledExampleExistingOne.
	selectorTwo := #gtMagritteCompiledExampleExistingTwo.
	sourceBeforeOne := ''gtMagritteCompiledExampleExistingOne ^ 10''.
	sourceBeforeTwo := ''gtMagritteCompiledExampleExistingTwo ^ 20''.
	targetClass compileMethod: sourceBeforeOne category: ''examples'' environmentId: 0.
	targetClass compileMethod: sourceBeforeTwo category: ''examples'' environmentId: 0.
	[
		call := self
			executeTool: GtLMagritteToolForMethodsCompilation new
			withArguments: {
				''methods'' -> {
					{
						''methodClassName'' -> ''GtLMagritteToolForMethodsCompilationExamples''.
						''sourceCode'' -> ''gtMagritteCompiledExampleExistingOne ^ 11''.
						''protocol'' -> ''examples''.
						''classSide'' -> false
					} asDictionary.
					{
						''methodClassName'' -> ''GtLMagritteToolForMethodsCompilationExamples''.
						''sourceCode'' -> ''gtMagritteCompiledExampleExistingTwo ^ 21''.
						''protocol'' -> ''examples''.
						''classSide'' -> false
					} asDictionary
				}
			} asDictionary.
		self assert: (call result targetObject isKindOf: GtLMethodsCompilationResult).
		self assert: call result targetObject methodCompilationResults size equals: 2.
		self assert: call result targetObject methodCompilationResults first oldMethod sourceCode equals: sourceBeforeOne.
		self assert: call result targetObject methodCompilationResults second oldMethod sourceCode equals: sourceBeforeTwo.
		self assert: call result targetObject methodCompilationResults first newMethod sourceCode equals: ''gtMagritteCompiledExampleExistingOne ^ 11''.
		self assert: call result targetObject methodCompilationResults second newMethod sourceCode equals: ''gtMagritteCompiledExampleExistingTwo ^ 21''
	] ensure: [
		(targetClass includesSelector: selectorOne)
			ifTrue: [ targetClass removeSelector: selectorOne ].
		(targetClass includesSelector: selectorTwo)
			ifTrue: [ targetClass removeSelector: selectorTwo ] ].
	^ call'>
	<gtExample>
	| call targetClass selectorOne selectorTwo sourceBeforeOne sourceBeforeTwo |
	targetClass := GtLMagritteToolForMethodsCompilationExamples.
	selectorOne := #gtMagritteCompiledExampleExistingOne.
	selectorTwo := #gtMagritteCompiledExampleExistingTwo.
	sourceBeforeOne := 'gtMagritteCompiledExampleExistingOne ^ 10'.
	sourceBeforeTwo := 'gtMagritteCompiledExampleExistingTwo ^ 20'.
	targetClass compile: sourceBeforeOne classified: 'examples'.
	targetClass compile: sourceBeforeTwo classified: 'examples'.
	[ call := self
			executeTool: GtLMagritteToolForMethodsCompilation new
			withArguments: {'methods'
						-> {{'methodClassName' -> 'GtLMagritteToolForMethodsCompilationExamples'.
									'sourceCode' -> 'gtMagritteCompiledExampleExistingOne ^ 11'.
									'protocol' -> 'examples'.
									'classSide' -> false} asDictionary.
								{'methodClassName' -> 'GtLMagritteToolForMethodsCompilationExamples'.
									'sourceCode' -> 'gtMagritteCompiledExampleExistingTwo ^ 21'.
									'protocol' -> 'examples'.
									'classSide' -> false} asDictionary}} asDictionary.
	self assert: (call result targetObject isKindOf: GtLMethodsCompilationResult).
	self assert: call result targetObject methodCompilationResults size equals: 2.
	self
		assert: call result targetObject methodCompilationResults first oldMethod sourceCode
		equals: sourceBeforeOne.
	self
		assert: call result targetObject methodCompilationResults second oldMethod sourceCode
		equals: sourceBeforeTwo.
	self
		assert: call result targetObject methodCompilationResults first newMethod sourceCode
		equals: (RBParser parseMethod: 'gtMagritteCompiledExampleExistingOne ^ 11')
				formattedCode.
	self
		assert: call result targetObject methodCompilationResults second newMethod sourceCode
		equals: (RBParser parseMethod: 'gtMagritteCompiledExampleExistingTwo ^ 21')
				formattedCode ]
		ensure: [ (targetClass includesSelector: selectorOne)
				ifTrue: [ targetClass removeSelector: selectorOne ].
			(targetClass includesSelector: selectorTwo)
				ifTrue: [ targetClass removeSelector: selectorTwo ] ].
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodsCompilationExamples >> compileMethodsForUnknownClass [
	<gtExample>
	| call targetClass selector |
	targetClass := GtLMagritteToolForMethodsCompilationExamples.
	selector := #gtMagritteCompiledExampleKnown.
	[ | targetObject |
	call := self
			executeTool: GtLMagritteToolForMethodsCompilation new
			withArguments: {'methods'
						-> {{'methodClassName' -> 'ClassThatDoesNotExist'.
									'sourceCode' -> 'gtMagritteCompiledExampleUnknown ^ 1'.
									'protocol' -> 'examples'.
									'classSide' -> false} asDictionary.
								{'methodClassName' -> 'GtLMagritteToolForMethodsCompilationExamples'.
									'sourceCode' -> 'gtMagritteCompiledExampleKnown ^ 2'.
									'protocol' -> 'examples'.
									'classSide' -> false} asDictionary}} asDictionary.
	targetObject := call result targetObject.
	self assert: (targetObject isKindOf: GtLMethodsCompilationResult).
	self assert: targetObject methodCompilationResults size equals: 2.
	self assert: (targetObject methodCompilationResults first isKindOf: GtLMissingDomainObject).
	self
		assert: targetObject methodCompilationResults first objectName
		equals: 'ClassThatDoesNotExist'.
	self assert: (targetObject methodCompilationResults second isKindOf: GtLMethodCompilationResult).
	self assert: targetObject methodCompilationResults second oldMethod isNil.
	self
		assert: targetObject methodCompilationResults second newMethod sourceCode
		equals: (RBParser parseMethod: 'gtMagritteCompiledExampleKnown ^ 2') formattedCode ]
		ensure: [ (targetClass includesSelector: selector)
				ifTrue: [ targetClass removeSelector: selector ] ].
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodsCompilationExamples >> compileMethodsMissingArgument [
	<gtExample>
	| call |
	call := self
		executeTool: GtLMagritteToolForMethodsCompilation new
		withArguments: Dictionary new.
	self 
		assertMissingRequiredProperties: call result targetObject 
		withPropertyNames: #('methods') 
		path: #(nil) 
		errorMessage: 'required properties missing [methods]'.
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodsCompilationExamples >> compileMethodsWithSyntaxError [
	<gtExample>
	| call targetClass selector |
	targetClass := GtLMagritteToolForMethodsCompilationExamples.
	selector := #gtMagritteCompiledExampleSyntaxOkay.
	(targetClass includesSelector: selector)
		ifTrue: [ targetClass removeSelector: selector ].
	[ call := self
			executeTool: GtLMagritteToolForMethodsCompilation new
			withArguments: {'methods'
						-> {{'methodClassName' -> 'GtLMagritteToolForMethodsCompilationExamples'.
									'sourceCode' -> 'gtMagritteCompiledExampleSyntaxError ^'.
									'protocol' -> 'examples'.
									'classSide' -> false} asDictionary.
								{'methodClassName' -> 'GtLMagritteToolForMethodsCompilationExamples'.
									'sourceCode' -> 'gtMagritteCompiledExampleSyntaxOkay ^ 3'.
									'protocol' -> 'examples'.
									'classSide' -> false} asDictionary}} asDictionary.
	self assert: (call result targetObject isKindOf: GtLMethodsCompilationResult).
	self assert: call result targetObject methodCompilationResults size equals: 2.
	self
		assert: (call result targetObject methodCompilationResults first
				isKindOf: GtLMethodCompilationExceptionDomainObject).
	self
		assert: (call result targetObject methodCompilationResults first description beginsWith: 'Syntax error').
	self
		assert: (call result targetObject methodCompilationResults second isKindOf: GtLMethodCompilationResult).
	self assert: (targetClass includesSelector: selector).
	self assert: call result targetObject methodCompilationResults second oldMethod isNil.
	self
		assert: call result targetObject methodCompilationResults second newMethod sourceCode
		equals: (RBParser parseMethod: 'gtMagritteCompiledExampleSyntaxOkay ^ 3') formattedCode ]
		ensure: [ (targetClass includesSelector: #gtMagritteCompiledExampleSyntaxError)
				ifTrue: [ targetClass removeSelector: #gtMagritteCompiledExampleSyntaxError ].
			(targetClass includesSelector: selector)
				ifTrue: [ targetClass removeSelector: selector ] ].
	^ call
]
