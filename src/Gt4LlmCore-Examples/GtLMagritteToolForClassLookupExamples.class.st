"
Examples for GtLMagritteToolForClassLookup.
"
Class {
	#name : #GtLMagritteToolForClassLookupExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #examples }
GtLMagritteToolForClassLookupExamples >> lookupClassEmptyClassName [
	<gtExample>
	| call |
	
	call := self
		executeTool: GtLMagritteToolForClassLookup new
		withArguments: {
			'className' -> ''
		} asDictionary.
	
	self
		assertMissingObject: call result targetObject
		withObjectName: ''
		errorMessage: ' is not found'.
		
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassLookupExamples >> lookupClassMissingArgument [
	<gtExample>
	| call |
	
	call := self
		executeTool: GtLMagritteToolForClassLookup new
		withArguments: Dictionary new.
	
	self
		assertMissingRequiredProperties: call result targetObject
		withPropertyNames: #('className')
		path: #(nil)
		errorMessage: 'required properties missing [className]'.
		
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassLookupExamples >> lookupClassNilClassName [
	<gtExample>
	| call |
	
	call := self
		executeTool: GtLMagritteToolForClassLookup new
		withArguments: {
			'className' -> nil
		} asDictionary.
	
	self
		assertJSONSchemaValidationError: call result targetObject
		withPath: #('className')
		errorMessage: '@[className] string expected'.
		
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassLookupExamples >> lookupClassSuccessful [
	"A class without traits: its own selectors, not the inherited ones"

	<gtExample>
	| call targetObject |
	call := self
			executeTool: GtLMagritteToolForClassLookup new
			withArguments: {'className' -> GtLMagritteToolForClassLookup name} asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLClassDescription).
	self
		assert: targetObject currentClassName
		equals: GtLMagritteToolForClassLookup name.
	self assert: targetObject packageName equals: #Gt4LlmCore.
	self assert: targetObject instanceSlotNames isEmpty.
	self assert: targetObject classSlotNames isEmpty.
	self assert: targetObject classVariableNames isEmpty.
	self assert: targetObject isTrait not.
	self assert: targetObject traitCompositionString equals: '{}'.
	self assert: (targetObject allInstanceMethodNames includes: #description).
	self assert: (targetObject allInstanceMethodNames includes: #printOn:) not.
	self assert: (targetObject allClassMethodNames isKindOf: Collection).

	^ call
]

{ #category : #examples }
GtLMagritteToolForClassLookupExamples >> lookupClassSuccessfulWithTrait [
	<gtExample>
	| call targetObject |
	call := self
			executeTool: GtLMagritteToolForClassLookup new
			withArguments: {'className' -> 'TGtLInvalidInputDataAssertions'} asDictionary.
	targetObject := call result targetObject.

	self
		gtDo: [  ]
		gemstoneDo: [  "Traits are flattened into their consumers and are not defined in GemStone."self
				assertMissingObject: targetObject
				withObjectName: 'TGtLInvalidInputDataAssertions'
				errorMessage: 'TGtLInvalidInputDataAssertions is not found'.
			^ call ].

	self assert: (targetObject isKindOf: GtLClassDescription).
	self
		assert: targetObject currentClassName
		equals: #TGtLInvalidInputDataAssertions.
	self assert: targetObject superclassName isNil.
	self assert: targetObject isTrait.
	self assert: targetObject traitCompositionString equals: '{}'.
	self assert: targetObject allInstanceMethodNames notEmpty.
	self assert: (targetObject allClassMethodNames includes: #traitComposition) not.

	^ call
]

{ #category : #examples }
GtLMagritteToolForClassLookupExamples >> lookupClassUnknown [
	<gtExample>
	| call |
	
	call := self
		executeTool: GtLMagritteToolForClassLookup new
		withArguments: {
			'className' -> 'NonExistingClassName42'
		} asDictionary.
	
	self
		assertMissingObject: call result targetObject
		withObjectName: 'NonExistingClassName42'
		errorMessage: 'NonExistingClassName42 is not found'.
		
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassLookupExamples >> lookupClassUsingTrait [
	"A class that uses a trait: its trait composition is listed and the methods of the trait are among its selectors, but inherited methods are not. The class side does not list the trait machinery that the class side of a class with traits gets"

	<gtExample>
	| call targetObject |
	call := self
			executeTool: GtLMagritteToolForClassLookup new
			withArguments: {'className' -> 'GtLPrimitiveDataBlockVisitor'} asDictionary.
	targetObject := call result targetObject.
	self gtDo: [  ] gemstoneDo: [ ^ call ].
	self assert: targetObject isTrait not.
	self
		assert: targetObject traitCompositionString
		equals: 'TGtLPrimitiveDataBlockVisitor'.
	self
		assert: (GtLPrimitiveDataBlockVisitor includesLocalSelector: #visitNode:) not.
	self assert: (targetObject allInstanceMethodNames includes: #visitNode:).
	self assert: (targetObject allInstanceMethodNames includes: #printOn:) not.
	self
		assert: (GtLPrimitiveDataBlockVisitor class includesSelector: #traitComposition).
	self assert: targetObject allClassMethodNames isEmpty.
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassLookupExamples >> lookupClassWithClassVariables [
	<gtExample>
	| call targetObject |
	call := self
			executeTool: GtLMagritteToolForClassLookup new
			withArguments: {'className' -> 'GtLMcpServer'} asDictionary.
	targetObject := call result targetObject.
	self assert: targetObject classVariableNames asArray equals: #(#Current).
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassLookupExamples >> lookupClassWithTraitSlots [
	"The slots are the ones that the class defines itself: a slot of its trait is not listed, as changeClassOrTraitSignature takes only the slots of the class"

	<gtExample>
	| call targetObject |
	call := self
			executeTool: GtLMagritteToolForClassLookup new
			withArguments: {'className' -> 'GtLTools'} asDictionary.
	targetObject := call result targetObject.
	self gtDo: [  ] gemstoneDo: [ ^ call ].
	self assert: targetObject traitCompositionString equals: 'TGtGroupWithItems'.
	self assert: (GtLTools slotNames includes: #items).
	self assert: targetObject instanceSlotNames isEmpty.
	^ call
]
