"
I am a condition as the agent wrote it, read by Magritte from JSON: its type, its parameters, still as a JSON object, and negate. I make the condition I describe (#conditionAt:ifProblem:), a {{gtClass:GtLAgentFilterCondition}} with its filter, with the descriptor of my type among those of my tool (#searchFilterDescriptors, a {{gtClass:GtLSearchFilterDescriptors}}).
"
Class {
	#name : #GtLAgentFilterConditionSpecification,
	#superclass : #Object,
	#instVars : [
		'type',
		'parameters',
		'negate'
	],
	#category : #'Gt4LlmCore-Filters'
}

{ #category : #testing }
GtLAgentFilterConditionSpecification class >> isAbstract [
	^ self == GtLAgentFilterConditionSpecification
]

{ #category : #accessing }
GtLAgentFilterConditionSpecification class >> searchFilterDescriptors [
	"The descriptors of the condition types of my tool, a GtLSearchFilterDescriptors"

	^ self subclassResponsibility
]

{ #category : #'instance creation' }
GtLAgentFilterConditionSpecification class >> type: aString parameters: aDictionary [
	^ self new
		type: aString;
		parameters: aDictionary;
		yourself
]

{ #category : #converting }
GtLAgentFilterConditionSpecification >> argumentJsonObject [
	"Me as the agent writes me in the filter argument: my type, my parameters and negate, the keys left out as they were"

	| aJsonObject |
	aJsonObject := OrderedDictionary new.
	type ifNotNil: [ aJsonObject at: 'type' put: type ].
	parameters ifNotNil: [ aJsonObject at: 'parameters' put: parameters ].
	negate ifNotNil: [ aJsonObject at: 'negate' put: negate ].
	^ aJsonObject
]

{ #category : #reading }
GtLAgentFilterConditionSpecification >> conditionAt: aPath ifProblem: aBlock [
	"Return a new condition as I describe it, a GtLAgentFilterCondition with its filter, or the value of aBlock with an error message. aPath names me in the arguments, such as filter/conditions/0. The schema already refuses an unknown type, parameters that are not an object or a negate that is not a boolean; the checks here are for specifications made in code"

	| descriptor |
	descriptor := self class searchFilterDescriptors
			descriptorOfType: type
			ifAbsent: [ ^ aBlock
					value: aPath , '/type: unknown condition type ' , (NeoJSONWriter toString: type)
							, '. The types are: '
							, (', ' join: self class searchFilterDescriptors typeNames) , '.' ].
	parameters isDictionary
		ifFalse: [ ^ aBlock value: aPath , '/parameters must be a JSON object.' ].
	(negate isNil or: [ negate isBoolean ])
		ifFalse: [ ^ aBlock value: aPath , '/negate must be a boolean.' ].
	^ descriptor
		conditionFrom: self
		at: aPath
		ifProblem: aBlock
]

{ #category : #printing }
GtLAgentFilterConditionSpecification >> displayString [
	"The condition I describe in words, or my type and parameters when they do not describe one"

	^ (self conditionAt: '' ifProblem: [ :aMessage | nil ])
		ifNil: [ (negate = true ifTrue: [ 'NOT ' ] ifFalse: [ '' ]) , type asString , ' '
				, (NeoJSONWriter toString: parameters) ]
		ifNotNil: [ :aCondition | aCondition displayString ]
]

{ #category : #'gt extensions' }
GtLAgentFilterConditionSpecification >> gtJsonFor: aView [
	"Me as the agent writes me in the filter argument of the tool, as a JSON string; the button opens the JSON data"

	<gtView>
	^ aView textEditor
		title: 'JSON';
		priority: 1;
		text: [ NeoJSONWriter toStringPretty: self argumentJsonObject ];
		stylerParserClassName: #JSONParser;
		actionButtonIcon: BrGlamorousVectorIcons inspect
			label: 'JSON'
			tooltip: 'Inspect the JSON data'
			action: [ :aButton | aButton phlow spawnObject: self argumentJsonObject asGtJson ]
]

{ #category : #accessing }
GtLAgentFilterConditionSpecification >> negate [
	^ negate
]

{ #category : #accessing }
GtLAgentFilterConditionSpecification >> negate: aBooleanOrNil [
	negate := aBooleanOrNil
]

{ #category : #magritte }
GtLAgentFilterConditionSpecification >> negateDescription [
	<magritteDescription>
	^ MABooleanDescription new
		label: 'Negate';
		accessor: #negate;
		priority: 3;
		comment: 'true keeps the objects that do not match the condition; defaults to false.';
		default: false;
		beOptional
]

{ #category : #accessing }
GtLAgentFilterConditionSpecification >> parameters [
	^ parameters
]

{ #category : #accessing }
GtLAgentFilterConditionSpecification >> parameters: aDictionary [
	parameters := aDictionary
]

{ #category : #magritte }
GtLAgentFilterConditionSpecification >> parametersDescription [
	<magritteDescription>
	^ GtLJsonObjectDescription new
		label: 'Parameters';
		accessor: #parameters;
		priority: 2;
		comment: 'The parameters of the type, as listed in the tool description, such as {"substring": "abc"} for printStringContains.';
		beRequired
]

{ #category : #printing }
GtLAgentFilterConditionSpecification >> printOn: aStream [
	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		nextPutAll: self displayString;
		nextPut: $)
]

{ #category : #accessing }
GtLAgentFilterConditionSpecification >> type [
	^ type
]

{ #category : #accessing }
GtLAgentFilterConditionSpecification >> type: aString [
	type := aString
]

{ #category : #magritte }
GtLAgentFilterConditionSpecification >> typeDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Type';
		accessor: #type;
		priority: 1;
		comment: 'The condition type; the types and their parameters are listed in the tool description.';
		propertyAt: 'enum' put: self class searchFilterDescriptors typeNames;
		beRequired
]
