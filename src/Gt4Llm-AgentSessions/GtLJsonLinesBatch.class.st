"
I am what one call of a {{gtClass:GtLJsonLinesReader}} read: the JSON objects of the whole lines, each with its line number and byte offset.

I also hold the problems of the lines that could not be read ({{gtClass:GtLReadProblem}}), how many bytes were read, and whether the file was unchanged ({{gtMethod:GtLJsonLinesBatch>>#isUnchanged}}) or read again from its start ({{gtMethod:GtLJsonLinesBatch>>#isRestart}}). {{gtMethod:GtLJsonLinesBatch>>#recordsDo:}} gives each object with its line and offset. A {{gtClass:GtLSessionEntryReader}} decodes me into a {{gtClass:GtLSessionEntryBatch}}. My views show the records, the problems and what the read gave.
"
Class {
	#name : #GtLJsonLinesBatch,
	#superclass : #Object,
	#instVars : [
		'records',
		'lines',
		'offsets',
		'problems',
		'bytes',
		'isRestart',
		'isUnchanged'
	],
	#category : #'Gt4Llm-AgentSessions-Reading'
}

{ #category : #adding }
GtLJsonLinesBatch >> addBytes: anInteger [
	bytes := bytes + anInteger
]

{ #category : #adding }
GtLJsonLinesBatch >> addProblem: aProblem [
	problems add: aProblem
]

{ #category : #adding }
GtLJsonLinesBatch >> addRecord: aDictionary line: aLine offset: anOffset [
	records add: aDictionary.
	lines add: aLine.
	offsets add: anOffset
]

{ #category : #initialization }
GtLJsonLinesBatch >> beRestart [
	isRestart := true
]

{ #category : #initialization }
GtLJsonLinesBatch >> beUnchanged [
	isUnchanged := true
]

{ #category : #accessing }
GtLJsonLinesBatch >> bytes [
	^ bytes
]

{ #category : #views }
GtLJsonLinesBatch >> gtProblemsFor: aView [
	<gtView>
	problems ifEmpty: [ ^ aView empty ].
	^ (GtLReadProblem problemsView: aView items: [ problems asArray ])
		priority: 15;
		question: 'Which lines of this read could not be read as JSON objects, and why?'
]

{ #category : #views }
GtLJsonLinesBatch >> gtReadFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Read';
		priority: 20;
		question: 'What did this one read of the file give: how many bytes, records and problems, and was the file read again from its start or unchanged?';
		items: [ {'Bytes read' -> bytes.
				'Records' -> records size.
				'Problems' -> problems size.
				'Read again from the start' -> isRestart.
				'File unchanged' -> isUnchanged} ];
		column: 'Property' text: [ :aRow | aRow key ] width: 200;
		column: 'Value' text: [ :aRow | aRow value gtDisplayString ];
		send: [ :aRow | aRow value ]
]

{ #category : #views }
GtLJsonLinesBatch >> gtRecordsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Records';
		priority: 10;
		question: 'Which JSON objects did this read give, of which type, from which line and byte offset?';
		items: [ self viewRecords ];
		column: 'Line' text: [ :aRow | aRow first ] width: 50;
		column: 'Offset' text: [ :aRow | aRow second ] width: 70;
		column: 'Type' text: [ :aRow | aRow third at: 'type' ifAbsent: [ '' ] ];
		send: [ :aRow | aRow third ]
]

{ #category : #initialization }
GtLJsonLinesBatch >> initialize [
	super initialize.
	records := OrderedCollection new.
	lines := OrderedCollection new.
	offsets := OrderedCollection new.
	problems := OrderedCollection new.
	bytes := 0.
	isRestart := false.
	isUnchanged := false
]

{ #category : #testing }
GtLJsonLinesBatch >> isRestart [
	^ isRestart
]

{ #category : #testing }
GtLJsonLinesBatch >> isUnchanged [
	^ isUnchanged
]

{ #category : #printing }
GtLJsonLinesBatch >> printOn: aStream [
	aStream
		print: records size;
		nextPutAll: (' record' asPluralBasedOn: records size);
		nextPutAll: ', ';
		print: problems size;
		nextPutAll: (' problem' asPluralBasedOn: problems size);
		nextPutAll: ', ';
		print: bytes;
		nextPutAll: (' byte' asPluralBasedOn: bytes).
	isRestart ifTrue: [ aStream nextPutAll: ', read again from the start' ].
	isUnchanged ifTrue: [ aStream nextPutAll: ', unchanged' ]
]

{ #category : #accessing }
GtLJsonLinesBatch >> problems [
	^ problems
]

{ #category : #enumerating }
GtLJsonLinesBatch >> recordsDo: aBlock [
	"aBlock takes the record, its line number and the byte offset of its line."
	1 to: records size do: [ :i | aBlock value: (records at: i) value: (lines at: i) value: (offsets at: i) ]
]

{ #category : #accessing }
GtLJsonLinesBatch >> size [
	^ records size
]

{ #category : #views }
GtLJsonLinesBatch >> viewRecords [
	^ Array
		streamContents: [ :aStream | self recordsDo: [ :aRecord :aLine :anOffset | aStream nextPut: {aLine. anOffset. aRecord} ] ]
]
