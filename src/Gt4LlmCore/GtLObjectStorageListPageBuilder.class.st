"
I build the pages of listObjectStorage ({{gtClass:GtLToolForObjectStorageList}}).

My snapshot holds the ids of the matching objects, most recent first, and counts all the stored objects ({{gtMethod:GtLToolForObjectStorageList>>#snapshotOf:matching:}}). I look each id up only when its page is served ({{gtMethod:GtLObjectStorageListPageBuilder>>#serializeItem:on:}}), so the printString shown is the current one, and an object removed since is a {{gtClass:GtLObjectStorageRemovedListItem}}, with only its id.

My {{gtClass:GtLObjectStorageAgentFilter}} is only echoed in the pages; it was applied when the snapshot was made. My {{gtClass:GtLObjectStorageOutputSettings}}, the defaults when none are given, cut the strings of the items ({{gtMethod:GtLObjectStorageListPageBuilder>>#itemOf:id:}}) and limit them per page.
"
Class {
	#name : #GtLObjectStorageListPageBuilder,
	#superclass : #GtLPaginationPageBuilder,
	#instVars : [
		'objectStorage',
		'filter'
	],
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #pages }
GtLObjectStorageListPageBuilder >> addExtrasTo: aPage from: aPaginationSource [
	aPage
		storageObjectCount: aPaginationSource sourceCount;
		includeIterators: self filter includeIterators
]

{ #category : #accessing }
GtLObjectStorageListPageBuilder >> defaultOutputSettings [
	^ GtLObjectStorageOutputSettings new
]

{ #category : #pages }
GtLObjectStorageListPageBuilder >> displayStringOf: anObjectId [
	"One short line per id for the iterator's Items view: long multi-line reasons make the view slow to render"

	^ objectStorage
		storedObjectAt: anObjectId
		ifPresent: [ :aStoredObject | 
			anObjectId , ' ' , aStoredObject reasonKind , ' '
				, (aStoredObject storedValuePrintStringLimitedTo: 60) withSeparatorsCompacted ]
		ifAbsent: [ anObjectId , ' removed' ]
]

{ #category : #accessing }
GtLObjectStorageListPageBuilder >> filter [
	^ filter ifNil: [ filter := GtLObjectStorageAgentFilter new ]
]

{ #category : #accessing }
GtLObjectStorageListPageBuilder >> filter: aFilter [
	filter := aFilter
]

{ #category : #accessing }
GtLObjectStorageListPageBuilder >> filterJsonObject [
	^ self filter jsonObject
]

{ #category : #accessing }
GtLObjectStorageListPageBuilder >> filterString [
	self filter hasConditions ifFalse: [ ^ nil ].
	^ self filter echoString
]

{ #category : #pages }
GtLObjectStorageListPageBuilder >> itemOf: aStoredObject id: anObjectId [
	"The strings are cut by the limits of my outputSettings, the item keeps aStoredObject for its full strings"

	| settings |
	settings := self outputSettings.
	^ GtLObjectStorageListItem new
		storedObject: aStoredObject;
		objectId: anObjectId;
		sequenceNumber: aStoredObject sequenceNumber;
		objectClassName: aStoredObject storedValueClass name;
		objectValueString: (self valueStringOf: aStoredObject limitedTo: settings objectValueStringLimit);
		reasonString: (self reasonStringOf: aStoredObject limitedTo: settings reasonStringLimit);
		reasonKind: aStoredObject reasonKind;
		yourself
]

{ #category : #pages }
GtLObjectStorageListPageBuilder >> newPage [
	^ GtLObjectStorageListPage new
]

{ #category : #accessing }
GtLObjectStorageListPageBuilder >> objectStorage [
	^ objectStorage
]

{ #category : #accessing }
GtLObjectStorageListPageBuilder >> objectStorage: aStorage [
	objectStorage := aStorage
]

{ #category : #private }
GtLObjectStorageListPageBuilder >> reasonStringOf: aStoredObject limitedTo: aLimit [
	"The reason with at most aLimit characters; nil for 0"

	aLimit = 0 ifTrue: [ ^ nil ].
	^ GtLPaginationOutputSettings cut: aStoredObject safeReasonString to: aLimit
]

{ #category : #pages }
GtLObjectStorageListPageBuilder >> serializeItem: anObjectId on: aPage [
	"An object removed since the listing was made has only its id"

	^ objectStorage
		storedObjectAt: anObjectId
		ifPresent: [ :aStoredObject | self itemOf: aStoredObject id: anObjectId ]
		ifAbsent: [ GtLObjectStorageRemovedListItem objectId: anObjectId ]
]

{ #category : #private }
GtLObjectStorageListPageBuilder >> valueStringOf: aStoredObject limitedTo: aLimit [
	"The printString of the value with at most aLimit characters; nil for 0. The replacement for a value that fails to print is cut too"

	aLimit = 0 ifTrue: [ ^ nil ].
	^ GtLPaginationOutputSettings
		cut: (aStoredObject storedValuePrintStringLimitedTo: aLimit)
		to: aLimit
]
