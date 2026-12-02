"
I hold examples whose definition has problems, as GT lists them in the Problems view of an example: an invalid pragma. They are marked noTest, as they are not successes; examples of the run tools run them directly.
"
Class {
	#name : #GtLExampleRunProblemDummyExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #examples }
GtLExampleRunProblemDummyExamples >> problemExample [
	<gtExample>
	<noTest>
	<after: nil>
	^ 42
]

{ #category : #examples }
GtLExampleRunProblemDummyExamples >> problemWithErrorExample [
	<gtExample>
	<noTest>
	<after: nil>
	self error: 'Intentional example error'
]
