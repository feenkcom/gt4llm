Class {
	#name : #GtLMethodsWithSource,
	#superclass : #Object,
	#instVars : [
		'methods'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #views }
GtLMethodsWithSource >> gtMethodsFor: aView [
	<gtView>
	<gtLlmView>
	(self methods
		anySatisfy: [ :each | each isKindOf: GtLErroneousConditionDomainObject ])
		ifTrue: [ ^ aView empty ].
	^ aView forward
		title: 'Methods';
		priority: 1;
		object: [ GtSearchFixedMethodsFilter new
				methods: (self methods collect: [ :each | each compiledMethod ]) ];
		view: #gtItemsFor:
]

{ #category : #views }
GtLMethodsWithSource >> gtViewMethodsListFor: aView [
	<gtView>
	<gtLlmView>
	^ aView forward
		title: 'Methods list';
		priority: 2;
		object: [ methods ];
		view: #gtItemsFor:
]

{ #category : #testing }
GtLMethodsWithSource >> isGtLlmErrorDomainObject [
	"I am an error only when no method source was found: with some sources I am a result, and each failure is one of my methods"

	| results |
	results := self methods ifNil: [ ^ false ].
	^ results notEmpty
		and: [ results allSatisfy: [ :each | each isGtLlmErrorDomainObject ] ]
]

{ #category : #'llm views' }
GtLMethodsWithSource >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	
	^ aDataView magritteObject: [ self ]
]

{ #category : #accessing }
GtLMethodsWithSource >> methods [
	^ methods
]

{ #category : #accessing }
GtLMethodsWithSource >> methods: aCollection [
	methods := aCollection
]

{ #category : #accessing }
GtLMethodsWithSource >> methodsDescription [
	<magritteDescription>
	^ MAToManyRelationDescription new
		accessor: #methods;
		classes: {GtLMethodWithSource.
				GtLNotSourceSearchableMethod.
				GtLMissingDomainObject.
				GtLMissingArgumentDomainObject};
		beRequired
]
