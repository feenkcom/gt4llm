"
I show {{gtClass:GtLMethodReferenceParser}}: it creates a reference of the class it is given, and the words that may follow the class name come from that class.
"
Class {
	#name : #GtLMethodReferenceParserExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples-Domain Objects'
}

{ #category : #examples }
GtLMethodReferenceParserExamples >> classSideMethodReference [
	<gtExample>
	| aReference |
	aReference := (GtLMethodReferenceParser
			on: 'Collection class>>#withAll:'
			referenceClass: GtLMethodReference) parse.
	self assert: aReference class equals: GtLMethodReference.
	self assert: aReference methodClassName equals: 'Collection'.
	self assert: aReference methodName equals: 'withAll:'.
	self assert: aReference isClassSide.
	^ aReference
]

{ #category : #examples }
GtLMethodReferenceParserExamples >> exampleReference [
	<gtExample>
	| aReference |
	aReference := (GtLMethodReferenceParser
			on: ' GtLExampleReferenceFirstFixture >> localExample '
			referenceClass: GtLExampleReference) parse.
	self assert: aReference class equals: GtLExampleReference.
	self
		assert: aReference signatureString
		equals: 'GtLExampleReferenceFirstFixture>>#localExample'.
	self assert: aReference isClassSide not.
	^ aReference
]

{ #category : #examples }
GtLMethodReferenceParserExamples >> wordAfterTheClassNameIsRejected [
	"The reason lists the words that the reference class accepts"

	<gtExample>
	| anErrors |
	anErrors := {GtLMethodReference.
			GtLExampleReference}
			collect: [ :aReferenceClass | 
				[ (GtLMethodReferenceParser on: 'Foo meta>>#bar' referenceClass: aReferenceClass)
					parse.
				nil ] on: GtLStringEncodedValueParseError do: [ :anError | anError ] ].
	self
		assert: (anErrors collect: [ :each | each valueClass ])
		equals: {GtLMethodReference.
				GtLExampleReference}.
	self
		assert: (anErrors collect: [ :each | each input ])
		equals: #('Foo meta>>#bar' 'Foo meta>>#bar').
	self
		assert: (anErrors collect: [ :each | each reason ])
		equals: #('only class or classTrait may follow the class name in Foo meta' 'only class may follow the class name in Foo meta').
	^ anErrors
]
