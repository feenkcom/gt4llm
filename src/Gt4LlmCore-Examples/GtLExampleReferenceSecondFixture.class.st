"
I am a fixture of {{gtClass:GtLExampleReferenceExamples}}: I inherit #hookedExample with another #hook than {{gtClass:GtLExampleReferenceFirstFixture}}.
"
Class {
	#name : #GtLExampleReferenceSecondFixture,
	#superclass : #GtLExampleReferenceAbstractFixture,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #accessing }
GtLExampleReferenceSecondFixture >> hook [
	^ 2
]
