Class {
	#name : #GtLMagritteToolForMethodSourceExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #examples }
GtLMagritteToolForMethodSourceExamples >> methodSourceForClassSideTraitMethod [
	<gtExample>
	| call targetObject |
	call := self
			executeTool: GtLMagritteToolForMethodSource new
			withArguments: {'methodReference'
						-> (TGtLExampleTrait name asString , ' class>>#classTraitMethod')} asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLMethodWithSource).
	self
		assert: targetObject methodReference methodClassName
		equals: TGtLExampleTrait name asString.
	self assert: targetObject methodReference isClassSide.
	self
		assert: targetObject sourceCode
		equals: (TGtLExampleTrait classSide >> #classTraitMethod) sourceCode.
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodSourceExamples >> methodSourceForExistingClassSideMethod [
	<gtExample>
	| call targetObject |
	call := self
		executeTool: GtLMagritteToolForMethodSource new
		withArguments: {
			'methodReference' -> 'Collection class>>#withAll:'
		} asDictionary.
	targetObject := call result targetObject.
	self assert: (targetObject isKindOf: GtLMethodWithSource).
	self
		assert: targetObject sourceCode
		equals: (Collection class>>#withAll:) sourceCode.
	self
		assert: targetObject methodReference methodClassName
		sameContentAs: #Collection.
	self
		assert: targetObject methodReference methodName
		equals: 'withAll:'.
	self
		assert: targetObject methodReference isClassSide
		equals: true.
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodSourceExamples >> methodSourceForExistingInstanceSideMethod [
	<gtExample>
	| call targetObject |
	call := self
		executeTool: GtLMagritteToolForMethodSource new
		withArguments: {
			'methodReference' -> 'GtLMagritteToolForMethodSourceExamples>>#methodSourceForExistingInstanceSideMethod'
		} asDictionary.
	targetObject := call result targetObject.
	self assert: (targetObject isKindOf: GtLMethodWithSource).
	self
		assert: targetObject sourceCode
		equals: (GtLMagritteToolForMethodSourceExamples>>#methodSourceForExistingInstanceSideMethod) sourceCode.
	self
		assert: targetObject methodReference methodClassName
		sameContentAs: #GtLMagritteToolForMethodSourceExamples.
	self
		assert: targetObject methodReference methodName
		equals: 'methodSourceForExistingInstanceSideMethod'.
	self
		assert: targetObject methodReference isClassSide
		equals: false.
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodSourceExamples >> methodSourceForInheritedClassSideMethod [
	<gtExample>
	| call targetObject expectedSignature definingReference |
	call := self
			executeTool: GtLMagritteToolForMethodSource new
			withArguments: {'methodReference'
						-> 'GtLMagritteToolForMethodSourceExamples class>>#new'} asDictionary.
	targetObject := call result targetObject.
	expectedSignature := 'GtLMagritteToolForMethodSourceExamples class>>#new'.
	definingReference := GtLMethodReference
			fromCompiledMethod: (GtLMagritteToolForMethodSourceExamples class lookupSelector: #new).

	self
		assertMissingObject: targetObject
		withObjectName: expectedSignature
		errorMessage: expectedSignature
				, ' is not defined in its own class: it is inherited. Its source is '
				, definingReference signatureString.
	self assert: (targetObject isKindOf: GtLMissingInheritedMethodDomainObject).
	self assert: targetObject definingMethodReference equals: definingReference.
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodSourceExamples >> methodSourceForInheritedInstanceSideMethod [
	<gtExample>
	| call targetObject expectedSignature definingReference |
	call := self
			executeTool: GtLMagritteToolForMethodSource new
			withArguments: {'methodReference'
						-> 'GtLMagritteToolForMethodSourceExamples>>#printString'} asDictionary.
	targetObject := call result targetObject.
	expectedSignature := 'GtLMagritteToolForMethodSourceExamples>>#printString'.
	definingReference := GtLMethodReference
			fromCompiledMethod: (GtLMagritteToolForMethodSourceExamples lookupSelector: #printString).

	self
		assertMissingObject: targetObject
		withObjectName: expectedSignature
		errorMessage: expectedSignature
				, ' is not defined in its own class: it is inherited. Its source is '
				, definingReference signatureString.
	self assert: (targetObject isKindOf: GtLMissingInheritedMethodDomainObject).
	self assert: targetObject definingMethodReference equals: definingReference.
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodSourceExamples >> methodSourceForInvalidReference [
	<gtExample>
	| call |
	call := self
			executeTool: GtLMagritteToolForMethodSource new
			withArguments: {'methodReference' -> 'Collection withAll:'} asDictionary.
	self
		assertArgumentsError: call result targetObject
		errorMessage: '@[methodReference] "Collection withAll:" is not a method reference: >> is missing. Expected: '
				, self expectedMethodReferenceForm.
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodSourceExamples >> methodSourceForMissingArguments [
	<gtExample>
	| call |
	call := self
		executeTool: GtLMagritteToolForMethodSource new
		withArguments: Dictionary new.
	self 
		assertMissingRequiredProperties: call result targetObject 
		withPropertyNames: #('methodReference') 
		path: #(nil) 
		errorMessage: 'required properties missing [methodReference]'.
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodSourceExamples >> methodSourceForTraitProvidedMethod [
	"The source of a method provided by a trait is not returned for the class that uses the trait"

	<gtExample>
	| call targetObject expectedSignature |
	call := self
			executeTool: GtLMagritteToolForMethodSource new
			withArguments: {'methodReference'
						-> (GtLExampleTraitUser name asString , '>>#traitMethod')} asDictionary.
	targetObject := call result targetObject.
	expectedSignature := GtLExampleTraitUser name asString , '>>#traitMethod'.

	self
		assertMissingObject: targetObject
		withObjectName: expectedSignature
		errorMessage: expectedSignature
				, ' is not defined in its own class: it is provided by a trait. Its source is '
				, TGtLExampleTrait name asString , '>>#traitMethod'.
	self assert: targetObject class equals: GtLMissingTraitMethodDomainObject.
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodSourceExamples >> methodSourceForUnknownClass [
	<gtExample>
	| call |
	call := self
		executeTool: GtLMagritteToolForMethodSource new
		withArguments: {
			'methodReference' -> 'ClassThatDoesNotExist class>>#unknownSelector42'
		} asDictionary.
	self 
		assertMissingObject: call result targetObject 
		withObjectName: 'ClassThatDoesNotExist' 
		errorMessage: 'ClassThatDoesNotExist is not found'.
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodSourceExamples >> methodSourceForUnknownClassSideMethod [
	<gtExample>
	| call expectedSignature |
	call := self
		executeTool: GtLMagritteToolForMethodSource new
		withArguments: {
			'methodReference' -> (GtLMagritteToolForMethodImplementors name , ' class>>#unknownSelector42')
		} asDictionary.
	expectedSignature := GtLMagritteToolForMethodImplementors name asString, ' class>>#unknownSelector42'.
	self 
		assertMissingObject: call result targetObject 
		withObjectName: expectedSignature 
		errorMessage: expectedSignature, ' is not found'.
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodSourceExamples >> methodSourceForUnknownInstanceSideMethod [
	<gtExample>
	| call expectedSignature |
	call := self
		executeTool: GtLMagritteToolForMethodSource new
		withArguments: {
			'methodReference' -> (GtLMagritteToolForMethodImplementors name , '>>#unknownSelector42')
		} asDictionary.
	expectedSignature := GtLMagritteToolForMethodImplementors name asString, '>>#unknownSelector42'.
	self 
		assertMissingObject: call result targetObject 
		withObjectName: expectedSignature 
		errorMessage: expectedSignature, ' is not found'.
	^ call
]

{ #category : #examples }
GtLMagritteToolForMethodSourceExamples >> methodSourceWithNilReference [
	<gtExample>
	| call |
	call := self
			executeTool: GtLMagritteToolForMethodSource new
			withArguments: {'methodReference' -> nil} asDictionary.
	self
		assertJSONSchemaValidationError: call result targetObject
		withPath: #('methodReference')
		errorMessage: '@[methodReference] string expected'.
	^ call
]
