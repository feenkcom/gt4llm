"
I exemplify {{gtClass:GtLPushDownMethodSpecification}}, which previewRefactoring does not offer: I build it, check its problems and preview it in a refactoring model, so that the image does not change.
"
Class {
	#name : #GtLPushDownMethodSpecificationExamples,
	#superclass : #Object,
	#traits : 'TGtExampleAssertable',
	#classTraits : 'TGtExampleAssertable classTrait',
	#category : #'Gt4LlmCore-Examples-Formats'
}

{ #category : #examples }
GtLPushDownMethodSpecificationExamples >> pushDownMethod [
	<gtExample>
	| aSpecification |
	aSpecification := GtLPushDownMethodSpecification new
			methodToPushDown: (GtLMethodReference
					fromString: 'GtLExampleReferenceAbstractFixture>>#notAnExample');
			yourself.
	self assert: aSpecification methodClassName equals: 'GtLExampleReferenceAbstractFixture'.
	self assert: aSpecification classSide not.
	self assert: aSpecification behaviorName equals: 'GtLExampleReferenceAbstractFixture'.
	self assert: aSpecification gtProblems isEmpty.
	self
		assert: aSpecification gtDisplayString
		equals: 'Push down method notAnExample from GtLExampleReferenceAbstractFixture'.
	self assert: GtLPushDownMethodSpecification isConcrete not.
	^ aSpecification
]

{ #category : #examples }
GtLPushDownMethodSpecificationExamples >> pushDownMethodPreview [
	"The method is removed from its class and each direct subclass gets a copy"

	<gtExample>
	| aNamespace aPreview aChangesByKind |
	aNamespace := self pushDownMethod namespaceWithAppliedRefactoring.
	aPreview := GtLRefactoringPreview namespace: aNamespace.
	aChangesByKind := aPreview changes groupedBy: [ :each | each kind ].
	self
		assert: ((aChangesByKind at: 'added method') collect: [ :each | each target ]) asSet
		equals: (GtLExampleReferenceAbstractFixture subclasses
				collect: [ :each | each name asString , '>>#notAnExample' ]) asSet.
	self
		assert: ((aChangesByKind at: 'removed method') collect: [ :each | each target ]) asArray
		equals: #('GtLExampleReferenceAbstractFixture>>#notAnExample').
	self assert: (GtLExampleReferenceAbstractFixture includesSelector: #notAnExample).
	^ aPreview
]

{ #category : #examples }
GtLPushDownMethodSpecificationExamples >> pushDownMethodProblems [
	"An inherited method is not defined in the class itself, and a class side is given in the method reference"

	<gtExample>
	| aProblems |
	aProblems := (GtLPushDownMethodSpecification new
			methodToPushDown: (GtLMethodReference
					fromString: 'GtLExampleReferenceFirstFixture>>#notAnExample');
			yourself) gtProblems.
	self assert: aProblems size equals: 1.
	self assert: aProblems first class equals: GtLTransformationPreconditionProblem.
	self
		assert: aProblems first description
		equals: 'GtLExampleReferenceFirstFixture>>#notAnExample is not defined in its own class: it is inherited. Its source is GtLExampleReferenceAbstractFixture>>#notAnExample'.
	aProblems := (GtLPushDownMethodSpecification new
			methodToPushDown: (GtLMethodReference new
					methodClassName: 'GtLExampleReferenceAbstractFixture class';
					methodName: 'notAnExample';
					yourself);
			yourself) gtProblems.
	self assert: aProblems size equals: 1.
	self assert: aProblems first class equals: GtLTransformationParameterProblem.
	self
		assert: aProblems first description
		equals: 'GtLExampleReferenceAbstractFixture class is the class side of GtLExampleReferenceAbstractFixture: name GtLExampleReferenceAbstractFixture and give the side in the method reference, such as Foo class>>#bar'.
	^ aProblems
]
