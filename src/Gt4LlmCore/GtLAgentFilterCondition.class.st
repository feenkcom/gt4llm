"
I am a condition of an agent filter as it was read: the specification the agent wrote ({{gtClass:GtLAgentFilterConditionSpecification}}), the {{gtClass:GtLSearchFilterDescriptor}} that read it, the filter it made for my parameters, and negate. My GtSearchFilter is that filter, negated when I negate (#searchFilter). My parameters are read back from the filter once, with the descriptions of the descriptor, defaults included, so every page echoes what the filter does (#displayString, #jsonObject); the specification only shows what the agent sent.
"
Class {
	#name : #GtLAgentFilterCondition,
	#superclass : #Object,
	#instVars : [
		'descriptor',
		'filter',
		'parameters',
		'negate',
		'specification'
	],
	#category : #'Gt4LlmCore-Filters'
}

{ #category : #'instance creation' }
GtLAgentFilterCondition class >> specification: aSpecification descriptor: aDescriptor filter: aFilter [
	"A condition read from aSpecification, a GtLAgentFilterConditionSpecification, by aDescriptor, a GtLSearchFilterDescriptor, which made aFilter for its parameters"

	^ self new
		initializeSpecification: aSpecification
		descriptor: aDescriptor
		filter: aFilter
]

{ #category : #accessing }
GtLAgentFilterCondition >> descriptor [
	"The GtLSearchFilterDescriptor that read me and made my filter"

	^ descriptor
]

{ #category : #printing }
GtLAgentFilterCondition >> displayString [
	"Me in the form of the signature of my type, with the values written as JSON, such as NOT printStringContains(substring: ""abc"")"

	^ String
		streamContents: [ :aStream | 
			self negate ifTrue: [ aStream nextPutAll: 'NOT ' ].
			aStream
				nextPutAll: self type;
				nextPut: $(.
			self parameters associations
				do: [ :each | 
					aStream
						nextPutAll: each key;
						nextPutAll: ': ';
						nextPutAll: (NeoJSONWriter toString: each value) ]
				separatedBy: [ aStream nextPutAll: ', ' ].
			aStream nextPut: $) ]
]

{ #category : #accessing }
GtLAgentFilterCondition >> filter [
	"The filter of my parameters, not negated"

	^ filter
]

{ #category : #views }
GtLAgentFilterCondition >> gtParametersFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Parameters';
		priority: 1;
		items: [ self parameters associations ];
		column: 'Parameter' text: [ :each | each key ];
		column: 'Value' text: [ :each | NeoJSONWriter toString: each value ];
		send: [ :each | each value ]
]

{ #category : #views }
GtLAgentFilterCondition >> gtSpecificationFor: aView [
	<gtView>
	specification ifNil: [ ^ aView empty ].
	^ aView forward
		title: 'Specification';
		priority: 2;
		object: [ specification ];
		view: #gtJsonFor:
]

{ #category : #initialization }
GtLAgentFilterCondition >> initializeSpecification: aSpecification descriptor: aDescriptor filter: aFilter [
	"My parameters are read from the filter once, so that every page echoes the same ones and a descriptor that cannot read them fails here"

	specification := aSpecification.
	descriptor := aDescriptor.
	filter := aFilter.
	parameters := aDescriptor parametersOf: aFilter.
	negate := aSpecification negate = true
]

{ #category : #printing }
GtLAgentFilterCondition >> jsonObject [
	"Me as normalized JSON: my type, every parameter with the defaults, and negate"

	^ OrderedDictionary new
		at: 'type' put: self type;
		at: 'parameters' put: self parameters copy;
		at: 'negate' put: self negate;
		yourself
]

{ #category : #accessing }
GtLAgentFilterCondition >> negate [
	^ negate == true
]

{ #category : #accessing }
GtLAgentFilterCondition >> parameters [
	"My parameter values, defaults included, as my filter had them when I was read"

	^ parameters
]

{ #category : #printing }
GtLAgentFilterCondition >> printOn: aStream [
	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		nextPutAll: self displayString;
		nextPut: $)
]

{ #category : #accessing }
GtLAgentFilterCondition >> searchFilter [
	"The GtSearchFilter that does me: my filter, negated when I negate"

	^ self negate ifTrue: [ filter not ] ifFalse: [ filter ]
]

{ #category : #accessing }
GtLAgentFilterCondition >> specification [
	"The condition as the agent wrote it, a GtLAgentFilterConditionSpecification"

	^ specification
]

{ #category : #accessing }
GtLAgentFilterCondition >> type [
	^ descriptor type
]
