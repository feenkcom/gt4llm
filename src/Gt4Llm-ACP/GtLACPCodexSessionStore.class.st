"
I discover Codex sessions from index entries and byte-streamed rollout headers. sessions is the default browsing collection: known internal and delegated subagents are omitted, while missing origin metadata remains visible. allSessions retains every discovered session for provenance and direct lookup. Agent origins, internalAgents and subagents operate on that complete collection. Full rollout bodies remain unread until requested. Compressed files expose filename identity and explicit coverage issues; SQLite indices are not opened.
"
Class {
	#name : #GtLACPCodexSessionStore,
	#superclass : #GtLACPExternalSessionStore,
	#category : #'Gt4Llm-ACP-Session discovery'
}

{ #category : #accessing }
GtLACPCodexSessionStore >> agentName [
 ^ 'Codex'
]

{ #category : #accessing }
GtLACPCodexSessionStore >> allSessions [
	"All discovered sessions, including internal and delegated agents."

	^ super sessions
]

{ #category : #defaults }
GtLACPCodexSessionStore >> defaultDirectory [
 | configured |
 configured := OSEnvironment current at: 'CODEX_HOME' ifAbsent: [ nil ].
 ^ configured isEmptyOrNil
  ifTrue: [ (FileLocator home / '.codex') asFileReference ]
  ifFalse: [ configured asFileReference ]
]

{ #category : #'gt - views' }
GtLACPCodexSessionStore >> gtAgentOriginsFor: aView [
	"Which discovered sessions are internal or delegated agents, including those omitted from Sessions?"

	<gtView>
	^ aView columnedList
		title: 'Agent origins';
		priority: 5;
		items: [ self allSessions ];
		column: 'Kind' text: #agentKind;
		column: 'Title' text: #title;
		column: 'Agent' text: [ :session | session agentNickname ifNil: [ '' ] ];
		column: 'Path' text: [ :session | session agentPath ifNil: [ '' ] ];
		column: 'Parent thread'
			text: [ :session | session parentThreadId ifNil: [ '' ] ];
		column: 'Session ID' text: #sessionId
]

{ #category : #accessing }
GtLACPCodexSessionStore >> internalAgents [
	^ self allSessions select: #isInternalAgent
]

{ #category : #accessing }
GtLACPCodexSessionStore >> issues [
	^ super issues , (sessions values flatCollect: #issues)
]

{ #category : #clients }
GtLACPCodexSessionStore >> newClient [
	^ GtLACPCodexClient new
]

{ #category : #private }
GtLACPCodexSessionStore >> readCompressedRollout: aFile do: aBlock [
	[ | basename identifier record |
	basename := aFile basename allButLast: '.jsonl.zst' size.
	identifier := basename last: 36.
	UUID fromString: identifier.
	record := GtLACPCodexCompressedRolloutRecord new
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

{ #category : #reading }
GtLACPCodexSessionStore >> readIndex: aFile [
	self readIndex: aFile matching: nil
]

{ #category : #private }
GtLACPCodexSessionStore >> readIndex: aFile matching: sessionIds [
	self
		readJsonLines: aFile
		limit: Float infinity
		do: [ :data :line | 
			(sessionIds isNil or: [ sessionIds includes: (data at: 'id') ])
				ifTrue: [ | record |
					record := GtLACPCodexIndexRecord new
							file: aFile;
							lineNumber: line;
							rawData: data;
							yourself.
					(self sessionAt: record sessionId) addRecord: record ].
			false ]
]

{ #category : #private }
GtLACPCodexSessionStore >> readRollout: aFile do: aBlock [
	self
		readJsonLines: aFile
		limit: 50
		do: [ :data :line | 
			(data at: 'type' ifAbsent: [ '' ]) = 'session_meta'
				ifTrue: [ aBlock
						value: (GtLACPCodexRolloutRecord new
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

{ #category : #private }
GtLACPCodexSessionStore >> readRolloutsSince: cutoff do: aBlock [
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
										ifFalse: [ self readCompressedRollout: file do: aBlock ] ] ] ] ]
]

{ #category : #reading }
GtLACPCodexSessionStore >> readSessions [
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
GtLACPCodexSessionStore >> readSessionsSince: cutoff [
	| rollouts sessionIds index |
	rollouts := OrderedCollection new.
	self
		readRolloutsSince: cutoff
		do: [ :record | 
			self validateSessionId: record sessionId.
			rollouts add: record ].
	rollouts ifEmpty: [ ^ self ].
	sessionIds := (rollouts collect: #sessionId) asSet.
	index := rootDirectory / 'session_index.jsonl'.
	index isFile ifTrue: [ self readIndex: index matching: sessionIds ].
	rollouts do: [ :record | (self sessionAt: record sessionId) addRecord: record ]
]

{ #category : #accessing }
GtLACPCodexSessionStore >> sessions [
	"Browse top-level agents, excluding known subagents. Missing origin metadata stays visible."

	^ super sessions reject: #isSubagent
]

{ #category : #private }
GtLACPCodexSessionStore >> storedSessionClass [
	^ GtLACPCodexStoredSession
]

{ #category : #accessing }
GtLACPCodexSessionStore >> subagents [
	^ self allSessions select: #isSubagent
]
