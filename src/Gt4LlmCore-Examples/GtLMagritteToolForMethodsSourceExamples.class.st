Class {
	#name : #GtLMagritteToolForMethodsSourceExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #examples }
GtLMagritteToolForMethodsSourceExamples >> methodSourcesForExistingMethods [
	<gtExample>
	| call targetObject |
	call := self
		executeTool: GtLMagritteToolForMethodsSource new
		withArguments: {
			'methodReferences' -> {
				'Collection class>>#withAll:'.
					'GtLMagritteToolForMethodsSourceExamples>>#methodSourcesForExistingMethods'
			} asArray
		} asDictionary.
	targetObject := call result targetObject.
	self assert: (targetObject isKindOf: GtLMethodsWithSource).
	self assert: targetObject methods size equals: 2.
	self
		assert: targetObject methods first sourceCode
		equals: (Collection class>>#withAll:) sourceCode.
	self
		assert: targetObject methods second sourceCode
		equals: (GtLMagritteToolForMethodsSourceExamples>>#methodSourcesForExistingMethods) sourceCode.
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodsSourceExamples >> methodSourcesForInheritedMethod [
	<gtExample>
	| call targetObject |
	call := self
			executeTool: GtLMagritteToolForMethodsSource new
			withArguments: {'methodReferences'
						-> {'GtLMagritteToolForMethodsSourceExamples>>#methodSourcesForInheritedMethod'.
									'GtLMagritteToolForMethodsSourceExamples>>#printString'} asArray} asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLMethodsWithSource).
	self assert: targetObject methods size equals: 2.
	self assert: (targetObject methods first isKindOf: GtLMethodWithSource).
	self
		assert: targetObject methods first sourceCode
		equals: (GtLMagritteToolForMethodsSourceExamples >> #methodSourcesForInheritedMethod)
				sourceCode.
	self
		assert: (targetObject methods second isKindOf: GtLMissingInheritedMethodDomainObject).
	self
		assert: targetObject methods second definingMethodReference
		equals: (GtLMethodReference
				fromCompiledMethod: (GtLMagritteToolForMethodsSourceExamples lookupSelector: #printString)).
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodsSourceExamples >> methodSourcesForMissingArguments [
	<gtExample>
	| call |
	call := self
		executeTool: GtLMagritteToolForMethodsSource new
		withArguments: Dictionary new.
	self 
		assertMissingRequiredProperties: call result targetObject 
		withPropertyNames: #('methodReferences') 
		path: #(nil) 
		errorMessage: 'required properties missing [methodReferences]'.
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodsSourceExamples >> methodSourcesForTraitProvidedMethod [
	<gtExample>
	| call targetObject |
	call := self
			executeTool: GtLMagritteToolForMethodsSource new
			withArguments: {'methodReferences'
						-> {(TGtLExampleTrait name asString , '>>#traitMethod').
									(GtLExampleTraitUser name asString , '>>#aliasedTraitMethod')} asArray} asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLMethodsWithSource).
	self assert: targetObject methods size equals: 2.
	self assert: (targetObject methods first isKindOf: GtLMethodWithSource).
	self
		assert: targetObject methods first sourceCode
		equals: (TGtLExampleTrait >> #traitMethod) sourceCode.
	self
		assert: targetObject methods second class
		equals: GtLMissingTraitMethodDomainObject.
	self
		assert: targetObject methods second definingMethodReference
		equals: targetObject methods first methodReference.
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodsSourceExamples >> methodSourcesForUnknownClass [
	<gtExample>
	| call |
	call := self
		executeTool: GtLMagritteToolForMethodsSource new
		withArguments: {
			'methodReferences' -> {
				'ClassThatDoesNotExist class>>#unknownSelector42'.
					'Collection class>>#withAll:'
			} asArray
		} asDictionary.
	self assert: (call result targetObject isKindOf: GtLMethodsWithSource).
	self assert: call result targetObject methods size equals: 2.
	self assert: call result targetObject methods first isGtLlmErrorDomainObject.
	self assert: (call result targetObject methods second isKindOf: GtLMethodWithSource).
	self assert: call result targetObject methods first objectName equals: 'ClassThatDoesNotExist'.
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodsSourceExamples >> methodSourcesForUnknownMethod [
	<gtExample>
	| call expectedSignature |
	call := self
		executeTool: GtLMagritteToolForMethodsSource new
		withArguments: {
			'methodReferences' -> {
				(GtLMagritteToolForMethodImplementors name , '>>#unknownSelector42').
					'Collection class>>#withAll:'
			} asArray
		} asDictionary.
	self assert: (call result targetObject isKindOf: GtLMethodsWithSource).
	self assert: call result targetObject methods size equals: 2.
	self assert: call result targetObject methods first isGtLlmErrorDomainObject.
	self assert: (call result targetObject methods second isKindOf: GtLMethodWithSource).
	expectedSignature := GtLMagritteToolForMethodImplementors name asString, '>>#unknownSelector42'.
	self assert: call result targetObject methods first objectName equals: expectedSignature.
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodsSourceExamples >> methodSourcesWithAReferenceInsteadOfAList [
	"A string is not an array, although a Smalltalk String is a collection"

	<gtExample>
	| call |
	call := self
			executeTool: GtLMagritteToolForMethodsSource new
			withArguments: {'methodReferences' -> 'Collection class>>#withAll:'} asDictionary.
	self
		assertJSONSchemaValidationError: call result targetObject
		withPath: #('methodReferences')
		errorMessage: '@[methodReferences] array expected'.
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodsSourceExamples >> methodSourcesWithInvalidReferences [
	"All the invalid entries are reported at once, with their indexes"

	<gtExample>
	| call |
	call := self
			executeTool: GtLMagritteToolForMethodsSource new
			withArguments: {'methodReferences'
						-> {'Collection class>>#withAll:'.
								'Foo bar'.
								'Foo>>#at:put'}} asDictionary.
	self
		assertArgumentsError: call result targetObject
		errorMessage: '@[methodReferences/1] "Foo bar" is not a method reference: >> is missing. @[methodReferences/2] "Foo>>#at:put" is not a method reference: at:put is not a valid selector. Expected: '
				, self expectedMethodReferenceForm.
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodsSourceExamples >> methodSourcesWithNilReference [
	<gtExample>
	| call |
	call := self
			executeTool: GtLMagritteToolForMethodsSource new
			withArguments: {'methodReferences' -> {nil} asArray} asDictionary.
	self
		assertJSONSchemaValidationError: call result targetObject
		withPath: #('methodReferences' 0)
		errorMessage: '@[methodReferences/0] string expected'.
	^ call
]
