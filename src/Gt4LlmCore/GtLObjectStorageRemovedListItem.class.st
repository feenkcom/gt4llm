"
I am an object in a listObjectStorage page that was removed from the storage after the listing was made: its id is in the snapshot of the listing, but the object was gone when its page was served (the storage was cleared, an iterator expired, or the object was removed by hand). An agent gets only my objectId and removed: true.
"
Class {
	#name : #GtLObjectStorageRemovedListItem,
	#superclass : #Object,
	#instVars : [
		'objectId'
	],
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #'instance creation' }
GtLObjectStorageRemovedListItem class >> objectId: aString [
	^ self new initializeObjectId: aString
]

{ #category : #strings }
GtLObjectStorageRemovedListItem >> cutStringsToFit: aLimit [
	"I have no strings"

	
]

{ #category : #initialization }
GtLObjectStorageRemovedListItem >> initializeObjectId: aString [
	objectId := aString
]

{ #category : #views }
GtLObjectStorageRemovedListItem >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	^ aDataView magritteObject: [ self ]
]

{ #category : #accessing }
GtLObjectStorageRemovedListItem >> objectId [
	^ objectId
]

{ #category : #magritte }
GtLObjectStorageRemovedListItem >> objectIdDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Object id';
		accessor: #objectId;
		priority: 1;
		beRequired
]

{ #category : #strings }
GtLObjectStorageRemovedListItem >> omitStrings [
	"I have no strings"

	
]

{ #category : #printing }
GtLObjectStorageRemovedListItem >> printOn: aStream [
	aStream
		nextPutAll: (objectId ifNil: [ '' ]);
		nextPutAll: ' removed'
]

{ #category : #accessing }
GtLObjectStorageRemovedListItem >> removed [
	^ true
]

{ #category : #magritte }
GtLObjectStorageRemovedListItem >> removedDescription [
	<magritteDescription>
	^ MABooleanDescription new
		label: 'Removed';
		accessor: #removed;
		priority: 2;
		beReadOnly;
		beRequired
]

{ #category : #strings }
GtLObjectStorageRemovedListItem >> stringsSize [
	^ 0
]
