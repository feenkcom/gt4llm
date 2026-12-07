Extension { #name : #SequenceableCollection }

{ #category : #'*Gt4LlmCore' }
SequenceableCollection >> asGtLPaginationSource [
	^ GtLPaginationSequenceableSource on: self
]
