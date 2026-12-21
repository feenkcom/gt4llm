Class {
	#name : #GtLMethodChangeDescriptionElementExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples-Summarizers'
}

{ #category : #private }
GtLMethodChangeDescriptionElementExamples >> changeResultForClassSide: aBoolean [
	^ GtLMethodCompilationResult new
		newMethod: (GtLMethodWithSource new
				methodReference: (GtLMethodReference
						className: 'ExampleClass'
						selector: #exampleMethod
						classSide: aBoolean);
				yourself);
		yourself
]

{ #category : #examples }
GtLMethodChangeDescriptionElementExamples >> classSideDescription [
	<gtExample>
	| element |
	element := (self changeResultForClassSide: true) gtViewChangeDescriptionElement.
	self assert: element children first text asString equals: 'ExampleClass class'.
	self assert: element children second text asString equals: '>>'.
	self assert: element children third text asString equals: 'exampleMethod'.
	^ element
]

{ #category : #examples }
GtLMethodChangeDescriptionElementExamples >> instanceSideDescription [
	<gtExample>
	| element |
	element := (self changeResultForClassSide: false)
			gtViewChangeDescriptionElement.
	self assert: element children first text asString equals: 'ExampleClass'.
	self assert: element children third text asString equals: 'exampleMethod'.
	^ element
]

{ #category : #examples }
GtLMethodChangeDescriptionElementExamples >> switchFromClassToInstanceSide [
	<gtExample>
	| element |
	element := self classSideDescription.
	element updateForChangeObject: (self changeResultForClassSide: false).
	self assert: element children first text asString equals: 'ExampleClass'.
	^ element
]
