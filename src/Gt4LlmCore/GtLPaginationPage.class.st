"
I am one page of paginated results, as an agent gets it in JSON.

My fields: toolName, iteratorId (nil when nothing was stored), totalCount, offset, pageSize, displayedCount, nextOffset (nil on the last page), filter (the filter of the first call as normalized JSON, nil when there is no filter), warning, outputSettings ({{gtClass:GtLPaginationOutputSettings}}, those the page was made with) and items, and totalStringLimitReport ({{gtClass:GtLPaginationStringLimitReport}}) when the page exceeded the totalStringLimit of its settings; a nil one has no key ({{gtMethod:MADescription>>#beOmittedWhenNil}}).

A {{gtClass:GtLPaginationPageBuilder}} fills me. By default I decide what I keep for each item of the source ({{gtMethod:GtLPaginationPage>>#itemFor:}}): I keep the objects themselves and write them under the key items as their printStrings, cut after the itemStringLimit of my {{gtClass:GtLPaginationObjectsOutputSettings}} ({{gtMethod:GtLPaginationPage>>#itemsDescription}}, with {{gtClass:GtLPaginationStringsDescription}}).

Subclasses keep or describe their items in another way:
- {{gtClass:GtLPaginationSummariesPage}}: a summary with the class name and the printString of each item;
- {{gtClass:GtLObjectStorageListPage}}: the items of listObjectStorage, made by its page builder.

Serving me stores nothing.
"
Class {
	#name : #GtLPaginationPage,
	#superclass : #Object,
	#instVars : [
		'toolName',
		'iteratorId',
		'totalCount',
		'offset',
		'pageSize',
		'nextOffset',
		'warning',
		'filter',
		'items',
		'outputSettings',
		'totalStringLimitReport'
	],
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #accessing }
GtLPaginationPage >> addWarning: aString [
	aString ifNil: [ ^ self ].
	warning := warning ifNil: [ aString ] ifNotNil: [ warning , ' ' , aString ]
]

{ #category : #accessing }
GtLPaginationPage >> displayedCount [
	^ self items size
]

{ #category : #magritte }
GtLPaginationPage >> displayedCountDescription [
	<magritteDescription>
	^ MANumberDescription new
		label: 'Displayed count';
		accessor: #displayedCount;
		priority: 5;
		beIntegerInJsonSchema;
		beReadOnly;
		beRequired
]

{ #category : #accessing }
GtLPaginationPage >> filter [
	"The filter of the first call as normalized JSON, or nil without a filter"

	^ filter
]

{ #category : #accessing }
GtLPaginationPage >> filter: aJsonObjectOrNil [
	filter := aJsonObjectOrNil
]

{ #category : #magritte }
GtLPaginationPage >> filterDescription [
	<magritteDescription>
	^ GtLJsonObjectDescription new
		label: 'Filter';
		accessor: #filter;
		priority: 9.5;
		comment: 'The filter of the first call as normalized JSON, every parameter written out, defaults included; it can be passed again as the filter argument; null without a filter.';
		beOptional
]

{ #category : #views }
GtLPaginationPage >> gtCountsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Counts';
		priority: 2;
		items: [ {'tool' -> toolName.
				'iterator id' -> iteratorId.
				'total count' -> totalCount.
				'offset' -> offset.
				'displayed count' -> self displayedCount.
				'page size' -> pageSize.
				'next offset' -> nextOffset.
				'warning' -> warning.
				'filter' -> (filter ifNotNil: [ :aJson | NeoJSONWriter toString: aJson ]).
				'output settings' -> outputSettings.
				'total string limit report' -> totalStringLimitReport} ];
		column: 'Name' text: [ :each | each key ];
		column: 'Value' text: [ :each | each value ifNil: [ '' ] ];
		send: [ :each | each value ]
]

{ #category : #views }
GtLPaginationPage >> gtJsonFor: aView [
	"What the agent gets for me, as a JSON string; the button opens the JSON data"

	<gtView>
	^ aView textEditor
		title: 'JSON';
		priority: 3;
		text: [ NeoJSONWriter toStringPretty: self llmJsonObject ];
		aptitude: BrGlamorousCodeEditorAptitude;
		styler: JSONParser gtStyler;
		actionButtonIcon: BrGlamorousVectorIcons inspect
			label: 'JSON'
			tooltip: 'Inspect the JSON data'
			action: [ :aButton | aButton phlow spawnObject: self llmJsonObject asGtJson ]
]

{ #category : #views }
GtLPaginationPage >> gtOutputSettingsFor: aView [
	"The outputSettings I was made with"

	<gtView>
	outputSettings ifNil: [ ^ aView empty ].
	^ aView forward
		title: 'Output settings';
		priority: 4;
		object: [ outputSettings ];
		view: #gtSettingsFor:
]

{ #category : #views }
GtLPaginationPage >> gtPageFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Page';
		priority: 1;
		items: [ self items ];
		column: 'Index'
			text: [ :each :index | (offset ifNil: [ 0 ]) + index - 1 ]
			width: 60;
		column: 'Item' text: [ :each | each gtDisplayString ]
]

{ #category : #testing }
GtLPaginationPage >> isLastPage [
	^ nextOffset isNil
]

{ #category : #serializing }
GtLPaginationPage >> itemFor: anObject [
	"What I keep for anObject: the object itself, written as its printString when the JSON is made"

	^ anObject
]

{ #category : #accessing }
GtLPaginationPage >> itemStringLimit [
	"How many characters of the printString of each item an agent gets, from my GtLPaginationObjectsOutputSettings"

	^ (outputSettings
		ifNil: [ ^ GtLPaginationStringsDescription defaultStringLimit ])
		itemStringLimit
]

{ #category : #accessing }
GtLPaginationPage >> items [
	^ items ifNil: [ #() ]
]

{ #category : #accessing }
GtLPaginationPage >> items: aCollection [
	items := aCollection
]

{ #category : #magritte }
GtLPaginationPage >> itemsDescription [
	"My items as their printStrings, under the key items. Subclasses write or describe their items in another way"

	<magritteDescription>
	^ GtLPaginationStringsDescription new
		label: 'Items';
		accessor: #items;
		priority: 11;
		stringLimit: self itemStringLimit;
		beRequired;
		yourself
]

{ #category : #accessing }
GtLPaginationPage >> iteratorId [
	^ iteratorId
]

{ #category : #accessing }
GtLPaginationPage >> iteratorId: aString [
	iteratorId := aString
]

{ #category : #magritte }
GtLPaginationPage >> iteratorIdDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Iterator id';
		accessor: #iteratorId;
		priority: 2;
		comment: 'Pass it to getResultPage, with nextOffset as offset, for the next page; null when all results are in this page.';
		beOptional
]

{ #category : #serialization }
GtLPaginationPage >> llmJsonObject [
	"Me as the JSON object an LLM gets, written by my Magritte descriptions (llmRawDataViewFor:)"

	^ GtMagriteJSONDataCreationVisitor jsonObjectOf: self
]

{ #category : #'llm views' }
GtLPaginationPage >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	^ aDataView magritteObject: [ self ]
]

{ #category : #accessing }
GtLPaginationPage >> nextOffset [
	^ nextOffset
]

{ #category : #accessing }
GtLPaginationPage >> nextOffset: aNumberOrNil [
	nextOffset := aNumberOrNil
]

{ #category : #magritte }
GtLPaginationPage >> nextOffsetDescription [
	<magritteDescription>
	^ MANumberDescription new
		label: 'Next offset';
		accessor: #nextOffset;
		priority: 7;
		comment: 'The offset of the next page; null on the last page.';
		beIntegerInJsonSchema;
		beOptional
]

{ #category : #accessing }
GtLPaginationPage >> offset [
	^ offset
]

{ #category : #accessing }
GtLPaginationPage >> offset: aNumber [
	offset := aNumber
]

{ #category : #magritte }
GtLPaginationPage >> offsetDescription [
	<magritteDescription>
	^ MANumberDescription new
		label: 'Offset';
		accessor: #offset;
		priority: 4;
		beIntegerInJsonSchema;
		beRequired
]

{ #category : #accessing }
GtLPaginationPage >> omittedStringsCount [
	"The last items of the page that have no strings, because of the totalStringLimit of the outputSettings"

	^ totalStringLimitReport
		ifNil: [ 0 ]
		ifNotNil: [ :aReport | aReport omittedCount ]
]

{ #category : #accessing }
GtLPaginationPage >> outputSettings [
	^ outputSettings
]

{ #category : #accessing }
GtLPaginationPage >> outputSettings: aSettingsOrNil [
	outputSettings := aSettingsOrNil
]

{ #category : #magritte }
GtLPaginationPage >> outputSettingsDescription [
	<magritteDescription>
	^ MAToOneRelationDescription new
		label: 'Output settings';
		accessor: #outputSettings;
		priority: 12;
		classes: {GtLPaginationOutputSettings};
		comment: 'The outputSettings the page was made with; absent for a tool without them.';
		beOmittedWhenNil;
		beOptional
]

{ #category : #accessing }
GtLPaginationPage >> pageSize [
	^ pageSize
]

{ #category : #accessing }
GtLPaginationPage >> pageSize: aNumber [
	pageSize := aNumber
]

{ #category : #magritte }
GtLPaginationPage >> pageSizeDescription [
	<magritteDescription>
	^ MANumberDescription new
		label: 'Page size';
		accessor: #pageSize;
		priority: 6;
		beIntegerInJsonSchema;
		beRequired
]

{ #category : #printing }
GtLPaginationPage >> printOn: aStream [
	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		nextPutAll: (toolName ifNil: [ '' ]);
		space;
		print: self displayedCount;
		nextPutAll: ' from ';
		print: offset;
		nextPutAll: ' of ';
		print: totalCount;
		nextPutAll: (nextOffset ifNil: [ ', last' ] ifNotNil: [ ', next ' , nextOffset printString ]);
		nextPut: $)
]

{ #category : #accessing }
GtLPaginationPage >> toolName [
	^ toolName
]

{ #category : #accessing }
GtLPaginationPage >> toolName: aString [
	toolName := aString
]

{ #category : #magritte }
GtLPaginationPage >> toolNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Tool name';
		accessor: #toolName;
		priority: 1;
		comment: 'The tool that made the results.';
		beRequired
]

{ #category : #accessing }
GtLPaginationPage >> totalCount [
	^ totalCount
]

{ #category : #accessing }
GtLPaginationPage >> totalCount: aNumber [
	totalCount := aNumber
]

{ #category : #magritte }
GtLPaginationPage >> totalCountDescription [
	<magritteDescription>
	^ MANumberDescription new
		label: 'Total count';
		accessor: #totalCount;
		priority: 3;
		comment: 'All the results, exactly: nothing is cut.';
		beIntegerInJsonSchema;
		beRequired
]

{ #category : #accessing }
GtLPaginationPage >> totalStringLimitReport [
	^ totalStringLimitReport
]

{ #category : #accessing }
GtLPaginationPage >> totalStringLimitReport: aReportOrNil [
	totalStringLimitReport := aReportOrNil
]

{ #category : #magritte }
GtLPaginationPage >> totalStringLimitReportDescription [
	<magritteDescription>
	^ MAToOneRelationDescription new
		label: 'Total string limit report';
		accessor: #totalStringLimitReport;
		priority: 13;
		classes: {GtLPaginationStringLimitReport};
		comment: 'Present only when the strings of the items exceeded the totalStringLimit of the outputSettings.';
		beOmittedWhenNil;
		beOptional
]

{ #category : #accessing }
GtLPaginationPage >> warning [
	^ warning
]

{ #category : #accessing }
GtLPaginationPage >> warning: aStringOrNil [
	warning := aStringOrNil
]

{ #category : #magritte }
GtLPaginationPage >> warningDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Warning';
		accessor: #warning;
		priority: 8;
		beOptional
]
