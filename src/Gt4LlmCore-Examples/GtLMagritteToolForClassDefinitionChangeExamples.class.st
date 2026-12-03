"
Examples for GtLMagritteToolForClassDefinitionChange.
"
Class {
	#name : #GtLMagritteToolForClassDefinitionChangeExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changeClassInstanceVariables [
	<gsCode: '	<gtExample>
	| className call |
	
	className := #GtLMagritteToolForClassSignatureChangeExamplesWithIvars.
	self removeClassNamedIfPresent: className.
	[
		| targetClass targetObject |
		targetClass := Object subclass: className
 instVarNames: #(''first'')
 classVars: #()
 classInstVars: #()
 poolDictionaries: #()
 category: ''Gt4LlmCoreNewPackage''
 inDictionary: System myUserProfile symbolList first
 options: #().
		call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {
				''classChangeRequest'' -> {
					''targetClassName'' -> className.
					''superclassName'' -> #Object.
					''instanceSlotNames'' -> #(''alpha'' ''beta'').
					''classVariableNames'' -> #().
					''packageName'' -> ''Gt4LlmCoreNewPackage''
				} asDictionary
			} asDictionary.
		targetObject := call result targetObject.
		targetClass := GsSession currentSession objectNamed: className.
		
		self assert: (targetObject isKindOf: GtLClassModificationResult).
		self assert: (targetClass instVarNames collect: #asString) equals: #(''alpha'' ''beta'').
		self assert: targetObject instanceSlotNames asArray equals: #(''alpha'' ''beta'')
	] ensure: [ self removeClassNamedIfPresent: className ].
		
	^ call'>
	<gtExample>
	| className call |
	className := #GtLMagritteToolForClassSignatureChangeExamplesWithIvars.
	self removeClassNamedIfPresent: className.
	[ | targetClass targetObject |
	targetClass := ((Object << className)
			slots: {'first'};
			classSlots: {};
			package: 'Gt4LlmCoreNewPackage') install.
	call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest'
						-> {'targetClassName' -> className.
								'superclassName' -> 'Object'.
								'instanceSlotNames' -> #('alpha' 'beta').
								'classVariableNames' -> #().
								'packageName' -> 'Gt4LlmCoreNewPackage'} asDictionary} asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLClassModificationResult).
	self
		assert: (targetClass instanceVariables collect: #name)
		equals: #(#alpha #beta).
	self assert: targetObject instanceSlotNames asArray equals: #(#alpha #beta) ]
		ensure: [ self removeClassNamedIfPresent: className ].

	^ call
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changeClassVariablesWithPartialArguments [
	<gsCode: '	<gtExample>
	| className call |
	
	className := #GtLMagritteToolForClassSignatureChangeExamplesPartialCvars.
	self removeClassNamedIfPresent: className.
	[
		| targetClass targetObject |
		targetClass := Object subclass: className
 instVarNames: #(''first'' ''second'')
 classVars: #(''OldShared'')
 classInstVars: #()
 poolDictionaries: #()
 category: ''Gt4LlmCoreNewPackage''
 inDictionary: System myUserProfile symbolList first
 options: #().
		call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {
				''classChangeRequest'' -> {
					''targetClassName'' -> className.
					''classVariableNames'' -> #(''NewShared'' ''AnotherShared'')
				} asDictionary
			} asDictionary.
		targetObject := call result targetObject.
		targetClass := GsSession currentSession objectNamed: className.
		
		self assert: (targetObject isKindOf: GtLClassModificationResult).
		self assert: (targetClass instVarNames collect: #asString) equals: #(''first'' ''second'').
		self assert: (targetClass classVarNames collect: #asString) asSet equals: #(''NewShared'' ''AnotherShared'') asSet.
		self assert: targetClass superclass equals: Object.
		self assert: targetClass category equals: ''Gt4LlmCoreNewPackage''.
		self assert: targetObject instanceSlotNames asArray equals: #(''first'' ''second'').
		self assert: targetObject classVariableNames asSet equals: #(''NewShared'' ''AnotherShared'') asSet.
		self assert: targetObject superclassName equals: ''Object''.
		self assert: targetObject packageName equals: ''Gt4LlmCoreNewPackage''
	] ensure: [ self removeClassNamedIfPresent: className ].
		
	^ call'>
	<gtExample>
	| className call |
	className := #GtLMagritteToolForClassSignatureChangeExamplesPartialCvars.
	self removeClassNamedIfPresent: className.
	[ | targetClass targetObject |
	targetClass := ((Object << className)
			slots: {#first.
					#second};
			sharedVariables: {#OldShared};
			package: 'Gt4LlmCoreNewPackage') install.
	call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest'
						-> {'targetClassName' -> className.
								'classVariableNames' -> #('NewShared' 'AnotherShared')} asDictionary}
					asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLClassModificationResult).
	self
		assert: (targetClass instanceVariables collect: #name)
		equals: #(#first #second).
	self
		assert: (targetClass classVariables collect: #name) asSet
		equals: #(#NewShared #AnotherShared) asSet.
	self assert: targetClass superclass equals: Object.
	self assert: targetClass package name equals: #Gt4LlmCoreNewPackage.
	self assert: targetObject instanceSlotNames asArray equals: #(#first #second).
	self
		assert: targetObject classVariableNames asSet
		equals: #(#NewShared #AnotherShared) asSet.
	self assert: targetObject superclassName equals: #Object.
	self assert: targetObject packageName equals: #Gt4LlmCoreNewPackage ]
		ensure: [ self removeClassNamedIfPresent: className ].

	^ call
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changeInstanceVariablesTrimsTheNames [
	"Like the other names, the variable names are trimmed"

	<gsCode: '	<gtExample>
	| className call |
	className := #GtLMagritteToolForClassSignatureChangeExamplesTrimmed.
	self removeClassNamedIfPresent: className.
	[ | targetClass |
		Object subclass: className
			instVarNames: #()
			classVars: #()
			classInstVars: #()
			poolDictionaries: #()
			category: ''Gt4LlmCoreNewPackage''
			inDictionary: System myUserProfile symbolList first
			options: #().
		call := self
				executeTool: GtLMagritteToolForClassDefinitionChange new
				withArguments: {''classChangeRequest''
							-> {''targetClassName'' -> className.
									''instanceSlotNames'' -> #('' alpha '' ''beta  '')} asDictionary} asDictionary.
		targetClass := GsSession currentSession objectNamed: className.
		self assert: (targetClass instVarNames collect: #asString) equals: #(''alpha'' ''beta'') ]
		ensure: [ self removeClassNamedIfPresent: className ].
	^ call'>
	<gtExample>
	| className call |
	className := #GtLMagritteToolForClassSignatureChangeExamplesTrimmed.
	self removeClassNamedIfPresent: className.
	[ | targetClass |
	targetClass := ((Object << className)
			slots: {};
			package: 'Gt4LlmCoreNewPackage') install.
	call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest'
						-> {'targetClassName' -> className.
								'instanceSlotNames' -> #(' alpha ' 'beta  ')} asDictionary} asDictionary.
	self
		assert: (targetClass instanceVariables collect: #name)
		equals: #(#alpha #beta) ]
		ensure: [ self removeClassNamedIfPresent: className ].
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changeInstanceVariablesWithPartialArguments [
	<gsCode: '	<gtExample>
	| className call |
	
	className := #GtLMagritteToolForClassSignatureChangeExamplesPartial.
	self removeClassNamedIfPresent: className.
	[
		| targetClass targetObject |
		targetClass := Object subclass: className
 instVarNames: #(''first'' ''second'')
 classVars: #(''SharedValue'')
 classInstVars: #()
 poolDictionaries: #()
 category: ''Gt4LlmCoreNewPackage''
 inDictionary: System myUserProfile symbolList first
 options: #().
		call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {
				''classChangeRequest'' -> {
					''targetClassName'' -> className.
					''instanceSlotNames'' -> #(''alpha'' ''beta'')
				} asDictionary
			} asDictionary.
		targetObject := call result targetObject.
		targetClass := GsSession currentSession objectNamed: className.
		
		self assert: (targetObject isKindOf: GtLClassModificationResult).
		self assert: (targetClass instVarNames collect: #asString) equals: #(''alpha'' ''beta'').
		self assert: (targetClass classVarNames collect: #asString) equals: #(''SharedValue'').
		self assert: targetClass superclass equals: Object.
		self assert: targetClass category equals: ''Gt4LlmCoreNewPackage''.
		self assert: targetObject instanceSlotNames asArray equals: #(''alpha'' ''beta'').
		self assert: targetObject classVariableNames asArray equals: #(''SharedValue'').
		self assert: targetObject superclassName equals: ''Object''.
		self assert: targetObject packageName equals: ''Gt4LlmCoreNewPackage''
	] ensure: [ self removeClassNamedIfPresent: className ].
		
	^ call'>
	<gtExample>
	| className call |
	className := #GtLMagritteToolForClassSignatureChangeExamplesPartial.
	self removeClassNamedIfPresent: className.
	[ | targetClass targetObject |
	targetClass := ((Object << className)
			slots: {#first.
					#second};
			sharedVariables: {#SharedValue};
			package: 'Gt4LlmCoreNewPackage') install.
	call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest'
						-> {'targetClassName' -> className.
								'instanceSlotNames' -> #('alpha' 'beta')} asDictionary} asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLClassModificationResult).
	self
		assert: (targetClass instanceVariables collect: #name)
		equals: #(#alpha #beta).
	self
		assert: (targetClass classVariables collect: #name)
		equals: #(#SharedValue).
	self assert: targetClass superclass equals: Object.
	self assert: targetClass package name equals: #Gt4LlmCoreNewPackage.
	self assert: targetObject instanceSlotNames asArray equals: #(#alpha #beta).
	self assert: targetObject classVariableNames asArray equals: #(#SharedValue).
	self assert: targetObject superclassName equals: #Object.
	self assert: targetObject packageName equals: #Gt4LlmCoreNewPackage ]
		ensure: [ self removeClassNamedIfPresent: className ].

	^ call
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changePackageTagAndRemoveIt [
	"The answer has the package tag of the class, null without one. GemStone has no package tags, so its answer is always null"

	<gsCode: '	<gtExample>
	| className call |
	className := #GtLMagritteToolForClassSignatureChangeExamplesTag.
	self removeClassNamedIfPresent: className.
	[ Object subclass: className
			instVarNames: #()
			classVars: #()
			classInstVars: #()
			poolDictionaries: #()
			category: ''Gt4LlmCoreNewPackage''
			inDictionary: System myUserProfile symbolList first
			options: #().
		call := self
				executeTool: GtLMagritteToolForClassDefinitionChange new
				withArguments: {''classChangeRequest''
							-> {''targetClassName'' -> className.
									''packageTagName'' -> ''IgnoredByGemStone''} asDictionary} asDictionary.
		self assert: call result targetObject packageTagName isNil ]
		ensure: [ self removeClassNamedIfPresent: className ].
	^ call'>
	<gtExample>
	| className tagCall noTagCall |
	className := #GtLMagritteToolForClassSignatureChangeExamplesTag.
	self removeClassNamedIfPresent: className.
	[ | targetClass |
	targetClass := (Object << className)
			package: 'Gt4LlmCoreNewPackage';
			install.
	tagCall := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest'
						-> {'targetClassName' -> className.
								'packageTagName' -> 'Tag'} asDictionary} asDictionary.
	self assert: tagCall result targetObject packageTagName equals: #Tag.
	self assert: targetClass packageTag name equals: #Tag.
	noTagCall := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest'
						-> {'targetClassName' -> className.
								'packageTagName' -> ''} asDictionary} asDictionary.
	self assert: noTagCall result targetObject packageTagName isNil.
	self assert: targetClass packageTag isRoot ]
		ensure: [ self removeClassNamedIfPresent: className ].
	^ noTagCall
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changePackageWithPartialArguments [
	<gsCode: '	<gtExample>
	| className call |
	
	className := #GtLMagritteToolForClassSignatureChangeExamplesPartialPkg.
	self removeClassNamedIfPresent: className.
	[
		| targetClass targetObject |
		targetClass := Object subclass: className
 instVarNames: #(''first'' ''second'')
 classVars: #(''SharedValue'')
 classInstVars: #()
 poolDictionaries: #()
 category: ''Gt4LlmCoreNewPackage''
 inDictionary: System myUserProfile symbolList first
 options: #().
		call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {
				''classChangeRequest'' -> {
					''targetClassName'' -> className.
					''packageName'' -> ''Gt4LlmCoreNewPackage2''
				} asDictionary
			} asDictionary.
		targetObject := call result targetObject.
		targetClass := GsSession currentSession objectNamed: className.
		
		self assert: (targetObject isKindOf: GtLClassModificationResult).
		self assert: (targetClass instVarNames collect: #asString) equals: #(''first'' ''second'').
		self assert: (targetClass classVarNames collect: #asString) equals: #(''SharedValue'').
		self assert: targetClass superclass equals: Object.
		self assert: targetClass category equals: ''Gt4LlmCoreNewPackage2''.
		self assert: targetObject instanceSlotNames asArray equals: #(''first'' ''second'').
		self assert: targetObject classVariableNames asArray equals: #(''SharedValue'').
		self assert: targetObject superclassName equals: ''Object''.
		self assert: targetObject packageName equals: ''Gt4LlmCoreNewPackage2''
	] ensure: [ self removeClassNamedIfPresent: className ].
		
	^ call'>
	<gtExample>
	| className call |
	className := #GtLMagritteToolForClassSignatureChangeExamplesPartialPkg.
	self removeClassNamedIfPresent: className.
	[ | targetClass targetObject |
	targetClass := ((Object << className)
			slots: {#first.
					#second};
			sharedVariables: {#SharedValue};
			package: 'Gt4LlmCoreNewPackage') install.
	call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest'
						-> {'targetClassName' -> className.
								'packageName' -> 'Gt4LlmCoreNewPackage2'} asDictionary} asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLClassModificationResult).
	self
		assert: (targetClass instanceVariables collect: #name)
		equals: #(#first #second).
	self
		assert: (targetClass classVariables collect: #name)
		equals: #(#SharedValue).
	self assert: targetClass superclass equals: Object.
	self assert: targetClass package name equals: #Gt4LlmCoreNewPackage2.
	self assert: targetObject instanceSlotNames asArray equals: #(#first #second).
	self assert: targetObject classVariableNames asArray equals: #(#SharedValue).
	self assert: targetObject superclassName equals: #Object.
	self assert: targetObject packageName equals: #Gt4LlmCoreNewPackage2 ]
		ensure: [ self removeClassNamedIfPresent: className ].

	^ call
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changeSuperclassWithPartialArguments [
	<gsCode: '	<gtExample>
	| className call |
	
	className := #GtLMagritteToolForClassSignatureChangeExamplesPartialSuper.
	self removeClassNamedIfPresent: className.
	[
		| targetClass targetObject |
		targetClass := Object subclass: className
 instVarNames: #(''first'' ''second'')
 classVars: #(''SharedValue'')
 classInstVars: #()
 poolDictionaries: #()
 category: ''Gt4LlmCoreNewPackage''
 inDictionary: System myUserProfile symbolList first
 options: #().
		call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {
				''classChangeRequest'' -> {
					''targetClassName'' -> className.
					''superclassName'' -> ''Exception''
				} asDictionary
			} asDictionary.
		targetObject := call result targetObject.
		targetClass := GsSession currentSession objectNamed: className.
		
		self assert: (targetObject isKindOf: GtLClassModificationResult).
		self assert: (targetClass instVarNames collect: #asString) equals: #(''first'' ''second'').
		self assert: (targetClass classVarNames collect: #asString) equals: #(''SharedValue'').
		self assert: targetClass superclass equals: Exception.
		self assert: targetClass category equals: ''Gt4LlmCoreNewPackage''.
		self assert: targetObject instanceSlotNames asArray equals: #(''first'' ''second'').
		self assert: targetObject classVariableNames asArray equals: #(''SharedValue'').
		self assert: targetObject superclassName equals: ''Exception''.
		self assert: targetObject packageName equals: ''Gt4LlmCoreNewPackage''
	] ensure: [ self removeClassNamedIfPresent: className ].
		
	^ call'>
	<gtExample>
	| className call |
	
	className := #GtLMagritteToolForClassSignatureChangeExamplesPartialSuper.
	self removeClassNamedIfPresent: className.
	[
		| targetClass targetObject |
		targetClass := ((Object
			<< className)
			slots: { #first . #second };
			sharedVariables: { #SharedValue };
			package: 'Gt4LlmCoreNewPackage') install.
		call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {
				'classChangeRequest' -> {
					'targetClassName' -> className.
					'superclassName' -> 'Exception'
				} asDictionary
			} asDictionary.
		targetObject := call result targetObject.
		
		self assert: (targetObject isKindOf: GtLClassModificationResult).
		self assert: (targetClass instanceVariables collect: #name) equals: #(#first #second).
		self assert: (targetClass classVariables collect: #name) equals: #(#SharedValue).
		self assert: targetClass superclass equals: Exception.
		self assert: targetClass package name equals: #Gt4LlmCoreNewPackage.
		self assert: targetObject instanceSlotNames asArray equals: #(#first #second).
		self assert: targetObject classVariableNames asArray equals: #(#SharedValue).
		self assert: targetObject superclassName equals: #Exception.
		self assert: targetObject packageName equals: #Gt4LlmCoreNewPackage
	] ensure: [ self removeClassNamedIfPresent: className ].
		
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changeTraitCompositionRefusesCode [
	"The trait composition is read, not evaluated, and the class keeps its traits. GemStone has no traits, so it refuses any composition"

	<gsCode: '	<gtExample>
	| className globalName call |
	className := #GtLMagritteToolForClassSignatureChangeExamplesTraitCode.
	globalName := #GtLMagritteToolForClassSignatureChangeExamplesGlobal.
	self removeClassNamedIfPresent: className.
	[ Object subclass: className
			instVarNames: #()
			classVars: #()
			classInstVars: #()
			poolDictionaries: #()
			category: ''Gt4LlmCoreNewPackage''
			inDictionary: System myUserProfile symbolList first
			options: #().
		call := self
				executeTool: GtLMagritteToolForClassDefinitionChange new
				withArguments: {''classChangeRequest''
							-> {''targetClassName'' -> className.
									''traitCompositionString'' -> ''Smalltalk globals at: #GtLMagritteToolForClassSignatureChangeExamplesGlobal put: 1. {}''} asDictionary} asDictionary.
		self
			assert: call result targetObject errorMessage
			equals: ''GemStone does not support Trait composition''.
		self assert: (Smalltalk globals includesKey: globalName) not ]
		ensure: [ self removeClassNamedIfPresent: className.
			Smalltalk globals removeKey: globalName ifAbsent: [  ] ].
	^ call'>
	<gtExample>
	| className traitName globalName call |
	className := #GtLMagritteToolForClassSignatureChangeExamplesTraitCode.
	traitName := #TGtLMagritteToolForClassSignatureChangeExamplesTrait.
	globalName := #GtLMagritteToolForClassSignatureChangeExamplesGlobal.
	self removeClassNamedIfPresent: className.
	self removeClassNamedIfPresent: traitName.
	[ | trait targetClass |
	trait := (Trait << traitName)
			package: 'Gt4LlmCoreNewPackage';
			install.
	targetClass := (Object << className)
			traits: trait;
			package: 'Gt4LlmCoreNewPackage';
			install.
	call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest'
						-> {'targetClassName' -> className.
								'traitCompositionString'
									-> 'Smalltalk globals at: #GtLMagritteToolForClassSignatureChangeExamplesGlobal put: 1. {}'}
								asDictionary} asDictionary.
	self
		assert: (call result targetObject errorMessage
				beginsWith: 'traitCompositionString takes only trait names joined with +').
	self assert: (Smalltalk globals includesKey: globalName) not.
	self
		assert: targetClass traitComposition traitCompositionExpression
		equals: traitName ]
		ensure: [ self removeClassNamedIfPresent: className.
			self removeClassNamedIfPresent: traitName.
			Smalltalk globals removeKey: globalName ifAbsent: [  ] ].
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changeTraitCompositionToEmptyString [
	"An empty trait composition removes all the traits, like {}. GemStone has no traits, so it only accepts the empty composition"

	<gsCode: '	<gtExample>
	| className call |
	className := #GtLMagritteToolForClassSignatureChangeExamplesNoTraits.
	self removeClassNamedIfPresent: className.
	[ Object subclass: className
			instVarNames: #(''first'')
			classVars: #()
			classInstVars: #()
			poolDictionaries: #()
			category: ''Gt4LlmCoreNewPackage''
			inDictionary: System myUserProfile symbolList first
			options: #().
		call := self
				executeTool: GtLMagritteToolForClassDefinitionChange new
				withArguments: {''classChangeRequest''
							-> {''targetClassName'' -> className.
									''traitCompositionString'' -> ''''} asDictionary} asDictionary.
		self assert: (call result targetObject isKindOf: GtLClassModificationResult).
		self assert: ((GsSession currentSession objectNamed: className) instVarNames collect: #asString) equals: #(''first'') ]
		ensure: [ self removeClassNamedIfPresent: className ].
	^ call'>
	<gtExample>
	| className traitName call |
	className := #GtLMagritteToolForClassSignatureChangeExamplesNoTraits.
	traitName := #TGtLMagritteToolForClassSignatureChangeExamplesTrait.
	self removeClassNamedIfPresent: className.
	self removeClassNamedIfPresent: traitName.
	[ | trait targetClass |
	trait := (Trait << traitName)
			package: 'Gt4LlmCoreNewPackage';
			install.
	targetClass := ((Object << className)
			traits: trait;
			slots: {#first};
			package: 'Gt4LlmCoreNewPackage') install.
	call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest'
						-> {'targetClassName' -> className.
								'traitCompositionString' -> ''} asDictionary} asDictionary.
	self assert: targetClass traitComposition isEmpty.
	self assert: call result targetObject traitCompositionString equals: '{}'.
	self assert: (targetClass instanceVariables collect: #name) equals: #(#first) ]
		ensure: [ self removeClassNamedIfPresent: className.
			self removeClassNamedIfPresent: traitName ].
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changeTraitCompositionToOneTrait [
	"A single trait name gives the class that trait. GemStone has no traits, so it refuses any composition"

	<gsCode: '	<gtExample>
	| className call |
	className := #GtLMagritteToolForClassSignatureChangeExamplesOneTrait.
	self removeClassNamedIfPresent: className.
	[ Object subclass: className
			instVarNames: #()
			classVars: #()
			classInstVars: #()
			poolDictionaries: #()
			category: ''Gt4LlmCoreNewPackage''
			inDictionary: System myUserProfile symbolList first
			options: #().
		call := self
				executeTool: GtLMagritteToolForClassDefinitionChange new
				withArguments: {''classChangeRequest''
							-> {''targetClassName'' -> className.
									''traitCompositionString'' -> ''TGtLMagritteToolForClassSignatureChangeExamplesTrait''} asDictionary} asDictionary.
		self
			assert: call result targetObject errorMessage
			equals: ''GemStone does not support Trait composition'' ]
		ensure: [ self removeClassNamedIfPresent: className ].
	^ call'>
	<gtExample>
	| className traitName call |
	className := #GtLMagritteToolForClassSignatureChangeExamplesOneTrait.
	traitName := #TGtLMagritteToolForClassSignatureChangeExamplesTrait.
	self removeClassNamedIfPresent: className.
	self removeClassNamedIfPresent: traitName.
	[ | trait targetClass |
	trait := (Trait << traitName)
			package: 'Gt4LlmCoreNewPackage';
			install.
	trait compile: 'traitAnswer ^ 42' classified: 'examples'.
	targetClass := (Object << className)
			slots: {#first};
			package: 'Gt4LlmCoreNewPackage';
			install.
	call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest'
						-> {'targetClassName' -> className.
								'traitCompositionString' -> traitName asString} asDictionary}
					asDictionary.
	self
		assert: call result targetObject traitCompositionString
		equals: traitName asString.
	self
		assert: targetClass traitComposition traitCompositionExpression
		equals: traitName asString.
	self assert: (targetClass new perform: #traitAnswer) equals: 42.
	self assert: (targetClass instanceVariables collect: #name) equals: #(#first) ]
		ensure: [ self removeClassNamedIfPresent: className.
			self removeClassNamedIfPresent: traitName ].
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changeTraitWithSuperclassOrClassVariables [
	"A trait has no superclass and no class variables. GemStone has no traits, so it refuses a trait as target"

	<gsCode: '	<gtExample>
	| call |
	call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {''classChangeRequest'' -> {''targetClassName'' -> ''Trait''} asDictionary} asDictionary.
	self
		assert: call result targetObject errorMessage
		equals: ''GemStone does not support Trait modification''.
	^ call'>
	<gtExample>
	| traitName superclassCall classVariablesCall |
	traitName := #TGtLMagritteToolForClassSignatureChangeExamplesTrait.
	self removeClassNamedIfPresent: traitName.
	[ | trait |
	trait := (Trait << traitName)
			package: 'Gt4LlmCoreNewPackage';
			install.
	superclassCall := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest'
						-> {'targetClassName' -> traitName.
								'superclassName' -> 'Object'} asDictionary} asDictionary.
	classVariablesCall := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest'
						-> {'targetClassName' -> traitName.
								'classVariableNames' -> #('Cache')} asDictionary} asDictionary.
	self
		assert: superclassCall result targetObject errorMessage
		equals: traitName , ' is a trait: it has no superclass'.
	self
		assert: classVariablesCall result targetObject errorMessage
		equals: traitName , ' is a trait: it has no class variables'.
	self assert: trait classVariables isEmpty ]
		ensure: [ self removeClassNamedIfPresent: traitName ].
	^ classVariablesCall
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changeUnknownClass [
	<gsCode: '	<gtExample>
	| call className |
	
	className := #GtLMagritteToolForClassSignatureChangeExamplesMissing.
	self removeClassNamedIfPresent: className.
	call := self
		executeTool: GtLMagritteToolForClassDefinitionChange new
		withArguments: {
			''classChangeRequest'' -> {
				''targetClassName'' -> className.
				''superclassName'' -> #Object.
				''instanceSlotNames'' -> #().
				''classVariableNames'' -> #().
				''packageName'' -> ''Gt4LlmCoreNewPackage''
			} asDictionary
		} asDictionary.
	
	self
		assertMissingObject: call result targetObject
		withObjectName: className asString
		errorMessage: className asString, '' is not found''.
		
	^ call'>
	<gtExample>
	| call className |
	className := #GtLMagritteToolForClassSignatureChangeExamplesMissing.
	self removeClassNamedIfPresent: className.
	call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest'
						-> {'targetClassName' -> className.
								'superclassName' -> 'Object'.
								'instanceSlotNames' -> #().
								'classVariableNames' -> #().
								'packageName' -> 'Gt4LlmCoreNewPackage'} asDictionary} asDictionary.

	self
		assertMissingObject: call result targetObject
		withObjectName: className asString
		errorMessage: className asString , ' is not found'.

	^ call
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changeVariablesToEmptyLists [
	"A given empty list removes all the variables of its kind"

	<gsCode: '	<gtExample>
	| className call |
	className := #GtLMagritteToolForClassSignatureChangeExamplesEmptied.
	self removeClassNamedIfPresent: className.
	[ | targetClass targetObject |
		Object subclass: className
			instVarNames: #(''first'' ''second'')
			classVars: #(''SharedValue'')
			classInstVars: #(''classSide'')
			poolDictionaries: #()
			category: ''Gt4LlmCoreNewPackage''
			inDictionary: System myUserProfile symbolList first
			options: #().
		call := self
				executeTool: GtLMagritteToolForClassDefinitionChange new
				withArguments: {''classChangeRequest''
							-> {''targetClassName'' -> className.
									''instanceSlotNames'' -> #().
									''classSlotNames'' -> #().
									''classVariableNames'' -> #()} asDictionary} asDictionary.
		targetObject := call result targetObject.
		targetClass := GsSession currentSession objectNamed: className.
		self assert: targetClass instVarNames isEmpty.
		self assert: targetClass class instVarNames isEmpty.
		self assert: targetClass classVarNames isEmpty.
		self assert: targetObject instanceSlotNames isEmpty.
		self assert: targetObject classSlotNames isEmpty.
		self assert: targetObject classVariableNames isEmpty ]
		ensure: [ self removeClassNamedIfPresent: className ].
	^ call'>
	<gtExample>
	| className call |
	className := #GtLMagritteToolForClassSignatureChangeExamplesEmptied.
	self removeClassNamedIfPresent: className.
	[ | targetClass targetObject |
	targetClass := ((Object << className)
			slots: {#first.
					#second};
			classSlots: {#classSide};
			sharedVariables: {#SharedValue};
			package: 'Gt4LlmCoreNewPackage') install.
	call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest'
						-> {'targetClassName' -> className.
								'instanceSlotNames' -> #().
								'classSlotNames' -> #().
								'classVariableNames' -> #()} asDictionary} asDictionary.
	targetObject := call result targetObject.
	self assert: targetClass instanceVariables isEmpty.
	self assert: targetClass class instanceVariables isEmpty.
	self assert: targetClass classVariables isEmpty.
	self assert: targetObject instanceSlotNames isEmpty.
	self assert: targetObject classSlotNames isEmpty.
	self assert: targetObject classVariableNames isEmpty ]
		ensure: [ self removeClassNamedIfPresent: className ].
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changeWithATraitAsSuperclass [
	"The superclass must be a class: not a trait, Trait or another global"

	<gsCode: '	<gtExample>
	| className call |
	className := #GtLMagritteToolForClassSignatureChangeExamplesTraitSuper.
	self removeClassNamedIfPresent: className.
	[ Object subclass: className
			instVarNames: #()
			classVars: #()
			classInstVars: #()
			poolDictionaries: #()
			category: ''Gt4LlmCoreNewPackage''
			inDictionary: System myUserProfile symbolList first
			options: #().
		call := self
				executeTool: GtLMagritteToolForClassDefinitionChange new
				withArguments: {''classChangeRequest''
							-> {''targetClassName'' -> className.
									''superclassName'' -> ''AllUsers''} asDictionary} asDictionary.
		self
			assert: call result targetObject errorMessage
			equals: ''Superclass must be a class; Traits are not supported in GemStone'' ]
		ensure: [ self removeClassNamedIfPresent: className ].
	^ call'>
	<gtExample>
	| className traitName errors |
	className := #GtLMagritteToolForClassSignatureChangeExamplesTraitSuper.
	traitName := #TGtLMagritteToolForClassSignatureChangeExamplesTrait.
	self removeClassNamedIfPresent: className.
	self removeClassNamedIfPresent: traitName.
	[ | targetClass |
	(Trait << traitName)
		package: 'Gt4LlmCoreNewPackage';
		install.
	targetClass := ((Object << className)
			slots: {};
			package: 'Gt4LlmCoreNewPackage') install.
	errors := {traitName.
			#Trait.
			#Transcript}
			collect: [ :aSuperclassName | 
				(self
					executeTool: GtLMagritteToolForClassDefinitionChange new
					withArguments: {'classChangeRequest'
								-> {'targetClassName' -> className.
										'superclassName' -> aSuperclassName} asDictionary} asDictionary)
					result targetObject ].
	self
		assert: (errors collect: [ :each | each errorMessage ])
		equals: {traitName asString , ' is not a class'.
				'A class cannot have Trait as superclass'.
				'Transcript is not a class'}.
	self assert: targetClass superclass equals: Object ]
		ensure: [ self removeClassNamedIfPresent: className.
			self removeClassNamedIfPresent: traitName ].
	^ errors
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changeWithEmptyNames [
	"An empty targetClassName or superclassName is refused, as an empty packageName is"

	<gsCode: '	<gtExample>
	| className emptyTargetCall emptySuperclassCall |
	className := #GtLMagritteToolForClassSignatureChangeExamplesEmptyNames.
	self removeClassNamedIfPresent: className.
	[ Object subclass: className
			instVarNames: #()
			classVars: #()
			classInstVars: #()
			poolDictionaries: #()
			category: ''Gt4LlmCoreNewPackage''
			inDictionary: System myUserProfile symbolList first
			options: #().
		emptyTargetCall := self
				executeTool: GtLMagritteToolForClassDefinitionChange new
				withArguments: {''classChangeRequest'' -> {''targetClassName'' -> '' ''} asDictionary} asDictionary.
		emptySuperclassCall := self
				executeTool: GtLMagritteToolForClassDefinitionChange new
				withArguments: {''classChangeRequest''
							-> {''targetClassName'' -> className.
									''superclassName'' -> ''''} asDictionary} asDictionary.
		self
			assert: emptyTargetCall result targetObject errorMessage
			equals: ''targetClassName is empty''.
		self
			assert: emptySuperclassCall result targetObject errorMessage
			equals: ''superclassName is empty'' ]
		ensure: [ self removeClassNamedIfPresent: className ].
	^ emptySuperclassCall'>
	<gtExample>
	| className emptyTargetCall emptySuperclassCall |
	className := #GtLMagritteToolForClassSignatureChangeExamplesEmptyNames.
	self removeClassNamedIfPresent: className.
	[ (Object << className)
		package: 'Gt4LlmCoreNewPackage';
		install.
	emptyTargetCall := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest' -> {'targetClassName' -> ' '} asDictionary} asDictionary.
	emptySuperclassCall := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest'
						-> {'targetClassName' -> className.
								'superclassName' -> ''} asDictionary} asDictionary.
	self
		assert: emptyTargetCall result targetObject errorMessage
		equals: 'targetClassName is empty'.
	self
		assert: emptySuperclassCall result targetObject errorMessage
		equals: 'superclassName is empty' ]
		ensure: [ self removeClassNamedIfPresent: className ].
	^ emptySuperclassCall
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changeWithEmptyPackageName [
	"A class is always in a package: an empty packageName is refused"

	<gsCode: '	<gtExample>
	| className call |
	className := #GtLMagritteToolForClassSignatureChangeExamplesNoPackage.
	self removeClassNamedIfPresent: className.
	[ Object subclass: className
			instVarNames: #()
			classVars: #()
			classInstVars: #()
			poolDictionaries: #()
			category: ''Gt4LlmCoreNewPackage''
			inDictionary: System myUserProfile symbolList first
			options: #().
		call := self
				executeTool: GtLMagritteToolForClassDefinitionChange new
				withArguments: {''classChangeRequest''
							-> {''targetClassName'' -> className.
									''packageName'' -> ''  ''} asDictionary} asDictionary.
		self assert: call result targetObject errorMessage equals: ''packageName is empty''.
		self
			assert: (GsSession currentSession objectNamed: className) category
			equals: ''Gt4LlmCoreNewPackage'' ]
		ensure: [ self removeClassNamedIfPresent: className ].
	^ call'>
	<gtExample>
	| className call |
	className := #GtLMagritteToolForClassSignatureChangeExamplesNoPackage.
	self removeClassNamedIfPresent: className.
	[ | targetClass |
	targetClass := (Object << className)
			package: 'Gt4LlmCoreNewPackage';
			install.
	call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest'
						-> {'targetClassName' -> className.
								'packageName' -> '  '} asDictionary} asDictionary.
	self
		assert: call result targetObject errorMessage
		equals: 'packageName is empty'.
	self assert: targetClass package name equals: #Gt4LlmCoreNewPackage ]
		ensure: [ self removeClassNamedIfPresent: className ].
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changeWithInvalidVariableNames [
	"An empty or repeated name is refused before the class changes"

	<gsCode: '	<gtExample>
	| className emptyNameCall repeatedNameCall targetClass |
	className := #GtLMagritteToolForClassSignatureChangeExamplesNames.
	self removeClassNamedIfPresent: className.
	[ Object subclass: className
			instVarNames: #(''first'')
			classVars: #()
			classInstVars: #()
			poolDictionaries: #()
			category: ''Gt4LlmCoreNewPackage''
			inDictionary: System myUserProfile symbolList first
			options: #().
		emptyNameCall := self
				executeTool: GtLMagritteToolForClassDefinitionChange new
				withArguments: {''classChangeRequest''
							-> {''targetClassName'' -> className.
									''instanceSlotNames'' -> #(''first'' '''')} asDictionary} asDictionary.
		repeatedNameCall := self
				executeTool: GtLMagritteToolForClassDefinitionChange new
				withArguments: {''classChangeRequest''
							-> {''targetClassName'' -> className.
									''classVariableNames'' -> #(''Cache'' ''Cache'')} asDictionary} asDictionary.
		self
			assert: emptyNameCall result targetObject errorMessage
			equals: ''instanceSlotNames has an empty name''.
		self
			assert: repeatedNameCall result targetObject errorMessage
			equals: ''Cache is given more than once in classVariableNames''.
		targetClass := GsSession currentSession objectNamed: className.
		self assert: (targetClass instVarNames collect: #asString) equals: #(''first'').
		self assert: targetClass classVarNames isEmpty ]
		ensure: [ self removeClassNamedIfPresent: className ].
	^ repeatedNameCall'>
	<gtExample>
	| className emptyNameCall repeatedNameCall |
	className := #GtLMagritteToolForClassSignatureChangeExamplesNames.
	self removeClassNamedIfPresent: className.
	[ | targetClass |
	targetClass := ((Object << className)
			slots: {#first};
			package: 'Gt4LlmCoreNewPackage') install.
	emptyNameCall := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest'
						-> {'targetClassName' -> className.
								'instanceSlotNames' -> #('first' '')} asDictionary} asDictionary.
	repeatedNameCall := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest'
						-> {'targetClassName' -> className.
								'classVariableNames' -> #('Cache' 'Cache')} asDictionary} asDictionary.
	self
		assert: emptyNameCall result targetObject errorMessage
		equals: 'instanceSlotNames has an empty name'.
	self
		assert: repeatedNameCall result targetObject errorMessage
		equals: 'Cache is given more than once in classVariableNames'.
	self assert: (targetClass instanceVariables collect: #name) equals: #(#first).
	self assert: targetClass classVariables isEmpty ]
		ensure: [ self removeClassNamedIfPresent: className ].
	^ repeatedNameCall
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changeWithMissingClassChangeRequest [
	<gtExample>
	| call |
	
	call := self
		executeTool: GtLMagritteToolForClassDefinitionChange new
		withArguments: Dictionary new.
	
	self
		assertMissingRequiredProperties: call result targetObject
		withPropertyNames: #('classChangeRequest')
		path: #(nil)
		errorMessage: 'required properties missing [classChangeRequest]'.
		
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changeWithMissingTargetClassName [
	<gtExample>
	| call |
	call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest'
						-> {'superclassName' -> 'Object'.
								'packageName' -> 'SomePackage'} asDictionary} asDictionary.

	self
		assertMissingRequiredProperties: call result targetObject
		withPropertyNames: #('targetClassName')
		path: #('classChangeRequest')
		errorMessage: '@[classChangeRequest] required properties missing [targetClassName]'.

	^ call
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changeWithNilClassChangeRequest [
	<gtExample>
	| call |
	
	call := self
		executeTool: GtLMagritteToolForClassDefinitionChange new
		withArguments: {
			'classChangeRequest' -> nil
		} asDictionary.
	
	self
		assertJSONSchemaValidationError: call result targetObject
		withPath: #('classChangeRequest')
		errorMessage: '@[classChangeRequest] object expected'.
		
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changeWithNilTargetClassName [
	<gsCode: '	<gtExample>
	| call |
	
	call := self
		executeTool: GtLMagritteToolForClassDefinitionChange new
		withArguments: {
			''classChangeRequest'' -> {
				''targetClassName'' -> nil.
				''superclassName'' -> ''Object''.
				''packageName'' -> ''SomePackage''
			} asDictionary
		} asDictionary.
	
	self
		assertJSONSchemaValidationError: call result targetObject
		withPath: #(''classChangeRequest'' ''targetClassName'')
		errorMessage: ''@[classChangeRequest/targetClassName] string expected''.
		
	^ call'>
	<gtExample>
	| call |
	call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest'
						-> {'targetClassName' -> nil.
								'superclassName' -> 'Object'.
								'packageName' -> 'SomePackage'} asDictionary} asDictionary.

	self
		assertJSONSchemaValidationError: call result targetObject
		withPath: #('classChangeRequest' 'targetClassName')
		errorMessage: '@[classChangeRequest/targetClassName] string expected'.

	^ call
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changeWithOnlyTargetClassNameKeepsTheDefinition [
	"An omitted field keeps its current value"

	<gsCode: '	<gtExample>
	| className call |
	className := #GtLMagritteToolForClassSignatureChangeExamplesKept.
	self removeClassNamedIfPresent: className.
	[ | targetClass |
		Object subclass: className
			instVarNames: #(''first'' ''second'')
			classVars: #(''SharedValue'')
			classInstVars: #(''classSide'')
			poolDictionaries: #()
			category: ''Gt4LlmCoreNewPackage''
			inDictionary: System myUserProfile symbolList first
			options: #().
		call := self
				executeTool: GtLMagritteToolForClassDefinitionChange new
				withArguments: {''classChangeRequest'' -> {''targetClassName'' -> className} asDictionary} asDictionary.
		targetClass := GsSession currentSession objectNamed: className.
		self assert: (call result targetObject isKindOf: GtLClassModificationResult).
		self assert: (targetClass instVarNames collect: #asString) equals: #(''first'' ''second'').
		self assert: (targetClass class instVarNames collect: #asString) equals: #(''classSide'').
		self assert: (targetClass classVarNames collect: #asString) equals: #(''SharedValue'') ]
		ensure: [ self removeClassNamedIfPresent: className ].
	^ call'>
	<gtExample>
	| className call |
	className := #GtLMagritteToolForClassSignatureChangeExamplesKept.
	self removeClassNamedIfPresent: className.
	[ | targetClass |
	targetClass := ((Object << className)
			slots: {#first.
					#second};
			classSlots: {#classSide};
			sharedVariables: {#SharedValue};
			package: 'Gt4LlmCoreNewPackage') install.
	call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {'classChangeRequest' -> {'targetClassName' -> className} asDictionary}
					asDictionary.
	self assert: (call result targetObject isKindOf: GtLClassModificationResult).
	self
		assert: (targetClass instanceVariables collect: #name)
		equals: #(#first #second).
	self
		assert: (targetClass class instanceVariables collect: #name)
		equals: #(#classSide).
	self
		assert: (targetClass classVariables collect: #name)
		equals: #(#SharedValue) ]
		ensure: [ self removeClassNamedIfPresent: className ].
	^ call
]

{ #category : #examples }
GtLMagritteToolForClassDefinitionChangeExamples >> changeWithUnknownSuperclass [
	<gsCode: '	<gtExample>
	| className call |
	
	className := #GtLMagritteToolForClassSignatureChangeExamplesUnknownSuper.
	self removeClassNamedIfPresent: className.
	[
		| targetClass |
		targetClass := Object subclass: className
 instVarNames: #()
 classVars: #()
 classInstVars: #()
 poolDictionaries: #()
 category: ''Gt4LlmCoreNewPackage''
 inDictionary: System myUserProfile symbolList first
 options: #().
		call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {
				''classChangeRequest'' -> {
					''targetClassName'' -> className.
					''superclassName'' -> ''NonExistentSuperclass42''
				} asDictionary
			} asDictionary.
		
		self
			assertMissingObject: call result targetObject
			withObjectName: ''NonExistentSuperclass42''
			errorMessage: ''NonExistentSuperclass42 is not found''
	] ensure: [ self removeClassNamedIfPresent: className ].
		
	^ call'>
	<gtExample>
	| className call |
	
	className := #GtLMagritteToolForClassSignatureChangeExamplesUnknownSuper.
	self removeClassNamedIfPresent: className.
	[
		| targetClass |
		targetClass := ((Object
			<< className)
			slots: {};
			package: 'Gt4LlmCoreNewPackage') install.
		call := self
			executeTool: GtLMagritteToolForClassDefinitionChange new
			withArguments: {
				'classChangeRequest' -> {
					'targetClassName' -> className.
					'superclassName' -> 'NonExistentSuperclass42'
				} asDictionary
			} asDictionary.
		
		self
			assertMissingObject: call result targetObject
			withObjectName: 'NonExistentSuperclass42'
			errorMessage: 'NonExistentSuperclass42 is not found'
	] ensure: [ self removeClassNamedIfPresent: className ].
		
	^ call
]

{ #category : #private }
GtLMagritteToolForClassDefinitionChangeExamples >> removeClassNamedIfPresent: aSymbol [
	<gsCode: ' System myUserProfile symbolList do: [ :dictionary |
 (dictionary includesKey: aSymbol asSymbol) ifTrue: [ dictionary removeKey: aSymbol asSymbol ] ]'>
	Smalltalk globals
		at: aSymbol asSymbol
		ifPresent: [ :cls | cls removeFromSystem ]
]
