"
I am the filter argument of a tool as an agent writes it, read by Magritte from JSON: {""operator"": ""and"" | ""or"", ""conditions"": [...]}, each condition a specification ({{gtClass:GtLAgentFilterConditionSpecification}}) with its type, parameters and negate as written.

I make the filter I describe ({{gtMethod:GtLAgentFilterSpecification>>#filterIfProblem:}}), a new {{gtClass:GtLAgentFilter}} of my class side #filterClass with the conditions read with the search filter descriptors of my tool, or the first error message with its path. I am never changed by that: reading me again gives the same filter or the same error.
"
Class {
	#name : #GtLAgentFilterSpecification,
	#superclass : #Object,
	#instVars : [
		'operator',
		'conditionSpecifications'
	],
	#category : #'Gt4LlmCore-Filters'
}

{ #category : #accessing }
GtLAgentFilterSpecification class >> conditionSpecificationClass [
	"The class of my conditions as Magritte reads them from JSON, a GtLAgentFilterConditionSpecification"

	^ self subclassResponsibility
]

{ #category : #accessing }
GtLAgentFilterSpecification class >> filterClass [
	"The class of the filters I make, a GtLAgentFilter"

	^ self subclassResponsibility
]

{ #category : #testing }
GtLAgentFilterSpecification class >> isAbstract [
	^ self == GtLAgentFilterSpecification
]

{ #category : #'instance creation' }
GtLAgentFilterSpecification class >> operator: aString conditions: aCollection [
	"A specification made in code, with conditions written as the agents write them, such as (GtLObjectStorageConditionSpecification type: 'printStringContains' parameters: {'substring' -> 'abc'} asDictionary)"

	^ self new
		operator: aString;
		conditions: aCollection;
		yourself
]

{ #category : #accessing }
GtLAgentFilterSpecification class >> operators [
	^ #('and' 'or')
]

{ #category : #converting }
GtLAgentFilterSpecification >> argumentJsonObject [
	"Me as the agent writes me, the value of the filter argument of the tool, the keys left out as they were"

	| aJsonObject |
	aJsonObject := OrderedDictionary new.
	operator ifNotNil: [ aJsonObject at: 'operator' put: operator ].
	conditionSpecifications
		ifNotNil: [ aJsonObject
				at: 'conditions'
				put: (conditionSpecifications asArray collect: [ :each | each argumentJsonObject ]) ].
	^ aJsonObject
]

{ #category : #accessing }
GtLAgentFilterSpecification >> conditions [
	"My conditions as the agent wrote them, each a GtLAgentFilterConditionSpecification. A specification without conditions, as when the filter argument is absent, lists everything; the schema requires the key, and an empty list is an error"

	^ conditionSpecifications ifNil: [ #() ]
]

{ #category : #accessing }
GtLAgentFilterSpecification >> conditions: aCollection [
	conditionSpecifications := aCollection
]

{ #category : #magritte }
GtLAgentFilterSpecification >> conditionsDescription [
	<magritteDescription>
	^ MAToManyRelationDescription new
		label: 'Conditions';
		accessor: #conditions;
		priority: 2;
		classes: {self class conditionSpecificationClass};
		comment: 'At least one condition, each {"type": <condition type>, "parameters": {...}}; the types and their parameters are listed in the tool description.';
		beRequired
]

{ #category : #reading }
GtLAgentFilterSpecification >> conditionsIfProblem: aBlock [
	"My conditions read with the condition types of my tool, each a GtLAgentFilterCondition with its GtSearchFilter, or the value of aBlock with the first error message. The schema already refuses a wrong operator; that check is for specifications made in code"

	(operator notNil and: [ (self class operators includes: operator) not ])
		ifTrue: [ ^ aBlock
				value: 'filter/operator must be one of ' , (', ' join: self class operators) , ', not '
						, (NeoJSONWriter toString: operator) , '.' ].
	(conditionSpecifications notNil and: [ conditionSpecifications isEmpty ])
		ifTrue: [ ^ aBlock value: 'filter/conditions must have at least one condition.' ].
	^ self conditions asArray
		withIndexCollect: [ :each :anIndex | 
			each
				conditionAt: (self pathOfConditionAt: anIndex)
				ifProblem: [ :aMessage | ^ aBlock value: aMessage ] ]
]

{ #category : #reading }
GtLAgentFilterSpecification >> filterIfProblem: aBlock [
	"A new filter as I describe it, or the value of aBlock with the first error message"

	^ self class filterClass
		operator: operator
		conditions: (self conditionsIfProblem: [ :aMessage | ^ aBlock value: aMessage ])
]

{ #category : #'gt extensions' }
GtLAgentFilterSpecification >> gtConditionsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Conditions';
		priority: 1;
		items: [ self conditions asArray ];
		column: 'Condition' text: [ :each | each displayString ]
]

{ #category : #'gt extensions' }
GtLAgentFilterSpecification >> gtJsonFor: aView [
	"Me as the agent passes me to the tool, the value of its filter argument as a JSON string; the button opens the JSON data"

	<gtView>
	^ aView textEditor
		title: 'JSON';
		priority: 2;
		text: [ NeoJSONWriter toStringPretty: self argumentJsonObject ];
		stylerParserClassName: #JSONParser;
		actionButtonIcon: BrGlamorousVectorIcons inspect
			label: 'JSON'
			tooltip: 'Inspect the JSON data'
			action: [ :aButton | aButton phlow spawnObject: self argumentJsonObject asGtJson ]
]

{ #category : #accessing }
GtLAgentFilterSpecification >> operator [
	^ operator
]

{ #category : #accessing }
GtLAgentFilterSpecification >> operator: aString [
	operator := aString
]

{ #category : #magritte }
GtLAgentFilterSpecification >> operatorDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Operator';
		accessor: #operator;
		priority: 1;
		comment: 'and: an object must match every condition; or: at least one of them.';
		propertyAt: 'enum' put: self class operators;
		beRequired
]

{ #category : #private }
GtLAgentFilterSpecification >> pathOfConditionAt: anIndex [
	"The path of a condition in the arguments, with a 0-based index"

	^ 'filter/conditions/' , (anIndex - 1) printString
]

{ #category : #printing }
GtLAgentFilterSpecification >> printOn: aStream [
	aStream
		nextPutAll: 'Filter specification (';
		nextPutAll: (self conditions
				ifEmpty: [ 'none' ]
				ifNotEmpty: [ :someConditions | 
					' ' , (operator ifNil: [ 'and' ]) asString asUppercase , ' '
						join: (someConditions collect: [ :each | each displayString ]) ]);
		nextPut: $)
]

{ #category : #reading }
GtLAgentFilterSpecification >> problem [
	"Why I describe no filter, as #filterIfProblem: says it (without includeIterators), or nil"

	self filterIfProblem: [ :aMessage | ^ aMessage ].
	^ nil
]
