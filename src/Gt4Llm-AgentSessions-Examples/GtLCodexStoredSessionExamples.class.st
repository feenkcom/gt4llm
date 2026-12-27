"
I test what a Codex stored session knows about a thread: its title, project folder and kind of agent.

Codex keeps a thread in a rollout file, `sessions/YYYY/MM/DD/rollout-<time>-<id>.jsonl` (`archived_sessions/` holds the archived ones, some compressed), and its name in `session_index.jsonl`. A {{gtClass:GtLCodexStoredSession}} collects the records of both about one thread, answers from them without decoding the conversation, and says why each value was chosen. Most examples start from the folder of my superclass {{gtClass:GtLStoredSessionFixtures}} ({{gtMethod:GtLCodexStoredSessionExamples>>#discoveredSession}}) and cover:
- the title: it is the latest name in the index by its update time, else the first line of the first prompt, and a thread_name_updated event in the rollout does not change it ({{gtMethod:GtLCodexStoredSessionExamples>>#titleSelection}})
- the project folder: when two records disagree, the earlier source is kept and the conflict is an issue ({{gtMethod:GtLCodexStoredSessionExamples>>#directoryConflict}})
- the kind of agent the thread's header names: a session the user started, a sub-agent, or an internal agent (a guardian review, a review, a compaction); a store's sessions leave out the sub-agents and internal agents, and a thread of unknown kind stays listed ({{gtMethod:GtLCodexStoredSessionExamples>>#topLevelSessions}})
- partial threads: one known only from the index, one only as a compressed rollout, a header that is broken or comes after a long bad line; a broken line in the body is an issue only once the rollout is read
- token usage: the thread's total in the latest token_usage_record of the rollout, unknown when there is none or it lacks the total, and read again when the rollout's data changes ({{gtMethod:GtLCodexStoredSessionExamples>>#tokenUsageIsTheLatestThreadTotal}})
- lookups: a store reads only the threads changed in a recent span ({{gtMethod:GtLSessionStore>>#readSince:}}), and finds a thread by its id without reading the store, an archived or compressed one too

{{gtExample:GtLCodexStoredSessionExamples>>#directoryConflict|codeExpanded=false|previewExpanded=true|previewShow=#gtDirectoryEvidenceFor:|previewHeight=150}}

{{gtExample:GtLCodexStoredSessionExamples>>#topLevelSessions|codeExpanded=false|previewExpanded=true|previewShow=#gtAgentOriginsFor:|previewHeight=180}}
"
Class {
	#name : #GtLCodexStoredSessionExamples,
	#superclass : #GtLStoredSessionFixtures,
	#category : #'Gt4Llm-AgentSessions-Examples-Codex'
}

{ #category : #examples }
GtLCodexStoredSessionExamples >> aThreadWithoutARolloutHasNoConversation [
	"A thread known only from the index, or whose rollout is compressed, has no file to read: it reads as no entries, its entry reader reads nothing, and its Conversation view says that there is no conversation to read. That is no problem of the thread: only the compressed rollout is one."

	<gtExample>
	<return: #GtLCodexStoredSession>
	| store index compressed |
	store := self codexStore.
	index := store sessionWithId: self secondId.
	compressed := store sessionWithId: self compressedId.
	{index.
		compressed}
		do: [ :aSession | 
			| theEntries aView |
			self assert: aSession file isNil.
			theEntries := aSession readEntries.
			self assert: theEntries entries isEmpty.
			self assert: theEntries problems isEmpty.
			self assert: theEntries storedSession == aSession.
			self assert: aSession newEntryReader readAll entries isEmpty.
			aView := aSession gtEntriesFor: GtPhlowView empty.
			self assert: aView title equals: 'Conversation'.
			self
				assert: aView textBuilder value
				equals: 'No conversation to read: this session has no file that can be read. Either it is known only from an index, or its file is one that is not read, such as a compressed rollout. Its Sources view shows where it was found, and its Read problems view what could not be read.' ].
	self assert: index issues isEmpty.
	self assert: compressed issues size equals: 1.
	^ index
]

{ #category : #fixtures }
GtLCodexStoredSessionExamples >> addRecord: aRecord metadata: metadata to: session [
	aRecord
		file: (session file ifNil: [ FileSystem memory root / 'fixture.jsonl' ]);
		lineNumber: 1;
		rawData: metadata.
	session addRecord: aRecord.
	^ aRecord
]

{ #category : #examples }
GtLCodexStoredSessionExamples >> agentOrigins [
	<gtExample>
	<return: #Array>
	| sessions |
	sessions := {{'source' -> 'vscode'} asDictionary -> 'session'.
			{'thread_source' -> 'guardian_review'} asDictionary -> 'guardian review'.
			{'source'
					-> {'subagent' -> {'other' -> 'guardian'} asDictionary} asDictionary}
				asDictionary -> 'guardian review'.
			{'source' -> {'subagent' -> 'review'} asDictionary} asDictionary -> 'review'.
			{'source' -> {'subagent' -> 'compact'} asDictionary} asDictionary
				-> 'compact'.
			{'source'
					-> {'subagent'
								-> {'thread_spawn'
											-> {'parent_thread_id' -> self secondId.
													'agent_path' -> '/root/design'.
													'agent_nickname' -> 'Bacon'} asDictionary} asDictionary}
							asDictionary} asDictionary -> 'delegated agent'}
			collect: [ :case | 
				| session |
				session := self discoveredSession.
				self
					addRecord: GtLCodexIndexRecord new
					metadata: {'id' -> self firstId.
							'thread_name' -> 'Guardian review'.
							'updated_at' -> '2027-01-01T00:00:00Z'} asDictionary
					to: session.
				self
					addRecord: GtLCodexSessionMetaRecord new
					metadata: (case key copy
							at: 'id' put: self firstId;
							yourself)
					to: session.
				self assert: session agentKind equals: case value.
				self assert: session isSubagent equals: case value ~= 'session'.
				self
					assert: session isInternalAgent
					equals: (#('guardian review' 'review' 'compact') includes: case value).
				self assert: session isGuardianReview equals: case value = 'guardian review'.
				self assert: session hasRawBytes not.
				session ].
	self assert: sessions last agentPath equals: '/root/design'.
	self assert: sessions last agentNickname equals: 'Bacon'.
	self
		assert: sessions last parentSession
				== (sessions last store sessionWithId: self secondId).
	self assertViewsFor: {sessions second originRecord}.
	^ sessions
]

{ #category : #examples }
GtLCodexStoredSessionExamples >> anArchivedRolloutIsFoundByItsId [
	"A thread moved to archived_sessions/ is listed by a read, and found by its id as the Continue script finds it (storedSessionWithId:ifAbsent:); so is a compressed one, by the id in its name."

	<gtExample>
	<return: #GtLCodexStoredSession>
	| aRoot anId aCompressedId aStore aFound aCompressed |
	aRoot := FileSystem memory root / 'codex'.
	(aRoot / 'archived_sessions') ensureCreateDirectory.
	anId := '11111111-2222-4333-8444-555555555555'.
	aCompressedId := '66666666-7777-4888-8999-000000000000'.
	aRoot / 'archived_sessions'
		/ ('rollout-2026-01-01T00-00-00-' , anId , '.jsonl')
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: '{"timestamp":"2026-01-01T00:00:00Z","type":"session_meta","payload":{"id":"'
						, anId
						, '","cwd":"/tmp","timestamp":"2026-01-01T00:00:00Z","source":"cli"}}';
				lf ].
	aRoot / 'archived_sessions'
		/ ('rollout-2026-01-02T00-00-00-' , aCompressedId , '.jsonl.zst')
		binaryWriteStreamDo: [ :aStream | aStream nextPutAll: #[40 181 47 253] ].
	aStore := GtLCodexSessionStore on: aRoot.
	self assert: (aStore read sessionWithId: anId ifAbsent: [ nil ]) notNil.
	aFound := (GtLCodexSessionStore on: aRoot)
			storedSessionWithId: anId
			ifAbsent: [ nil ].
	self assert: aFound sessionId equals: anId.
	self assert: aFound recordedDirectoryPath equals: '/tmp'.
	self assert: aFound directory equals: '/tmp' asFileReference.
	aCompressed := (GtLCodexSessionStore on: aRoot)
			storedSessionWithId: aCompressedId
			ifAbsent: [ nil ].
	self assert: aCompressed sessionId equals: aCompressedId.
	^ aFound
]

{ #category : #fixtures }
GtLCodexStoredSessionExamples >> codexRootWithLines: theLines indexName: aName [
	| aRoot aDay |
	aRoot := FileSystem memory root / 'codex'.
	aDay := (aRoot / 'sessions' / '2026' / '12' / '01') ensureCreateDirectory.
	aDay / 'rollout-2026-12-01T10-00-00-11111111-1111-4111-8111-111111111111.jsonl'
		writeStreamDo: [ :aStream | 
			theLines
				do: [ :each | 
					aStream
						nextPutAll: each;
						lf ] ].
	aName
		ifNotNil: [ aRoot / 'session_index.jsonl'
				writeStreamDo: [ :aStream | 
					aStream
						nextPutAll: '{"id":"11111111-1111-4111-8111-111111111111","thread_name":"' , aName
								, '","updated_at":"2026-12-01T10:05:00Z"}';
						lf ] ].
	^ aRoot
]

{ #category : #examples }
GtLCodexStoredSessionExamples >> directoryConflict [
	<gtExample>
	<return: #GtLCodexStoredSession>
	| session other |
	session := self discoveredSession.
	other := GtLCodexSessionMetaRecord new
			file: FileSystem memory root / 'conflicting.jsonl';
			lineNumber: 1;
			rawData: {'id' -> self firstId.
					'cwd' -> '/other-project'} asDictionary;
			yourself.
	session addRecord: other.
	self assert: session directory equals: self projectDirectory.
	self assert: session directoryRecord == session rolloutRecords first.
	self
		assert: other selectionReason
		equals: 'Conflicting directory; earlier source retained'.
	self
		assert: (session issues
				anySatisfy: [ :issue | issue description includesSubstring: 'Conflicting project directory' ]).
	self assert: session hasRawBytes not.
	^ session
]

{ #category : #fixtures }
GtLCodexStoredSessionExamples >> discoveredSession [
	^ self codexStore sessionWithId: self firstId
]

{ #category : #examples }
GtLCodexStoredSessionExamples >> inspectorViews [
	<gtExample>
	<return: #GtLCodexStoredSession>
	| session store |
	session := self directoryConflict.
	store := session store.
	self
		assertViewsFor: {session.
				session indexRecords first.
				session rolloutRecords first.
				store sessionWithId: self secondId.
				store sessionWithId: self compressedId.
				(store sessionWithId: self compressedId) metadataRecords first.
				session allRecords last}.
	^ session
]

{ #category : #examples }
GtLCodexStoredSessionExamples >> invalidRolloutHeaderKeepsReading [
	<gtExample>
	<return: #GtLCodexSessionStore>
	| root file store |
	root := FileSystem memory root.
	file := root / 'sessions' / 'rollout-invalid-header.jsonl'.
	self
		writeRecords: {{'type' -> 'session_meta'.
					'payload' -> Dictionary new} asDictionary.
				{'type' -> 'session_meta'.
					'payload'
						-> {'id' -> self firstId.
								'cwd' -> self projectDirectory fullName} asDictionary} asDictionary}
		to: file.
	store := (GtLCodexSessionStore on: root) read.
	self
		assert: (store sessionWithId: self firstId) rolloutRecords first lineNumber
		equals: 2.
	self assert: store issues size equals: 1.
	self assert: store issues first lineNumber equals: 1.
	^ store
]

{ #category : #examples }
GtLCodexStoredSessionExamples >> longFirstLinesStillGiveTheFirstPromptAsTitle [
	"A Codex session without an index name is titled by the first line of its first prompt. A first line longer than the 64 KB the title reads first (a session_meta with long instructions, a first prompt pasted at length) does not hide that prompt: the title reads on in larger windows, and gives the first prompt the whole rollout gives. The list keeps its one session, with no issue."

	<gtExample>
	<return: #Array>
	| aLong theSessions |
	aLong := String new: 100000 withAll: $x.
	theSessions := {{'{"timestamp":"2026-12-01T10:00:00.000Z","type":"session_meta","payload":{"id":"11111111-1111-4111-8111-111111111111","timestamp":"2026-12-01T10:00:00.000Z","cwd":"/tmp","originator":"codex_cli_rs","cli_version":"0.1","source":"cli","instructions":"'
					, aLong , '"}}'.
				'{"timestamp":"2026-12-01T10:00:01.000Z","type":"event_msg","payload":{"type":"user_message","message":"Fix the bug\nin the parser"}}'}.
			{'{"timestamp":"2026-12-01T10:00:00.000Z","type":"session_meta","payload":{"id":"11111111-1111-4111-8111-111111111111","timestamp":"2026-12-01T10:00:00.000Z","cwd":"/tmp","originator":"codex_cli_rs","cli_version":"0.1","source":"cli"}}'.
				'{"timestamp":"2026-12-01T10:00:01.000Z","type":"event_msg","payload":{"type":"user_message","message":"Fix the bug '
					, aLong , '\nin the parser"}}'}}
			collect: [ :theLines | 
				| aStore |
				aStore := (GtLCodexSessionStore
						on: (self codexRootWithLines: theLines indexName: nil)) read.
				self assert: aStore sessions size equals: 1.
				self assert: aStore issues isEmpty.
				self
					assert: (GtLSessionEntryReader codexOn: aStore sessions first file) readAll title
					equals: aStore sessions first title.
				aStore sessions first ].
	self assert: theSessions first title equals: 'Fix the bug'.
	self assert: theSessions second title equals: 'Fix the bug ' , aLong.
	^ theSessions
]

{ #category : #examples }
GtLCodexStoredSessionExamples >> longMalformedFirstLineKeepsLaterRolloutHeader [
	<gtExample>
	<return: #GtLCodexStoredSession>
	| root file payload header store session |
	root := FileSystem memory root.
	file := root / 'sessions' / 'rollout-long-first-line.jsonl'.
	file parent ensureCreateDirectory.
	payload := {'id' -> self firstId.
			'cwd' -> self projectDirectory fullName.
			'timestamp' -> '2026-10-30T13:00:00Z'.
			'agent_nickname' -> 'Révision 🦊'} asDictionary.
	header := {'type' -> 'session_meta'.
			'payload' -> payload} asDictionary.
	file
		binaryWriteStreamDo: [ :stream | 
			stream
				nextPutAll: (ByteArray new: 40000 withAll: 65);
				nextPut: 255;
				nextPut: Character lf asciiValue;
				nextPutAll: (STONJSON toString: header) utf8Encoded;
				nextPut: Character lf asciiValue;
				nextPutAll: '{broken JSON' utf8Encoded ].
	store := (GtLCodexSessionStore on: root) read.
	session := store sessionWithId: self firstId.
	self assert: store sessions equals: {session}.
	self assert: session rolloutRecords first lineNumber equals: 2.
	self
		assert: (session rolloutRecords first rawData at: 'agent_nickname')
		equals: 'Révision 🦊'.
	self assert: store issues size equals: 1.
	self assert: store issues first lineNumber equals: 1.
	self assert: session hasRawBytes not.
	^ session
]

{ #category : #examples }
GtLCodexStoredSessionExamples >> malformedBodyIsDeferred [
	<gtExample>
	<return: #GtLCodexStoredSession>
	| session |
	session := self discoveredSession.
	session file
		writeStreamDo: [ :stream | 
			stream
				nextPutAll: (STONJSON
						toString: {'type' -> 'session_meta'.
								'payload' -> session rolloutRecords first rawData} asDictionary);
				lf;
				nextPutAll: '{broken JSON' ].
	self assert: session issues isEmpty.
	self assert: session hasParsedRecords not.
	self assert: session recordCount equals: 1.
	self assert: session issues size equals: 1.
	self assert: session issues first lineNumber equals: 2.
	^ session
]

{ #category : #examples }
GtLCodexStoredSessionExamples >> metadataViewsStayLazy [
	<gtExample>
	<return: #GtLCodexStoredSession>
	| session result |
	session := self discoveredSession.
	#(gtMetadataRecordsFor: gtTitleEvidenceFor: gtDirectoryEvidenceFor: gtDetailsFor: gtSourcesFor: gtIssuesFor:)
		do: [ :selector | 
			result := GtPhlowViewTester new
					testView: (session perform: selector with: GtPhlowView empty).
			self assert: (result isOk or: [ result isEmpty ]) description: selector.
			self assert: session hasRawBytes not.
			self assert: session hasParsedRecords not ].
	result := GtPhlowViewTester new
			testView: (GtLStoredSession sessionsView: GtPhlowView empty items: [ {session} ]).
	self assert: result isOk.
	self assert: session hasRawBytes not.
	^ session
]

{ #category : #examples }
GtLCodexStoredSessionExamples >> partialMetadata [
	<gtExample>
	<return: #GtLCodexSessionStore>
	| store index compressed |
	store := self codexStore.
	index := store sessionWithId: self secondId.
	compressed := store sessionWithId: self compressedId.
	self assert: index title equals: 'Index only'.
	self assert: index issues isEmpty.
	self
		assert: compressed metadataRecords first class
		equals: GtLCodexCompressedRolloutRecord.
	self assert: compressed issues size equals: 1.
	{index.
		compressed}
		do: [ :session | 
			self assert: session file isNil.
			self assert: session directory isNil.
			self assert: session agentKind equals: 'unknown'.
			self assert: session hasRawBytes not ].
	^ store
]

{ #category : #examples }
GtLCodexStoredSessionExamples >> readSinceUsesRecentRolloutsAndTheirIndexTitles [
	<gtExample>
	<return: #GtLCodexSessionStore>
	| root cutoff visible guardian compressed old header store session |
	root := FileSystem memory root.
	cutoff := DateAndTime fromString: '2026-11-01T10:00:00Z'.
	visible := root / 'sessions' / 'rollout-visible.jsonl'.
	guardian := root / 'sessions' / 'rollout-guardian.jsonl'.
	compressed := root / 'archived_sessions'
			/ ('rollout-old-date-' , self compressedId , '.jsonl.zst').
	old := root / 'sessions' / 'rollout-malformed-old.jsonl'.
	header := [ :id :origin | 
		{'type' -> 'session_meta'.
			'payload'
				-> {'id' -> id.
						'cwd' -> self projectDirectory fullName.
						'timestamp' -> '2026-10-30T10:00:00Z'.
						'thread_source' -> origin} asDictionary} asDictionary ].
	self writeRecords: {header value: self firstId value: 'user'} to: visible.
	self
		writeRecords: {header value: self secondId value: 'guardian_review'}
		to: guardian.
	self writeRecords: #() to: compressed.
	old writeStreamDo: [ :stream | stream nextPutAll: '{broken JSON' ].
	self
		writeRecords: {{'id' -> self firstId.
					'thread_name' -> 'Retained title'.
					'updated_at' -> '2026-10-30T12:00:00Z'} asDictionary.
				{'id' -> 'index-only'.
					'thread_name' -> 'No rollout'} asDictionary}
		to: root / 'session_index.jsonl'.
	self modificationTime: cutoff forFile: visible.
	self modificationTime: cutoff + 1 second forFile: guardian.
	self modificationTime: cutoff + 1 second forFile: compressed.
	self modificationTime: cutoff - 1 second forFile: old.
	store := (GtLCodexSessionStore on: root) readSinceCutoff: cutoff.
	self
		assert: (store sessions collect: [ :aSession | aSession sessionId ]) asSet
		equals: {self firstId.
				self compressedId} asSet.
	self assert: (store sessionWithId: self secondId) isSubagent.
	self assert: (store sessionWithId: 'index-only' ifAbsent: [ nil ]) isNil.
	session := store sessionWithId: self firstId.
	self assert: session metadataRecords first isIndexRecord.
	self assert: session title equals: 'Retained title'.
	self assert: session hasRawBytes not.
	self assert: (store issues noneSatisfy: [ :issue | issue file = old ]).
	store read.
	self assert: (store sessionWithId: 'index-only') title equals: 'No rollout'.
	self assert: (store issues anySatisfy: [ :issue | issue file = old ]).
	^ store
]

{ #category : #examples }
GtLCodexStoredSessionExamples >> rolloutLinesAreLazy [
	"Discovering a rollout keeps only its bytes: no slot of the session holds the decoded text, which rawData decodes when asked."

	<gtExample>
	<return: #GtLCodexStoredSession>
	| session |
	session := self discoveredSession.
	self assert: session hasParsedRecords not.
	self assert: session recordCount equals: 2.
	self assert: session hasRawBytes.
	self
		assert: ((1 to: session class instSize)
				noneSatisfy: [ :index | 
					| value |
					value := session instVarAt: index.
					value isString and: [ value includesSubstring: 'session_meta' ] ]).
	self assert: (session rawData includesSubstring: 'session_meta').
	self assert: session hasParsedRecords.
	self assert: session allRecords first kind equals: 'session_meta'.
	self assert: session allRecords last kind equals: 'response_item'.
	self assert: session allRecords last session == session.
	self assert: session allRecords last lineNumber equals: 2.
	self assert: (session recordKinds at: 'response_item') equals: 1.
	^ session
]

{ #category : #private }
GtLCodexStoredSessionExamples >> sessionWithRolloutLines: theLines [
	"The first thread of the Codex store, whose rollout is theLines (one JSON object each, joined by line feeds as in a rollout file)"

	^ (self codexStore sessionWithId: self firstId)
		rawData: (String lf join: theLines);
		yourself
]

{ #category : #examples }
GtLCodexStoredSessionExamples >> titleSelection [
	<gtExample>
	<return: #GtLCodexStoredSession>
	| session record |
	session := self discoveredSession.
	self assert: session title equals: 'Current title'.
	self assert: session titleRecord == session indexRecords first.
	record := self
			addRecord: GtLCodexIndexRecord new
			metadata: {'id' -> self firstId.
					'thread_name' -> 'Renamed'.
					'updated_at' -> '2026-10-30T14:00:00Z'} asDictionary
			to: session.
	self assert: session title equals: 'Renamed'.
	self assert: session titleRecord == record.
	self assert: record selectionReason equals: 'Selected title'.
	record := self
			addRecord: GtLCodexIndexRecord new
			metadata: {'id' -> self firstId.
					'thread_name' -> 'Invalid date'.
					'updated_at' -> 'invalid'} asDictionary
			to: session.
	self assert: session title equals: 'Renamed'.
	self assert: record issues size equals: 1.
	self assert: record selectionReason equals: 'No valid update time'.
	self assert: session hasRawBytes not.
	^ session
]

{ #category : #'examples - token usage' }
GtLCodexStoredSessionExamples >> tokenUsageFollowsTheRolloutsData [
	"New raw data replaces what was read: the token usage is that of the new records."

	<gtExample>
	<return: #GtLCodexStoredSession>
	| session |
	session := self tokenUsageIsTheLatestThreadTotal.
	session
		rawData: '{"type":"token_usage_record","payload":{"thread_token_usage":{"total_tokens":0}}}'.
	self assert: session totalTokenUsage equals: 0.
	session rawData: ''.
	self assert: session totalTokenUsage isNil.
	^ session
]

{ #category : #'examples - token usage' }
GtLCodexStoredSessionExamples >> tokenUsageIsTheLatestThreadTotal [
	"The thread's token usage is the thread total of the last token_usage_record in the rollout, whatever the records' times; the totals of a turn, of a request or of other records do not count."

	<gtExample>
	<return: #GtLCodexStoredSession>
	| session |
	session := self
			sessionWithRolloutLines: #('{"type":"token_usage_record","timestamp":"2026-12-23T12:00:00Z","payload":{"thread_token_usage":{"total_tokens":100}}}' '{"type":"token_usage_record","timestamp":"2026-12-23T11:00:00Z","payload":{"thread_token_usage":{"total_tokens":250},"usage":{"total_tokens":5},"turn_token_usage":{"total_tokens":20}}}' '{"type":"response_item","payload":{"total_tokens":999}}').
	self assert: session totalTokenUsage equals: 250.
	^ session
]

{ #category : #'examples - token usage' }
GtLCodexStoredSessionExamples >> tokenUsageOfAnIncompleteLatestRecordIsUnknown [
	"A latest token_usage_record without a payload, without the thread's usage or without its total gives no token usage, even when an earlier record had one."

	<gtExample>
	<return: #Array>
	^ #('{"type":"token_usage_record"}' '{"type":"token_usage_record","payload":null}' '{"type":"token_usage_record","payload":"text"}' '{"type":"token_usage_record","payload":{}}' '{"type":"token_usage_record","payload":{"thread_token_usage":null}}' '{"type":"token_usage_record","payload":{"thread_token_usage":{}}}' '{"type":"token_usage_record","payload":{"thread_token_usage":{"total_tokens":null}}}')
		collect: [ :aLine | 
			| session |
			session := self
					sessionWithRolloutLines: {'{"type":"token_usage_record","payload":{"thread_token_usage":{"total_tokens":100}}}'.
							aLine}.
			self assert: session totalTokenUsage isNil.
			session ]
]

{ #category : #'examples - token usage' }
GtLCodexStoredSessionExamples >> tokenUsageWithoutUsageRecordsIsUnknown [
	"An empty rollout, or one whose only token counts are those of token_count events or of other records, gives no token usage."

	<gtExample>
	<return: #Array>
	| sessions |
	sessions := {self sessionWithRolloutLines: #().
			self
				sessionWithRolloutLines: #('{"type":"event_msg","payload":{"type":"token_count","info":{"total_token_usage":{"total_tokens":999}}}}' '{"type":"assistant","usage":{"total_tokens":888}}')}.
	sessions do: [ :each | self assert: each totalTokenUsage isNil ].
	^ sessions
]

{ #category : #examples }
GtLCodexStoredSessionExamples >> topLevelSessions [
	<gtExample>
	<return: #GtLCodexSessionStore>
	| store guardian delegated root |
	store := self codexStore.
	root := store sessionWithId: self firstId.
	root
		addRecord: (GtLCodexSessionMetaRecord new
				file: root file;
				lineNumber: 1;
				rawData: {'id' -> root sessionId.
						'source' -> 'vscode'} asDictionary;
				yourself).
	guardian := store sessionAt: 'guardian-child'.
	guardian
		addRecord: (GtLCodexSessionMetaRecord new
				file: root file;
				lineNumber: 1;
				rawData: {'id' -> guardian sessionId.
						'thread_source' -> 'guardian_review'.
						'parent_thread_id' -> root sessionId.
						'cwd' -> self projectDirectory fullName} asDictionary;
				yourself).
	delegated := store sessionAt: 'delegated-child'.
	delegated
		addRecord: (GtLCodexSessionMetaRecord new
				file: root file;
				lineNumber: 1;
				rawData: {'id' -> delegated sessionId.
						'cwd' -> self projectDirectory fullName.
						'source'
							-> {'subagent'
										-> {'thread_spawn'
													-> {'parent_thread_id' -> root sessionId.
															'agent_path' -> '/root/design'} asDictionary} asDictionary}
									asDictionary} asDictionary;
				yourself).
	self assert: (store sessions includes: root).
	self assert: (store sessions includes: guardian) not.
	self assert: (store sessions includes: delegated) not.
	self assert: (store allSessions includes: guardian).
	self assert: (store subagents includes: delegated).
	self assert: (store internalAgents includes: guardian).
	self assert: (store sessionWithId: guardian sessionId) == guardian.
	self assert: guardian parentSession == root.
	self
		assert: (store allSessions allSatisfy: [ :session | session hasRawBytes not ]).
	self assert: (store sessions includes: (store sessionWithId: self secondId)).
	self
		assert: (store sessions includes: (store sessionWithId: self compressedId)).
	self
		assert: (store sessionWithId: self compressedId) agentKind
		equals: 'unknown'.
	self
		assert: ((store forDirectory: self projectDirectory) sessions noneSatisfy: [ :aSession | aSession isSubagent ]).
	self
		assert: ((store forDirectory: self projectDirectory) unresolvedSessions
				noneSatisfy: [ :aSession | aSession isSubagent ]).
	self assertViewsFor: {store}.
	self
		assert: (store allSessions allSatisfy: [ :session | session hasRawBytes not ]).
	^ store
]

{ #category : #examples }
GtLCodexStoredSessionExamples >> viewTitleIsTheListTitle [
	"A Codex session's plain view shows the title its list shows, the thread name of session_index.jsonl, else the first line of the first prompt: with an index name, without any title, and with only a thread_name_updated event in the rollout (the list reads only the head of the rollout, for its first prompt)."

	<gtExample>
	<return: #Array>
	| theTitles |
	theTitles := {'Index name'.
			nil.
			nil}
			with: {#().
					#().
					{'{"timestamp":"2026-12-01T10:00:02.000Z","type":"event_msg","payload":{"type":"thread_name_updated","thread_name":"Event name"}}'}}
			collect: [ :anIndexName :theMoreLines | 
				| aRoot aStore aListed aLookedUp |
				aRoot := self
						codexRootWithLines: {'{"timestamp":"2026-12-01T10:00:00.000Z","type":"session_meta","payload":{"id":"11111111-1111-4111-8111-111111111111","timestamp":"2026-12-01T10:00:00.000Z","cwd":"/tmp","originator":"codex_cli_rs","cli_version":"0.1","source":"cli"}}'.
								'{"timestamp":"2026-12-01T10:00:01.000Z","type":"event_msg","payload":{"type":"user_message","message":"Fix the bug\nin the parser"}}'} , theMoreLines
						indexName: anIndexName.
				aStore := (GtLCodexSessionStore on: aRoot) read.
				aListed := aStore sessions first.
				aLookedUp := (GtLCodexSessionStore on: aRoot)
						storedSessionWithId: '11111111-1111-4111-8111-111111111111'
						ifAbsent: [ nil ].
				self assert: aLookedUp title equals: aListed title.
				self assert: aListed readEntries title equals: aListed title.
				self assert: aLookedUp readEntries title equals: aListed title.
				aListed title ].
	self
		assert: theTitles asArray
		equals: #('Index name' 'Fix the bug' 'Fix the bug').
	^ theTitles
]
