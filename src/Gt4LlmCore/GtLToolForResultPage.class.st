"
I am getResultPage: I answer the page of a stored {{gtClass:GtLPaginationIterator}} that starts at the offset given, whichever tool or code made the iterator ({{gtMethod:GtLToolForResultPage>>#privatePerformToolCall:inContext:}}).

My outputSettings argument is a JSON object whose keys depend on that tool ({{gtClass:GtLJsonObjectDescription}}): I check them against the outputSettings of the iterator and apply the changes to this page only ({{gtMethod:GtLToolForResultPage>>#outputSettingsOf:id:arguments:warningsDo:ifProblem:}}).

I store nothing. For an iterator over a snapshot, such as those of listObjectStorage, the same arguments give the same page, so a call can be retried or made in parallel; an iterator made by code over a live collection shows its current items.
"
Class {
	#name : #GtLToolForResultPage,
	#superclass : #GtLAbstractMagritteFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #accessing }
GtLToolForResultPage >> description [
	^ 'Gets the next page of a listing of listObjectStorage that did not fit in one page. Pass the iteratorId of its first page and, as offset, the nextOffset of the previous page; nextOffset null means done. The page has the fields of the first page; getting it stores nothing.

The listing is a snapshot made by its first call: the same arguments give the same items, so a call can be retried or made in parallel; totalCount and storageObjectCount are those of the first call, and the printStrings shown are the current ones.

outputSettings changes the outputSettings of the first call for this page only: the keys given replace those values, the others are kept, and null stands for the default of its key. The keys are those of the outputSettings argument of listObjectStorage, also the ones the pages do not show because they are not set, such as totalStringLimit. nextOffset depends on them: with a totalStringLimit, the items that do not fit have no strings and nextOffset points to the first of them.

The storage keeps the ' , GtLObjectStorage maximumIteratorCount printString
		, ' most recently used iterators that listings stored, of all the sessions of the server; getting a page counts as a use. An iterator that was removed has expired: call listObjectStorage again.

Example JSON arguments:
{"iteratorId": "abc123", "offset": 20, "outputSettings": {"reasonStringLimit": 2000}}

Example JSON response:
{"toolName": "listObjectStorage", "iteratorId": "abc123", "totalCount": 45, "storageObjectCount": 46, "offset": 20, "displayedCount": 20, "pageSize": 20, "nextOffset": 40, "warning": null, "filter": {"operator": "and", "conditions": [{"type": "reasonKindIs", "parameters": {"kind": "evaluation"}, "negate": false}]}, "includeIterators": false, "outputSettings": {"objectValueStringLimit": 200, "reasonStringLimit": 2000}, "items": [{"objectId": "def456", "objectClassName": "OrderedCollection", "objectValueString": "an OrderedCollection(1 2 3)", "reasonString": "OrderedCollection new add: 1; add: 2; add: 3; yourself", "reasonKind": "evaluation"}]}'
]

{ #category : #private }
GtLToolForResultPage >> iteratorAt: anIteratorId in: aStorage ifProblem: aBlock [
	"Return the stored object of the iterator, or the value of aBlock with an error domain object. A missing iterator that the storage knows has expired; the storage forgets the oldest of those"

	| storedObject |
	storedObject := aStorage
			storedObjectAt: anIteratorId
			ifPresent: [ :each | each ]
			ifAbsent: [ ^ aBlock
					value: ((aStorage knownIteratorToolNameAt: anIteratorId ifAbsent: [ nil ])
							ifNil: [ GtLMissingDomainObject new
									objectName: anIteratorId;
									errorMessage: anIteratorId
											, ' is not found: pass the iteratorId of the first page of a listing. An iterator that expired long ago is forgotten: call its tool again.';
									yourself ]
							ifNotNil: [ :aToolName | 
								GtLProblemDomainObject new
									errorMessage: 'iteratorId ' , anIteratorId , ' has expired: call ' , aToolName , ' again.' ]) ].
	(storedObject storedValueClass includesBehavior: GtLPaginationIterator)
		ifFalse: [ ^ aBlock
				value: (GtLProblemDomainObject new
						errorMessage: anIteratorId , ' is not an iterator: it is a stored '
								, storedObject storedValueClass name
								, '. Use getObjectStorageValue to read it.') ].
	^ storedObject
]

{ #category : #magritte }
GtLToolForResultPage >> iteratorIdDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Iterator id';
		accessor: #iteratorId;
		priority: 1;
		comment: 'The iteratorId of the first page.';
		beRequired
]

{ #category : #accessing }
GtLToolForResultPage >> name [
	^ 'getResultPage'
]

{ #category : #private }
GtLToolForResultPage >> nonBlank: aStringOrNil [
	"Blank strings count as absent"

	aStringOrNil ifNil: [ ^ nil ].
	aStringOrNil isString ifFalse: [ ^ aStringOrNil ].
	aStringOrNil trimBoth ifEmpty: [ ^ nil ].
	^ aStringOrNil
]

{ #category : #magritte }
GtLToolForResultPage >> offsetDescription [
	<magritteDescription>
	^ MANumberDescription new
		label: 'Offset';
		accessor: #offset;
		priority: 2;
		comment: 'The index (0-based) of the first result of the page: pass the nextOffset of the previous page. nextOffset null means done.';
		beIntegerInJsonSchema;
		min: 0;
		beRequired
]

{ #category : #magritte }
GtLToolForResultPage >> outputSettingsDescription [
	<magritteDescription>
	^ GtLJsonObjectDescription new
		label: 'Output settings';
		accessor: #outputSettings;
		priority: 4;
		comment: 'Changes the outputSettings of the first call for this page only: the keys given replace those values, the others are kept, and null stands for the default of its key. The keys are those of the outputSettings argument of the tool that made the iterator.';
		beOptional
]

{ #category : #private }
GtLToolForResultPage >> outputSettingsOf: anIterator id: anIteratorId arguments: anArguments warningsDo: aWarningBlock ifProblem: aBlock [
	"Return the resolved outputSettings for this page: those of the first call changed by the outputSettings argument, or nil without one. aBlock gets an error domain object for a key the tool of anIterator does not have or a value it cannot use"

	| changes base settings |
	changes := (anArguments at: 'outputSettings' ifAbsent: [ nil ])
			ifNil: [ ^ nil ].
	changes isDictionary
		ifFalse: [ ^ aBlock
				value: (GtLProblemDomainObject new
						errorMessage: 'outputSettings must be a JSON object.') ].
	base := anIterator pageBuilder outputSettings.
	(self
		unknownKeysMessageIn: changes
		allowed: base keys
		named: 'outputSettings of ' , (anIterator toolName ifNil: [ 'its tool' ]))
		ifNotNil: [ :aMessage | ^ aBlock value: (GtLProblemDomainObject new errorMessage: aMessage) ].
	settings := base withValuesFrom: changes.
	settings problem
		ifNotNil: [ :aMessage | ^ aBlock value: (GtLProblemDomainObject new errorMessage: aMessage) ].
	^ settings resolvedWithWarningsDo: aWarningBlock
]

{ #category : #private }
GtLToolForResultPage >> pageOf: aStoredObject arguments: anArguments in: anObjectStorage [
	"Serving a page counts as a use of the iterator. The page has the id under which the iterator is stored, in its own letter case: ids are case-insensitive"

	| iterator warnings settings page |
	iterator := aStoredObject storedValue.
	warnings := OrderedCollection new.
	settings := self
			outputSettingsOf: iterator
			id: aStoredObject idString36
			arguments: anArguments
			warningsDo: [ :aWarning | warnings add: aWarning ]
			ifProblem: [ :aProblem | ^ aProblem ].
	anObjectStorage touchIteratorId: aStoredObject idString36.
	page := iterator
			pageFromOffset: (anArguments at: 'offset' ifAbsent: [ 0 ])
			size: (anArguments at: 'pageSize' ifAbsent: [ nil ])
			outputSettings: settings.
	page iteratorId: aStoredObject idString36.
	warnings do: [ :aWarning | page addWarning: aWarning ].
	^ page
]

{ #category : #magritte }
GtLToolForResultPage >> pageSizeDescription [
	<magritteDescription>
	^ MANumberDescription new
		label: 'Page size';
		accessor: #pageSize;
		priority: 3;
		comment: 'The maximum number of results in the page. Defaults to the pageSize of the first call; a value above the maximum ('
				, GtLPaginationPageBuilder new maximumPageSize printString
				, ') is clamped, with a warning.';
		beIntegerInJsonSchema;
		min: 1;
		beOptional
]

{ #category : #private }
GtLToolForResultPage >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	| storedObject |
	storedObject := self
			storedIteratorFor: aToolCall
			inContext: anExecutionContext
			ifProblem: [ :aProblem | ^ aProblem ].
	^ self
		pageOf: storedObject
		arguments: (aToolCall arguments ifNil: [ Dictionary new ])
		in: anExecutionContext objectStorage
]

{ #category : #private }
GtLToolForResultPage >> storedIteratorFor: aToolCall inContext: anExecutionContext ifProblem: aBlock [
	"Return the stored object of the iterator that the arguments name, or the value of aBlock with an error domain object"

	| arguments iteratorId storage |
	arguments := aToolCall arguments ifNil: [ Dictionary new ].
	iteratorId := (self nonBlank: (arguments at: 'iteratorId' ifAbsent: [ nil ]))
			ifNotNil: [ :anId | anId trimBoth ].
	iteratorId
		ifNil: [ ^ aBlock
				value: (GtLMissingArgumentDomainObject new
						arguments: arguments;
						missingArgument: 'iteratorId') ].
	storage := anExecutionContext objectStorage
			ifNil: [ ^ aBlock
					value: (GtLMissingInformationDomainObject new missingModelName: 'objectStorage') ].
	^ self
		iteratorAt: iteratorId
		in: storage
		ifProblem: aBlock
]

{ #category : #accessing }
GtLToolForResultPage >> unknownArgumentHints [
	| aFilterHint |
	aFilterHint := 'The filter of a listing is set by its first call: call listObjectStorage again with the new one.'.
	^ Dictionary new
		at: 'objectId' put: 'Pass the iteratorId of the first page as iteratorId.';
		at: 'filter' put: aFilterHint;
		at: 'includeIterators' put: aFilterHint;
		yourself
]
