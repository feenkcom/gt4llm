"
I am a fixture of {{gtClass:GtLExampleReferenceExamples}}: I use {{gtClass:TGtLExampleReferenceUsersTraitFixture}} and am abstract, so its examples do not run in me.
"
Class {
	#name : #GtLExampleReferenceUsersCAbstractFixture,
	#superclass : #Object,
	#traits : 'TGtLExampleReferenceUsersTraitFixture',
	#classTraits : 'TGtLExampleReferenceUsersTraitFixture classTrait',
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #testing }
GtLExampleReferenceUsersCAbstractFixture class >> isAbstract [
	^ true
]
