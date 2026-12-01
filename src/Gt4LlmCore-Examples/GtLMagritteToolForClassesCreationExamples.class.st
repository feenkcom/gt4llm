"
Examples for GtLMagritteToolForClassesCreation.
"
Class {
	#name : #GtLMagritteToolForClassesCreationExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#instVars : [
		'environment'
	],
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #examples }
GtLMagritteToolForClassesCreationExamples >> createClassAlongsideTrait [
	<gtExample>
	| className traitName call result created |
	className := #GtLMagritteToolForClassesCreationExamplesMixedClass.
	traitName := #TGtLMagritteToolForClassesCreationExamplesMixedTrait.
	self removeClassNamedIfPresent: className.
	self removeClassNamedIfPresent: traitName.
	[ call := self
			executeTool: GtLMagritteToolForClassesCreation new
			withArguments: {'classes'
						-> {{'targetClassName' -> className.
									'superclassName' -> 'Object'.
									'packageName' -> 'Gt4LlmCoreNewPackage'.
									'packageTagName' -> 'IgnoredByGemStone'.
									'instanceSlotNames' -> #('value').
									'classVariableNames' -> #('SharedValue').
									'classSlotNames' -> #('classValue').
									'comment' -> 'A class created alongside a Trait request'} asDictionary}.
					'traits'
						-> {{'targetTraitName' -> traitName.
									'packageName' -> 'Gt4LlmCoreNewPackage'} asDictionary}} asDictionary.
	result := call result targetObject.
	self assert: result classes size equals: 2.
	self assert: result classes last isClassAdditionResult.
	self
		assert: (result classes last instanceSlotNames collect: [ :each | each asString ])
		equals: #('value').
	self
		assert: (result classes last classVariableNames collect: [ :each | each asString ])
		equals: #('SharedValue').
	self
		assert: (result classes last classSlotNames collect: [ :each | each asString ])
		equals: #('classValue').
	self
		assert: result classes last packageName asString
		equals: 'Gt4LlmCoreNewPackage'.
	self
		assert: result classes last comment
		equals: 'A class created alongside a Trait request'.
	created := Smalltalk globals at: className.
	self
		gtDo: [ self assert: (Smalltalk globals at: traitName) isTrait.
			self assert: result classes first isClassAdditionResult ]
		gemstoneDo: [ self assert: result classes first isGtLlmErrorDomainObject.
			self
				assert: result classes first errorMessage
				equals: 'GemStone does not support Trait creation'.
			self assert: (Smalltalk globals includesKey: traitName) not.
			self
				assert: ((ClassOrganizer gtDefault
						classNamesInClassCategoryNamed: created category
						dictionaryName: nil) includes: className asString) ] ]
		ensure: [ self removeClassNamedIfPresent: className.
			self removeClassNamedIfPresent: traitName ].
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassesCreationExamples >> createClassUsingTraitOfTheSameCall [
	"The traits are created first, so a class can use a trait of the same request. GemStone has no traits, so it refuses both"

	<gtExample>
	| className traitName call result |
	className := #GtLMagritteToolForClassesCreationExamplesTraitUser.
	traitName := #TGtLMagritteToolForClassesCreationExamplesUsedTrait.
	self removeClassNamedIfPresent: className.
	self removeClassNamedIfPresent: traitName.
	[ call := self
			executeTool: GtLMagritteToolForClassesCreation new
			withArguments: {'classes'
						-> {{'targetClassName' -> className.
									'superclassName' -> 'Object'.
									'packageName' -> 'Gt4LlmCoreNewPackage'.
									'traitCompositionString' -> traitName asString} asDictionary}.
					'traits'
						-> {{'targetTraitName' -> traitName.
									'packageName' -> 'Gt4LlmCoreNewPackage'.
									'packageTagName' -> 'Traits'} asDictionary}} asDictionary.
	result := call result targetObject classes.
	self assert: result size equals: 2.
	self
		gtDo: [ self assert: result first isTrait.
			self assert: result first packageTagName equals: #Traits.
			self assert: result last isTrait not.
			self assert: result last traitCompositionString equals: traitName asString.
			self
				assert: (Smalltalk globals at: className) traitComposition traitCompositionExpression
				equals: traitName asString ]
		gemstoneDo: [ self
				assert: (result allSatisfy: [ :each | each isGtLlmErrorDomainObject ]) ] ]
		ensure: [ self removeClassNamedIfPresent: className.
			self removeClassNamedIfPresent: traitName ].
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassesCreationExamples >> createClassWithCodeAsTraitComposition [
	"The trait composition is read, not evaluated. GemStone has no traits, so it refuses any composition"

	<gtExample>
	| className globalName call result |
	className := #GtLMagritteToolForClassesCreationExamplesTraitCode.
	globalName := #GtLMagritteToolForClassesCreationExamplesGlobal.
	self removeClassNamedIfPresent: className.
	[ call := self
			executeTool: GtLMagritteToolForClassesCreation new
			withArguments: {'classes'
						-> {{'targetClassName' -> className.
									'superclassName' -> 'Object'.
									'packageName' -> 'Gt4LlmCoreNewPackage'.
									'traitCompositionString'
										-> 'Smalltalk globals at: #GtLMagritteToolForClassesCreationExamplesGlobal put: 1. {}'}
									asDictionary}.
					'traits' -> {}} asDictionary.
	result := call result targetObject classes first.
	self assert: result isGtLlmErrorDomainObject.
	self
		gtDo: [ self
				assert: (result errorMessage
						beginsWith: 'traitCompositionString takes only trait names joined with +') ]
		gemstoneDo: [ self
				assert: result errorMessage
				equals: 'GemStone does not support Trait composition' ].
	self assert: (Smalltalk globals includesKey: className) not.
	self assert: (Smalltalk globals includesKey: globalName) not ]
		ensure: [ self removeClassNamedIfPresent: className.
			Smalltalk globals removeKey: globalName ifAbsent: [  ] ].
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassesCreationExamples >> createClassWithEmptyPackageName [
	<gtExample>
	| className call |
	className := #GtLMagritteToolForClassesCreationExamplesNoPackage.
	self removeClassNamedIfPresent: className.
	[ call := self
			executeTool: GtLMagritteToolForClassesCreation new
			withArguments: {'classes'
						-> {{'targetClassName' -> className.
									'superclassName' -> 'Object'.
									'packageName' -> ' '} asDictionary}.
					'traits' -> {}} asDictionary.
	self
		assert: call result targetObject classes first errorMessage
		equals: 'packageName is empty'.
	self assert: (Smalltalk globals includesKey: className) not ]
		ensure: [ self removeClassNamedIfPresent: className ].
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassesCreationExamples >> createClassWithInvalidVariableNames [
	"An empty name is refused, and the class is not created"

	<gtExample>
	| className call |
	className := #GtLMagritteToolForClassesCreationExamplesInvalidNames.
	self removeClassNamedIfPresent: className.
	[ call := self
			executeTool: GtLMagritteToolForClassesCreation new
			withArguments: {'classes'
						-> {{'targetClassName' -> className.
									'superclassName' -> 'Object'.
									'packageName' -> 'Gt4LlmCoreNewPackage'.
									'instanceSlotNames' -> #('first' '')} asDictionary}.
					'traits' -> {}} asDictionary.
	self
		assert: call result targetObject classes first errorMessage
		equals: 'instanceSlotNames has an empty name'.
	self assert: (Smalltalk globals includesKey: className) not ]
		ensure: [ self removeClassNamedIfPresent: className ].
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassesCreationExamples >> createClassWithMissingTargetClassName [
	<gtExample>
	| call |
	call := self
			executeTool: GtLMagritteToolForClassesCreation new
			withArguments: {'classes'
						-> {{'superclassName' -> 'Object'.
									'packageName' -> 'Gt4LlmCoreNewPackage'} asDictionary} asArray.
					'traits' -> {}} asDictionary.

	self
		assertMissingRequiredProperties: call result targetObject
		withPropertyNames: #('targetClassName')
		path: (self gtDo: [ #('classes' 0) ] gemstoneDo: [ #('classes' 0) ])
		errorMessage: '@[classes/0] required properties missing [targetClassName]'.

	^ call
]

{ #category : #examples }
GtLMagritteToolForClassesCreationExamples >> createClassWithTraitOrNonClassAsSuperclass [
	"A class entry takes a class as superclass: a trait, Trait or another global is refused, and nothing is created. Traits go under traits"

	<gtExample>
	| classNames call result |
	classNames := #(#GtLMagritteToolForClassesCreationExamplesOverTraitClass #GtLMagritteToolForClassesCreationExamplesOverTrait #GtLMagritteToolForClassesCreationExamplesOverGlobal).
	classNames do: [ :each | self removeClassNamedIfPresent: each ].
	[ call := self
			executeTool: GtLMagritteToolForClassesCreation new
			withArguments: {'classes'
						-> ({'Trait'.
								'TGtLExampleTrait'.
								'Transcript'}
								with: classNames
								collect: [ :aSuperclassName :aClassName | 
									{'targetClassName' -> aClassName.
										'superclassName' -> aSuperclassName.
										'packageName' -> 'Gt4LlmCoreNewPackage'} asDictionary ]).
					'traits' -> {}} asDictionary.
	result := call result targetObject classes.
	self assert: (result allSatisfy: [ :each | each isGtLlmErrorDomainObject ]).
	self
		gtDo: [ self
				assert: (result collect: [ :each | each errorMessage ])
				equals: #('A class cannot have Trait as superclass: give traits under traits' 'TGtLExampleTrait is not a class' 'Transcript is not a class') ]
		gemstoneDo: [  ].
	self
		assert: (classNames noneSatisfy: [ :each | Smalltalk globals includesKey: each ]) ]
		ensure: [ classNames do: [ :each | self removeClassNamedIfPresent: each ] ].
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassesCreationExamples >> createClassesThatAlreadyExist [
	<gtExample>
	| className call |
	className := self
			gtDo: [ environment := GtPharoDummyEnvironment withPackages: 1 classes: 1.
				environment anyDummyClass className ]
			gemstoneDo: [ #Object ].
	[ | targetObject |
	call := self
			executeTool: GtLMagritteToolForClassesCreation new
			withArguments: {'classes'
						-> {{'targetClassName' -> className.
									'superclassName' -> 'Object'.
									'packageName' -> 'Gt4LlmCoreNewPackage'} asDictionary} asArray.
					'traits' -> {}} asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLClassesCreationResult).
	self assert: targetObject classes first isGtLlmErrorDomainObject.
	self
		assertUnexpectedObject: targetObject classes first
		withObjectName: className asString
		errorMessage: className asString , ' already exists' ] ensure: [  ].

	^ call
]

{ #category : #examples }
GtLMagritteToolForClassesCreationExamples >> createClassesWithInstanceVariables [
	<gtExample>
	| classNames call |
	classNames := {#GtLMagritteToolForClassesCreationExamplesGenerated1.
			#GtLMagritteToolForClassesCreationExamplesGenerated2}.
	classNames do: [ :className | self removeClassNamedIfPresent: className ].
	[ | createdClasses targetObject |
	call := self
			executeTool: GtLMagritteToolForClassesCreation new
			withArguments: {'classes'
						-> {{'targetClassName' -> classNames first.
									'superclassName' -> 'Object'.
									'instanceSlotNames' -> #('firstSlot' 'secondSlot').
									'packageName' -> 'Gt4LlmCoreNewPackage'} asDictionary.
								{'targetClassName' -> classNames second.
									'superclassName' -> 'Object'.
									'instanceSlotNames' -> #('value').
									'packageName' -> 'Gt4LlmCoreNewPackage'} asDictionary} asArray.
					'traits' -> {}} asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLClassesCreationResult).
	self assert: targetObject classes size equals: 2.
	createdClasses := classNames
			collect: [ :each | Smalltalk globals at: each ifAbsent: [ nil ] ].
	self assert: (createdClasses allSatisfy: #notNil).
	self
		assert: (self
				gtDo: [ createdClasses first instanceVariables collect: [ :each | each name asString ] ]
				gemstoneDo: [ createdClasses first instVarNames collect: [ :each | each asString ] ])
		equals: #('firstSlot' 'secondSlot').
	self
		assert: (self
				gtDo: [ createdClasses second instanceVariables
						collect: [ :each | each name asString ] ]
				gemstoneDo: [ createdClasses second instVarNames
						collect: [ :each | each asString ] ])
		equals: #('value') ]
		ensure: [ classNames do: [ :each | self removeClassNamedIfPresent: each ] ].

	^ call
]

{ #category : #examples }
GtLMagritteToolForClassesCreationExamples >> createClassesWithMissingArguments [
	<gtExample>
	| call |
	
	call := self
		executeTool: GtLMagritteToolForClassesCreation new
		withArguments: Dictionary new.
	
	self
		assertMissingRequiredProperties: call result targetObject
		withPropertyNames: #('classes' 'traits')
		path: #(nil)
		errorMessage: 'required properties missing [classes, traits]'.
		
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassesCreationExamples >> createClassesWithNilClasses [
	<gtExample>
	| call |
	
	call := self
		executeTool: GtLMagritteToolForClassesCreation new
		withArguments: {
			'classes' -> nil.
			'traits' -> {}
		} asDictionary.
	
	self
		assertJSONSchemaValidationError: call result targetObject
		withPath: #('classes')
		errorMessage: '@[classes] array expected'.
		
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassesCreationExamples >> createClassesWithNilTraits [
	<gtExample>
	| call |
	
	call := self
		executeTool: GtLMagritteToolForClassesCreation new
		withArguments: {
			'classes' -> {}.
			'traits' -> nil
		} asDictionary.
	
	self
		assertJSONSchemaValidationError: call result targetObject
		withPath: #('traits')
		errorMessage: '@[traits] array expected'.
		
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassesCreationExamples >> createClassesWithUnknownSuperclass [
	<gtExample>
	| className call |
	className := #GtLMagritteToolForClassesCreationExamplesUnknownSuperclass.
	self removeClassNamedIfPresent: className.
	[ | targetObject |
	call := self
			executeTool: GtLMagritteToolForClassesCreation new
			withArguments: {'classes'
						-> {{'targetClassName' -> className.
									'superclassName' -> 'ClassThatDoesNotExistForClassesCreation'.
									'packageName' -> 'Gt4LlmCoreNewPackage'} asDictionary} asArray.
					'traits' -> {}} asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLClassesCreationResult).
	self assert: targetObject classes first isGtLlmErrorDomainObject.
	self
		assertMissingObject: targetObject classes first
		withObjectName: 'ClassThatDoesNotExistForClassesCreation'
		errorMessage: 'ClassThatDoesNotExistForClassesCreation is not found' ]
		ensure: [ self removeClassNamedIfPresent: className ].

	^ call
]

{ #category : #examples }
GtLMagritteToolForClassesCreationExamples >> createEmptyClassesAndTraits [
	<gtExample>
	| call targetObject |
	
	call := self
		executeTool: GtLMagritteToolForClassesCreation new
		withArguments: {
			'classes' -> {}.
			'traits' -> {}
		} asDictionary.
	targetObject := call result targetObject.
	
	self assert: (targetObject isKindOf: GtLClassesCreationResult).
	self assert: targetObject classes isEmpty.
		
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassesCreationExamples >> createTraitWithMissingTargetTraitName [
	<gtExample>
	| call |
	call := self
			executeTool: GtLMagritteToolForClassesCreation new
			withArguments: {'classes' -> {}.
					'traits'
						-> {{'instanceSlotNames' -> #('value').
									'packageName' -> 'Gt4LlmCoreNewPackage'} asDictionary} asArray}
					asDictionary.

	self
		assertMissingRequiredProperties: call result targetObject
		withPropertyNames: #('targetTraitName')
		path: (self gtDo: [ #('traits' 0) ] gemstoneDo: [ #('traits' 0) ])
		errorMessage: '@[traits/0] required properties missing [targetTraitName]'.

	^ call
]

{ #category : #examples }
GtLMagritteToolForClassesCreationExamples >> createTraitsWithInstanceVariables [
	<gtExample>
	| traitsNames call |
	traitsNames := {#TGtLMagritteToolForClassesCreationExamplesGeneratedTrait1.
			#TGtLMagritteToolForClassesCreationExamplesGeneratedTrait2}.
	traitsNames do: [ :traitName | self removeClassNamedIfPresent: traitName ].
	[ | createdTraits targetObject |
	call := self
			executeTool: GtLMagritteToolForClassesCreation new
			withArguments: {'classes' -> {}.
					'traits'
						-> {{'targetTraitName' -> traitsNames first.
									'instanceSlotNames' -> #('firstSlot' 'secondSlot').
									'packageName' -> 'Gt4LlmCoreNewPackage'.
									'packageTagName' -> 'TagOne'} asDictionary.
								{'targetTraitName' -> traitsNames second.
									'instanceSlotNames' -> #('value').
									'classSlotNames' -> #('classValue').
									'packageName' -> 'Gt4LlmCoreNewPackage'.
									'packageTagName' -> 'TagTwo'} asDictionary} asArray} asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLClassesCreationResult).
	self assert: targetObject classes size equals: 2.
	self
		gtDo: [ createdTraits := traitsNames
					collect: [ :each | Smalltalk globals at: each ifAbsent: [ nil ] ].
			self assert: (createdTraits allSatisfy: #notNil).
			self assert: (createdTraits allSatisfy: #isTrait).
			self
				assert: (createdTraits first instanceVariables collect: #name)
				equals: #(#firstSlot #secondSlot).
			self
				assert: (createdTraits second instanceVariables collect: #name)
				equals: #(#value).
			self
				assert: (createdTraits second classSide instanceVariables collect: #name as: Array)
				equals: #(#classValue).
			self assert: createdTraits first package name equals: #Gt4LlmCoreNewPackage.
			self assert: createdTraits second package name equals: #Gt4LlmCoreNewPackage.
			self assert: createdTraits second packageTag name equals: #TagTwo ]
		gemstoneDo: [ self
				assert: (targetObject classes
						allSatisfy: [ :each | 
							each isGtLlmErrorDomainObject
								and: [ each errorMessage = 'GemStone does not support Trait creation' ] ]).
			self
				assert: (traitsNames allSatisfy: [ :each | (Smalltalk globals includesKey: each) not ]) ] ]
		ensure: [ traitsNames do: [ :each | self removeClassNamedIfPresent: each ] ].

	^ call
]

{ #category : #private }
GtLMagritteToolForClassesCreationExamples >> removeClassNamedIfPresent: aSymbol [
	self
		gtDo: [ Smalltalk globals at: aSymbol asSymbol ifPresent: [ :cls | cls removeFromSystem ] ]
		gemstoneDo: [
			System myUserProfile symbolList do: [ :dictionary |
				dictionary removeKey: aSymbol asSymbol ifAbsent: [ ] ].
			SessionTemps current removeKey: #GtGs_ClassOrganizer_Cache ifAbsent: [ ] ]
]
