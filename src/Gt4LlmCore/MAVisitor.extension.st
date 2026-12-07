Extension { #name : #MAVisitor }

{ #category : #'*Gt4LlmCore' }
MAVisitor >> visitJsonObjectDescription: aDescription [
	self visitElementDescription: aDescription
]

{ #category : #'*Gt4LlmCore' }
MAVisitor >> visitPaginationStringsDescription: aDescription [
	self visitToManyScalarRelationDescription: aDescription
]

{ #category : #'*Gt4LlmCore' }
MAVisitor >> visitStringEncodedValueDescription: aDescription [
	self visitStringDescription: aDescription
]

{ #category : #'*Gt4LlmCore' }
MAVisitor >> visitStringEncodedValuesDescription: aDescription [
	self visitToManyScalarRelationDescription: aDescription
]
