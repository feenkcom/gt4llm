"
I stream Claude Code transcript lines to discover session metadata. Directory and creation time lookups stop at the first matching directory record. Title lookup scans for later titles. Raw transcript bytes, full records and diagnostics are loaded on demand. If a raw byte snapshot already exists, I stream metadata from that snapshot until read invalidates it. Optional custom-title sidecar evidence is loaded lazily.
"
Class {
	#name : #GtLACPClaudeCodeStoredSession,
	#superclass : #GtLACPFileStoredSession,
	#instVars : [
		'file',
		'sidecarRecords',
		'metadataRecords',
		'directoryRecordSelection'
	],
	#category : #'Gt4Llm-ACP-Session discovery'
}

{ #category : #'instance creation' }
GtLACPClaudeCodeStoredSession class >> on: aFile [
	^ self new
		store: GtLACPClaudeCodeSessionStore new;
		sessionId: aFile basenameWithoutExtension;
		file: aFile;
		yourself
]

{ #category : #accessing }
GtLACPClaudeCodeStoredSession >> createdAt [
	file ifNil: [ ^ super createdAt ].
	^ createdAt
		ifNil: [ createdAt := self directoryRecord
					ifNotNil: [ :record | 
						(record rawData at: 'timestamp' ifAbsent: [ nil ])
							ifNotNil: [ :timestamp | [ (DateAndTime fromString: timestamp) asUTC ] on: Error do: [ :error | nil ] ] ] ]
]

{ #category : #accessing }
GtLACPClaudeCodeStoredSession >> directory [
	file ifNil: [ ^ super directory ].
	^ directory
		ifNil: [ directory := self directoryRecord
					ifNotNil: [ :record | [ self directoryFromRecord: record ] on: Error do: [ :error | nil ] ] ]
]

{ #category : #private }
GtLACPClaudeCodeStoredSession >> directoryFromRecord: aRecord [
	| path |
	path := aRecord directory.
	path isString ifFalse: [ self error: 'Project directory must be a string' ].
	path ifEmpty: [ self error: 'Project directory must not be empty' ].
	path := path asFileReference.
	path isAbsolute
		ifFalse: [ self error: 'Recorded project directory must be absolute' ].
	^ path
]

{ #category : #accessing }
GtLACPClaudeCodeStoredSession >> directoryRecord [
	"An array also caches a missing directory record."

	directoryRecordSelection
		ifNil: [ directoryRecordSelection := {self findDirectoryRecord} ].
	^ directoryRecordSelection first
]

{ #category : #accessing }
GtLACPClaudeCodeStoredSession >> file [
	^ file
]

{ #category : #accessing }
GtLACPClaudeCodeStoredSession >> file: aFile [
	file := aFile.
	self read
]

{ #category : #private }
GtLACPClaudeCodeStoredSession >> findDirectoryRecord [
	| matches |
	matches := [ :record | record hasDirectory and: [ record belongsToSession ] ].
	metadataRecords ifNotNil: [ ^ metadataRecords detect: matches ifNone: [ nil ] ].
	self
		metadataRecordsDo: [ :record | (matches value: record) ifTrue: [ ^ record ] ].
	^ nil
]

{ #category : #'gt - views' }
GtLACPClaudeCodeStoredSession >> gtIssuesFor: aView [
	"What prevented metadata from being read or associated with this session?"

	<gtView>
	^ aView columnedList
		title: 'Read problems';
		priority: 15;
		items: [ self issues ];
		column: 'File' text: [ :issue | issue file fullName ];
		column: 'Line' text: [ :issue | issue lineNumber ifNil: [ '' ] ];
		column: 'Reason' text: #description
]

{ #category : #'gt - views' }
GtLACPClaudeCodeStoredSession >> gtKindsFor: aView [
	"What kinds of records occur in the JSONL snapshot, including those without metadata?"

	<gtView>
	^ aView columnedList
		title: 'Record kinds';
		priority: 10;
		items: [ self recordKinds associations sorted: [ :a :b | a key <= b key ] ];
		column: 'Kind' text: #key;
		column: 'Count' text: #value
]

{ #category : #'gt - views' }
GtLACPClaudeCodeStoredSession >> gtRawDataFor: aView [
	"What exact JSONL snapshot do the properties derive from?"

	<gtView>
	^ aView textEditor
		title: 'Raw data';
		priority: 30;
		text: [ self rawData ]
]

{ #category : #'gt - views' }
GtLACPClaudeCodeStoredSession >> gtRecordsFor: aView [
	"Which metadata records were retained, where did each come from, and which supplies the directory?"

	<gtView>
	^ aView columnedList
		title: 'Metadata records';
		priority: 5;
		items: [ self records ];
		column: 'Line' text: [ :record | record lineNumber ifNil: [ 'sidecar' ] ];
		column: 'Kind' text: #kind;
		column: 'Session matches' text: #belongsToSession;
		column: 'Directory' text: #directory;
		column: 'Directory evidence' text: #directorySelectionReason
]

{ #category : #'gt - views' }
GtLACPClaudeCodeStoredSession >> gtTitlesFor: aView [
	"Which title is selected, and why were other candidates not selected?"

	<gtView>
	^ aView columnedList
		title: 'Title evidence';
		priority: -10;
		items: [ self titleRecords ];
		column: 'Line' text: [ :record | record lineNumber ifNil: [ 'sidecar' ] ];
		column: 'Field' text: #titleField;
		column: 'Title' text: #title;
		column: 'Priority' text: #priority;
		column: 'Decision' text: #selectionReason
]

{ #category : #accessing }
GtLACPClaudeCodeStoredSession >> issues [
	| result record |
	file ifNil: [ ^ #() ].
	self allRecords.
	self sidecarRecords.
	result := parseIssues copy.
	self records , self sidecarRecords
		do: [ :each | 
			each belongsToSession
				ifFalse: [ result
						add: (GtLACPStoredSessionReadIssue new
								file: each file;
								lineNumber: each lineNumber;
								description: 'Session ID disagrees with transcript filename';
								yourself) ] ].
	record := self directoryRecord.
	record
		ifNil: [ result
				add: (self newIssueAt: nil description: 'Project directory is unknown in transcript') ]
		ifNotNil: [ [ self directoryFromRecord: record ]
				on: Error
				do: [ :error | result add: (self newIssueAt: record lineNumber description: error messageText) ].
			(record rawData at: 'timestamp' ifAbsent: [ nil ])
				ifNotNil: [ :timestamp | 
					[ DateAndTime fromString: timestamp ]
						on: Error
						do: [ :error | 
							result
								add: (self
										issueAt: record lineNumber
										description: 'Invalid timestamp: ' , timestamp printString) ] ] ].
	^ result
]

{ #category : #private }
GtLACPClaudeCodeStoredSession >> metadataLinesDo: aBlock [
	| readLines |
	readLines := [ :stream | 
		self
			readLinesFrom: stream
			chunkSize: 16384 "16 kilo"
			do: aBlock ].
	self hasRawBytes ifTrue: [ ^ readLines value: self rawBytes readStream ].
	file ifNil: [ ^ self ].
	[ file binaryReadStreamDo: readLines ]
		on: Error
		do: [ :error | parseIssues add: (self newIssueAt: nil description: error messageText) ]
]

{ #category : #private }
GtLACPClaudeCodeStoredSession >> metadataRecordFromLine: line atLine: lineNumber [
	^ [ | text data |
	text := line isAsciiString
			ifTrue: [ line ]
			ifFalse: [ line asByteArray utf8Decoded ].
	data := STONJSON fromString: text.
	(data isKindOf: Dictionary)
		ifTrue: [ (self recordFrom: data)
				file: file;
				lineNumber: lineNumber;
				session: self;
				yourself ] ] on: Error do: [ :error | nil ]
]

{ #category : #accessing }
GtLACPClaudeCodeStoredSession >> metadataRecords [
	^ metadataRecords ifNil: [ metadataRecords := self parseMetadataRecords ]
]

{ #category : #private }
GtLACPClaudeCodeStoredSession >> metadataRecordsDo: aBlock [
	| titleMarkers directoryFound lineNumber |
	titleMarkers := GtLACPClaudeCodeTranscriptRecord titleFields
			collect: [ :field | '"' , field , '"' ].
	directoryFound := false.
	lineNumber := 0.
	self
		metadataLinesDo: [ :line | 
			| directoryCandidate |
			lineNumber := lineNumber + 1.
			directoryCandidate := directoryFound not
					and: [ line includesSubstring: '"cwd"' ].
			(directoryCandidate
				or: [ titleMarkers anySatisfy: [ :marker | line includesSubstring: marker ] ])
				ifTrue: [ (self metadataRecordFromLine: line atLine: lineNumber)
						ifNotNil: [ :record | 
							(record isTitleRecord or: [ directoryCandidate and: [ record hasDirectory ] ])
								ifTrue: [ aBlock value: record ].
							directoryFound := directoryFound
									or: [ record hasDirectory and: [ record belongsToSession ] ] ] ] ]
]

{ #category : #loading }
GtLACPClaudeCodeStoredSession >> newClient [
	^ GtLACPClaudeCodeClient new
]

{ #category : #private }
GtLACPClaudeCodeStoredSession >> parseMetadataRecords [
	| records |
	records := OrderedCollection new.
	self metadataRecordsDo: [ :record | records add: record ].
	^ records
]

{ #category : #private }
GtLACPClaudeCodeStoredSession >> parseSidecarRecords [
	| sidecar data record |
	file ifNil: [ ^ #() ].
	sidecar := file parent / self sessionId / 'custom-title.json'.
	sidecar exists ifFalse: [ ^ #() ].
	^ [ data := STONJSON fromString: sidecar contents.
	(data isKindOf: Dictionary) ifFalse: [ self error: 'Expected a JSON object' ].
	(data includesKey: 'customTitle')
		ifFalse: [ #() ]
		ifTrue: [ record := GtLACPClaudeCodeTranscriptRecord from: data.
			record
				file: sidecar;
				session: self.
			{record} ] ]
		on: Error
		do: [ :error | 
			parseIssues
				add: (GtLACPStoredSessionReadIssue new
						file: sidecar;
						description: error messageText;
						yourself).
			#() ]
]

{ #category : #reading }
GtLACPClaudeCodeStoredSession >> read [
	super read.
	directoryRecordSelection := nil.
	metadataRecords := nil.
	sidecarRecords := nil.
	file
		ifNotNil: [ updatedAt := [ file modificationTime ifNotNil: [ :time | time asUTC ] ]
					on: Error
					do: [ :error | 
						parseIssues add: (self newIssueAt: nil description: error messageText).
						nil ] ].
	^ self
]

{ #category : #private }
GtLACPClaudeCodeStoredSession >> readLinesFrom: stream chunkSize: chunkSize do: aBlock [
	"Treat each chunk as a byte string. UTF-8 decoding happens after adjoining pieces of a line have been joined."

	| pendingLine previousEndedWithCR |
	previousEndedWithCR := false.
	[ stream atEnd ]
		whileFalse: [ | chunk |
			chunk := (stream next: chunkSize) asString.
			(previousEndedWithCR
				and: [ chunk notEmpty and: [ chunk first = Character lf ] ])
				ifTrue: [ chunk := chunk allButFirst ].
			previousEndedWithCR := chunk notEmpty and: [ chunk last = Character cr ].
			chunk
				lineIndicesDo: [ :start :end :delimiterEnd | 
					| part |
					part := chunk copyFrom: start to: end.
					(pendingLine notNil or: [ end = delimiterEnd ])
						ifTrue: [ pendingLine ifNil: [ pendingLine := String new writeStream ].
							pendingLine nextPutAll: part.
							end = delimiterEnd
								ifFalse: [ aBlock value: pendingLine contents.
									pendingLine := nil ] ]
						ifFalse: [ aBlock value: part ] ] ].
	pendingLine ifNotNil: [ aBlock value: pendingLine contents ]
]

{ #category : #private }
GtLACPClaudeCodeStoredSession >> readTailLinesFrom: stream do: aBlock [
	| start skipsPartialLine |
	start := stream size - self titleTailSize max: 0.
	skipsPartialLine := start > 0.
	stream position: start.
	self
		readLinesFrom: stream
		chunkSize: 16384
		do: 
			[:line |
			skipsPartialLine
				ifTrue: [skipsPartialLine := false]
				ifFalse: [aBlock value: line]]
]

{ #category : #private }
GtLACPClaudeCodeStoredSession >> recordFrom: aDictionary [
	^ GtLACPClaudeCodeTranscriptRecord from: aDictionary
]

{ #category : #accessing }
GtLACPClaudeCodeStoredSession >> records [
	^ self allRecords
		select: [ :record | GtLACPClaudeCodeTranscriptRecord includesMetadata: record rawData ]
]

{ #category : #reading }
GtLACPClaudeCodeStoredSession >> selectedTitleRecord [
	^self selectedTitleRecordAmong: self titleRecords
]

{ #category : #private }
GtLACPClaudeCodeStoredSession >> selectedTitleRecordAmong: records [
	| selected |
	selected := nil.
	records do: 
			[:record |
			record isUsable
				ifTrue: 
					[(selected isNil or: [record priority >= selected priority])
						ifTrue: [selected := record]]].
	^selected
]

{ #category : #accessing }
GtLACPClaudeCodeStoredSession >> sidecarRecords [
	^ sidecarRecords ifNil: [ sidecarRecords := self parseSidecarRecords ]
]

{ #category : #accessing }
GtLACPClaudeCodeStoredSession >> sources [
	| metadata |
	file ifNil: [ ^ super sources ].
	metadata := {'filenameSessionId' -> self sessionId} asDictionary.
	self directoryRecord ifNotNil: [ :record | metadata addAll: record rawData ].
	^ {GtLACPStoredSessionSource new
			file: file;
			format: #claudeTranscript;
			metadata: metadata;
			yourself}
]

{ #category : #private }
GtLACPClaudeCodeStoredSession >> tailLinesDo: aBlock [
	| readTail |
	readTail := [:stream | self readTailLinesFrom: stream do: aBlock].
	self hasRawBytes ifTrue: [^readTail value: self rawBytes readStream].
	file ifNil: [^self].
	[file binaryReadStreamDo: readTail] on: Error
		do: [:error | parseIssues add: (self newIssueAt: nil description: error messageText)]
]

{ #category : #private }
GtLACPClaudeCodeStoredSession >> tailTitleRecords [
	| titleMarkers records lineNumber |
	titleMarkers := GtLACPClaudeCodeTranscriptRecord titleFields
				collect: [:field | '"' , field , '"'].
	records := OrderedCollection new.
	lineNumber := 0.
	self tailLinesDo: 
			[:line |
			lineNumber := lineNumber + 1.
			(titleMarkers anySatisfy: [:marker | line includesSubstring: marker])
				ifTrue: 
					[(self metadataRecordFromLine: line atLine: lineNumber)
						ifNotNil: [:record | record isTitleRecord ifTrue: [records add: record]]]].
	^records , self sidecarRecords
]

{ #category : #accessing }
GtLACPClaudeCodeStoredSession >> title [
	file ifNil: [^super title].
	^title
		ifNil: 
			[title := (self selectedTitleRecordAmong: self tailTitleRecords)
						ifNil: ['']
						ifNotNil: [:record | record title]]
]

{ #category : #accessing }
GtLACPClaudeCodeStoredSession >> titleRecords [
	^ (self metadataRecords select: #isTitleRecord) , self sidecarRecords
]

{ #category : #private }
GtLACPClaudeCodeStoredSession >> titleTailSize [
	^64 * 1024
]
