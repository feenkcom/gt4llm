"
I am a fixture of {{gtClass:GtLExampleReferenceExamples}}: I override the inherited example #hookedExample without the gtExample pragma. GT still counts it as my example, defined by {{gtClass:GtLExampleReferenceAbstractFixture}}, and running it runs my override (as GtExamplesExamplesWithInheritance>>#inheritedExampleBInSubclassEOverridenByNonExampleMethod shows).
"
Class {
	#name : #GtLExampleReferenceOverridingFixture,
	#superclass : #GtLExampleReferenceAbstractFixture,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #examples }
GtLExampleReferenceOverridingFixture >> hookedExample [
	^ 'overridden without the pragma'
]
