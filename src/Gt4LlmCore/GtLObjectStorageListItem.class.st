"
I am one stored object in a listObjectStorage page: its id, class name, value printString, reason and reasonKind. I also keep its sequence number, for the order of the listing, but it is not written in the JSON.

My strings are the ones written in the JSON, cut by the outputSettings of the page when it is served ({{gtMethod:GtLObjectStorageListPageBuilder>>#itemOf:id:}}). A string that is nil has no key: its limit is 0, or it does not fit in the totalStringLimit of the page ({{gtMethod:GtLObjectStorageListItem>>#omitStrings}}, {{gtMethod:GtLObjectStorageListItem>>#cutStringsToFit:}}).

I keep my stored object, so that my Strings view shows the full strings next to the written ones ({{gtMethod:GtLObjectStorageListItem>>#fullObjectValueString}}, printed only when asked for). An object removed from the storage after the listing was made is a {{gtClass:GtLObjectStorageRemovedListItem}} instead.
"
Class {
	#name : #GtLObjectStorageListItem,
	#superclass : #Object,
	#instVars : [
		'objectId',
		'sequenceNumber',
		'objectClassName',
		'objectValueString',
		'reasonString',
		'reasonKind',
		'storedObject'
	],
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #strings }
GtLObjectStorageListItem >> cutStringsToFit: aLimit [
	"Cut my strings so that they have at most aLimit characters together (at least 100). A string that fits in half of aLimit is kept whole and the other one gets the rest; otherwise each gets half"

	| valueSize reasonSize half |
	valueSize := objectValueString
			ifNil: [ 0 ]
			ifNotNil: [ :aString | aString size ].
	reasonSize := reasonString ifNil: [ 0 ] ifNotNil: [ :aString | aString size ].
	valueSize + reasonSize <= aLimit ifTrue: [ ^ self ].
	half := aLimit // 2.
	valueSize <= half
		ifTrue: [ ^ reasonString := GtLPaginationOutputSettings
					cut: reasonString
					to: aLimit - valueSize ].
	reasonSize <= half
		ifTrue: [ ^ objectValueString := GtLPaginationOutputSettings
					cut: objectValueString
					to: aLimit - reasonSize ].
	objectValueString := GtLPaginationOutputSettings
			cut: objectValueString
			to: half.
	reasonString := GtLPaginationOutputSettings cut: reasonString to: aLimit - half
]

{ #category : #accessing }
GtLObjectStorageListItem >> fullObjectValueString [
	"The printString of the value, up to 100000 characters, printed when asked for: the item keeps only the cut one"

	storedObject ifNil: [ ^ objectValueString ].
	^ storedObject storedValuePrintStringLimitedTo: 100000
]

{ #category : #accessing }
GtLObjectStorageListItem >> fullReasonString [
	storedObject ifNil: [ ^ reasonString ].
	^ storedObject safeReasonString
]

{ #category : #views }
GtLObjectStorageListItem >> gtJsonFor: aView [
	"What the agent gets for me, as a JSON string: my strings as cut by the outputSettings of the page. The button opens the JSON data"

	<gtView>
	^ aView textEditor
		title: 'JSON';
		priority: 2;
		text: [ NeoJSONWriter toStringPretty: self llmJsonObject ];
		stylerParserClassName: #JSONParser;
		actionButtonIcon: BrGlamorousVectorIcons inspect
			label: 'JSON'
			tooltip: 'Inspect the JSON data'
			action: [ :aButton | aButton phlow spawnObject: self llmJsonObject asGtJson ]
]

{ #category : #views }
GtLObjectStorageListItem >> gtObjectValueStringFor: aView [
	"The full printString of the value, printed when the view is shown"

	<gtView>
	^ aView textEditor
		title: 'Value string';
		priority: 3;
		text: [ self fullObjectValueString ]
]

{ #category : #views }
GtLObjectStorageListItem >> gtReasonStringFor: aView [
	<gtView>
	^ aView textEditor
		title: 'Reason string';
		priority: 4;
		text: [ self fullReasonString ]
]

{ #category : #views }
GtLObjectStorageListItem >> gtStringsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Strings';
		priority: 1;
		items: [ {'objectValueString'
					-> {objectValueString.
							self fullObjectValueString}.
				'reasonString'
					-> {reasonString.
							self fullReasonString}} ];
		column: 'String'
			text: [ :each | each key ]
			width: 140;
		column: 'Written'
			text: [ :each | 
				each value first
					ifNil: [ 'left out' ]
					ifNotNil: [ :aString | aString size printString , ' characters' ] ]
			width: 120;
		column: 'Full'
			text: [ :each | each value second size printString , ' characters' ]
			width: 120;
		column: 'Written string'
			text: [ :each | (each value first ifNil: [ '' ]) withSeparatorsCompacted ];
		send: [ :each | each value second ]
]

{ #category : #serialization }
GtLObjectStorageListItem >> llmJsonObject [
	"Me as the JSON object of a listObjectStorage page, written by my Magritte descriptions as the page writes its items"

	^ GtMagriteJSONDataCreationVisitor jsonObjectOf: self
]

{ #category : #'llm views' }
GtLObjectStorageListItem >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	^ aDataView magritteObject: [ self ]
]

{ #category : #accessing }
GtLObjectStorageListItem >> objectClassName [
	^ objectClassName
]

{ #category : #accessing }
GtLObjectStorageListItem >> objectClassName: aString [
	objectClassName := aString
]

{ #category : #magritte }
GtLObjectStorageListItem >> objectClassNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Object class name';
		accessor: #objectClassName;
		priority: 3;
		beOptional
]

{ #category : #accessing }
GtLObjectStorageListItem >> objectId [
	^ objectId
]

{ #category : #accessing }
GtLObjectStorageListItem >> objectId: aString [
	objectId := aString
]

{ #category : #magritte }
GtLObjectStorageListItem >> objectIdDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Object id';
		accessor: #objectId;
		priority: 1;
		beRequired
]

{ #category : #accessing }
GtLObjectStorageListItem >> objectValueString [
	^ objectValueString
]

{ #category : #accessing }
GtLObjectStorageListItem >> objectValueString: aString [
	objectValueString := aString
]

{ #category : #magritte }
GtLObjectStorageListItem >> objectValueStringDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Object value string';
		accessor: #objectValueString;
		priority: 4;
		beOmittedWhenNil;
		beOptional
]

{ #category : #strings }
GtLObjectStorageListItem >> omitStrings [
	"My strings do not fit in the totalStringLimit of the page: I write none"

	objectValueString := nil.
	reasonString := nil
]

{ #category : #printing }
GtLObjectStorageListItem >> printOn: aStream [
	aStream
		nextPutAll: (objectId ifNil: [ '' ]);
		space;
		nextPutAll: (reasonKind ifNil: [ '' ]);
		space;
		nextPutAll: (objectValueString ifNil: [ '' ])
]

{ #category : #accessing }
GtLObjectStorageListItem >> reasonKind [
	^ reasonKind
]

{ #category : #accessing }
GtLObjectStorageListItem >> reasonKind: aString [
	reasonKind := aString
]

{ #category : #magritte }
GtLObjectStorageListItem >> reasonKindDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Reason kind';
		accessor: #reasonKind;
		priority: 6;
		beRequired
]

{ #category : #accessing }
GtLObjectStorageListItem >> reasonString [
	^ reasonString
]

{ #category : #accessing }
GtLObjectStorageListItem >> reasonString: aString [
	reasonString := aString
]

{ #category : #magritte }
GtLObjectStorageListItem >> reasonStringDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Reason string';
		accessor: #reasonString;
		priority: 5;
		beOmittedWhenNil;
		beOptional
]

{ #category : #accessing }
GtLObjectStorageListItem >> sequenceNumber [
	^ sequenceNumber
]

{ #category : #accessing }
GtLObjectStorageListItem >> sequenceNumber: aNumberOrNil [
	sequenceNumber := aNumberOrNil
]

{ #category : #accessing }
GtLObjectStorageListItem >> storedObject [
	^ storedObject
]

{ #category : #accessing }
GtLObjectStorageListItem >> storedObject: aStoredObject [
	storedObject := aStoredObject
]

{ #category : #strings }
GtLObjectStorageListItem >> stringsSize [
	"The characters of the strings I write, counted against the totalStringLimit"

	^ (objectValueString ifNil: [ 0 ] ifNotNil: [ :aString | aString size ])
		+ (reasonString ifNil: [ 0 ] ifNotNil: [ :aString | aString size ])
]
