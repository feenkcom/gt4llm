Class {
	#name : #GtLAbstractMagritteFunctionTool,
	#superclass : #GtLAbstractFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #testing }
GtLAbstractMagritteFunctionTool class >> isAbstract [
	^ self name = #GtLAbstractMagritteFunctionTool
]

{ #category : #utils }
GtLAbstractMagritteFunctionTool class >> unknownKeysMessageFor: unknownKeys allowed: allowedKeys named: aLabel [
	"The error message of the keys unknownKeys of the JSON object aLabel, which allows allowedKeys"

	^ 'Unknown keys in ' , aLabel , ': '
		, (', '
				join: ((unknownKeys collect: [ :each | each asString ])
						asSortedCollection: [ :a :b | a <= b ]))
		, (allowedKeys
				ifEmpty: [ '. No keys are allowed.' ]
				ifNotEmpty: [ '. The allowed keys are: ' , (', ' join: allowedKeys) , '.' ])
]

{ #category : #arguments }
GtLAbstractMagritteFunctionTool class >> unknownKeysMessageIn: aJsonObject allowed: allowedKeys named: aLabel [
	"Return an error message when the JSON object aJsonObject has keys that are not allowedKeys, or nil. For the objects that the schema leaves open, such as the parameters of a filter condition"

	| unknown |
	aJsonObject isDictionary ifFalse: [ ^ nil ].
	unknown := aJsonObject keys reject: [ :each | allowedKeys includes: each ].
	unknown ifEmpty: [ ^ nil ].
	^ self
		unknownKeysMessageFor: unknown
		allowed: allowedKeys
		named: aLabel
]

{ #category : #utils }
GtLAbstractMagritteFunctionTool >> agentOrderedErrors: aCollection [
	"The validation errors with the unknown keys first, the outermost first: an agent sees the first one, and a misspelled key also leaves a required key missing"

	| unknown |
	unknown := (aCollection select: [ :each | each isAdditionalPropertiesError ])
			asSortedCollection: [ :a :b | (a location ifNil: [ #() ]) size <= (b location ifNil: [ #() ]) size ].
	^ unknown asArray
		, (aCollection reject: [ :each | each isAdditionalPropertiesError ]) asArray
]

{ #category : #accessing }
GtLAbstractMagritteFunctionTool >> computeParametersFormat [
	^ self parametersDescription
]

{ #category : #'as yet unclassified' }
GtLAbstractMagritteFunctionTool >> gtMagritteFor: aView [
	"do not show the view"
	^ aView	empty
]

{ #category : #'gt - extensions' }
GtLAbstractMagritteFunctionTool >> gtParameterDescriptionsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Parameter descriptions';
		priority: 8;
		items: [ self magritteDescription children ];
		column: 'Accessor' text: [ :aDescription | aDescription accessor selector ];
		column: 'Kind'
			text: [ :aDescription | (aDescription class name withoutPrefix: 'MA') withoutSuffix: 'Description' ];
		column: 'Label' text: [ :aDescription | aDescription label ifNil: [ '' ] ];
		column: 'Required'
			text: [ :aDescription | aDescription isRequired ifTrue: [ 'yes' ] ifFalse: [ '' ] ]
			width: 70;
		column: 'Defined in'
			text: [ :aDescription | 
				(aDescription propertyAt: #definingContext ifAbsent: [ nil ])
					ifNil: [ '' ]
					ifNotNil: [ :aContext | aContext methodSelector ] ];
		send: [ :aDescription | 
			(aDescription propertyAt: #definingContext ifAbsent: [ nil ])
				ifNil: [ aDescription ]
				ifNotNil: [ :aContext | aContext compiledMethod ] ]
]

{ #category : #utils }
GtLAbstractMagritteFunctionTool >> jsonSchemaArgumentValidationErrorsFor: aToolCall [
	| parameters schema validator |
	parameters := self parametersDescription.
	schema := parameters schema.

	validator := schema validator.
	validator enforcesAdditionalProperties: self refusesUnknownKeys.
	validator validate: aToolCall rawArgumentsJsonObject.
	^ (self agentOrderedErrors: validator validationErrors)
		collect: [ :each | each asGtLErrorReturnObjectFor: self ]
]

{ #category : #'private - arguments' }
GtLAbstractMagritteFunctionTool >> objectArgument: aKey ofClass: aClass in: aToolCall ifProblem: aBlock [
	"Return the object that Magritte read from the JSON object argument aKey, or a new aClass when it is absent. aBlock gets the error message of a value the object cannot use (its problem). Unknown keys are refused by the argument validation of a tool that refusesUnknownKeys"

	| object |
	object := (aToolCall arguments ifNil: [ Dictionary new ])
			at: aKey
			ifAbsent: [ nil ].
	object ifNil: [ object := aClass new ].
	object problem ifNotNil: [ :aMessage | ^ aBlock value: aMessage ].
	^ object
]

{ #category : #utils }
GtLAbstractMagritteFunctionTool >> parametersDescription [
	^ GtLResponseMagritteFormat new
			name: 'Parameters';
			modelClass: self class
]

{ #category : #utils }
GtLAbstractMagritteFunctionTool >> performToolCall: aToolCall inContext: anExecutionContext [
	| domainObject resultObject |
	aToolCall markAsStartedByTool: self.

	[ | arguments |
	(self jsonSchemaArgumentValidationErrorsFor: aToolCall)
		ifNotEmpty: [ :aCollectionOfErrors | 
			resultObject := self resultObjectFromDomainObject: aCollectionOfErrors first.
			aToolCall updateResult: resultObject.
			^ resultObject ].

	arguments := self parametersDescription
			readGenericDomainObjectsFrom: aToolCall rawArgumentsJsonString.
	aToolCall arguments: arguments ]
		on: NeoJSONParseError
		do: [ :anException | 
			aToolCall
				updateResult: (self
						resultObjectFromDomainObject: anException gtLlmArgumentsErrorDomainObject).
			^ aToolCall result ].

	domainObject := self
			privatePerformToolCall: aToolCall
			inContext: anExecutionContext.
	resultObject := self resultObjectFromDomainObject: domainObject.

	aToolCall updateResult: resultObject.

	^ resultObject
]

{ #category : #accessing }
GtLAbstractMagritteFunctionTool >> refusesUnknownKeys [
	"Whether the argument validation refuses the keys that my schema does not have (additionalProperties false), at any level, instead of ignoring them"

	^ true
]

{ #category : #utils }
GtLAbstractMagritteFunctionTool >> resultObjectFromDomainObject: domainObject [ 

	^GtLWrappedObjectModel new 
			model:  domainObject
]

{ #category : #validation }
GtLAbstractMagritteFunctionTool >> selectorArgumentProblemOf: anArgumentName in: arguments [
	"The error for a method reference, such as Foo>>#bar, given as the selector argument anArgumentName; nil for a selector. A binary selector, such as >>, has no letter"

	| aValue |
	aValue := arguments at: anArgumentName.
	((aValue indexOfSubCollection: '>>') > 0
		and: [ (aValue detect: [ :each | each isLetter ] ifNone: [ nil ]) notNil ])
		ifFalse: [ ^ nil ].
	^ GtLIncorrectArgumentTypeDomainObject new
		argumentName: anArgumentName;
		argumentValue: aValue;
		expectedArgumentValueKind: Symbol;
		errorMessage: ('{1} is a selector, such as at:put:, not a method reference: {2}'
				format: {anArgumentName.
						aValue});
		yourself
]

{ #category : #private }
GtLAbstractMagritteFunctionTool >> unknownArgumentHints [
	"Hints added to the error of unknown arguments, by argument name, such as where an argument of another tool belongs"

	^ Dictionary new
]

{ #category : #utils }
GtLAbstractMagritteFunctionTool >> unknownKeysErrorFor: anAdditionalPropertiesError [
	"The error of keys that my schema does not have, such as 'Unknown keys in filter/conditions/0: x. The allowed keys are: ...', with my hints for unknown arguments"

	| label message |
	label := anAdditionalPropertiesError location
			ifNil: [ 'the arguments of ' , self name ]
			ifNotNil: [ :aLocation | $/ join: (aLocation collect: [ :each | each asString ]) ].
	message := OrderedCollection
			with: (self class
					unknownKeysMessageFor: anAdditionalPropertiesError additionalProperties
					allowed: anAdditionalPropertiesError allowedProperties
					named: label).
	anAdditionalPropertiesError location
		ifNil: [ anAdditionalPropertiesError additionalProperties
				do: [ :aName | 
					self unknownArgumentHints
						at: aName
						ifPresent: [ :aHint | message addIfNotPresent: aHint ] ] ].
	^ GtLJSONSchemaValidationErrorDomainObject new
		path: anAdditionalPropertiesError gtLlmPath;
		errorMessage: (' ' join: message)
]

{ #category : #'private - arguments' }
GtLAbstractMagritteFunctionTool >> unknownKeysMessageIn: aJsonObject allowed: allowedKeys named: aLabel [
	^ self class
		unknownKeysMessageIn: aJsonObject
		allowed: allowedKeys
		named: aLabel
]
