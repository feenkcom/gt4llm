"
I am a fixture of {{gtClass:GtLExampleReferenceExamples}}: I inherit #hookedExample, define the local example #localExample and the class-side example #classSideExample.
"
Class {
	#name : #GtLExampleReferenceFirstFixture,
	#superclass : #GtLExampleReferenceAbstractFixture,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #examples }
GtLExampleReferenceFirstFixture class >> classSideExample [
	<gtExample>
	^ 3
]

{ #category : #accessing }
GtLExampleReferenceFirstFixture >> hook [
	^ 1
]

{ #category : #examples }
GtLExampleReferenceFirstFixture >> localExample [
	<gtExample>
	^ 'local'
]
