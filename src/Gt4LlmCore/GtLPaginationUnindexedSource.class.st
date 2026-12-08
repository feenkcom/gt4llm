"
I read a collection that has no at:, such as a Set or a Bag, by walking it with {{gtMethod:GtLPaginationUnindexedSource>>#itemsDo:}}, which sends do:. That is the order of its Items view, which lists asOrderedCollection ({{gtMethod:Collection>>#gtItemsFor:}}); see {{gtMethod:GtLPaginationIteratorExamples>>#setPagesFollowItsItemsView}}. A subclass walks in another way, such as {{gtClass:GtLPaginationDictionarySource}}.

Each page walks the collection from its start and stops after its last item, so a page further on costs more: the offset plus the page size.

The order of a Set depends on its capacity: growing it rehashes it, and its items can come in another order. Its size changed then too, so the pages warn ({{gtClass:GtLPaginationCollectionSource}}).
"
Class {
	#name : #GtLPaginationUnindexedSource,
	#superclass : #GtLPaginationCollectionSource,
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #enumerating }
GtLPaginationUnindexedSource >> itemsDo: aBlock [
	collection do: aBlock
]

{ #category : #enumerating }
GtLPaginationUnindexedSource >> itemsFromOffset: anOffset count: aCount do: aBlock [
	"My collection has no at:, so each page walks it with itemsDo: from its start, and stops after the page"

	| offset end |
	end := anOffset + aCount.
	end <= anOffset ifTrue: [ ^ self ].
	offset := 0.
	self
		itemsDo: [ :each | 
			offset >= anOffset ifTrue: [ aBlock cull: each cull: offset ].
			offset := offset + 1.
			offset >= end ifTrue: [ ^ self ] ]
]
