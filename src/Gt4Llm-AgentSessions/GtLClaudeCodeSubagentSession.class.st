"
I am a sub-agent of a Claude Code session, read from its own file (a sidecar).

Claude Code writes each sub-agent's conversation to a sidecar, `<session id>/subagents/agent-<agent id>.jsonl` (a workflow's agents under `subagents/workflows/<run>/`, {{gtMethod:GtLClaudeCodeSubagentSession>>#workflowRun}}), next to `agent-<agent id>.meta.json`. The meta file gives the agent type, a description and, for a sub-agent started by another sub-agent, that one ({{gtMethod:GtLClaudeCodeSubagentSession>>#parentAgentId}}). It also names the call that started me ({{gtMethod:GtLClaudeCodeSubagentSession>>#toolUseId}}), except for a workflow's agent: that one is found from the workflow call by its run folder ({{gtMethod:GtLClaudeCodeStoredSession>>#subagentSessionsOfCall:}}).

My entries are my own conversation: my file is decoded as a main file ({{gtMethod:GtLClaudeCodeDecoder>>#beSubagentFile}}), not as side content of another. {{gtMethod:GtLClaudeCodeSubagentSession>>#sessionId}} is the session I belong to, as my records carry it; my own id is {{gtMethod:GtLClaudeCodeSubagentSession>>#agentId}}. My title is the description in my meta file, else the session's title rule ({{gtMethod:GtLClaudeCodeStoredSession>>#title}}) over my file without the slug (the slug names the session, not me). My project folder is my parent session's.

{{gtMethod:GtLClaudeCodeSubagentSession>>#subagentSessions}} are the sub-agents my own calls started; {{gtMethod:GtLClaudeCodeSubagentSession>>#allSubagentSessions}} are all those below me, each once.
"
Class {
	#name : #GtLClaudeCodeSubagentSession,
	#superclass : #GtLClaudeCodeStoredSession,
	#instVars : [
		'parentSession',
		'toolUseId',
		'agentType',
		'subagentDescription',
		'parentAgentId',
		'workflowRun',
		'startedAt'
	],
	#category : #'Gt4Llm-AgentSessions-Claude Code'
}

{ #category : #'instance creation' }
GtLClaudeCodeSubagentSession class >> on: aFile parent: aStoredSession [
	^ (self on: aFile)
		parentSession: aStoredSession;
		readMeta;
		yourself
]

{ #category : #accessing }
GtLClaudeCodeSubagentSession >> agentId [
	"agent-<agentId>.jsonl"
	^ file basenameWithoutExtension allButFirst: 6
]

{ #category : #accessing }
GtLClaudeCodeSubagentSession >> agentType [
	^ agentType
]

{ #category : #accessing }
GtLClaudeCodeSubagentSession >> allSubagentSessions [
	"Every sub-agent below me, nested ones too, each once: of the root's sidecars as it read them last (knownSubagentSessions), those my calls started, then those theirs started, and so on. So the tokens of each of a call's sub-agents (GtLSessionChat>>#tokensUsedBy:) do not list the sidecars again."

	| theSidecars theIds theBelow theNew |
	parentSession ifNil: [ ^ #() ].
	theSidecars := self withAllParentSessions first knownSubagentSessions.
	theIds := Set with: self agentId.
	theBelow := OrderedCollection new.
	[ theNew := theSidecars
			select: [ :each | 
				(theIds includes: each parentAgentId)
					and: [ (theIds includes: each agentId) not ] ].
	theNew notEmpty ]
		whileTrue: [ theBelow addAll: theNew.
			theIds addAll: (theNew collect: [ :each | each agentId ]) ].
	^ theBelow
]

{ #category : #accessing }
GtLClaudeCodeSubagentSession >> directory [
	^ parentSession ifNil: [ super directory ] ifNotNil: [ :aSession | aSession directory ]
]

{ #category : #views }
GtLClaudeCodeSubagentSession >> gtDetailsFor: aView [
	<gtView>
	^ (super gtDetailsFor: aView)
		question: 'Which session and which call of its agent started this sub-agent, and under which sub-agent id?';
		row: 'Parent session'
			value: [ parentSession ]
			text: [ :aSession | aSession ifNil: [ '(unknown)' ] ifNotNil: [ aSession printString ] ];
		row: 'Sub-agent id' value: [ self agentId ];
		row: 'Started by call' value: [ toolUseId ] text: [ :anId | anId ifNil: [ '(unknown)' ] ]
]

{ #category : #accessing }
GtLClaudeCodeSubagentSession >> hasFirstRecordRead [
	"Whether what a workflow's agent needs of its file's first record was read (startedAt): an agent of no workflow needs nothing of it."

	^ workflowRun isNil or: [ startedAt notNil ]
]

{ #category : #accessing }
GtLClaudeCodeSubagentSession >> knownSubagentSessions [
	"The sub-agents my own calls started (nested), among my root's sidecars as it last read them."

	parentSession ifNil: [ ^ #() ].
	^ self withAllParentSessions first knownSubagentSessions
		select: [ :each | each parentAgentId = self agentId ]
]

{ #category : #'reading entries' }
GtLClaudeCodeSubagentSession >> newDecoder [
	^ super newDecoder beSubagentFile; yourself
]

{ #category : #accessing }
GtLClaudeCodeSubagentSession >> parentAgentId [
	"The sub-agent whose call started me (nested), nil when the main conversation's did."
	^ parentAgentId
]

{ #category : #accessing }
GtLClaudeCodeSubagentSession >> parentSession [
	^ parentSession
]

{ #category : #accessing }
GtLClaudeCodeSubagentSession >> parentSession: aStoredSession [
	parentSession := aStoredSession
]

{ #category : #printing }
GtLClaudeCodeSubagentSession >> printOn: aStream [
	aStream
		nextPutAll: self agentName;
		nextPutAll: ' sub-agent ';
		nextPutAll: self agentId;
		nextPutAll: ' of session ';
		nextPutAll: (self sessionId ifNil: [ '?' ])
]

{ #category : #reading }
GtLClaudeCodeSubagentSession >> readMeta [
	| aMeta theData |
	aMeta := file parent / (file basenameWithoutExtension , '.meta.json').
	(file parent parent basename = 'workflows') ifTrue: [ workflowRun := file parent basename ].
	aMeta isFile ifFalse: [ ^ self ].
	theData := [ STONJSON fromString: aMeta contents ] on: Error do: [ :anError | ^ self ].
	theData isDictionary ifFalse: [ ^ self ].
	toolUseId := theData at: 'toolUseId' ifAbsent: [ nil ].
	agentType := theData at: 'agentType' ifAbsent: [ nil ].
	parentAgentId := theData at: 'parentAgentId' ifAbsent: [ nil ].
	subagentDescription := theData at: 'description' ifAbsent: [ nil ]
]

{ #category : #reading }
GtLClaudeCodeSubagentSession >> readStartedAt [
	"Reads the time of my file's first record (startedAt), nil while my file has none."

	startedAt := [ | aLine |
		aLine := file readStreamDo: [ :aStream | aStream nextLine ].
		(aLine isNil or: [ aLine isEmpty ])
			ifTrue: [ nil ]
			ifFalse: [ ((STONJSON fromString: aLine) at: 'timestamp' ifAbsent: [ nil ])
					ifNotNil: [ :aString | (DateAndTime fromString: aString) asUTC ] ] ]
			on: Error
			do: [ :anError | nil ]
]

{ #category : #accessing }
GtLClaudeCodeSubagentSession >> recordedDirectoryPath [
	^ parentSession
		ifNil: [ super recordedDirectoryPath ]
		ifNotNil: [ :aSession | aSession recordedDirectoryPath ]
]

{ #category : #accessing }
GtLClaudeCodeSubagentSession >> refreshSubagentSessions [
	"My root reads its sidecars again when their files changed, mine among them (knownSubagentSessions)."

	parentSession ifNil: [ ^ false ].
	^ self withAllParentSessions first refreshSubagentSessions
]

{ #category : #accessing }
GtLClaudeCodeSubagentSession >> sessionId [
	"The session (conversation) I belong to: my records carry it. My own id is agentId."
	parentSession ifNotNil: [ :aSession | ^ aSession sessionId ].
	^ (file withParents reverse detect: [ :each | each basename = 'subagents' ] ifNone: [ nil ])
		ifNil: [ nil ] ifNotNil: [ :aFolder | aFolder parent basename ]
]

{ #category : #accessing }
GtLClaudeCodeSubagentSession >> startedAt [
	"The time of my file's first record, for a workflow's agent, read when my root reads its sidecars (readStartedAt); nil before, or while my file has no record."

	^ startedAt
]

{ #category : #accessing }
GtLClaudeCodeSubagentSession >> subagentDescription [
	^ subagentDescription
]

{ #category : #accessing }
GtLClaudeCodeSubagentSession >> subagentSessions [
	"The sub-agents my own calls started (nested): the root's sidecars whose meta names me as parentAgentId."
	parentSession ifNil: [ ^ #() ].
	^ self withAllParentSessions first subagentSessions select: [ :each | each parentAgentId = self agentId ]
]

{ #category : #testing }
GtLClaudeCodeSubagentSession >> takesSlugAsTitle [
	"A sidecar's records carry its conversation's slug, which names the conversation, not the sub-agent."
	^ false
]

{ #category : #accessing }
GtLClaudeCodeSubagentSession >> title [
	"The meta's description, else the one title rule over my file (filtered by my conversation's session id, which my records carry)."
	^ (subagentDescription isString and: [ subagentDescription notEmpty ])
		ifTrue: [ subagentDescription ]
		ifFalse: [ super title ]
]

{ #category : #accessing }
GtLClaudeCodeSubagentSession >> titleOfEntries: anEntries [
	^ (subagentDescription isString and: [ subagentDescription notEmpty ])
		ifTrue: [ subagentDescription ]
		ifFalse: [ super titleOfEntries: anEntries ]
]

{ #category : #accessing }
GtLClaudeCodeSubagentSession >> toolUseId [
	^ toolUseId
]

{ #category : #accessing }
GtLClaudeCodeSubagentSession >> withAllParentSessions [
	^ (parentSession respondsTo: #withAllParentSessions)
		ifTrue: [ parentSession withAllParentSessions , { parentSession } ]
		ifFalse: [ { parentSession } ]
]

{ #category : #accessing }
GtLClaudeCodeSubagentSession >> workflowRun [
	"The workflow run whose folder holds me, if any."
	^ workflowRun
]
