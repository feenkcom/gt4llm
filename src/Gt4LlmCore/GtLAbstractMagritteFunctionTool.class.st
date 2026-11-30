Class {
	#name : #GtLAbstractMagritteFunctionTool,
	#superclass : #GtLAbstractFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #testing }
GtLAbstractMagritteFunctionTool class >> isAbstract [
	^ self name = #GtLAbstractMagritteFunctionTool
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
	validator validate: aToolCall rawArgumentsJsonObject.
	^ validator validationErrors collect: [ :each |
		each asGtLErrorReturnObject ]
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
