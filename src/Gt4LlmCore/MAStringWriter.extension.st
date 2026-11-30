Extension { #name : #MAStringWriter }

{ #category : #'*Gt4LlmCore' }
MAStringWriter >> visitStringEncodedValueDescription: aDescription [
	self stream nextPutAll: self object encodedString
]

{ #category : #'*Gt4LlmCore' }
MAStringWriter >> visitStringEncodedValuesDescription: aDescription [
	self object
		do: [ :each | self stream nextPutAll: each encodedString ]
		separatedBy: [ self stream nextPutAll: ', ' ]
]
