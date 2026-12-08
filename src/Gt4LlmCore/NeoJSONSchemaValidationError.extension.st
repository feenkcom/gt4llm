Extension { #name : #NeoJSONSchemaValidationError }

{ #category : #'*Gt4LlmCore' }
NeoJSONSchemaValidationError >> asGtLErrorReturnObject [
	(self message beginsWith: 'required properties missing')
		ifTrue: [ ^ GtLMissingRequiredPropertiesDomainObject new
				path: self gtLlmPath;
				errorMessage: self messageText;
				missingPropertyNames: (((((message removePrefix: 'required properties missing') trimBoth
						removePrefix: '[') removeSuffix: ']') splitOn: $,)
						collect: [ :each | each trimBoth ]) asArray ].
	^ GtLJSONSchemaValidationErrorDomainObject new
		path: self gtLlmPath;
		errorMessage: self messageText
]

{ #category : #'*Gt4LlmCore' }
NeoJSONSchemaValidationError >> asGtLErrorReturnObjectFor: aTool [
	^ self asGtLErrorReturnObject
]

{ #category : #'*Gt4LlmCore' }
NeoJSONSchemaValidationError >> gtLlmPath [
	"The path of the error for an agent: the keys and 0-based indexes from the root, or {nil} at the root"

	^ self location ifNil: [ {nil} ] ifNotNil: [ :aLocation | aLocation asArray ]
]
