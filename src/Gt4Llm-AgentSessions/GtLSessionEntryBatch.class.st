"
I am what one incremental read of a session file gave: the entries decoded from the records read.

Besides the entries I hold the records themselves ({{gtClass:GtLSessionRecord}}, what branches are computed from), the problems of the lines or records that could not be read ({{gtClass:GtLReadProblem}}), how many records of each type were read (a type no decoder knows is only counted here), the time of the last record that has one, and the bytes read.

A consumer that follows a file applies me to its model. When the file was read again from its start ({{gtMethod:GtLSessionEntryBatch>>#isRestart}}), it starts its model again, as {{gtMethod:GtLSessionEntries>>#addBatch:}} and {{gtMethod:GtLClaudeCodeBranches>>#addBatch:}} do; when it was unchanged ({{gtMethod:GtLSessionEntryBatch>>#isUnchanged}}), there is nothing to apply. A record that fails to decode leaves no entry in me, though its record is still kept and counted ({{gtMethod:GtLSessionEntryBatch>>#decodeLine:offset:with:}}).

My views show the entries, the problems, the record types and what the read gave: the bytes, the counts, and whether the file was read again or unchanged ({{gtMethod:GtLSessionEntryBatch>>#gtReadFor:}}).
"
Class {
	#name : #GtLSessionEntryBatch,
	#superclass : #Object,
	#instVars : [
		'entries',
		'records',
		'problems',
		'recordCount',
		'recordTypes',
		'lastTime',
		'bytes',
		'isRestart',
		'isUnchanged'
	],
	#category : #'Gt4Llm-AgentSessions-Reading'
}

{ #category : #'instance creation' }
GtLSessionEntryBatch class >> fromLines: aLineBatch [
	^ self new setFromLines: aLineBatch
]

{ #category : #adding }
GtLSessionEntryBatch >> add: anEntry [
	entries add: anEntry
]

{ #category : #adding }
GtLSessionEntryBatch >> addRecord: aRecord [
	records add: aRecord.
	recordCount := recordCount + 1.
	recordTypes add: (aRecord type ifNil: [ '(none)' ])
]

{ #category : #accessing }
GtLSessionEntryBatch >> bytes [
	^ bytes
]

{ #category : #adding }
GtLSessionEntryBatch >> decodeLine: aLine offset: anOffset with: aBlock [
	"aBlock decodes the record of aLine into me; when it fails, the entries it added are dropped and the line is a #decode problem."
	| anEntryCount |
	anEntryCount := entries size.
	aBlock
		on: Error
		do: [ :anError | 
			entries removeLast: entries size - anEntryCount.
			problems
				add: (GtLReadProblem
						kind: #decode
						description: 'a field of an unexpected type: ' , anError messageText asString
						line: aLine
						offset: anOffset
						size: nil).
			anError return: nil ]
]

{ #category : #accessing }
GtLSessionEntryBatch >> entries [
	^ entries
]

{ #category : #views }
GtLSessionEntryBatch >> gtEntriesFor: aView [
	<gtView>
	^ (GtLSessionEntry entriesView: aView items: [ entries asArray ])
		title: 'Entries';
		priority: 10;
		question: 'Which entries did this one read decode, in order?'
]

{ #category : #views }
GtLSessionEntryBatch >> gtProblemsFor: aView [
	<gtView>
	problems ifEmpty: [ ^ aView empty ].
	^ (GtLReadProblem problemsView: aView items: [ problems asArray ])
		priority: 15;
		question: 'Which lines of this read could not be read, or which records not decoded, and why?'
]

{ #category : #views }
GtLSessionEntryBatch >> gtReadFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Read';
		priority: 20;
		question: 'What did this one read of the file give: how many bytes, records, entries and problems, was the file read again from its start or unchanged, and when was the last record written?';
		items: [ {'Bytes read' -> bytes.
				'Records' -> recordCount.
				'Entries' -> entries size.
				'Problems' -> problems size.
				'Read again from the start' -> isRestart.
				'File unchanged' -> isUnchanged.
				'Last record time' -> lastTime} ];
		column: 'Property' text: [ :aRow | aRow key ] width: 200;
		column: 'Value' text: [ :aRow | aRow value gtDisplayString ];
		send: [ :aRow | aRow value ]
]

{ #category : #views }
GtLSessionEntryBatch >> gtRecordTypesFor: aView [
	<gtView>
	^ (GtLSessionRecord typesView: aView items: [ recordTypes ])
		priority: 30;
		question: 'Which record types did this read find and how many of each, also the types no decoder knows?'
]

{ #category : #initialization }
GtLSessionEntryBatch >> initialize [
	super initialize.
	entries := OrderedCollection new.
	records := OrderedCollection new.
	problems := OrderedCollection new.
	recordCount := 0.
	recordTypes := Bag new.
	bytes := 0.
	isRestart := false.
	isUnchanged := false
]

{ #category : #testing }
GtLSessionEntryBatch >> isEmpty [
	^ bytes = 0 and: [ isRestart not ]
]

{ #category : #testing }
GtLSessionEntryBatch >> isRestart [
	^ isRestart
]

{ #category : #testing }
GtLSessionEntryBatch >> isUnchanged [
	^ isUnchanged
]

{ #category : #accessing }
GtLSessionEntryBatch >> lastTime [
	^ lastTime
]

{ #category : #accessing }
GtLSessionEntryBatch >> lastTime: aDateAndTime [
	lastTime := aDateAndTime
]

{ #category : #accessing }
GtLSessionEntryBatch >> malformedLineCount [
	^ (problems select: [ :each | each isMalformed ]) size
]

{ #category : #printing }
GtLSessionEntryBatch >> printOn: aStream [
	aStream
		print: entries size;
		nextPutAll: (entries size = 1 ifTrue: [ ' entry' ] ifFalse: [ ' entries' ]);
		nextPutAll: ' from ';
		print: recordCount;
		nextPutAll: (' record' asPluralBasedOn: recordCount);
		nextPutAll: ', ';
		print: bytes;
		nextPutAll: (' byte' asPluralBasedOn: bytes).
	isRestart ifTrue: [ aStream nextPutAll: ', read again from the start' ].
	isUnchanged ifTrue: [ aStream nextPutAll: ', unchanged' ]
]

{ #category : #accessing }
GtLSessionEntryBatch >> problems [
	^ problems
]

{ #category : #accessing }
GtLSessionEntryBatch >> recordCount [
	^ recordCount
]

{ #category : #accessing }
GtLSessionEntryBatch >> recordTypes [
	^ recordTypes
]

{ #category : #accessing }
GtLSessionEntryBatch >> records [
	"Every record read, with its links: what the branches are computed from."
	^ records
]

{ #category : #initialization }
GtLSessionEntryBatch >> setFromLines: aLineBatch [
	problems addAll: aLineBatch problems.
	bytes := aLineBatch bytes.
	isRestart := aLineBatch isRestart.
	isUnchanged := aLineBatch isUnchanged
]
