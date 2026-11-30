"
I am a fixture of {{gtClass:GtLExampleReferenceExamples}}: I use {{gtClass:TGtLExampleReferenceUsersTraitFixture}} and override its examples without the pragma.
"
Class {
	#name : #GtLExampleReferenceUsersBOverridingFixture,
	#superclass : #Object,
	#traits : 'TGtLExampleReferenceUsersTraitFixture',
	#classTraits : 'TGtLExampleReferenceUsersTraitFixture classTrait',
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #accessing }
GtLExampleReferenceUsersBOverridingFixture >> unrunExample [
	^ 45
]

{ #category : #accessing }
GtLExampleReferenceUsersBOverridingFixture >> usedExample [
	^ 44
]
