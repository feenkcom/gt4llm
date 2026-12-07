Extension { #name : #NeoJSONSchemaCompositionError }

{ #category : #'*Gt4LlmCore' }
NeoJSONSchemaCompositionError >> asGtLErrorReturnObjectFor: aTool [
	"The first error of the branch that the instance fits, as an agent can act on it; without one, the keys of each alternative and of the instance"

	| alternatives message |
	self fittingBranchErrors
		ifNotEmpty: [ :errors | ^ (aTool agentOrderedErrors: errors) first asGtLErrorReturnObjectFor: aTool ].
	alternatives := self alternativeKeys.
	alternatives ifEmpty: [ ^ self asGtLErrorReturnObject ].
	message := self messageText
			, ': an object with the keys of one of the alternatives: '
			, ('; ' join: alternatives) , '.'.
	(instance isDictionary and: [ instance notEmpty ])
		ifTrue: [ message := message , ' Its keys are: '
					, (', ' join: (instance keys collect: [ :each | each asString ]) asArray sort)
					, '.' ].
	^ GtLJSONSchemaValidationErrorDomainObject new
		path: self gtLlmPath;
		errorMessage: message
]
