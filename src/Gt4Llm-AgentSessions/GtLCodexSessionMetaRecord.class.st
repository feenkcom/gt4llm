"
I am the session_meta record at the start of a Codex rollout: the thread's id, project folder, start time and origin.

To find a session, my store reads its rollout only up to me. More of the rollout is read only for the first prompt, when the index gives the thread no name ({{gtMethod:GtLCodexStoredSession>>#title}}), for the entries, and for the detail views, which read the whole file ({{gtMethod:GtLFileStoredSession>>#allRecords}}). My project folder must be an absolute path; otherwise I give none and my issues say why.

My origin fields say what started the thread: the user, an agent another thread delegated to (with its parent thread, nickname and path), or one of Codex's own (a review, a compaction, a guardian review). {{gtMethod:GtLCodexSessionMetaRecord>>#agentKind}} names it, {{gtMethod:GtLCodexSessionMetaRecord>>#isSubagent}} and {{gtMethod:GtLCodexSessionMetaRecord>>#isInternalAgent}} sort it, and my Agent origin view shows the fields.
"
Class {
	#name : #GtLCodexSessionMetaRecord,
	#superclass : #GtLCodexSessionRecord,
	#category : #'Gt4Llm-AgentSessions-Codex'
}

{ #category : #accessing }
GtLCodexSessionMetaRecord >> agentKind [
	| subagent |
	self isGuardianReview ifTrue: [ ^ 'guardian review' ].
	subagent := self subagentSource.
	subagent = 'review' ifTrue: [ ^ 'review' ].
	subagent = 'compact' ifTrue: [ ^ 'compact' ].
	((subagent isDictionary) and: [ subagent includesKey: 'thread_spawn' ])
		ifTrue: [ ^ 'delegated agent' ].
	self isSubagent ifTrue: [ ^ 'subagent' ].
	self source isString ifTrue: [ ^ 'session' ].
	^ 'unknown'
]

{ #category : #accessing }
GtLCodexSessionMetaRecord >> agentNickname [
	^ metadata
		at: 'agent_nickname'
		ifAbsent: [ self spawnMetadata at: 'agent_nickname' ifAbsent: [ nil ] ]
]

{ #category : #accessing }
GtLCodexSessionMetaRecord >> agentPath [
	^ metadata
		at: 'agent_path'
		ifAbsent: [ self spawnMetadata at: 'agent_path' ifAbsent: [ nil ] ]
]

{ #category : #accessing }
GtLCodexSessionMetaRecord >> createdAt [
	^ self dateAt: 'timestamp'
]

{ #category : #metadata }
GtLCodexSessionMetaRecord >> dateKeys [
	^ #('timestamp')
]

{ #category : #accessing }
GtLCodexSessionMetaRecord >> directory [
	^ [ self validatedDirectory ] on: Error do: [ :error | nil ]
]

{ #category : #views }
GtLCodexSessionMetaRecord >> gtOriginFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Agent origin';
		priority: -10;
		question: 'What started this Codex thread: the user, another thread that delegated to it (which parent, nickname and path), or Codex itself (a review, a compaction)?';
		items: [ {'Kind' -> self agentKind.
				'Source' -> self source.
				'Thread source' -> self threadSource.
				'Parent thread' -> self parentThreadId.
				'Agent nickname' -> self agentNickname.
				'Agent path' -> self agentPath} ];
		column: 'Property' text: [ :aRow | aRow key ];
		column: 'Value'
			text: [ :aRow | aRow value ifNil: [ '(unknown)' ] ifNotNil: [ :aValue | aValue printString ] ];
		send: [ :aRow | aRow value ]
]

{ #category : #testing }
GtLCodexSessionMetaRecord >> hasOrigin [
	^ self source notNil or: [ self threadSource notNil ]
]

{ #category : #initialization }
GtLCodexSessionMetaRecord >> initialize [
	super initialize.
	format := #codexRollout
]

{ #category : #testing }
GtLCodexSessionMetaRecord >> isGuardianReview [
	| subagent |
	self threadSource = 'guardian_review' ifTrue: [ ^ true ].
	subagent := self subagentSource.
	^ (subagent isDictionary)
		and: [ (subagent at: 'other' ifAbsent: [ nil ]) = 'guardian' ]
]

{ #category : #testing }
GtLCodexSessionMetaRecord >> isInternalAgent [
	^ #('guardian review' 'review' 'compact') includes: self agentKind
]

{ #category : #testing }
GtLCodexSessionMetaRecord >> isRolloutRecord [
	^ true
]

{ #category : #testing }
GtLCodexSessionMetaRecord >> isSubagent [
	^ self subagentSource notNil or: [ self isGuardianReview ]
]

{ #category : #accessing }
GtLCodexSessionMetaRecord >> issues [
	| result |
	result := super issues.
	[ self validatedDirectory ]
		on: Error
		do: [ :error | result add: (self newIssue: error messageText) ].
	^ result
]

{ #category : #metadata }
GtLCodexSessionMetaRecord >> metadataKeys [
	^ #('id' 'cwd' 'timestamp' 'originator' 'cli_version' 'source' 'thread_source' 'parent_thread_id' 'forked_from_id' 'agent_nickname' 'agent_path' 'agent_role')
]

{ #category : #accessing }
GtLCodexSessionMetaRecord >> parentThreadId [
	^ metadata
		at: 'parent_thread_id'
		ifAbsent: [ self spawnMetadata at: 'parent_thread_id' ifAbsent: [ nil ] ]
]

{ #category : #accessing }
GtLCodexSessionMetaRecord >> recordedDirectoryPath [
	"The cwd as Codex wrote it, once it is a valid folder (directory)."

	^ self directory ifNotNil: [ metadata at: 'cwd' ]
]

{ #category : #accessing }
GtLCodexSessionMetaRecord >> selectionReason [
	self directory ifNil: [ ^ 'Directory unavailable or invalid' ].
	self == session directoryRecord ifTrue: [ ^ 'Selected directory' ].
	self directory = session directory ifTrue: [ ^ 'Same directory' ].
	^ 'Conflicting directory; earlier source retained'
]

{ #category : #accessing }
GtLCodexSessionMetaRecord >> source [
	^ metadata at: 'source' ifAbsent: [ nil ]
]

{ #category : #accessing }
GtLCodexSessionMetaRecord >> spawnMetadata [
	| subagent |
	subagent := self subagentSource.
	^ (subagent isDictionary)
		ifTrue: [ subagent at: 'thread_spawn' ifAbsent: [ Dictionary new ] ]
		ifFalse: [ Dictionary new ]
]

{ #category : #accessing }
GtLCodexSessionMetaRecord >> subagentSource [
	| source |
	source := self source.
	^ (source isDictionary)
		ifTrue: [ source at: 'subagent' ifAbsent: [ nil ] ]
		ifFalse: [ nil ]
]

{ #category : #accessing }
GtLCodexSessionMetaRecord >> threadSource [
	^ metadata at: 'thread_source' ifAbsent: [ nil ]
]

{ #category : #private }
GtLCodexSessionMetaRecord >> validatedDirectory [
	| path |
	path := metadata at: 'cwd' ifAbsent: [ ^ nil ].
	path isString ifFalse: [ self error: 'Project directory must be a string' ].
	path ifEmpty: [ self error: 'Project directory must not be empty' ].
	path := path asFileReference.
	path isAbsolute
		ifFalse: [ self error: 'Recorded project directory must be absolute' ].
	^ path
]
