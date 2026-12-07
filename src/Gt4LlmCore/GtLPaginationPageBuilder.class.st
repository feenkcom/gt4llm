"
I build the pages of one paginated tool. A {{gtClass:GtLPaginationIterator}} asks me for each page and gives me its {{gtClass:GtLPaginationSource}}; I fill the page in {{gtMethod:GtLPaginationPageBuilder>>#fill:from:offset:size:}}, with the warning of the source when it changed.

Subclasses decide:
- the page class: {{gtMethod:GtLPaginationPageBuilder>>#newPage}};
- how an item of the source becomes a page item: {{gtMethod:GtLPaginationPageBuilder>>#serializeItem:on:}};
- the default and maximum page size: {{gtMethod:GtLPaginationPageBuilder>>#defaultPageSize}}, {{gtMethod:GtLPaginationPageBuilder>>#maximumPageSize}};
- the extra fields of a page: {{gtMethod:GtLPaginationPageBuilder>>#addExtrasTo:from:}};
- the class of their outputSettings: {{gtMethod:GtLPaginationPageBuilder>>#defaultOutputSettings}}.

My outputSettings ({{gtClass:GtLPaginationOutputSettings}}) say how much text the items have; every page shows them, and getResultPage can change them for one page ({{gtMethod:GtLPaginationPageBuilder>>#withOutputSettings:}}). By default they are {{gtClass:GtLPaginationObjectsOutputSettings}}, whose itemStringLimit cuts the printString of each item. Settings with a totalStringLimit leave the strings of the last items of a page out, and nextOffset then points to the first of those items ({{gtMethod:GtLPaginationPageBuilder>>#applyTotalStringLimitTo:on:}}); the items of such a builder answer stringsSize, omitStrings and cutStringsToFit:.

I do not choose the items: the tool does, when it makes the source. I know the name of that tool; the iterator knows no tools.

By default the page itself decides what it keeps for each item ({{gtMethod:GtLPaginationPage>>#itemFor:}}) and how an agent gets it, so the class of my pages ({{gtMethod:GtLPaginationPageBuilder>>#paginationPageClass}}) is the format: {{gtClass:GtLPaginationPage}} keeps the objects and writes their printStrings; {{gtClass:GtLPaginationSummariesPage}} keeps a summary of each, with its class name and printString. My view lists my {{gtMethod:GtLPaginationPageBuilder>>#summaryAttributes}}.
"
Class {
	#name : #GtLPaginationPageBuilder,
	#superclass : #Object,
	#instVars : [
		'toolName',
		'paginationPageClass',
		'outputSettings'
	],
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #arguments }
GtLPaginationPageBuilder class >> pageSizeArgumentDescriptionFor: aPluralNoun [
	^ MANumberDescription new
		label: 'Page size';
		accessor: #pageSize;
		comment: (self pageSizeHelpFor: aPluralNoun);
		beIntegerInJsonSchema;
		min: 1;
		beOptional
]

{ #category : #arguments }
GtLPaginationPageBuilder class >> pageSizeHelpFor: aPluralNoun [
	^ 'The maximum number of ' , aPluralNoun , ' in the first page. Defaults to '
		, self new defaultPageSize printString , ', at most '
		, self new maximumPageSize printString
		, '; a larger value is clamped and the page has a warning.'
]

{ #category : #pages }
GtLPaginationPageBuilder >> addExtrasTo: aPage from: aPaginationSource [
	"Subclasses set the extra fields of their pages"

	
]

{ #category : #building }
GtLPaginationPageBuilder >> applyTotalStringLimitTo: pageItems on: aPage [
	"When the strings of pageItems exceed the totalStringLimit of my outputSettings, the first item keeps its strings, cut to fit, the items from the first one that does not fit on keep none, and aPage gets a report. Following nextOffset then always moves on"

	| limit needed firstOmitted |
	limit := self totalStringLimit ifNil: [ ^ self ].
	self checkItemsHaveStrings: pageItems.
	needed := self stringsSizeOf: pageItems.
	needed <= limit ifTrue: [ ^ self ].
	pageItems first cutStringsToFit: limit.
	firstOmitted := self indexOfFirstItemNotFitting: pageItems in: limit.
	(pageItems allButFirst: firstOmitted - 1) do: [ :each | each omitStrings ].
	aPage
		totalStringLimitReport: (GtLPaginationStringLimitReport new
				limit: limit;
				neededCharacters: needed;
				returnedCharacters: (self stringsSizeOf: pageItems);
				omittedCount: pageItems size - firstOmitted + 1;
				yourself)
]

{ #category : #building }
GtLPaginationPageBuilder >> checkItemsHaveStrings: pageItems [
	"The items of a builder with a totalStringLimit answer stringsSize, omitStrings and cutStringsToFit:"

	(pageItems allSatisfy: [ :each | each respondsTo: #stringsSize ])
		ifFalse: [ self
				error: 'A totalStringLimit needs page items with strings (stringsSize, omitStrings and cutStringsToFit:), as made by '
						, self class name , '>>#serializeItem:on:' ]
]

{ #category : #accessing }
GtLPaginationPageBuilder >> defaultOutputSettings [
	"The settings of my pages when none are given: my pages, by default, have objects as items"

	^ GtLPaginationObjectsOutputSettings new
]

{ #category : #accessing }
GtLPaginationPageBuilder >> defaultPageSize [
	^ 20
]

{ #category : #pages }
GtLPaginationPageBuilder >> displayStringOf: anItem [
	^ anItem gtDisplayString
]

{ #category : #pages }
GtLPaginationPageBuilder >> fill: aPage from: aPaginationSource offset: anOffset size: aSize [
	"An offset past the end gives an empty page without nextOffset. An offset read from JSON can be a Float, such as 3.0. The page gets its outputSettings first, as it may use them to make its items. nextOffset points to the first item that has no strings because of the totalStringLimit, if any"

	| total start pageItems end |
	aPage outputSettings: self outputSettings.
	total := aPaginationSource size.
	start := (anOffset ifNil: [ 0 ]) asInteger max: 0.
	pageItems := start >= total
			ifTrue: [ #() ]
			ifFalse: [ self
					itemsFrom: aPaginationSource
					offset: start
					count: aSize
					on: aPage ].
	end := start + pageItems size - aPage omittedStringsCount.
	aPage
		toolName: toolName;
		totalCount: total;
		offset: start;
		pageSize: aSize;
		items: (Array withAll: pageItems);
		nextOffset: (end < total ifTrue: [ end ] ifFalse: [ nil ]);
		filter: self filterJsonObject.
	aPaginationSource changeWarning
		ifNotNil: [ :aWarning | aPage addWarning: aWarning ].
	self addExtrasTo: aPage from: aPaginationSource.
	^ aPage
]

{ #category : #accessing }
GtLPaginationPageBuilder >> filterJsonObject [
	"The filter as normalized JSON, for the pages; nil when there is none"

	^ nil
]

{ #category : #accessing }
GtLPaginationPageBuilder >> filterString [
	"The filter in words, for print strings, views and the summary of an iterator; nil when there is none"

	^ nil
]

{ #category : #views }
GtLPaginationPageBuilder >> gtOutputSettingsFor: aView [
	"The outputSettings of my pages, unless getResultPage changes them for one page"

	<gtView>
	^ aView forward
		title: 'Output settings';
		priority: 2;
		object: [ self outputSettings ];
		view: #gtSettingsFor:
]

{ #category : #views }
GtLPaginationPageBuilder >> gtPageBuilderFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Page builder';
		priority: 1;
		items: [ self summaryAttributes ];
		column: 'Name' text: [ :each | each key ];
		column: 'Value' text: [ :each | each value ifNil: [ '' ] ];
		send: [ :each | each value ]
]

{ #category : #building }
GtLPaginationPageBuilder >> indexOfFirstItemNotFitting: pageItems in: aLimit [
	"The index of the first item whose strings do not fit in aLimit after the strings of the items before it; one past the last item when they all fit"

	| total |
	total := 0.
	pageItems
		withIndexDo: [ :each :index | 
			total := total + each stringsSize.
			total > aLimit ifTrue: [ ^ index ] ].
	^ pageItems size + 1
]

{ #category : #pages }
GtLPaginationPageBuilder >> itemsFrom: aPaginationSource offset: anOffset count: aCount on: aPage [
	"Return the serialized items of the page, within the totalStringLimit of my outputSettings, if any"

	| pageItems |
	pageItems := OrderedCollection new.
	aPaginationSource
		itemsFromOffset: anOffset
		count: aCount
		do: [ :each | pageItems add: (self serializeItem: each on: aPage) ].
	self applyTotalStringLimitTo: pageItems on: aPage.
	^ pageItems
]

{ #category : #accessing }
GtLPaginationPageBuilder >> maximumPageSize [
	^ 200
]

{ #category : #pages }
GtLPaginationPageBuilder >> newPage [
	^ self paginationPageClass new
]

{ #category : #accessing }
GtLPaginationPageBuilder >> outputSettings [
	"My GtLPaginationOutputSettings, resolved; the defaults of my pages when none were given"

	^ outputSettings
		ifNil: [ outputSettings := self defaultOutputSettings
					resolvedWithWarningsDo: [ :aWarning |  ] ]
]

{ #category : #accessing }
GtLPaginationPageBuilder >> outputSettings: aSettingsOrNil [
	"Settings given by code are resolved here: limits not given get their defaults, values out of range are clamped without a warning"

	outputSettings := aSettingsOrNil
			ifNotNil: [ :aSettings | aSettings resolvedWithWarningsDo: [ :aWarning |  ] ]
]

{ #category : #pages }
GtLPaginationPageBuilder >> pageSizeFor: aPageSizeOrNil on: aPage [
	"Return the page size to use; nil asks for the default. Values above the maximum are clamped, and the page says so. A size below 1 becomes 1, so that a tool without a schema minimum cannot make a client loop on empty pages"

	| size |
	aPageSizeOrNil ifNil: [ ^ self defaultPageSize ].
	size := aPageSizeOrNil isNumber
			ifTrue: [ aPageSizeOrNil asInteger ]
			ifFalse: [ self defaultPageSize ].
	size < 1 ifTrue: [ ^ 1 ].
	size > self maximumPageSize
		ifTrue: [ aPage
				addWarning: 'pageSize ' , aPageSizeOrNil printString , ' is above the maximum '
						, self maximumPageSize printString , ': '
						, self maximumPageSize printString , ' was used.'.
			^ self maximumPageSize ].
	^ size
]

{ #category : #accessing }
GtLPaginationPageBuilder >> paginationPageClass [
	"The class of my pages, which decides what they keep for each item and how an agent gets it: GtLPaginationPage writes their printStrings"

	^ paginationPageClass ifNil: [ GtLPaginationPage ]
]

{ #category : #accessing }
GtLPaginationPageBuilder >> paginationPageClass: aPaginationPageClass [
	paginationPageClass := aPaginationPageClass
]

{ #category : #printing }
GtLPaginationPageBuilder >> printOn: aStream [
	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		nextPutAll: (toolName ifNil: [ '' ]);
		nextPut: $)
]

{ #category : #pages }
GtLPaginationPageBuilder >> serializeItem: anItem on: aPage [
	"What aPage keeps for anItem of the source: by default, what the page itself chooses"

	^ aPage itemFor: anItem
]

{ #category : #building }
GtLPaginationPageBuilder >> stringsSizeOf: pageItems [
	^ pageItems inject: 0 into: [ :aSum :each | aSum + each stringsSize ]
]

{ #category : #accessing }
GtLPaginationPageBuilder >> summaryAttributes [
	"Answer a collection of key/value attributes that can simply be listed as a summary of the receiver"

	^ {'tool' -> toolName.
		'filter' -> self filterString.
		'page class' -> self newPage class.
		'output settings' -> self outputSettings.
		'default page size' -> self defaultPageSize.
		'maximum page size' -> self maximumPageSize}
]

{ #category : #accessing }
GtLPaginationPageBuilder >> toolName [
	^ toolName
]

{ #category : #accessing }
GtLPaginationPageBuilder >> toolName: aString [
	toolName := aString
]

{ #category : #accessing }
GtLPaginationPageBuilder >> totalStringLimit [
	"The most characters of the strings of the items of a page, or nil"

	^ self outputSettings ifNotNil: [ :aSettings | aSettings totalStringLimit ]
]

{ #category : #accessing }
GtLPaginationPageBuilder >> withOutputSettings: aResolvedSettings [
	"A copy of me that builds pages with aResolvedSettings, such as the outputSettings that getResultPage gives for one page"

	^ self copy
		outputSettings: aResolvedSettings;
		yourself
]
