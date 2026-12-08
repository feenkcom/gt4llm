Extension { #name : #OrderedDictionary }

{ #category : #'*Gt4LlmCore' }
OrderedDictionary >> asGtLPaginationSource [
	"My associations, in my order, without a copy"

	^ GtLPaginationDictionarySource on: self
]
