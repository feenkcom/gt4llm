"
Examples for {{gtClass:GtLExampleCannotRunInTraitDomainObject}}: the class its errorMessage names, its definingMethodReference and its data view, with the fixture {{gtClass:TGtLExampleReferenceUsersTraitFixture}} and the classes that use it.
"
Class {
	#name : #GtLExampleCannotRunInTraitDomainObjectExamples,
	#superclass : #GtLErroneousConditionDomainObjectExamples,
	#category : #'Gt4LlmCore-Examples-Domain Objects'
}

{ #category : #private }
GtLExampleCannotRunInTraitDomainObjectExamples >> assertJsonOf: aDomainObject equals: aDictionary [
	| compositeView dataBlock |
	compositeView := aDomainObject llmDataViewsFor: GtLDataView new.
	self assert: compositeView dataViews size equals: 1.
	dataBlock := compositeView serializeToLlmPrimiteData.
	self assertDataBlockHasOnlyJsonData: dataBlock.
	self assert: dataBlock compositeJsonData equals: aDictionary
]

{ #category : #examples }
GtLExampleCannotRunInTraitDomainObjectExamples >> exampleOfTraitDomainObject [
	"The classes that exclude the example, override it without the pragma or are abstract are not named"

	<gtExample>
	<return: #GtLExampleCannotRunInTraitDomainObject>
	| domainObject |
	domainObject := GtLExampleCannotRunInTraitDomainObject
			example: (self exampleOfTraitNamed: 'TGtLExampleReferenceUsersTraitFixture>>#usedExample').
	self assert: domainObject trait equals: TGtLExampleReferenceUsersTraitFixture.
	self assert: (domainObject runsExampleIn: GtLExampleReferenceUsersAExcludingFixture) not.
	self assert: (domainObject runsExampleIn: GtLExampleReferenceUsersBOverridingFixture) not.
	self assert: GtLExampleReferenceUsersCAbstractFixture isAbstract.
	self assert: (domainObject runsExampleIn: GtLExampleReferenceUsersZFixture).
	self assert: domainObject classUsingTrait equals: GtLExampleReferenceUsersZFixture.
	self assert: domainObject definingMethodReference isNil.
	self
		assert: domainObject errorMessage
		equals: 'TGtLExampleReferenceUsersTraitFixture>>#usedExample is an example of a trait: it runs in a class that uses the trait, such as GtLExampleReferenceUsersZFixture>>#usedExample'.
	self
		assertJsonOf: domainObject
		equals: {'errorMessage' -> domainObject errorMessage.
				'exampleReference' -> 'TGtLExampleReferenceUsersTraitFixture>>#usedExample'} asDictionary.
	^ domainObject
]

{ #category : #examples }
GtLExampleCannotRunInTraitDomainObjectExamples >> exampleOfTraitDomainObjectFromAnotherTrait [
	"A trait that gets the example from another trait: definingMethodReference names the method of that trait"

	<gtExample>
	<return: #GtLExampleCannotRunInTraitDomainObject>
	| domainObject |
	domainObject := GtLExampleCannotRunInTraitDomainObject
			example: (self exampleOfTraitNamed: 'TGtLExampleReferenceUsersComposedTraitFixture>>#usedExample').
	self
		assert: domainObject definingMethodReference
		equals: (GtLMethodReference fromString: 'TGtLExampleReferenceUsersTraitFixture>>#usedExample').
	self assert: domainObject classUsingTrait equals: GtLExampleReferenceUsersZFixture.
	self
		assertJsonOf: domainObject
		equals: {'errorMessage'
					-> 'TGtLExampleReferenceUsersComposedTraitFixture>>#usedExample is an example of a trait: it runs in a class that uses the trait, such as GtLExampleReferenceUsersZFixture>>#usedExample'.
				'exampleReference' -> 'TGtLExampleReferenceUsersComposedTraitFixture>>#usedExample'.
				'definingMethodReference' -> 'TGtLExampleReferenceUsersTraitFixture>>#usedExample'}
				asDictionary.
	^ domainObject
]

{ #category : #examples }
GtLExampleCannotRunInTraitDomainObjectExamples >> exampleOfTraitDomainObjectOfClassSide [
	<gtExample>
	<return: #GtLExampleCannotRunInTraitDomainObject>
	| domainObject |
	domainObject := GtLExampleCannotRunInTraitDomainObject
			example: (self exampleOfTraitNamed: 'TGtLExampleReferenceTraitFixture class>>#traitClassSideExample').
	self assert: domainObject trait equals: TGtLExampleReferenceTraitFixture.
	self
		assert: domainObject errorMessage
		equals: 'TGtLExampleReferenceTraitFixture class>>#traitClassSideExample is an example of a trait: it runs in a class that uses the trait, such as GtLExampleReferenceTraitUserFixture class>>#traitClassSideExample'.
	^ domainObject
]

{ #category : #examples }
GtLExampleCannotRunInTraitDomainObjectExamples >> exampleOfTraitDomainObjectWithoutClassThatRunsIt [
	"Every class that uses the trait excludes the example, overrides it without the pragma or is abstract"

	<gtExample>
	<return: #GtLExampleCannotRunInTraitDomainObject>
	| domainObject |
	domainObject := GtLExampleCannotRunInTraitDomainObject
			example: (self exampleOfTraitNamed: 'TGtLExampleReferenceUsersTraitFixture>>#unrunExample').
	self assert: domainObject classUsingTrait isNil.
	self
		assertJsonOf: domainObject
		equals: {'errorMessage'
					-> 'TGtLExampleReferenceUsersTraitFixture>>#unrunExample is an example of a trait: it runs in a class that uses the trait, and no class that uses TGtLExampleReferenceUsersTraitFixture has this example'.
				'exampleReference' -> 'TGtLExampleReferenceUsersTraitFixture>>#unrunExample'} asDictionary.
	^ domainObject
]

{ #category : #accessing }
GtLExampleCannotRunInTraitDomainObjectExamples >> exampleOfTraitNamed: anExampleReferenceString [
	"The example of a trait, as GT collects it from the trait"

	| aReference |
	aReference := GtLExampleReference fromString: anExampleReferenceString.
	^ (GtExampleFactory new
		sourceClass: (Smalltalk globals at: aReference methodClassName asSymbol);
		gtExamplesAllContained)
		detect: [ :each | (GtLExampleReference fromExample: each) = aReference ]
]
