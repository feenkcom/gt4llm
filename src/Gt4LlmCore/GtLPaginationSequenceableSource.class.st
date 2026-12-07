"
I read a sequenceable collection, such as an Array, an OrderedCollection or an Interval, with at:, in its own order, as its Items view does ({{gtMethod:SequenceableCollection>>#gtItemsFor:}}). Any page costs only its own items.

See {{gtClass:GtLPaginationCollectionSource}} for what reading a collection without a copy means.
"
Class {
	#name : #GtLPaginationSequenceableSource,
	#superclass : #GtLPaginationCollectionSource,
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #enumerating }
GtLPaginationSequenceableSource >> itemsFromOffset: anOffset count: aCount do: aBlock [
	anOffset + 1
		to: (anOffset + aCount min: collection size)
		do: [ :anIndex | aBlock cull: (collection at: anIndex) cull: anIndex - 1 ]
]
