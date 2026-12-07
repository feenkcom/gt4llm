"
I am listObjectStorage: I list the objects of the object storage, most recent first, a page at a time ({{gtMethod:GtLToolForObjectStorageList>>#privatePerformToolCall:inContext:}}).

- The filter argument chooses the objects: an operator and a list of conditions. Magritte reads it as a {{gtClass:GtLObjectStorageFilterSpecification}}, which makes the {{gtClass:GtLObjectStorageAgentFilter}} with the includeIterators argument ({{gtMethod:GtLToolForObjectStorageList>>#filterIn:ifProblem:}}). The condition types are described by the stored-object search filters ({{gtClass:GtLSearchStoredObjectsFilter}}) and listed in my description ({{gtMethod:GtLObjectStorageAgentFilter class>>#searchFilterDescriptors}}); the filter matches with the GtSearchFilter it builds from them.
- The includeIterators argument also lists the iterators of paged results, which are left out by default.
- The outputSettings argument, a {{gtClass:GtLObjectStorageOutputSettings}}, says how much text the items have; values out of range are clamped with a warning on the first page.
- I answer the first page, a {{gtClass:GtLObjectStorageListPage}}. When there are more, I store a {{gtClass:GtLPaginationIterator}}, and getResultPage serves the other pages from its iteratorId.
- The argument validation refuses unknown arguments and unknown keys of filter, also in its conditions, and of outputSettings ({{gtMethod:GtLAbstractMagritteFunctionTool>>#refusesUnknownKeys}}), with a hint for the arguments that belong to getResultPage ({{gtMethod:GtLToolForObjectStorageList>>#unknownArgumentHints}}). The parameters of a condition are checked by the descriptor of its type.
"
Class {
	#name : #GtLToolForObjectStorageList,
	#superclass : #GtLAbstractMagritteFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #private }
GtLToolForObjectStorageList >> argument: aName in: aToolCall [
	^ self
		argument: aName
		in: aToolCall
		ifAbsent: [ nil ]
]

{ #category : #private }
GtLToolForObjectStorageList >> argument: aName in: aToolCall ifAbsent: aBlock [
	"The value of the argument aName, or the value of aBlock when the agent left it out; the schema refuses null"

	^ (aToolCall arguments ifNil: [ Dictionary new ]) at: aName ifAbsent: aBlock
]

{ #category : #accessing }
GtLToolForObjectStorageList >> description [
	^ 'Lists the objects of the object storage, most recent first, a page at a time. The storage is shared by the sessions of the server. Without a filter, every object is listed; the iterators that listings store (reasonKind pagination) are listed only with includeIterators: true; other iterators are listed like any object.

The filter is {"operator": "and" | "or", "conditions": [...]}, also for a single condition; conditions cannot be nested. A condition is {"type": <type>, "parameters": {...}}; "negate": true keeps the objects that do not match it. The types, as type(parameters); ? marks an optional parameter, = its default:
' , GtLObjectStorageAgentFilter searchFilterDescriptors descriptionText
		, '

Each item has objectId, objectClassName, objectValueString (the current printString), reasonString and reasonKind; outputSettings sets how many characters the strings keep. totalCount counts all the matching objects; storageObjectCount counts all the stored objects when the listing was made, iterators included. The listing is a snapshot of the ids: objects stored later are not in it, and an object removed since has only its objectId and removed: true. Every page repeats the filter (filter) as normalized JSON with every parameter, which can be passed again as is; null without a filter.

When the objects do not fit in one page, the page has an iteratorId, and listing stores only that iterator: call getResultPage with it and offset = nextOffset; nextOffset null means done. With a totalStringLimit, the items that do not fit are still listed, without strings, nextOffset points to the first of them, and the page has a totalStringLimitReport.

Example JSON arguments, OrderedCollections made by code that sends add:
{"filter": {"operator": "and", "conditions": [{"type": "objectClassIs", "parameters": {"className": "OrderedCollection"}}, {"type": "reasonContains", "parameters": {"substring": "add:"}}]}, "pageSize": 10}

Example JSON arguments, objects that print with invoice, except example results:
{"filter": {"operator": "and", "conditions": [{"type": "printStringContains", "parameters": {"substring": "invoice"}}, {"type": "reasonKindIs", "parameters": {"kind": "example"}, "negate": true}]}}

Example JSON response, for the first arguments:
{"toolName": "listObjectStorage", "iteratorId": "abc123", "totalCount": 45, "storageObjectCount": 120, "offset": 0, "displayedCount": 10, "nextOffset": 10, "filter": {"operator": "and", "conditions": ["..."]}, "includeIterators": false, "items": [{"objectId": "def456", "objectClassName": "OrderedCollection", "objectValueString": "an OrderedCollection(1 2)", "reasonString": "OrderedCollection new add: 1; add: 2; yourself", "reasonKind": "evaluation"}, "..."]}'
]

{ #category : #magritte }
GtLToolForObjectStorageList >> filterDescription [
	<magritteDescription>
	^ MAToOneRelationDescription new
		label: 'Filter';
		accessor: #filter;
		priority: 1;
		classes: {GtLObjectStorageFilterSpecification};
		beOptional
]

{ #category : #private }
GtLToolForObjectStorageList >> filterIn: aToolCall ifProblem: aBlock [
	"The filter that the filter and includeIterators arguments describe, or the value of aBlock with an error message"

	| specification |
	specification := self
			argument: 'filter'
			in: aToolCall
			ifAbsent: [ GtLObjectStorageFilterSpecification new ].
	^ specification
		filterIncludingIterators: (self
				argument: 'includeIterators'
				in: aToolCall
				ifAbsent: [ false ])
		ifProblem: aBlock
]

{ #category : #magritte }
GtLToolForObjectStorageList >> includeIteratorsDescription [
	<magritteDescription>
	^ MABooleanDescription new
		label: 'Include iterators';
		accessor: #includeIterators;
		priority: 4;
		comment: 'true also lists the iterators that listings store (reasonKind pagination); false, the default, leaves them out, whatever the filter, and a reasonKindIs pagination condition that is not negated is then an error. Iterators stored as results of code or examples are listed like other objects.';
		beOptional
]

{ #category : #private }
GtLToolForObjectStorageList >> iteratorOver: anObjectStorage filter: aFilter outputSettings: someOutputSettings [
	"An iterator over the snapshot of the matching objects, whose pages list them with someOutputSettings"

	^ GtLPaginationIterator
		paginationSource: (self snapshotOf: anObjectStorage matching: aFilter)
		pageBuilder: (GtLObjectStorageListPageBuilder new
				toolName: self name;
				objectStorage: anObjectStorage;
				filter: aFilter;
				outputSettings: someOutputSettings;
				yourself)
]

{ #category : #accessing }
GtLToolForObjectStorageList >> name [
	^ 'listObjectStorage'
]

{ #category : #magritte }
GtLToolForObjectStorageList >> outputSettingsDescription [
	<magritteDescription>
	^ MAToOneRelationDescription new
		label: 'Output settings';
		accessor: #outputSettings;
		priority: 3;
		classes: {GtLObjectStorageOutputSettings};
		beOptional
]

{ #category : #private }
GtLToolForObjectStorageList >> outputSettingsIn: aToolCall ifProblem: aBlock [
	"The outputSettings argument, not yet resolved, or the value of aBlock with an error message"

	^ self
		objectArgument: 'outputSettings'
		ofClass: GtLObjectStorageOutputSettings
		in: aToolCall
		ifProblem: aBlock
]

{ #category : #magritte }
GtLToolForObjectStorageList >> pageSizeDescription [
	<magritteDescription>
	^ (GtLObjectStorageListPageBuilder pageSizeArgumentDescriptionFor: 'objects')
		priority: 2;
		yourself
]

{ #category : #private }
GtLToolForObjectStorageList >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	"The first page of the stored objects that the filter chooses. The iterator behind it is stored only when there are more pages. A wrong argument answers a problem with its error message"

	| storage filter outputSettings warnings iterator page |
	storage := anExecutionContext objectStorage
			ifNil: [ ^ GtLMissingInformationDomainObject new missingModelName: 'objectStorage' ].
	filter := self
			filterIn: aToolCall
			ifProblem: [ :aMessage | ^ self problemWith: aMessage ].
	outputSettings := self
			outputSettingsIn: aToolCall
			ifProblem: [ :aMessage | ^ self problemWith: aMessage ].
	warnings := OrderedCollection new.
	iterator := self
			iteratorOver: storage
			filter: filter
			outputSettings: (outputSettings
					resolvedWithWarningsDo: [ :aWarning | warnings add: aWarning ]).
	page := iterator
			firstPageWithSize: (self argument: 'pageSize' in: aToolCall)
			storedIn: storage
			reason: (GtLStoredObjectIteratorReason
					toolName: self name
					toolCall: aToolCall).
	warnings do: [ :aWarning | page addWarning: aWarning ].
	^ page
]

{ #category : #private }
GtLToolForObjectStorageList >> problemWith: aMessage [
	^ GtLProblemDomainObject new errorMessage: aMessage
]

{ #category : #private }
GtLToolForObjectStorageList >> snapshotOf: anObjectStorage matching: aFilter [
	"The ids of the matching objects, most recent first, and the count of all the stored objects. The stored objects are copied inside the storage mutex; the filter runs on the copy"

	| storedObjects |
	storedObjects := anObjectStorage storedObjectsMostRecentFirst.
	^ GtLPaginationSnapshot
		withAll: (aFilter matchingIdsIn: storedObjects)
		sourceCount: storedObjects size
]

{ #category : #private }
GtLToolForObjectStorageList >> unknownArgumentHints [
	| aHint |
	aHint := 'For the next page, call getResultPage with the iteratorId of the first page and offset = its nextOffset.'.
	^ Dictionary new
		at: 'offset' put: aHint;
		at: 'iteratorId' put: aHint;
		yourself
]
