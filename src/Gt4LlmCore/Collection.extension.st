Extension { #name : #Collection }

{ #category : #'*Gt4LlmCore' }
Collection >> addContentOneLineSummaryTo: aWriteStream [
	self
		do: [ :eachValue | 
			eachValue addContentOneLineSummaryTo: aWriteStream ]
		separatedBy: [ aWriteStream nextPutAll: ', ' ]
]

{ #category : #'*Gt4LlmCore' }
Collection >> asGtLPaginationSnapshot [
	"Return a copy of my items for a GtLPaginationIterator, in the order of asGtLPaginationSource"

	^ self asGtLPaginationSource asGtLPaginationSnapshot
]

{ #category : #'*Gt4LlmCore' }
Collection >> asGtLPaginationSource [
	"Return my items for a GtLPaginationIterator, read from me without a copy, in the order of my Items view. Collections that keep their items in another form can answer their own source"

	^ GtLPaginationUnindexedSource on: self
]
