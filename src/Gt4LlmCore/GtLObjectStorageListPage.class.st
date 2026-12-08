"
I am a page of listObjectStorage. My items are {{gtClass:GtLObjectStorageListItem}}s, and {{gtClass:GtLObjectStorageRemovedListItem}}s for the objects removed after the listing was made.

Besides totalCount, the number of matching objects, I have storageObjectCount: all the objects in the storage when the listing was made, iterators included; and includeIterators, whether the iterators of paged results are listed.
"
Class {
	#name : #GtLObjectStorageListPage,
	#superclass : #GtLPaginationPage,
	#instVars : [
		'storageObjectCount',
		'includeIterators'
	],
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #accessing }
GtLObjectStorageListPage >> includeIterators [
	^ includeIterators
]

{ #category : #accessing }
GtLObjectStorageListPage >> includeIterators: aBoolean [
	includeIterators := aBoolean
]

{ #category : #magritte }
GtLObjectStorageListPage >> includeIteratorsDescription [
	<magritteDescription>
	^ MABooleanDescription new
		label: 'Include iterators';
		accessor: #includeIterators;
		priority: 9.7;
		comment: 'Whether the iterators of paged results are listed: the includeIterators argument of the first call.';
		beRequired
]

{ #category : #magritte }
GtLObjectStorageListPage >> itemsDescription [
	<magritteDescription>
	^ MAToManyRelationDescription new
		label: 'Items';
		accessor: #items;
		priority: 11;
		classes: {GtLObjectStorageListItem.
				GtLObjectStorageRemovedListItem};
		beRequired
]

{ #category : #accessing }
GtLObjectStorageListPage >> storageObjectCount [
	^ storageObjectCount
]

{ #category : #accessing }
GtLObjectStorageListPage >> storageObjectCount: aNumber [
	storageObjectCount := aNumber
]

{ #category : #magritte }
GtLObjectStorageListPage >> storageObjectCountDescription [
	<magritteDescription>
	^ MANumberDescription new
		label: 'Storage object count';
		accessor: #storageObjectCount;
		priority: 10;
		comment: 'All the objects in the storage when the listing was made, iterators included; totalCount counts the ones that match the filter.';
		beIntegerInJsonSchema;
		beRequired
]
