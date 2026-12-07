"
I am the items that a {{gtClass:GtLPaginationIterator}} pages. I am abstract.

Pages get my items only through {{gtMethod:GtLPaginationSource>>#size}} and {{gtMethod:GtLPaginationSource>>#itemsFromOffset:count:do:}}, which also gives the offset of each item to a block that takes it. A subclass can therefore keep the items in any form, such as {{gtClass:GtLPaginationRangeSourceFixture}}, which keeps only their count.

There are two kinds of sources:
- a copy, {{gtClass:GtLPaginationSnapshot}}: the same page call gives the same page;
- a collection read as it is, without a copy ({{gtClass:GtLPaginationCollectionSource}}): each page shows the collection as it is now, and {{gtMethod:GtLPaginationSource>>#changeWarning}} tells the page when it changed.

A collection chooses its source with {{gtMethod:Collection>>#asGtLPaginationSource}}, and its copy with {{gtMethod:Collection>>#asGtLPaginationSnapshot}}. Both list the items in the order of the collection's Items view, so offset n is row n of what a user sees in GT.

I print only my size, so that inspecting an iterator through the tools does not answer every item.
"
Class {
	#name : #GtLPaginationSource,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #testing }
GtLPaginationSource class >> isAbstract [
	^ self = GtLPaginationSource
]

{ #category : #converting }
GtLPaginationSource >> asArray [
	"All my items, through the same hook as the pages, for the views"

	^ Array
		new: self size
		streamContents: [ :aStream | 
			self
				itemsFromOffset: 0
				count: self size
				do: [ :each | aStream nextPut: each ] ]
]

{ #category : #converting }
GtLPaginationSource >> asGtLPaginationSnapshot [
	"A copy of my items, in my order"

	^ GtLPaginationSnapshot withAll: self asArray
]

{ #category : #converting }
GtLPaginationSource >> asGtLPaginationSource [
	^ self
]

{ #category : #accessing }
GtLPaginationSource >> changeWarning [
	"A warning for each page when my items may differ from the first page's, or nil"

	^ nil
]

{ #category : #views }
GtLPaginationSource >> gtItemsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Items';
		priority: 1;
		items: [ self asArray ];
		column: 'Offset'
			text: [ :each :index | index - 1 ]
			width: 60;
		column: 'Item' text: [ :each | each gtDisplayString ]
]

{ #category : #enumerating }
GtLPaginationSource >> itemsFromOffset: anOffset count: aCount do: aBlock [
	"Evaluate aBlock with at most aCount of my items, from the 0-based anOffset, in my order. aBlock can also take the offset of each item"

	^ self subclassResponsibility
]

{ #category : #printing }
GtLPaginationSource >> printOn: aStream [
	aStream
		print: self size;
		space;
		nextPutAll: ('item' asPluralBasedOn: self size)
]

{ #category : #accessing }
GtLPaginationSource >> size [
	"How many items there are now"

	^ self subclassResponsibility
]

{ #category : #accessing }
GtLPaginationSource >> sourceCount [
	"How many candidates my items were chosen from, or nil when they were not chosen"

	^ nil
]
