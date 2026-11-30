Extension { #name : #NeoJSONParseError }

{ #category : #'*Gt4LlmCore' }
NeoJSONParseError >> gtLlmArgumentsErrorDomainObject [
	^ GtLExceptionDomainObject freeze: self
]
