Class {
	#name : #GtLExplicitMethodReferenceExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples-Domain Objects'
}

{ #category : #examples }
GtLExplicitMethodReferenceExamples >> classSideReferenceAsMethodReference [
	"The three fields name the method that the method reference writes as one string"

	<gtExample>
	| anExplicitReference aMethodReference |
	anExplicitReference := GtLExplicitMethodReference new
			methodClassName: 'Collection';
			methodName: 'withAll:';
			classSide: true;
			yourself.
	self
		assert: (anExplicitReference magritteDescription children
				collect: [ :each | each accessor selector ]) asSet
		equals: #(#methodClassName #methodName #classSide) asSet.
	aMethodReference := anExplicitReference asMethodReference.
	self
		assert: aMethodReference
		equals: (GtLMethodReference fromString: 'Collection class>>#withAll:').
	self assert: aMethodReference compiledMethod equals: Collection class >> #withAll:.
	^ anExplicitReference
]
