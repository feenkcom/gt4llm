"
Result of removing multiple methods, containing individual removal results.
"
Class {
	#name : #GtLMethodsRemovalResult,
	#superclass : #Object,
	#instVars : [
		'methods'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #views }
GtLMethodsRemovalResult >> gtMethodsFor: aView [
	<gtView>
	<gtLlmView>
	^ aView list
		title: 'Methods';
		priority: 1;
		items: [ self methods ];
		itemText: [ :each |
			each isGtLlmErrorDomainObject
				ifTrue: [ each printString ]
				ifFalse: [ each removedMethod methodReference signatureString , ' — ' , each status ] ]
]

{ #category : #views }
GtLMethodsRemovalResult >> gtMethodsListFor: aView [
	<gtView>
	<gtLlmView>
	methods ifNil: [ ^ aView empty ].

	^ aView columnedList
		title: 'Method list';
		priority: 2;
		items: [ self successfulMethodsRemovalResult ];
		column: 'Removed method'
			stencil: [ :each | self newRemovedMethodExpanderFor: each ]
]

{ #category : #testing }
GtLMethodsRemovalResult >> isGtLlmErrorDomainObject [
	"I am an error only when no method was removed: with some removed methods I am a result, and each failure is one of my method removal results"

	| results |
	results := self methodsRemovalResult ifNil: [ ^ false ].
	^ results notEmpty
		and: [ results allSatisfy: [ :each | each isGtLlmErrorDomainObject ] ]
]

{ #category : #'llm views' }
GtLMethodsRemovalResult >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	
	^ aDataView magritteObject: [ self ]
]

{ #category : #accessing }
GtLMethodsRemovalResult >> methods [
	^ methods
]

{ #category : #accessing }
GtLMethodsRemovalResult >> methods: aCollection [
	methods := aCollection
]

{ #category : #magritte }
GtLMethodsRemovalResult >> methodsDescription [
	<magritteDescription>
	^ MAToManyRelationDescription new
		accessor: #methods;
		classes: {
			GtLMethodRemovalResult.
			GtLMissingDomainObject.
			GtLMissingArgumentDomainObject.
			GtLExceptionDomainObject };
		beRequired
]

{ #category : #accessing }
GtLMethodsRemovalResult >> methodsRemovalResult [
	^ self methods
]

{ #category : #views }
GtLMethodsRemovalResult >> newRemovedMethodExpanderFor: aMethodRemovalResult [
	^ BrExpander new
		vFitContent;
		hMatchParent;
		margin: (BlInsets
				top: 5
				left: 0
				bottom: 5
				right: 5);
		collapse;
		aptitude: GtCoderExpanderAptitude new;
		header: [ BrEditorElement new
				constraintsDo: [ :c | 
					c horizontal matchParent.
					c vertical fitContent ];
				editor: (BrTextEditorModel new
						text: aMethodRemovalResult removedMethod methodReference signatureString asRopedText
								glamorousRegularFont) ];
		content: [ aMethodRemovalResult asDiffElement ]
]

{ #category : #printing }
GtLMethodsRemovalResult >> printOn: aStream [
	super printOn: aStream.
	aStream parenthesize: [
		aStream
			print: self methods size;
			nextPutAll: ' methods' ]
]

{ #category : #accessing }
GtLMethodsRemovalResult >> successfulMethodsRemovalResult [
	^ self methodsRemovalResult reject: [ :aMethodRemovalResult |
			aMethodRemovalResult isGtLlmErrorDomainObject ]
]
