"
I am a copy of the items that a {{gtClass:GtLPaginationIterator}} pages: the same page call gives the same page, whatever happens to the source of the items.

- items: copied into an Array when I am made ({{gtMethod:GtLPaginationSnapshot class>>#withAll:}}).
- sourceCount: optionally, how many candidates they were chosen from, such as all the stored objects before the filter ({{gtMethod:GtLPaginationSnapshot class>>#withAll:sourceCount:}}).

listObjectStorage pages a snapshot of the ids of the stored objects ({{gtMethod:GtLToolForObjectStorageList>>#snapshotOf:matching:}}). A collection gives its snapshot with {{gtMethod:Collection>>#asGtLPaginationSnapshot}}, in the order of its Items view; to page it without a copy, see {{gtClass:GtLPaginationCollectionSource}}.
"
Class {
	#name : #GtLPaginationSnapshot,
	#superclass : #GtLPaginationSource,
	#instVars : [
		'items',
		'sourceCount'
	],
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #'instance creation' }
GtLPaginationSnapshot class >> withAll: aCollection [
	"Always a copy, of any collection: asArray answers an Array itself, which may change later, and Array withAll: needs an indexable collection"

	^ self new
		items: (Array
				new: aCollection size
				streamContents: [ :aStream | aCollection do: [ :each | aStream nextPut: each ] ])
]

{ #category : #'instance creation' }
GtLPaginationSnapshot class >> withAll: aCollection sourceCount: aNumber [
	"aNumber counts the source the items were chosen from, such as all the stored objects before the filter"

	^ (self withAll: aCollection)
		sourceCount: aNumber;
		yourself
]

{ #category : #converting }
GtLPaginationSnapshot >> asGtLPaginationSnapshot [
	^ self
]

{ #category : #accessing }
GtLPaginationSnapshot >> items [
	^ items
]

{ #category : #accessing }
GtLPaginationSnapshot >> items: anArray [
	items := anArray
]

{ #category : #enumerating }
GtLPaginationSnapshot >> itemsFromOffset: anOffset count: aCount do: aBlock [
	"Evaluate aBlock with at most aCount of my items, from the 0-based anOffset. aBlock can also take the offset of each item"

	anOffset + 1
		to: (anOffset + aCount min: items size)
		do: [ :anIndex | aBlock cull: (items at: anIndex) cull: anIndex - 1 ]
]

{ #category : #accessing }
GtLPaginationSnapshot >> size [
	^ items size
]

{ #category : #accessing }
GtLPaginationSnapshot >> sourceCount [
	^ sourceCount
]

{ #category : #accessing }
GtLPaginationSnapshot >> sourceCount: aNumber [
	sourceCount := aNumber
]
