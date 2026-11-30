Class {
	#name : #GtLPushUpMethodSpecificationExamples,
	#superclass : #Object,
	#traits : 'TGtExampleAssertable',
	#classTraits : 'TGtExampleAssertable classTrait',
	#category : #'Gt4LlmCore-Examples-Formats'
}

{ #category : #private }
GtLPushUpMethodSpecificationExamples >> assertOnePreconditionProblemOf: aSpecification equals: aString [
	| aProblems |
	aProblems := aSpecification gtProblems.
	self assert: aProblems size equals: 1.
	self assert: aProblems first class equals: GtLTransformationPreconditionProblem.
	self assert: aProblems first description equals: aString
]

{ #category : #examples }
GtLPushUpMethodSpecificationExamples >> pushUpMethodOfTrait [
	<gtExample>
	| aSpecification |
	aSpecification := GtLPushUpMethodSpecification new
			methodToPushUp: (GtLMethodReference fromString: 'TGtLExampleTrait>>#traitMethod');
			targetClassName: 'Object'.
	self
		assertOnePreconditionProblemOf: aSpecification
		equals: 'TGtLExampleTrait>>#traitMethod is a method of the trait TGtLExampleTrait: only a method of a class can be pushed up'.
	^ aSpecification
]

{ #category : #examples }
GtLPushUpMethodSpecificationExamples >> pushUpToClassThatIsNotASuperclass [
	<gtExample>
	| aSpecification |
	aSpecification := GtLPushUpMethodSpecification new
			methodToPushUp: (GtLMethodReference fromString: 'DiffPatchVisitor>>#initialize');
			targetClassName: 'OrderedCollection'.
	self
		assertOnePreconditionProblemOf: aSpecification
		equals: 'targetClassName OrderedCollection is not a superclass of DiffPatchVisitor, the class of methodToPushUp'.
	^ aSpecification
]

{ #category : #examples }
GtLPushUpMethodSpecificationExamples >> pushUpToItsOwnClass [
	<gtExample>
	| aSpecification |
	aSpecification := GtLPushUpMethodSpecification new
			methodToPushUp: (GtLMethodReference fromString: 'DiffPatchVisitor>>#initialize');
			targetClassName: 'DiffPatchVisitor'.
	self
		assertOnePreconditionProblemOf: aSpecification
		equals: 'targetClassName DiffPatchVisitor is not a superclass of DiffPatchVisitor, the class of methodToPushUp'.
	^ aSpecification
]

{ #category : #'as yet unclassified' }
GtLPushUpMethodSpecificationExamples >> pushUpWithExistingSubclassAndSuperclass [
	<gtExample>
	| specification namespace |
	specification := GtLPushUpMethodSpecification new
			methodToPushUp: (GtLMethodReference fromString: 'DiffPatchVisitor>>#initialize');
			targetClassName: DiffVisitor name.
	namespace := specification namespaceWithAppliedRefactoring.
	self assert: namespace changes changesSize > 0.
	^ specification
]

{ #category : #'as yet unclassified' }
GtLPushUpMethodSpecificationExamples >> pushUpWithNonExistingSubclassAndSuperclass [
	<gtExample>
	| specification refactoring |
	specification := GtLPushUpMethodSpecification new
			methodToPushUp: (GtLMethodReference fromString: 'Asdf>>#initialize');
			targetClassName: #AsdfSuperclass.
	self should: [ specification namespaceWithAppliedRefactoring ] raise: Error.
	refactoring := specification asRefactoring.
	self assert: (refactoring isKindOf: GtPushUpMethodRefactoring).
	self assert: refactoring gtDescription equals: 'Push up method Asdf>>initialize'.
	^ specification
]
