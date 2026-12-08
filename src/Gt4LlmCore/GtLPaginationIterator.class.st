"
I serve, page by page, the results of one tool call or of a collection.

- My paginationSource, a {{gtClass:GtLPaginationSource}}, holds the items. {{gtMethod:GtLPaginationIterator class>>#paginationSource:pageBuilder:}} converts a collection with asGtLPaginationSource: it is read as it is, without a copy. A tool whose pages must not change, such as listObjectStorage, gives me a {{gtClass:GtLPaginationSnapshot}}.
- My {{gtClass:GtLPaginationPageBuilder}} builds each page; I ask for it in {{gtMethod:GtLPaginationIterator>>#pageFromOffset:size:}}, one page at a time (inside my mutex). Pages start at an offset, not at a page number: a page can end early, and the page size can change between calls.
- I am stored in the object storage only when the results do not fit in the first page: see {{gtMethod:GtLPaginationIterator>>#firstPageWithSize:storedIn:reason:}}. getResultPage ({{gtClass:GtLToolForResultPage}}) then serves the other pages.

I keep the page size of the first page, used when a later call gives none, and, for my views, the position after the last page served and the number of pages served. {{gtMethod:GtLPaginationIterator>>#summary}} is what an agent sees of me.
"
Class {
	#name : #GtLPaginationIterator,
	#superclass : #Object,
	#instVars : [
		'position',
		'pagesServed',
		'pageSize',
		'mutex',
		'iteratorId',
		'pageBuilder',
		'paginationSource'
	],
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #'instance creation' }
GtLPaginationIterator class >> on: aCollection [
	"An iterator over aCollection with the default page builder, as code makes one for getResultPage: an agent evaluates it and pages it with the objectId of the result"

	^ self paginationSource: aCollection pageBuilder: GtLPaginationPageBuilder new
]

{ #category : #'instance creation' }
GtLPaginationIterator class >> paginationSource: aCollectionOrSource pageBuilder: aPageBuilder [
	"A collection is converted with asGtLPaginationSource: it is read as it is, without a copy. Pass aCollection asGtLPaginationSnapshot for pages that do not change"

	^ self new
		initializeWithPaginationSource: aCollectionOrSource asGtLPaginationSource
		pageBuilder: aPageBuilder
]

{ #category : #pages }
GtLPaginationIterator >> firstPageWithSize: aPageSizeOrNil storedIn: anObjectStorageOrNil reason: aReason [
	"Return my first page. I am stored, once, only when my results do not fit in it"

	| page |
	page := self pageFromOffset: 0 size: aPageSizeOrNil.
	pageSize := page pageSize.
	page isLastPage ifTrue: [ ^ page ].
	anObjectStorageOrNil
		ifNil: [ ^ page
				addWarning: 'There is no object storage to keep the other pages.';
				yourself ].
	iteratorId := anObjectStorageOrNil addIterator: self reason: aReason.
	^ page
		iteratorId: iteratorId;
		yourself
]

{ #category : #views }
GtLPaginationIterator >> gtItemsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Items';
		priority: 2;
		items: [ paginationSource asArray ];
		column: 'Offset'
			text: [ :each :index | 
				index - 1 = position
					ifTrue: [ (index - 1) printString asRopedText bold , ' <- position' asRopedText ]
					ifFalse: [ (index - 1) printString ] ]
			width: 120;
		column: 'Item' text: [ :each | pageBuilder displayStringOf: each ]
]

{ #category : #views }
GtLPaginationIterator >> gtSummaryFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Summary';
		priority: 3;
		items: [ self summary associations ];
		column: 'Name' text: [ :each | each key ];
		column: 'Value' text: [ :each | each value ifNil: [ '' ] ];
		send: [ :each | each value ]
]

{ #category : #initialization }
GtLPaginationIterator >> initializeWithPaginationSource: aPaginationSource pageBuilder: aPageBuilder [
	paginationSource := aPaginationSource.
	pageBuilder := aPageBuilder.
	position := 0.
	pagesServed := 0.
	mutex := Mutex new
]

{ #category : #accessing }
GtLPaginationIterator >> iteratorId [
	^ iteratorId
]

{ #category : #accessing }
GtLPaginationIterator >> iteratorId: aString [
	"The id under which the storage keeps me. A page call gives it to its pages, so that an iterator stored another way also answers its id"

	iteratorId := aString
]

{ #category : #'llm views' }
GtLPaginationIterator >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	^ aDataView
		title: 'Iterator';
		jsonData: [ self summary ]
]

{ #category : #accessing }
GtLPaginationIterator >> mutex [
	^ mutex ifNil: [ mutex := Mutex new ]
]

{ #category : #accessing }
GtLPaginationIterator >> pageBuilder [
	^ pageBuilder
]

{ #category : #pages }
GtLPaginationIterator >> pageFromOffset: anOffset size: aPageSizeOrNil [
	"Return the page from anOffset, with the outputSettings of my page builder"

	^ self
		pageFromOffset: anOffset
		size: aPageSizeOrNil
		outputSettings: nil
]

{ #category : #accessing }
GtLPaginationIterator >> pageFromOffset: anOffset size: aPageSizeOrNil outputSettings: aResolvedSettingsOrNil [
	"Return the page from anOffset. Without a page size, the one of the first call; without outputSettings, those of my page builder: settings given apply to this page only. Pages asked for in parallel are built one at a time"

	^ self mutex
		critical: [ | builder page size |
			builder := aResolvedSettingsOrNil
					ifNil: [ pageBuilder ]
					ifNotNil: [ pageBuilder withOutputSettings: aResolvedSettingsOrNil ].
			page := builder newPage.
			size := aPageSizeOrNil
					ifNil: [ self pageSize ]
					ifNotNil: [ builder pageSizeFor: aPageSizeOrNil on: page ].
			builder
				fill: page
				from: paginationSource
				offset: anOffset
				size: size.
			page iteratorId: iteratorId.
			position := page nextOffset ifNil: [ self totalCount ].
			pagesServed := pagesServed + 1.
			page ]
]

{ #category : #accessing }
GtLPaginationIterator >> pageSize [
	"The clamped page size of the first call, used by page calls without a page size"

	^ pageSize ifNil: [ pageBuilder defaultPageSize ]
]

{ #category : #accessing }
GtLPaginationIterator >> pagesServed [
	^ pagesServed
]

{ #category : #accessing }
GtLPaginationIterator >> paginationSource [
	^ paginationSource
]

{ #category : #accessing }
GtLPaginationIterator >> position [
	^ position
]

{ #category : #printing }
GtLPaginationIterator >> printOn: aStream [
	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		nextPutAll: (self toolName ifNil: [ '' ]);
		space;
		print: position;
		nextPut: $/;
		print: self totalCount;
		nextPutAll: ', ';
		print: pagesServed;
		space;
		nextPutAll: ('page' asPluralBasedOn: pagesServed);
		nextPutAll: ' served)'
]

{ #category : #accessing }
GtLPaginationIterator >> summary [
	"What I iterate and where I am, in short; the filter as the pages give it"

	^ OrderedDictionary new
		at: 'iteratorId' put: iteratorId;
		at: 'toolName' put: self toolName;
		at: 'filter' put: pageBuilder filterJsonObject;
		at: 'outputSettings'
			put: (pageBuilder outputSettings ifNotNil: [ :aSettings | aSettings echoString ]);
		at: 'totalCount' put: self totalCount;
		at: 'position' put: position;
		at: 'pagesServed' put: pagesServed;
		at: 'pageSize' put: self pageSize;
		at: 'maximumPageSize' put: pageBuilder maximumPageSize;
		yourself
]

{ #category : #accessing }
GtLPaginationIterator >> toolName [
	^ pageBuilder toolName
]

{ #category : #accessing }
GtLPaginationIterator >> totalCount [
	^ paginationSource size
]
