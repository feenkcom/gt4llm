Extension { #name : #NeoJSONSchemaAdditionalPropertiesError }

{ #category : #'*Gt4LlmCore' }
NeoJSONSchemaAdditionalPropertiesError >> asGtLErrorReturnObjectFor: aTool [
	^ aTool unknownKeysErrorFor: self
]
