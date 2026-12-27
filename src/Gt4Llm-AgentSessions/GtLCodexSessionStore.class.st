"
I am the store of Codex's sessions under a root folder (the user's own: `~/.codex`, or the folder CODEX_HOME names).

Codex writes each session (a thread) as a rollout file, `sessions/YYYY/MM/DD/rollout-<time>-<id>.jsonl` (archived ones under `archived_sessions/`), and keeps the threads' names and update times in `session_index.jsonl`. To list the sessions I read the index and only the header of each rollout, up to its session_meta record (in its first 50 lines, else an issue); the conversation stays unread. A compressed rollout (`.jsonl.zst`) gives only the id its name holds, and the SQLite index (`state_*.sqlite`) is not opened: both are issues, so that a gap in what I found is visible. The SQLite one is mine, on a full read; the compressed rollout one is its thread's, which the Check every session action of my Read problems view lists with those of the other threads.

Codex also runs sub-agents as threads: an agent one thread delegates work to, or one of Codex's own (a review, a compaction, a guardian review). {{gtMethod:GtLCodexSessionStore>>#sessions}} leaves out these sub-agents, so the list shows what the user started; a thread whose origin is not recorded stays in it. {{gtMethod:GtLCodexSessionStore>>#allSessions}} keeps every thread, and my Agent origins view tells which is which.

Lookups that do not read the whole store:
- {{gtMethod:GtLCodexSessionStore>>#storedSessionWithId:ifAbsent:}}: the latest rollout of an id, read up to its header, and that id's lines of `session_index.jsonl` for its title and update time;
- {{gtMethod:GtLCodexSessionStore>>#rolloutOf:since:until:}}: the rollout of an id among the day folders since a time, at most the last week;
- {{gtMethod:GtLCodexSessionStore>>#sessionStartedIn:since:until:excluding:}}: the thread a Codex run started in a folder, that is the oldest top-level thread of that folder that started since the run began (with a clock margin) and whose id the caller does not exclude, so that two runs in one folder never take each other's thread.

Each session I find is a {{gtClass:GtLCodexStoredSession}}.

{{gtExample:GtLCodexStoredSessionExamples>>#topLevelSessions|codeExpanded=false|previewExpanded=true|previewShow=#gtAgentOriginsFor:|previewHeight=180}}
"
Class {
	#name : #GtLCodexSessionStore,
	#superclass : #GtLSessionStore,
	#category : #'Gt4Llm-AgentSessions-Codex'
}

{ #category : #defaults }
GtLCodexSessionStore class >> clockMargin [
	"How much earlier than a launch a session may say it started: the clocks of the launching image and of Codex are not one."

	^ 10 seconds
]

{ #category : #accessing }
GtLCodexSessionStore >> agentName [
 ^ 'Codex'
]

{ #category : #accessing }
GtLCodexSessionStore >> allSessions [
	"All discovered sessions, including internal and delegated agents."

	^ super sessions
]

{ #category : #classes }
GtLCodexSessionStore >> compressedRolloutRecordClass [
	"The class of the record of a compressed rollout. A deprecated subclass answers its old name, so that released code that checks the class keeps working."

	^ GtLCodexCompressedRolloutRecord
]

{ #category : #lookup }
GtLCodexSessionStore >> dayFoldersFrom: aStart to: anEnd [
	"Codex files a session under the local date it started; the day before the start and the day after the end are looked at too, for a clock or a time zone that differs, and at most the last week."

	| aRoot aDate aLastDate theFolders |
	aRoot := self rootDirectoryToRead.
	aLastDate := anEnd asLocal asDate next.
	aDate := aStart asLocal asDate previous.
	(aLastDate subtractDate: aDate) > 7 ifTrue: [ aDate := aLastDate addDays: -7 ].
	theFolders := OrderedCollection new.
	[ aDate <= aLastDate ]
		whileTrue: [ theFolders
				add: aRoot / 'sessions' / (aDate year printPaddedWith: $0 to: 4)
						/ (aDate monthIndex printPaddedWith: $0 to: 2)
						/ (aDate dayOfMonth printPaddedWith: $0 to: 2).
			aDate := aDate next ].
	^ theFolders
]

{ #category : #defaults }
GtLCodexSessionStore >> defaultDirectoryInHome [
	^ (FileLocator home / '.codex') asFileReference
]

{ #category : #views }
GtLCodexSessionStore >> gtAgentOriginsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Agent origins';
		priority: 5;
		question: 'Which Codex threads of this store did the user start, and which are sub-agents (delegated by another thread, or Codex''s own reviews and compactions) that the Sessions list leaves out?';
		items: [ self allSessions ];
		column: 'Kind' text: [ :aSession | aSession agentKind ];
		column: 'Title' text: [ :aSession | aSession title ];
		column: 'Agent' text: [ :aSession | aSession agentNickname ifNil: [ '' ] ];
		column: 'Path' text: [ :aSession | aSession agentPath ifNil: [ '' ] ];
		column: 'Parent thread' text: [ :aSession | aSession parentThreadId ifNil: [ '' ] ];
		column: 'Session ID' text: [ :aSession | aSession sessionId ]
]

{ #category : #classes }
GtLCodexSessionStore >> indexRecordClass [
	"The class of a session_index.jsonl record. A deprecated subclass answers its old name, so that released code that checks the class keeps working."

	^ GtLCodexIndexRecord
]

{ #category : #accessing }
GtLCodexSessionStore >> internalAgents [
	^ self allSessions select: [ :aSession | aSession isInternalAgent ]
]

{ #category : #reading }
GtLCodexSessionStore >> readIndex: aFile [
	self readIndex: aFile matching: nil
]

{ #category : #private }
GtLCodexSessionStore >> readIndex: aFile matching: sessionIds [
	self
		readJsonLines: aFile
		limit: Float infinity
		do: [ :data :line | 
			(sessionIds isNil or: [ sessionIds includes: (data at: 'id') ])
				ifTrue: [ | record |
					record := self indexRecordClass new
							file: aFile;
							lineNumber: line;
							rawData: data;
							yourself.
					(self sessionAt: record sessionId) addRecord: record ].
			false ]
]

{ #category : #private }
GtLCodexSessionStore >> readRollout: aFile do: aBlock [
	self
		readJsonLines: aFile
		limit: 50
		do: [ :data :line | 
			(data at: 'type' ifAbsent: [ '' ]) = 'session_meta'
				ifTrue: [ aBlock
						value: (self sessionMetaRecordClass new
								file: aFile;
								lineNumber: line;
								rawData: (data at: 'payload');
								yourself).
					^ self ].
			false ].
	self
		issueFor: aFile
		line: nil
		description: 'No session_meta record found in the first 50 records'
]

{ #category : #lookup }
GtLCodexSessionStore >> readRolloutHeaderOf: aFile [
	"The rollout's header: its session_meta, or for a compressed rollout the id its name gives."
	(aFile basename endsWith: '.jsonl.zst')
		ifTrue: [ ^ self recordOfCompressedRollout: aFile do: [ :aRecord | (self sessionAt: aRecord sessionId) addRecord: aRecord ] ].
	self readRollout: aFile do: [ :aRecord | (self sessionAt: aRecord sessionId) addRecord: aRecord ]
]

{ #category : #private }
GtLCodexSessionStore >> readRolloutsSince: cutoff do: aBlock [
	#('sessions' 'archived_sessions')
		do: [ :name | 
			| directory |
			directory := rootDirectory / name.
			directory isDirectory
				ifTrue: [ directory allEntries
						do: [ :entry | 
							| file basename uncompressed |
							file := entry reference.
							basename := file basename.
							uncompressed := basename endsWith: '.jsonl'.
							((entry isFile and: [ basename beginsWith: 'rollout-' ])
								and: [ (uncompressed or: [ basename endsWith: '.jsonl.zst' ])
										and: [ self entry: entry modifiedSince: cutoff ] ])
								ifTrue: [ uncompressed
										ifTrue: [ self readRollout: file do: aBlock ]
										ifFalse: [ self recordOfCompressedRollout: file do: aBlock ] ] ] ] ]
]

{ #category : #reading }
GtLCodexSessionStore >> readSessions [
	| index |
	index := rootDirectory / 'session_index.jsonl'.
	index isFile ifTrue: [ self readIndex: index ].
	self
		readRolloutsSince: nil
		do: [ :record | (self sessionAt: record sessionId) addRecord: record ].
	rootDirectory children
		do: [ :file | 
			((file basename beginsWith: 'state_') and: [ file basename endsWith: '.sqlite' ])
				ifTrue: [ self
						issueFor: file
						line: nil
						description: 'SQLite index not read; discovery uses rollout files and session_index.jsonl' ] ]
]

{ #category : #private }
GtLCodexSessionStore >> readSessionsSince: cutoff [
	| rollouts sessionIds index |
	rollouts := OrderedCollection new.
	self
		readRolloutsSince: cutoff
		do: [ :record | 
			self validateSessionId: record sessionId.
			rollouts add: record ].
	rollouts ifEmpty: [ ^ self ].
	sessionIds := (rollouts collect: [ :aRecord | aRecord sessionId ]) asSet.
	index := rootDirectory / 'session_index.jsonl'.
	index isFile ifTrue: [ self readIndex: index matching: sessionIds ].
	rollouts do: [ :record | (self sessionAt: record sessionId) addRecord: record ]
]

{ #category : #private }
GtLCodexSessionStore >> recordOfCompressedRollout: aFile do: aBlock [
	"The record of a compressed rollout, from the id its name ends with; its content is not read."

	[ | basename identifier record |
	basename := aFile basename allButLast: '.jsonl.zst' size.
	identifier := basename last: 36.
	UUID fromString: identifier.
	record := self compressedRolloutRecordClass new
			file: aFile;
			rawData: {'filenameSessionId' -> identifier} asDictionary;
			yourself.
	aBlock value: record ]
		on: Error
		do: [ :error |
			self
				issueFor: aFile
				line: nil
				description: error messageText ]
]

{ #category : #lookup }
GtLCodexSessionStore >> rolloutFilesIn: aFolder [
	"The rollouts under aFolder, compressed ones too (rollout-<time>-<id>.jsonl or .jsonl.zst)."
	aFolder isDirectory ifFalse: [ ^ #() ].
	^ aFolder allChildren
		select: [ :each | 
			(each basename beginsWith: 'rollout-')
				and: [ ((each basename endsWith: '.jsonl') or: [ each basename endsWith: '.jsonl.zst' ]) and: [ each isFile ] ] ]
]

{ #category : #lookup }
GtLCodexSessionStore >> rolloutOf: anId [
	"The rollout of a thread anywhere under sessions/ or archived_sessions/ (where read finds it too), the latest copy by the time in its name, or nil."

	| aRoot |
	aRoot := self rootDirectoryToRead.
	^ self
		rolloutOf: anId
		in: (self rolloutFilesIn: aRoot / 'sessions') , (self rolloutFilesIn: aRoot / 'archived_sessions')
]

{ #category : #lookup }
GtLCodexSessionStore >> rolloutOf: anId in: theFiles [
	| theRollouts |
	(anId isString and: [ anId notEmpty and: [ (anId includes: $/) not ] ]) ifFalse: [ ^ nil ].
	theRollouts := theFiles
			select: [ :each | (each basename endsWith: '-' , anId , '.jsonl') or: [ each basename endsWith: '-' , anId , '.jsonl.zst' ] ].
	^ theRollouts ifEmpty: [ nil ] ifNotEmpty: [ (theRollouts asSortedCollection: [ :a :b | a basename >= b basename ]) first ]
]

{ #category : #lookup }
GtLCodexSessionStore >> rolloutOf: anId since: aDateAndTime until: aNow [
	"The rollout of a thread among those filed since aDateAndTime, the latest copy by the time in its name; nil while there is none (no read of the whole home)."
	^ self rolloutOf: anId in: ((self dayFoldersFrom: aDateAndTime to: aNow) flatCollect: [ :each | self rolloutFilesIn: each ])
]

{ #category : #defaults }
GtLCodexSessionStore >> rootVariableName [
	^ 'CODEX_HOME'
]

{ #category : #classes }
GtLCodexSessionStore >> sessionMetaRecordClass [
	"The class of a rollout's session_meta record. A deprecated subclass answers its old name, so that released code that checks the class keeps working."

	^ GtLCodexSessionMetaRecord
]

{ #category : #lookup }
GtLCodexSessionStore >> sessionStartedIn: aFolder since: aDateAndTime until: aNow excluding: aBlock [
	"The oldest top-level thread whose session_meta names aFolder and that started at aDateAndTime or later (with the clock margin), of an id aBlock does not exclude; only rollouts changed since then are opened, each up to its session_meta. The oldest, so that two runs in one shared folder never take each other's ids."

	| aSince aStore theSessions |
	aSince := aDateAndTime - self class clockMargin.
	aStore := self class on: self rootDirectoryToRead.
	(self dayFoldersFrom: aSince to: aNow)
		do: [ :aDayFolder |
			(self rolloutFilesIn: aDayFolder)
				do: [ :each | each modificationTime >= aSince ifTrue: [ aStore readRolloutHeaderOf: each ] ] ].
	theSessions := aStore sessions
			select: [ :each |
				each createdAt notNil
					and: [ each createdAt >= aSince
							and: [ (each directory ifNotNil: [ :aDirectory | aDirectory fullName ])
									= aFolder fullName and: [ (aBlock value: each sessionId) not ] ] ] ].
	^ theSessions
		ifEmpty: [ nil ]
		ifNotEmpty: [ (theSessions asSortedCollection: [ :a :b | a createdAt <= b createdAt ]) first ]
]

{ #category : #accessing }
GtLCodexSessionStore >> sessions [
	"Browse top-level agents, excluding known subagents. Missing origin metadata stays visible."

	^ super sessions reject: [ :aSession | aSession isSubagent ]
]

{ #category : #private }
GtLCodexSessionStore >> storedSessionClass [
	^ GtLCodexStoredSession
]

{ #category : #lookup }
GtLCodexSessionStore >> storedSessionOn: aFile [
	"A stored session of a rollout I know of, without reading the store: the rollout's header, and the lines of session_index.jsonl about its thread (its title and update time, as a store read gives them). A sub-agent's thread too (sessions leaves sub-agents out, allSessions keeps them)."

	| aRoot aStore anIndex |
	aRoot := self rootDirectoryToRead.
	aStore := self class on: aRoot.
	aStore readRolloutHeaderOf: aFile.
	anIndex := aRoot / 'session_index.jsonl'.
	(anIndex isFile and: [ aStore allSessions notEmpty ])
		ifTrue: [ aStore
				readIndex: anIndex
				matching: (aStore allSessions collect: [ :each | each sessionId ]) asSet ].
	^ aStore allSessions
		ifEmpty: [ nil ]
		ifNotEmpty: [ :theSessions | theSessions first ]
]

{ #category : #lookup }
GtLCodexSessionStore >> storedSessionWithId: anId ifAbsent: aBlock [
	"Targeted: the thread's rollout, read up to its session_meta, without reading the store."
	^ (self rolloutOf: anId) ifNil: [ aBlock value ] ifNotNil: [ :aFile | (self storedSessionOn: aFile) ifNil: [ aBlock value ] ]
]

{ #category : #accessing }
GtLCodexSessionStore >> subagents [
	^ self allSessions select: [ :aSession | aSession isSubagent ]
]
