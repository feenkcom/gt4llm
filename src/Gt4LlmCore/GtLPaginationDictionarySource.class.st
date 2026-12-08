"
I page a dictionary as its own associations, walked with associationsDo: without a copy ({{gtMethod:GtLPaginationDictionarySource>>#itemsDo:}}). For a Dictionary that is the order of its Keys view ({{gtMethod:Dictionary>>#gtKeysFor:}}); an OrderedDictionary keeps its own order. See {{gtMethod:GtLPaginationIteratorExamples>>#dictionaryPagesWalkItsAssociations}}.

The associations are the dictionary's own, so a value changed later shows in them. As for a Set, each page walks from the start, and growing the dictionary rehashes it and can change the order; the size changed then too, so the pages warn ({{gtClass:GtLPaginationCollectionSource}}).

For the order of the Items view of a Dictionary, sorted by key asString, use {{gtClass:GtLPaginationSortedDictionarySource}}: it copies and sorts the keys when it is made.
"
Class {
	#name : #GtLPaginationDictionarySource,
	#superclass : #GtLPaginationUnindexedSource,
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #enumerating }
GtLPaginationDictionarySource >> itemsDo: aBlock [
	collection associationsDo: aBlock
]
