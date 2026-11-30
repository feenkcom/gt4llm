"
I am an abstract fixture of {{gtClass:GtLExampleReferenceExamples}}: my example #hookedExample answers #hook, which my subclasses override, so the inherited example answers another value in each class that runs it. #notAnExample is a method without the gtExample pragma.
"
Class {
	#name : #GtLExampleReferenceAbstractFixture,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #examples }
GtLExampleReferenceAbstractFixture class >> inheritedClassSideExample [
	<gtExample>
	^ self name
]

{ #category : #testing }
GtLExampleReferenceAbstractFixture class >> isAbstract [
	^ self name = #GtLExampleReferenceAbstractFixture
]

{ #category : #accessing }
GtLExampleReferenceAbstractFixture >> hook [
	^ 0
]

{ #category : #examples }
GtLExampleReferenceAbstractFixture >> hookedExample [
	<gtExample>
	^ self hook
]

{ #category : #accessing }
GtLExampleReferenceAbstractFixture >> notAnExample [
	^ 42
]
