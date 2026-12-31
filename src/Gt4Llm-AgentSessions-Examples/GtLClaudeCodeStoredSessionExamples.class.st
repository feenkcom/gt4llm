"
I test what a Claude Code stored session knows about its transcript file: its title, project folder and times, and where each one comes from.

A store lists many sessions, so a {{gtClass:GtLClaudeCodeStoredSession}} answers these from a few lines of its file and decodes the whole conversation only when asked. My examples write small transcripts in a memory file system ({{gtMethod:GtLClaudeCodeStoredSessionExamples>>#transcriptWithRecords:}}) and cover:
- listing stays cheap: the title, project folder, times, sources and the list view parse no records; the issues parse them all without keeping them, and the record count parses and keeps them ({{gtMethod:GtLClaudeCodeStoredSessionExamples>>#detailsParseConversationRecordsOnDemand}})
- the first line of the first prompt, which a search may match, is read from the start of the file only ({{gtMethod:GtLClaudeCodeStoredSessionExamples>>#firstPromptLineReadsOnlyTheStartOfTheFile}}), its lines decoded only up to that prompt ({{gtMethod:GtLClaudeCodeStoredSessionExamples>>#firstPromptLineDecodesUpToTheFirstPrompt}})
- what a search shows of a session it found, its details, reads no conversation ({{gtMethod:GtLClaudeCodeStoredSessionExamples>>#searchPreviewReadsNoConversation}})
- the title: it follows the title rule of {{gtMethod:GtLClaudeCodeStoredSession>>#title}}, and the Title evidence view says why each candidate was taken or not ({{gtMethod:GtLClaudeCodeStoredSessionExamples>>#titleEvidenceFollowsTheTitleRule}})
- a custom title on the line that starts the last 64 KB is read
- the project folder and creation time from the first record of the session that names a folder, also after many lines; the update time from the file
- bad lines: a line that is not UTF-8, or a timestamp that cannot be read, is an issue of its line, and the other lines keep their records; a transcript that cannot be read is one issue, however often it is read ({{gtMethod:GtLClaudeCodeStoredSessionExamples>>#aTranscriptThatCannotBeReadIsOneIssue}})
- the file's bytes and its update time are read once and kept until {{gtMethod:GtLClaudeCodeStoredSession>>#forgetWhatWasRead}} forgets them ({{gtMethod:GtLClaudeCodeStoredSessionExamples>>#decodedTextSharesByteSnapshot}})
- copies: of two files of one session in two project folders, the one modified last is the session; a file outside any store's folder belongs to a store without a root, which refuses to read

{{gtExample:GtLClaudeCodeStoredSessionExamples>>#titleEvidenceFollowsTheTitleRule|codeExpanded=false|previewExpanded=true|previewShow=#gtTitlesFor:|previewHeight=150}}
"
Class {
	#name : #GtLClaudeCodeStoredSessionExamples,
	#superclass : #GtLStoredSessionFixtures,
	#category : #'Gt4Llm-AgentSessions-Examples-Claude Code'
}

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> aCustomTitleThatStartsTheLastWindowIsRead [
	"The title rule reads the last 64 KB of a large transcript. A custom title whose line starts exactly where those 64 KB start is a whole line of that window, so it gives the title, and the Title evidence view selects it; the first 64 KB do not reach it."

	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
	| aFile aCustom aFillerLine aWindow aSession |
	aFile := FileSystem memory root / 'projects' / 'p' / (self firstId , '.jsonl').
	aFile parent ensureCreateDirectory.
	aCustom := (STONJSON toString: (self titleRecord: 'At the window start' field: 'customTitle')) , String lf.
	aFillerLine := [ :aSize | | aStart |
		aStart := '{"type":"user","sessionId":"' , self firstId , '","message":{"role":"user","content":"'.
		aStart , (String new: aSize - aStart size - 4 withAll: $x) , '"}}' , String lf ].
	aWindow := GtLClaudeCodeStoredSession new titleTailSize.
	aFile
		writeStreamDo: [ :aStream |
			40 timesRepeat: [ aStream nextPutAll: (aFillerLine value: 2000) ].
			aStream nextPutAll: aCustom.
			32 timesRepeat: [ aStream nextPutAll: (aFillerLine value: 2000) ].
			aStream nextPutAll: (aFillerLine value: aWindow - 64000 - aCustom size) ].
	self assert: aFile size equals: 80000 + aWindow.
	aSession := GtLClaudeCodeStoredSession on: aFile.
	self assert: aSession title equals: 'At the window start'.
	self assert: aSession selectedTitleRecord title equals: 'At the window start'.
	self assert: aSession titleRecords first selectionReason equals: 'Selected'.
	^ aSession
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> aTranscriptThatCannotBeReadIsOneIssue [
	"A transcript deleted after it was listed: every value that reads it (the title, the project folder, the update time, the records) meets the same read error, which is one issue of the file, however often it is read; with it, that the project folder is unknown."

	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
	| aSession theDescriptions |
	aSession := self transcriptWithRecords: { (self titleRecord: 'Gone' field: 'aiTitle') at: 'cwd' put: '/tmp/p'; yourself }.
	aSession file delete.
	self assert: aSession title isEmpty.
	self assert: aSession directory isNil.
	self assert: aSession updatedAt isNil.
	self assert: aSession metadataRecords isEmpty.
	self assert: aSession allRecords isEmpty.
	aSession forgetWhatWasRead.
	self assert: aSession title isEmpty.
	theDescriptions := (aSession issues collect: [ :anIssue | anIssue description ]) asArray.
	self assert: theDescriptions size equals: 2.
	self assert: theDescriptions last equals: 'Project directory is unknown in transcript'.
	self assert: aSession issues size equals: 2.
	^ aSession
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> aTranscriptThatIsGoneHasNoConversation [
	"A transcript deleted after it was listed reads as no entries, and its Conversation view says that its file does not exist; the read error is an issue of the file (aTranscriptThatCannotBeReadIsOneIssue)."

	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
	| aSession aView |
	aSession := self transcriptWithRecords: {self titleRecord: 'Gone' field: 'aiTitle'}.
	self assert: aSession readEntries entries size equals: 1.
	aSession file delete.
	self assert: aSession readEntries entries isEmpty.
	self assert: aSession readEntries problems isEmpty.
	aView := aSession gtEntriesFor: GtPhlowView empty.
	self assert: aView title equals: 'Conversation'.
	self
		assert: aView textBuilder value
		equals: 'No conversation to read: the file ' , aSession file fullName , ' does not exist.'.
	^ aSession
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> browsingDoesNotDecodeSnapshot [
	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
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
	self assert: session hasParsedRecords not.
	result := GtPhlowViewTester new
			testView: (GtLStoredSession sessionsView: GtPhlowView empty items: [ {session} ]).
	self assert: result isOk.
	self assert: session hasRawBytes not.
	self assert: session hasParsedRecords not.
	^ session
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> creationTimeLeavesTitleDiscoveryLazy [
	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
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
GtLClaudeCodeStoredSessionExamples >> decodedTextSharesByteSnapshot [
	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
	| session |
	session := self
			transcriptWithRecords: {self titleRecord: 'Révision 🦊' field: 'aiTitle'}.
	session rawBytes.
	session file writeStreamDo: [ :stream | stream nextPutAll: '{}' ].
	self assert: session title equals: 'Révision 🦊'.
	self assert: (session rawData includesSubstring: 'Révision 🦊').
	self assert: session recordCount equals: 1.
	session forgetWhatWasRead.
	self assert: session hasRawBytes not.
	self assert: session title isEmpty.
	self assert: session rawData equals: '{}'.
	^ session
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> detailsParseConversationRecordsOnDemand [
	"Listing parses no records. The issues parse them all without keeping them; the record count, for the detail views, parses them and keeps them."

	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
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
			testView: (GtLStoredSession sessionsView: GtPhlowView empty items: [ {session} ]).
	self assert: result isOk.
	self assert: session hasParsedRecords not.
	self assert: session issues size equals: 1.
	self assert: session issues first lineNumber equals: 2.
	self assert: session hasParsedRecords not.
	self assert: session recordCount equals: 2.
	self assert: session hasParsedRecords.
	self assert: session issues size equals: 1.
	self
		assert: session directoryRecord directorySelectionReason
		equals: 'Selected directory'.
	self assert: session selectedTitleRecord selectionReason equals: 'Selected'.
	^ session
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> firstPromptLineDecodesUpToTheFirstPrompt [
	"The first prompt is found by decoding the user lines of the first 64 KB in order: the lines after it are not decoded."

	<gtExample>
	<return: #GtLCountingClaudeCodeStoredSession>
	| aFixtures aFile aSession |
	aFixtures := GtLSessionFixtures new.
	aFile := FileSystem memory root / 'projects' / 'example' / 's.jsonl'.
	self
		writeRecords: {aFixtures
					record: 'user'
					uuid: 'u1'
					parent: nil
					message: 'Look around.'}
				, ((1 to: 5)
						collect: [ :i | 
							aFixtures
								record: 'user'
								uuid: 'r' , i printString
								parent: 'u1'
								message: {aFixtures toolResult: 't' , i printString} ])
		to: aFile.
	aSession := GtLCountingClaudeCodeStoredSession on: aFile.
	self assert: aSession firstPromptLine equals: 'Look around.'.
	self assert: aSession recordsDecoded equals: 1.
	^ aSession
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> firstPromptLineReadsOnlyTheStartOfTheFile [
	"The first line of the first prompt is read as the last step of the title rule reads it, from the first 64 KB of the file: a prompt further on is not found, and the file's bytes are not kept."

	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
	| aFixtures aFile aSession aLaterFile aLaterSession aPadding |
	aFixtures := GtLSessionFixtures new.
	aFile := FileSystem memory root / 'projects' / 'example' / 's.jsonl'.
	self writeRecords: aFixtures realShapeRecords to: aFile.
	aSession := GtLClaudeCodeStoredSession on: aFile.
	self assert: aSession firstPromptLine equals: 'Look around.'.
	self assert: aSession hasRawBytes not.
	aPadding := String new: 70 * 1024 withAll: $x.
	aLaterFile := FileSystem memory root / 'projects' / 'example' / 's.jsonl'.
	self
		writeRecords: {(aFixtures
					record: 'assistant'
					uuid: 'a0'
					parent: nil
					message: nil)
					at: 'message'
						put: (aFixtures assistantMessage: 'm0' blocks: {aFixtures text: aPadding});
					yourself.
				aFixtures
					record: 'user'
					uuid: 'u1'
					parent: 'a0'
					message: 'A prompt after 70 KB.'}
		to: aLaterFile.
	aLaterSession := GtLClaudeCodeStoredSession on: aLaterFile.
	self assert: aLaterSession firstPromptLine equals: ''.
	^ aSession
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> inspectorViews [
	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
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
GtLClaudeCodeStoredSessionExamples >> invalidTimestampIsAReadProblem [
	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
	| session |
	session := self
			transcriptWithRecords: {{'type' -> 'user'.
						'sessionId' -> self firstId.
						'cwd' -> self projectDirectory fullName.
						'timestamp' -> 'not a time'} asDictionary}.
	self assert: session directory equals: self projectDirectory.
	self assert: session createdAt isNil.
	self
		assert: (session issues
				anySatisfy: [ :each | 
					each lineNumber = 1
						and: [ each description = 'Invalid timestamp: ''not a time''' ] ]).
	^ session
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> invalidUtf8LineIsOneReadProblem [
	"Each line is decoded on its own: a line that is not UTF-8 is a read problem with its line number, and the other lines keep their records."

	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
	| session |
	session := self transcriptWithRecords: #().
	session file
		binaryWriteStreamDo: [ :stream | 
			stream
				nextPutAll: (STONJSON toString: (self titleRecord: 'Before' field: 'aiTitle')) utf8Encoded;
				nextPut: Character lf asciiValue;
				nextPutAll: '{"aiTitle":"Invalid ' utf8Encoded;
				nextPut: 255;
				nextPutAll: '"}' utf8Encoded;
				nextPut: Character lf asciiValue;
				nextPutAll: (STONJSON toString: (self titleRecord: 'After 🦊' field: 'aiTitle')) utf8Encoded;
				nextPut: Character lf asciiValue ].
	self assert: session recordCount equals: 2.
	self assert: (session allRecords collect: [ :aRecord | aRecord lineNumber ]) asArray equals: #(1 3).
	self
		assert: (session issues select: [ :each | each lineNumber = 2 ]) size
		equals: 1.
	^ session
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> lateTitleAndDirectory [
	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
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
	store := (GtLClaudeCodeSessionStore on: transcript file parent parent parent)
			read.
	session := store sessionWithId: self firstId.
	self assert: session directory equals: self projectDirectory.
	self
		assert: session recordedDirectoryPath
		equals: self projectDirectory fullName.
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
GtLClaudeCodeStoredSessionExamples >> metadataContinuesAfterInvalidUtf8 [
	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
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
GtLClaudeCodeStoredSessionExamples >> metadataLineNumbersWithMixedLineEndings [
	"Lines end as in JSON Lines: at an LF, a CR before it dropped (the foreign record's CRLF); a lone CR stays in its line, where it is JSON whitespace (the custom title's line). An empty line counts."

	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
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
					nextPutAll: '"Across a CR"}';
					lf;
					nextPutAll: (STONJSON toString: directory);
					lf;
					nextPutAll: (STONJSON toString: (self titleRecord: 'Révision 🦊' field: 'aiTitle')) ].
	session file
		binaryWriteStreamDo: [ :stream | stream nextPutAll: contents utf8Encoded ].
	self assert: session directory equals: self projectDirectory.
	self assert: session directoryRecord lineNumber equals: 4.
	self assert: session title equals: 'Across a CR'.
	self assert: session selectedTitleRecord lineNumber equals: 3.
	self assert: session metadataRecords size equals: 4.
	self assert: session hasRawBytes not.
	self assert: session hasParsedRecords not.
	^ session
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> missingDirectoryIsCachedUntilForgotten [
	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
	| session |
	session := self
			transcriptWithRecords: {self titleRecord: 'Title only' field: 'aiTitle'}.
	self assert: session directoryRecord isNil.
	self
		writeRecords: {{'cwd' -> self projectDirectory fullName} asDictionary}
		to: session file.
	self assert: session directoryRecord isNil.
	session forgetWhatWasRead.
	self assert: session directory equals: self projectDirectory.
	^ session
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> rawDataReadsFileAfterBrowsing [
	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
	| session |
	session := self browsingDoesNotDecodeSnapshot.
	session file writeStreamDo: [ :stream | stream nextPutAll: '{}' ].
	self assert: session rawData equals: '{}'.
	self assert: session hasRawBytes.
	self assert: session recordCount equals: 1.
	^ session
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> readSinceSelectsWinningTranscriptByModificationTime [
	"When the file of a session is in two project folders, the one modified last is the session, in read and in readSince: alike, and the other is its copy."

	<gtExample>
	<return: #GtLClaudeCodeSessionStore>
	| root cutoff recent older newer store session |
	root := FileSystem memory root.
	cutoff := DateAndTime fromString: '2026-11-01T10:00:00Z'.
	recent := root / 'projects' / 'one' / (self firstId , '.jsonl').
	older := root / 'projects' / 'one' / (self secondId , '.jsonl').
	newer := root / 'projects' / 'two' / (self secondId , '.jsonl').
	self
		writeRecords: {self titleRecord: 'Recently modified' field: 'aiTitle'}
		to: recent.
	self writeRecords: #() to: older.
	self writeRecords: #() to: newer.
	self modificationTime: cutoff forFile: recent.
	self modificationTime: cutoff - 1 second forFile: older.
	self modificationTime: cutoff + 1 second forFile: newer.
	store := (GtLClaudeCodeSessionStore on: root) read.
	self assert: (store sessionWithId: self secondId) file equals: newer.
	self
		assert: (store sessionWithId: self secondId) copies asArray
		equals: {older}.
	store readSinceCutoff: cutoff.
	self
		assert: (store sessions collect: [ :aSession | aSession sessionId ]) asSet
		equals: {self firstId.
				self secondId} asSet.
	self assert: (store sessionWithId: self secondId) file equals: newer.
	session := store sessionWithId: self firstId.
	self assert: (session instVarNamed: 'metadataRecords') isNil.
	self assert: session title equals: 'Recently modified'.
	self assert: session hasRawBytes not.
	store readSinceCutoff: cutoff + 2 seconds.
	self assert: store sessions isEmpty.
	self modificationTime: cutoff + 3 seconds forFile: older.
	store read.
	self assert: (store sessionWithId: self secondId) file equals: older.
	^ store
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> searchPreviewReadsNoConversation [
	"A search for sessions shows the session it highlights with its searchPreviewElement: the session's details, all of them read when it was listed. No conversation is read, nor any line beyond those that listing and its search text read."

	<gtExample>
	<return: #BlScripter>
	| aStore aSession aLineCount aScripter |
	aStore := GtLCountingClaudeCodeSessionStore on: self claudeRoot.
	aStore read.
	aSession := aStore sessionWithId: self firstId.
	aSession searchText.
	aLineCount := aSession linesRead.
	aScripter := BlScripter new.
	aScripter element: aSession searchPreviewElement.
	aScripter extent: 600 @ 400.
	aScripter wait
		forElementCondition: [ :anElement | 
				(anElement query // BrLabel) all
					anySatisfy: [ :each | each text asString = 'Session ID' ] ]
			timeout: 5 seconds;
		play.
	self assert: aSession readCount equals: 0.
	self assert: aSession hasRawBytes not.
	self assert: aSession hasParsedRecords not.
	self assert: aSession linesRead equals: aLineCount.
	^ aScripter
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> sessionFileOutsideAStoreHasAStoreWithoutRoot [
	"A stored session made on a file belongs to the store of the file's root; a file outside any store's projects folder gets a store without a root, which reads nothing, neither the user's store nor another."

	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
	| inStore outside |
	inStore := self transcriptWithRecords: #().
	self
		assert: inStore store rootDirectory
		equals: inStore file parent parent parent.
	outside := GtLClaudeCodeStoredSession
			on: FileSystem memory root / (self firstId , '.jsonl').
	self assert: outside store rootDirectory isNil.
	self
		assert: outside store printString
		equals: 'Claude Code sessions at (no root)'.
	self
		assert: ([ outside store read.
			false ]
				on: Error
				do: [ :error | error messageText includesSubstring: 'no root' ]).
	^ outside
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> sidecarTitlePrecedence [
	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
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
	session forgetWhatWasRead.
	self assert: session title equals: 'Transcript rename'.
	^ session
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> titleComesFromTranscriptTail [
	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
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
	"The one title rule: the latest custom title (here in the first 64 KB) wins over an AI title, in the list as in the full read."
	self assert: session title equals: 'Early rename'.
	self assert: session hasRawBytes not.
	self assert: session hasParsedRecords not.
	self assert: session selectedTitleRecord title equals: 'Early rename'.
	^session
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> titleEvidenceFollowsTheTitleRule [
	"The Title evidence view decides as the title rule does: of a file larger than one window, the custom title of custom-title.json is selected over the custom title at the file's start, and an AI title in the middle, which the rule does not read, is not selected either. The view gives each record the reason the record itself gives, with the selected record found once for all rows."

	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
	| aFile aFiller aSession theReasons |
	aFile := FileSystem memory root / 'projects' / 'p' / (self firstId , '.jsonl').
	aFile parent ensureCreateDirectory.
	aFiller := String new: 2000 withAll: $x.
	aFile
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: (STONJSON toString: (self titleRecord: 'Head custom' field: 'customTitle'));
				lf.
			100
				timesRepeat: [ aStream
						nextPutAll: '{"type":"user","sessionId":"' , self firstId
								, '","message":{"role":"user","content":"' , aFiller , '"}}';
						lf ].
			aStream
				nextPutAll: (STONJSON toString: (self titleRecord: 'Middle AI' field: 'aiTitle'));
				lf.
			100
				timesRepeat: [ aStream
						nextPutAll: '{"type":"user","sessionId":"' , self firstId
								, '","message":{"role":"user","content":"' , aFiller , '"}}';
						lf ] ].
	(aFile parent / self firstId) ensureCreateDirectory.
	aFile parent / self firstId / 'custom-title.json'
		writeStreamDo: [ :aStream | aStream nextPutAll: '{"customTitle":"Sidecar custom"}' ].
	aSession := GtLClaudeCodeStoredSession on: aFile.
	self assert: aFile size > (2 * aSession titleTailSize).
	self assert: aSession title equals: 'Sidecar custom'.
	self assert: aSession selectedTitleRecord title equals: 'Sidecar custom'.
	theReasons := (aSession titleRecords
			collect: [ :each | each title -> each selectionReason ]) asArray.
	self
		assert: theReasons
		equals: {'Head custom' -> 'An earlier rule step gives the title'.
				'Middle AI' -> 'Not read by the title rule'.
				'Sidecar custom' -> 'Selected'}.
	self
		assert: (aSession titleRecordsWithReasons
				collect: [ :aRow | aRow key title -> aRow value ]) asArray
		equals: theReasons.
	^ aSession
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> titleRecord: text field: field [
	^ {'type' -> field.
		'sessionId' -> self firstId.
		field -> text} asDictionary
]

{ #category : #'examples - title' }
GtLClaudeCodeStoredSessionExamples >> titleRuleLooksInItsStepsInOrder [
	"The title rule of a session is a list of steps, the same for its title and for the ranks of its Title evidence view: custom titles first (the last 64 KB, custom-title.json, the first 64 KB), then AI titles, summaries and slugs (the last 64 KB before the first), then the first prompt. The fixture's session has only a slug, read by step 8. A sub-agent's rule has no slug steps: its slug names its parent's conversation."

	<gtExample>
	<return: #GtLClaudeCodeTitleRule>
	| aSession aRule aSubagentRule |
	aSession := GtLStoredSessionFixtures new claudeStore
			sessionWithId: self firstId.
	aRule := aSession titleRule.
	self
		assert: (aRule steps collect: [ :each | each printString ]) asArray
		equals: #('1. latest custom title in the last 64 KB' '2. latest custom title in custom-title.json' '3. latest custom title in the first 64 KB' '4. latest AI title in the last 64 KB' '5. latest AI title in the first 64 KB' '6. latest summary in the last 64 KB' '7. latest summary in the first 64 KB' '8. latest slug in the last 64 KB' '9. latest slug in the first 64 KB' '10. first line of the first prompt (the first 64 KB)').
	self assert: aRule title equals: aSession title.
	self
		assert: (aSession titleRecords collect: [ :each | each titleStep number ]) asArray
		equals: #(8).
	aSubagentRule := aSession subagentSessions first titleRule.
	self assert: (aSubagentRule steps noneSatisfy: [ :each | each isSlug ]).
	self assert: aSubagentRule steps size equals: 8.
	^ aRule
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> titleSelection [
	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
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
		equals: 'An earlier rule step gives the title'.
	session rawData: '{}'.
	self assert: session selectedTitleRecord isNil.
	self assert: session title isEmpty.
	^ session
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> transcriptWithRecords: entries [
	| file |
	file := FileSystem memory root / 'projects' / 'example'
			/ (self firstId , '.jsonl').
	self writeRecords: entries to: file.
	^ GtLClaudeCodeStoredSession on: file
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> updatedAtFollowsTheFileOnceForgotten [
	"The update time is the file's modification time, asked once it is needed and kept until forgetWhatWasRead; a file that cannot tell it gives no time and one issue, and is not asked again until forgetWhatWasRead, so sorting a list does not ask it at every comparison."

	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
	| session timestamp later theIssues |
	session := self transcriptWithRecords: #().
	timestamp := (DateAndTime fromString: '2026-11-01T10:00:00Z') asUTC.
	later := timestamp + 1 minute.
	self modificationTime: timestamp forFile: session file.
	session forgetWhatWasRead.
	self assert: session updatedAt equals: timestamp.
	self modificationTime: later forFile: session file.
	self assert: session updatedAt equals: timestamp.
	session forgetWhatWasRead.
	self assert: session updatedAt equals: later.
	session file delete.
	session forgetWhatWasRead.
	self assert: session updatedAt isNil.
	theIssues := session issues size.
	session file ensureCreateFile.
	self modificationTime: later forFile: session file.
	self assert: session updatedAt isNil.
	self assert: session issues size equals: theIssues.
	session forgetWhatWasRead.
	self assert: session updatedAt equals: later.
	^ session
]

{ #category : #examples }
GtLClaudeCodeStoredSessionExamples >> updatedAtUsesTranscriptModificationTime [
	<gtExample>
	<return: #GtLClaudeCodeSessionStore>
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
	store := (GtLClaudeCodeSessionStore on: root) read.
	sessions := store sessions.
	self
		assert: (sessions collect: [ :aSession | aSession sessionId ])
		equals: {self secondId.
				self firstId}.
	self assert: sessions first updatedAt equals: timestamp.
	self assert: sessions second updatedAt equals: timestamp - 1 second.
	self assert: (sessions noneSatisfy: [ :aSession | aSession hasRawBytes ]).
	self assert: (sessions noneSatisfy: [ :aSession | aSession hasParsedRecords ]).
	^ store
]
