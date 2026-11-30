"
I am a fixture trait of {{gtClass:GtLExampleReferenceExamples}} for the class that the refusal of a trait example names: I define the examples #usedExample and #unrunExample. The classes that use me sort before the one that runs #usedExample: {{gtClass:GtLExampleReferenceUsersAExcludingFixture}} excludes both examples, {{gtClass:GtLExampleReferenceUsersBOverridingFixture}} overrides them without the pragma and {{gtClass:GtLExampleReferenceUsersCAbstractFixture}} is abstract. {{gtClass:GtLExampleReferenceUsersZFixture}} runs #usedExample, which it gets through {{gtClass:TGtLExampleReferenceUsersComposedTraitFixture}}; no class runs #unrunExample.
"
Trait {
	#name : #TGtLExampleReferenceUsersTraitFixture,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #examples }
TGtLExampleReferenceUsersTraitFixture >> unrunExample [
	<gtExample>
	^ 43
]

{ #category : #examples }
TGtLExampleReferenceUsersTraitFixture >> usedExample [
	<gtExample>
	^ 42
]
