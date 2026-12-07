"
I read the items of a collection as it is, without a copy, for a {{gtClass:GtLPaginationIterator}}. I am abstract: each subclass reads one kind of collection.
- {{gtClass:GtLPaginationSequenceableSource}}: with at:, such as an Array, an OrderedCollection or an Interval;
- {{gtClass:GtLPaginationUnindexedSource}}: with do:, such as a Set or a Bag;
- {{gtClass:GtLPaginationDictionarySource}}: the associations of a dictionary, with associationsDo:;
- {{gtClass:GtLPaginationSortedDictionarySource}}: the associations sorted by key, from a copy of the keys.

Each page reads the collection as it is now, so a later page can show items that moved, or miss some. I keep the size of the collection when I was made: once it differs, each page has my {{gtMethod:GtLPaginationCollectionSource>>#changeWarning}}. An item replaced in place keeps the size, so it is not noticed. A stored iterator keeps its collection alive until the iterator expires.

For pages that do not change, page a copy instead: {{gtMethod:Collection>>#asGtLPaginationSnapshot}}.
"
Class {
	#name : #GtLPaginationCollectionSource,
	#superclass : #GtLPaginationSource,
	#instVars : [
		'collection',
		'initialSize'
	],
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #testing }
GtLPaginationCollectionSource class >> isAbstract [
	^ self = GtLPaginationCollectionSource
]

{ #category : #'instance creation' }
GtLPaginationCollectionSource class >> on: aCollection [
	^ self new initializeOn: aCollection
]

{ #category : #accessing }
GtLPaginationCollectionSource >> changeWarning [
	"Only a change of size is noticed: an item replaced in place is not"

	| size |
	size := collection size.
	size = initialSize ifTrue: [ ^ nil ].
	^ 'The collection changed since the iterator was made: it has '
		, size printString , ' ' , ('item' asPluralBasedOn: size) , ', it had '
		, initialSize printString
		, '. Items may have moved or been skipped between pages.'
]

{ #category : #accessing }
GtLPaginationCollectionSource >> collection [
	^ collection
]

{ #category : #accessing }
GtLPaginationCollectionSource >> initialSize [
	^ initialSize
]

{ #category : #initialization }
GtLPaginationCollectionSource >> initializeOn: aCollection [
	collection := aCollection.
	initialSize := aCollection size
]

{ #category : #accessing }
GtLPaginationCollectionSource >> size [
	^ collection size
]
