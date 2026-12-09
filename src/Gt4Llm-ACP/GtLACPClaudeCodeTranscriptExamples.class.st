"
I provide in-memory transcript fixtures for metadata provenance, title resolution and inspector views.
"
Class {
	#name : #GtLACPClaudeCodeTranscriptExamples,
	#superclass : #GtLACPStoredSessionFixtures,
	#category : #'Gt4Llm-ACP-Examples'
}

{ #category : #examples }
GtLACPClaudeCodeTranscriptExamples >> browsingDoesNotDecodeSnapshot [
	<gtExample>
	| session result |
	session := self
			transcriptWithRecords: {{'type' -> 'user'.
						'sessionId' -> self firstId.
						'cwd' -> self projectDirectory fullName.
						'timestamp' -> '2026-11-01T10:00:00Z'} asDictionary.
					self titleRecord: 'Révision 🦊' field: 'aiTitle'}.
	self assert: session hasRawBytes not.
	self assert: session title equals: 'Révision 🦊'.
	self assert: session directory equals: self projectDirectory.
	self assert: session createdAt notNil.
	self assert: session hasRawBytes not.
	self assert: session hasRawData not.
	self assert: session hasParsedRecords not.
	result := GtPhlowViewTester new
			testView: (GtLACPStoredSession sessionsView: GtPhlowView empty items: [ {session} ]).
	self assert: result isOk.
	self assert: session hasRawBytes not.
	self assert: session hasRawData not.
	self assert: session hasParsedRecords not.
	^ session
]

{ #category : #examples }
GtLACPClaudeCodeTranscriptExamples >> creationTimeLeavesTitleDiscoveryLazy [
	<gtExample>
	| entries session timestamp |
	timestamp := '2026-11-01T10:00:00Z'.
	entries := {{'cwd' -> '/other-project'.
				'sessionId' -> self secondId.
				'timestamp' -> '2026-10-31T10:00:00Z'} asDictionary.
			{'cwd' -> self projectDirectory fullName.
				'sessionId' -> self firstId.
				'timestamp' -> timestamp} asDictionary.
			self titleRecord: 'Initial title' field: 'aiTitle'}.
	session := self transcriptWithRecords: entries.
	self
		assert: session createdAt
		equals: (DateAndTime fromString: timestamp) asUTC.
	self assert: session directoryRecord lineNumber equals: 2.
	self assert: session hasRawBytes not.
	self
		writeRecords: entries , {self titleRecord: 'Later title' field: 'aiTitle'}
		to: session file.
	self assert: session title equals: 'Later title'.
	self assert: session selectedTitleRecord lineNumber equals: 4.
	^ session
]

{ #category : #examples }
GtLACPClaudeCodeTranscriptExamples >> decodedTextSharesByteSnapshot [
	<gtExample>
	| session |
	session := self
			transcriptWithRecords: {self titleRecord: 'Révision 🦊' field: 'aiTitle'}.
	session rawBytes.
	session file writeStreamDo: [ :stream | stream nextPutAll: '{}' ].
	self assert: session title equals: 'Révision 🦊'.
	self assert: (session rawData includesSubstring: 'Révision 🦊').
	self assert: session recordCount equals: 1.
	session read.
	self assert: session hasRawBytes not.
	self assert: session hasRawData not.
	self assert: session title isEmpty.
	self assert: session rawData equals: '{}'.
	^ session
]

{ #category : #examples }
GtLACPClaudeCodeTranscriptExamples >> detailsParseConversationRecordsOnDemand [
	<gtExample>
	| session result |
	session := self claudeStore sessionWithId: self firstId.
	session
		rawData: (String
				streamContents: [ :stream | 
					stream
						nextPutAll: (STONJSON
								toString: {'type' -> 'user'.
										'sessionId' -> self firstId.
										'cwd' -> self projectDirectory fullName.
										'timestamp' -> '2026-11-01T10:00:00Z'} asDictionary);
						lf;
						nextPutAll: '{"type":"assistant","message":';
						lf;
						nextPutAll: (STONJSON toString: (self titleRecord: 'Révision 🦊' field: 'aiTitle')) ]).
	self assert: session title equals: 'Révision 🦊'.
	self assert: session directory equals: self projectDirectory.
	self assert: session createdAt notNil.
	session
		sortKey;
		sources.
	self assert: session hasParsedRecords not.
	result := GtPhlowViewTester new
			testView: (GtLACPStoredSession sessionsView: GtPhlowView empty items: [ {session} ]).
	self assert: result isOk.
	self assert: session hasParsedRecords not.
	self assert: session issues size equals: 1.
	self assert: session issues first lineNumber equals: 2.
	self assert: session hasParsedRecords.
	self assert: session recordCount equals: 2.
	self
		assert: session directoryRecord directorySelectionReason
		equals: 'Selected directory'.
	self assert: session selectedTitleRecord selectionReason equals: 'Selected'.
	^ session
]

{ #category : #examples }
GtLACPClaudeCodeTranscriptExamples >> inspectorViews [
	<gtExample>
	| session |
	session := self
			transcriptWithRecords: {{'type' -> 'user'.
						'sessionId' -> self firstId.
						'cwd' -> self projectDirectory fullName} asDictionary.
					self titleRecord: 'Title' field: 'aiTitle'}.
	self
		assertViewsFor: {session.
				session titleRecords first.
				session records first}.
	^ session
]

{ #category : #examples }
GtLACPClaudeCodeTranscriptExamples >> lateTitleAndDirectory [
	<gtExample>
	| entries transcript store session |
	entries := ((1 to: 60)
			collect: [ :index | 
				{'type' -> 'assistant'.
					'message' -> 'Body is not retained'} asDictionary ]) asOrderedCollection.
	entries
		add: {'type' -> 'user'.
				'cwd' -> self projectDirectory fullName.
				'sessionId' -> self firstId.
				'timestamp' -> '2026-10-30T13:00:00Z'.
				'message' -> 'Body is not retained'} asDictionary.
	entries add: (self titleRecord: 'Title beyond the old limit' field: 'aiTitle').
	transcript := self transcriptWithRecords: entries.
	store := (GtLACPClaudeCodeSessionStore on: transcript file parent parent parent)
			read.
	session := store sessionWithId: self firstId.
	self assert: session directory equals: self projectDirectory.
	self assert: session title equals: 'Title beyond the old limit'.
	self assert: transcript recordCount equals: 62.
	self assert: transcript records size equals: 2.
	self
		assert: (transcript records
				allSatisfy: [ :record | (record rawData includesKey: 'message') not ]).
	self assert: (transcript recordKinds at: 'assistant') equals: 60.
	self assert: store issues isEmpty.
	^ session
]

{ #category : #examples }
GtLACPClaudeCodeTranscriptExamples >> metadataContinuesAfterInvalidUtf8 [
	<gtExample>
	| session |
	session := self transcriptWithRecords: #().
	session file
		binaryWriteStreamDo: [ :stream | 
			stream
				nextPutAll: '{"aiTitle":"Invalid ' utf8Encoded;
				nextPut: 255;
				nextPutAll: '"}' utf8Encoded;
				nextPut: Character lf asciiValue;
				nextPutAll: (STONJSON toString: (self titleRecord: 'Recovered 🦊' field: 'aiTitle'))
						utf8Encoded ].
	self assert: session title equals: 'Recovered 🦊'.
	self assert: session metadataRecords size equals: 1.
	self assert: session selectedTitleRecord lineNumber equals: 2.
	^ session
]

{ #category : #examples }
GtLACPClaudeCodeTranscriptExamples >> metadataLineNumbersWithMixedLineEndings [
	<gtExample>
	| session foreignDirectory directory contents |
	session := self transcriptWithRecords: #().
	foreignDirectory := {'sessionId' -> self secondId.
			'cwd' -> '/different-project'} asDictionary.
	directory := {'sessionId' -> self firstId.
			'cwd' -> self projectDirectory fullName.
			'timestamp' -> '2026-11-01T10:00:00Z'} asDictionary.
	contents := String
			streamContents: [ :stream | 
				stream
					nextPutAll: (STONJSON toString: foreignDirectory);
					cr;
					lf;
					lf;
					nextPutAll: '{"customTitle":';
					cr;
					nextPutAll: (STONJSON toString: directory);
					lf;
					nextPutAll: (STONJSON toString: (self titleRecord: 'Révision 🦊' field: 'aiTitle')) ].
	session file
		binaryWriteStreamDo: [ :stream | stream nextPutAll: contents utf8Encoded ].
	self assert: session directory equals: self projectDirectory.
	self assert: session directoryRecord lineNumber equals: 4.
	self assert: session title equals: 'Révision 🦊'.
	self assert: session selectedTitleRecord lineNumber equals: 5.
	self assert: session metadataRecords size equals: 3.
	self assert: session hasRawBytes not.
	self assert: session hasRawData not.
	self assert: session hasParsedRecords not.
	^ session
]

{ #category : #examples }
GtLACPClaudeCodeTranscriptExamples >> missingDirectoryIsCachedUntilRead [
	<gtExample>
	| session |
	session := self
			transcriptWithRecords: {self titleRecord: 'Title only' field: 'aiTitle'}.
	self assert: session directoryRecord isNil.
	self
		writeRecords: {{'cwd' -> self projectDirectory fullName} asDictionary}
		to: session file.
	self assert: session directoryRecord isNil.
	session read.
	self assert: session directory equals: self projectDirectory.
	^ session
]

{ #category : #examples }
GtLACPClaudeCodeTranscriptExamples >> rawDataReadsFileAfterBrowsing [
	<gtExample>
	| session |
	session := self browsingDoesNotDecodeSnapshot.
	session file writeStreamDo: [ :stream | stream nextPutAll: '{}' ].
	self assert: session rawData equals: '{}'.
	self assert: session hasRawBytes.
	self assert: session recordCount equals: 1.
	^ session
]

{ #category : #examples }
GtLACPClaudeCodeTranscriptExamples >> readLinesAcrossChunkBoundaries [
	<gtExample>
	| session bytes lines |
	session := self transcriptWithRecords: #().
	bytes := (String
			streamContents: [ :stream | 
				stream
					nextPutAll: 'abc';
					cr;
					lf;
					lf;
					nextPutAll: 'éx🦊 encore';
					cr;
					nextPutAll: 'final' ]) utf8Encoded.
	lines := OrderedCollection new.
	session
		readLinesFrom: bytes readStream
		chunkSize: 4
		do: [ :line | lines add: line asByteArray utf8Decoded ].
	self assert: lines asArray equals: #('abc' '' 'éx🦊 encore' 'final').
	^ lines
]

{ #category : #examples }
GtLACPClaudeCodeTranscriptExamples >> readSinceSelectsWinningTranscriptByModificationTime [
	<gtExample>
	| root cutoff recent duplicateA duplicateB winner loser store session |
	root := FileSystem memory root.
	cutoff := DateAndTime fromString: '2026-11-01T10:00:00Z'.
	recent := root / 'projects' / 'one' / (self firstId , '.jsonl').
	duplicateA := root / 'projects' / 'one' / (self secondId , '.jsonl').
	duplicateB := root / 'projects' / 'two' / (self secondId , '.jsonl').
	self
		writeRecords: {self titleRecord: 'Recently modified' field: 'aiTitle'}
		to: recent.
	self writeRecords: #() to: duplicateA.
	self writeRecords: #() to: duplicateB.
	store := (GtLACPClaudeCodeSessionStore on: root) read.
	winner := (store sessionWithId: self secondId) file.
	loser := winner = duplicateA ifTrue: [ duplicateB ] ifFalse: [ duplicateA ].
	self modificationTime: cutoff forFile: recent.
	self modificationTime: cutoff - 1 second forFile: winner.
	self modificationTime: cutoff + 1 second forFile: loser.
	store readSinceCutoff: cutoff.
	self assert: (store sessions collect: #sessionId) equals: {self firstId}.
	session := store sessions first.
	self assert: (session instVarNamed: 'metadataRecords') isNil.
	self assert: session title equals: 'Recently modified'.
	self assert: session hasRawBytes not.
	store readSinceCutoff: cutoff + 2 seconds.
	self assert: store sessions isEmpty.
	store read.
	self assert: (store sessionWithId: self secondId) file equals: winner.
	^ store
]

{ #category : #examples }
GtLACPClaudeCodeTranscriptExamples >> sidecarTitlePrecedence [
	<gtExample>
	| session sidecar |
	session := self
			transcriptWithRecords: {self titleRecord: 'Generated' field: 'aiTitle'}.
	sidecar := session file parent / self firstId / 'custom-title.json'.
	sidecar parent ensureCreateDirectory.
	sidecar
		writeStreamDo: [ :stream | 
			stream
				nextPutAll: (STONJSON toString: {'customTitle' -> 'Sidecar'} asDictionary) ].
	self assert: session title equals: 'Sidecar'.
	self assert: session selectedTitleRecord file equals: sidecar.
	self assert: session selectedTitleRecord lineNumber isNil.
	self
		writeRecords: {self titleRecord: 'Transcript rename' field: 'customTitle'}
		to: session file.
	session read.
	self assert: session title equals: 'Transcript rename'.
	^ session
]

{ #category : #examples }
GtLACPClaudeCodeTranscriptExamples >> titleComesFromTranscriptTail [
	<gtExample>
	| entries session |
	entries := OrderedCollection new.
	entries add: (self titleRecord: 'Early rename' field: 'customTitle').
	100 timesRepeat: 
			[entries
				add: 
					{'type' -> 'assistant'.
					'sessionId' -> self firstId.
					'slug' -> 'filler-slug'.
					'message' -> (String new: 1000 withAll: $x)}
							asDictionary].
	entries add: (self titleRecord: 'Recent title' field: 'aiTitle').
	session := self transcriptWithRecords: entries.
	self assert: session file size > session titleTailSize.
	self assert: session title equals: 'Recent title'.
	self assert: session hasRawBytes not.
	self assert: session hasParsedRecords not.
	self assert: session selectedTitleRecord title equals: 'Early rename'.
	^session
]

{ #category : #examples }
GtLACPClaudeCodeTranscriptExamples >> titleRecord: text field: field [
	^ {'type' -> field.
		'sessionId' -> self firstId.
		field -> text} asDictionary
]

{ #category : #examples }
GtLACPClaudeCodeTranscriptExamples >> titleSelection [
	<gtExample>
	| session foreign |
	session := self
			transcriptWithRecords: {self titleRecord: 'Initial' field: 'aiTitle'.
					self titleRecord: 'Revised' field: 'aiTitle'}.
	self assert: session title equals: 'Revised'.
	self
		assert: session titleRecords first selectionReason
		equals: 'Superseded by later record'.
	foreign := self titleRecord: 'Foreign' field: 'customTitle'.
	foreign at: 'sessionId' put: self secondId.
	session
		rawData: (String
				streamContents: [ :stream | 
					{self titleRecord: 'Explicit' field: 'customTitle'.
						self titleRecord: 'Generated' field: 'aiTitle'.
						self titleRecord: '   ' field: 'customTitle'.
						self titleRecord: 42 field: 'customTitle'.
						foreign}
						do: [ :record | 
							stream
								nextPutAll: (STONJSON toString: record);
								lf ] ]).
	self assert: session title equals: 'Explicit'.
	self
		assert: session titleRecords last selectionReason
		equals: 'Different session'.
	self
		assert: session titleRecords second selectionReason
		equals: 'Lower priority'.
	session rawData: '{}'.
	self assert: session selectedTitleRecord isNil.
	self assert: session title isEmpty.
	^ session
]

{ #category : #examples }
GtLACPClaudeCodeTranscriptExamples >> transcriptWithRecords: entries [
	| file |
	file := FileSystem memory root / 'projects' / 'example'
			/ (self firstId , '.jsonl').
	self writeRecords: entries to: file.
	^ GtLACPClaudeCodeStoredSession on: file
]

{ #category : #examples }
GtLACPClaudeCodeTranscriptExamples >> updatedAtRefreshesWhenReread [
	<gtExample>
	| session timestamp later |
	session := self transcriptWithRecords: #().
	timestamp := (DateAndTime fromString: '2026-11-01T10:00:00Z') asUTC.
	later := timestamp + 1 minute.
	self modificationTime: timestamp forFile: session file.
	session read.
	self assert: session updatedAt equals: timestamp.
	self modificationTime: later forFile: session file.
	session read.
	self assert: session updatedAt equals: later.
	^ session
]

{ #category : #examples }
GtLACPClaudeCodeTranscriptExamples >> updatedAtUsesTranscriptModificationTime [
	<gtExample>
	| root older newer timestamp store sessions |
	root := FileSystem memory root.
	older := root / 'projects' / 'example' / (self firstId , '.jsonl').
	newer := root / 'projects' / 'example' / (self secondId , '.jsonl').
	self
		writeRecords: {{'sessionId' -> self firstId.
					'cwd' -> self projectDirectory fullName.
					'timestamp' -> '2026-11-02T10:00:00Z'} asDictionary}
		to: older.
	self writeRecords: #() to: newer.
	timestamp := (DateAndTime fromString: '2026-11-01T10:00:00Z') asUTC.
	self modificationTime: timestamp - 1 second forFile: older.
	self modificationTime: timestamp forFile: newer.
	store := (GtLACPClaudeCodeSessionStore on: root) read.
	sessions := store sessions.
	self
		assert: (sessions collect: #sessionId)
		equals: {self secondId.
				self firstId}.
	self assert: sessions first updatedAt equals: timestamp.
	self assert: sessions second updatedAt equals: timestamp - 1 second.
	self assert: (sessions noneSatisfy: #hasRawBytes).
	self assert: (sessions noneSatisfy: #hasRawData).
	self assert: (sessions noneSatisfy: #hasParsedRecords).
	^ store
]
