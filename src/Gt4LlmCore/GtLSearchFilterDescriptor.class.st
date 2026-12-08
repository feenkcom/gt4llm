"
I describe a search filter to agents as a condition type of a tool's filter: {""type"": <my type>, ""parameters"": {...}, ""negate"": false}. I have the type and a comment; my subclasses say where the Magritte descriptions of the parameters come from and how the filter is made ({{gtMethod:GtLSearchFilterDescriptor>>#filterFor:}}). The accessor of each description also reads the value back from the filter, so that the pages echo what the filter does ({{gtMethod:GtLSearchFilterDescriptor>>#parametersOf:}}).

- {{gtClass:GtLMagritteSearchFilterDescriptor}}: the filter class describes its parameters with Magritte descriptions of its instances, as the tools do; for our own filters.
- {{gtClass:GtLPluggableSearchFilterDescriptor}}: the descriptions and a block that makes the filter are given; for filters whose class we do not describe, such as the GT search filters.

A filter class declares me in a class-side method with the pragma <gtLlmSearchFilterDescriptor>; a tool lists the descriptors of its filter family ({{gtClass:GtLSearchFilterDescriptors}}). The schema enum, the lines of the tool description ({{gtMethod:GtLSearchFilterDescriptor>>#descriptionText}}) and the reading of a condition ({{gtMethod:GtLSearchFilterDescriptor>>#conditionFrom:at:ifProblem:}}) follow from me, like the filter descriptors of the GT search filters (GtSearchFilter class>>#globalFilterDescriptors).
"
Class {
	#name : #GtLSearchFilterDescriptor,
	#superclass : #Object,
	#instVars : [
		'type',
		'comment'
	],
	#category : #'Gt4LlmCore-Filters'
}

{ #category : #testing }
GtLSearchFilterDescriptor class >> isAbstract [
	^ self == GtLSearchFilterDescriptor
]

{ #category : #accessing }
GtLSearchFilterDescriptor >> comment [
	^ comment ifNil: [ '' ]
]

{ #category : #accessing }
GtLSearchFilterDescriptor >> comment: aString [
	comment := aString
]

{ #category : #reading }
GtLSearchFilterDescriptor >> conditionFrom: aSpecification at: aPath ifProblem: aBlock [
	"A new condition with the filter that I make for the parameters of aSpecification, negated when it says so; or the value of aBlock with an error message"

	| values filter |
	values := self
			parametersFrom: aSpecification parameters
			at: aPath
			ifProblem: [ :aMessage | ^ aBlock value: aMessage ].
	filter := self filterFor: values.
	(self problemOf: filter)
		ifNotNil: [ :aMessage | ^ aBlock value: (self labelAt: aPath) , ': ' , aMessage ].
	^ GtLAgentFilterCondition
		specification: aSpecification
		descriptor: self
		filter: filter
]

{ #category : #printing }
GtLSearchFilterDescriptor >> descriptionText [
	"My lines in the description of a tool: my signature, then my comment"

	^ self signature , String cr , '    ' , self comment
]

{ #category : #reading }
GtLSearchFilterDescriptor >> filterFor: aDictionary [
	"A new filter for the values of my parameters, defaults included"

	^ self subclassResponsibility
]

{ #category : #views }
GtLSearchFilterDescriptor >> gtParametersFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Parameters';
		priority: 1;
		items: [ self parameterDescriptions ];
		column: 'Parameter' text: [ :each | each accessor selector ];
		column: 'Type' text: [ :each | self jsonTypeNameOf: each ];
		column: 'Required' text: [ :each | each isRequired ];
		column: 'Comment' text: [ :each | each comment ifNil: [ '' ] ]
]

{ #category : #printing }
GtLSearchFilterDescriptor >> jsonTypeNameOf: aDescription [
	"The JSON type of the values of a parameter described by aDescription"

	aDescription kind == Boolean ifTrue: [ ^ 'boolean' ].
	(aDescription kind includesBehavior: Number) ifTrue: [ ^ 'number' ].
	^ 'string'
]

{ #category : #printing }
GtLSearchFilterDescriptor >> labelAt: aPath [
	"A condition of my type in error messages: its path in the arguments and my type, such as filter/conditions/0 (objectClassIs)"

	^ aPath , ' (' , self type , ')'
]

{ #category : #accessing }
GtLSearchFilterDescriptor >> parameterDescriptions [
	"The Magritte descriptions of my parameters, in their order. The selector of the accessor of each is the key of the parameter in the JSON object, and the accessor reads its value from the filters I make"

	^ self subclassResponsibility
]

{ #category : #accessing }
GtLSearchFilterDescriptor >> parameterKeys [
	^ (self parameterDescriptions
		collect: [ :each | each accessor selector asString ]) asArray
]

{ #category : #reading }
GtLSearchFilterDescriptor >> parametersFrom: aDictionary at: aPath ifProblem: aBlock [
	"The values of my parameters in the JSON object aDictionary, defaults included, in the order of my descriptions; or the value of aBlock with an error message: an unknown key, a missing parameter or a value of the wrong JSON type. aPath names the condition, such as filter/conditions/0"

	| values |
	(GtLAbstractMagritteFunctionTool
		unknownKeysMessageIn: aDictionary
		allowed: self parameterKeys
		named: (self labelAt: aPath , '/parameters'))
		ifNotNil: [ :aMessage | ^ aBlock value: aMessage ].
	values := OrderedDictionary new.
	self parameterDescriptions
		do: [ :each | 
			| key value |
			key := each accessor selector asString.
			value := aDictionary at: key ifAbsent: [ nil ].
			value
				ifNil: [ each isRequired
						ifTrue: [ ^ aBlock value: (self labelAt: aPath) , ': ' , key , ' is missing.' ].
					each default ifNotNil: [ :aDefault | values at: key put: aDefault ] ]
				ifNotNil: [ (value isKindOf: each kind)
						ifFalse: [ ^ aBlock
								value: (self labelAt: aPath) , ': ' , key , ' must be a ' , (self jsonTypeNameOf: each)
										, ', not ' , (NeoJSONWriter toString: value) , '.' ].
					values at: key put: value ] ].
	^ values
]

{ #category : #reading }
GtLSearchFilterDescriptor >> parametersOf: aFilter [
	"The values of my parameters in aFilter, which I made, read with their descriptions in their order; the absent ones are left out. The pages echo them"

	| values |
	values := OrderedDictionary new.
	self parameterDescriptions
		do: [ :each | 
			(each read: aFilter)
				ifNotNil: [ :aValue | values at: each accessor selector asString put: aValue ] ].
	^ values
]

{ #category : #printing }
GtLSearchFilterDescriptor >> printOn: aStream [
	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		nextPutAll: self signature;
		nextPut: $)
]

{ #category : #reading }
GtLSearchFilterDescriptor >> problemOf: aFilter [
	"Why aFilter, which I made, cannot be used, such as an unknown class name, or nil"

	^ self subclassResponsibility
]

{ #category : #printing }
GtLSearchFilterDescriptor >> signature [
	"My type and parameters, such as objectClassIs(className: string, includeSubclasses?: boolean = false): a parameter marked ? is optional, = gives its default"

	^ String
		streamContents: [ :aStream | 
			aStream
				nextPutAll: self type;
				nextPut: $(.
			self parameterDescriptions
				do: [ :each | 
					aStream nextPutAll: each accessor selector.
					each isRequired ifFalse: [ aStream nextPut: $? ].
					aStream
						nextPutAll: ': ';
						nextPutAll: (self jsonTypeNameOf: each).
					each default
						ifNotNil: [ :aDefault | 
							aStream
								nextPutAll: ' = ';
								nextPutAll: (NeoJSONWriter toString: aDefault) ] ]
				separatedBy: [ aStream nextPutAll: ', ' ].
			aStream nextPut: $) ]
]

{ #category : #accessing }
GtLSearchFilterDescriptor >> type [
	^ type
]

{ #category : #accessing }
GtLSearchFilterDescriptor >> type: aString [
	type := aString
]
