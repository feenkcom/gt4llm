"
Holds method reference results for LLM tools.
"
Class {
	#name : #GtLMethodsSearchResult,
	#superclass : #Object,
	#instVars : [
		'foundMethods',
		'mayHaveMore'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #'instance creation' }
GtLMethodsSearchResult class >> fromReferences: aCollection [
	"A match can be a copy that a class gets from a trait; it is reported, once, as the method that defines it. A cached search can still hold a method of a removed class, which cannot be requested"

	| references |
	references := ((aCollection asArray
			reject: [ :each | each methodClass isObsolete ])
			collect: [ :each | GtLMethodReference fromDefinitionOf: each ])
			asOrderedCollection.
	references removeDuplicates.
	^ self new
		foundMethods: (references asArray first: (200 min: references size));
		mayHaveMore: references size > 200;
		yourself
]

{ #category : #accessing }
GtLMethodsSearchResult >> foundMethods [
	^ foundMethods ifNil: [ #() ]
]

{ #category : #accessing }
GtLMethodsSearchResult >> foundMethods: aCollection [
	foundMethods := aCollection
]

{ #category : #accessing }
GtLMethodsSearchResult >> foundMethodsDescription [
	<magritteDescription>

	^ GtLStringEncodedValuesDescription new
		label: 'Found methods';
		accessor: #foundMethods;
		valueClass: GtLMethodReference;
		beRequired
]

{ #category : #views }
GtLMethodsSearchResult >> gtFoundMethodsFor: aView [
	<gtView>
	<gtLlmView>
	^ aView columnedList
		title: 'Found methods';
		priority: 1;
		items: [ self foundMethods ];
		column: 'Class' text: [ :each | each methodClass name ] width: 200;
		column: 'Method' text: [ :each | each methodName ]
]

{ #category : #views }
GtLMethodsSearchResult >> gtMethodsFor: aView [
	<gtView>
	<gtLlmView>
	(self foundMethods anySatisfy: [:each | each isKindOf: GtLMissingDomainObject]) ifTrue: [ ^ aView empty ].
	^ aView forward
		title: 'Methods';
		priority: 1;
		object: [ GtSearchFixedMethodsFilter new methods: (self foundMethods 
			collect: [ :each | each compiledMethod ]) ];
		view: #gtItemsFor:
]

{ #category : #'llm views' }
GtLMethodsSearchResult >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	
	^ aDataView magritteObject: [ self ]
]

{ #category : #accessing }
GtLMethodsSearchResult >> mayHaveMore [
	^ mayHaveMore ifNil: [ false ]
]

{ #category : #accessing }
GtLMethodsSearchResult >> mayHaveMore: aBoolean [
	mayHaveMore := aBoolean
]

{ #category : #accessing }
GtLMethodsSearchResult >> mayHaveMoreDescription [
	<magritteDescription>

	^ MABooleanDescription new
		label: 'May have more';
		accessor: #mayHaveMore;
		beRequired
]

{ #category : #printing }
GtLMethodsSearchResult >> printOn: aStream [
	super printOn: aStream.
	aStream parenthesize: [
		aStream
			nextPutAll: self foundMethods size asString;
			nextPutAll: ' methods'.
		self mayHaveMore ifTrue: [ aStream nextPutAll: ' (more available)' ] ]
]
