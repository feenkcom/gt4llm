Extension { #name : #Dictionary }

{ #category : #'*Gt4LlmCore' }
Dictionary >> addContentOneLineSummaryTo: aWriteStream [
	| anIndex |
	anIndex := 0.
	self
		keysAndValuesDo: [ :eachKey :eachValue | 
			anIndex := anIndex + 1.
			eachKey addContentOneLineSummaryTo: aWriteStream.
			aWriteStream nextPutAll: ': '.
			eachValue addContentOneLineSummaryTo: aWriteStream.
			anIndex < self size ifTrue: [ aWriteStream nextPutAll: ', ' ] ]
]

{ #category : #'*Gt4LlmCore' }
Dictionary >> asGtLPaginationSource [
	"My associations, read without a copy in the order of associationsDo:, as my Keys view lists my keys. GtLPaginationSortedDictionarySource gives the order of my Items view, from a sorted copy of my keys"

	^ GtLPaginationDictionarySource on: self
]
