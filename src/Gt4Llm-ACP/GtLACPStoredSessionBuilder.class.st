"
I build a {{gtClass:GtLACPSession}} from the entries of a stored session as the agent's adapter replays them on session/load, with no adapter running: the subclass of each agent ({{gtClass:GtLACPClaudeCodeStoredSessionBuilder}}, {{gtClass:GtLACPCodexStoredSessionBuilder}}; {{gtMethod:GtLACPStoredSessionBuilder class>>#builderClassFor:}}) turns the entries it replays into session/update messages, and they are fed to {{gtMethod:GtLACPSession>>#receiveUpdate:}} while the session is loading, so its turns are built by ACP's own rules. I hold what every replay shares: the updates and their times, user texts and commands, MCP tool titles, task notifications attached to their calls, and paths shown relative to the session's folder.
"
Class {
	#name : #GtLACPStoredSessionBuilder,
	#superclass : #GtLSessionEntryVisitor,
	#instVars : [
		'content',
		'updates',
		'subagentsWithFiles',
		'compactionCapability',
		'pendingCommand',
		'currentUuid',
		'times',
		'currentTime',
		'toolNames',
		'notifications',
		'cwd'
	],
	#category : #'Gt4Llm-ACP-Building'
}

{ #category : #building }
GtLACPStoredSessionBuilder class >> builderClassFor: theEntries [
	"Each agent's adapter replays its own way: codex-acp for a Codex rollout, claude-agent-acp otherwise (GtLSessionEntries>>#format)."

	^ theEntries format = #codex
		ifTrue: [ GtLACPCodexStoredSessionBuilder ]
		ifFalse: [ GtLACPClaudeCodeStoredSessionBuilder ]
]

{ #category : #digesting }
GtLACPStoredSessionBuilder class >> canonical: anObject [
	anObject isDictionary
		ifTrue: [ ^ ((anObject associations collect: [ :each | each key -> (self canonical: each value) ])
				asSortedCollection: [ :a :b | a key <= b key ]) asArray ].
	(anObject isCollection and: [ anObject isString not ])
		ifTrue: [ ^ anObject asArray collect: [ :each | self canonical: each ] ].
	^ anObject
]

{ #category : #digesting }
GtLACPStoredSessionBuilder class >> comparableDataOf: aToolCall [
	| aData |
	aData := aToolCall data copy.
	aData removeKey: 'sessionUpdate' ifAbsent: [ nil ].
	(aData at: '_meta' ifAbsent: [ nil ]) ifNotNil: [ :aMeta | aMeta isDictionary ifTrue: [ aData at: '_meta' put: (aMeta copy removeKey: 'gt4llm' ifAbsent: [ nil ]; yourself) ] ].
	^ aData
]

{ #category : #digesting }
GtLACPStoredSessionBuilder class >> digestOf: aSession [
	"What a replay carries, per turn: the messages (role and text) in order and every key of every tool call (title, kind, content, locations, name, rawInput, rawOutput, status, _meta without gt4llm's own); then the plan and compaction updates of the session."
	| theTurns theOthers |
	theTurns := aSession turns asArray
		collect: [ :aTurn | 
			(aTurn messages asArray collect: [ :each | each role printString , ' ' , ((each text ifNil: [ '' ]) copyReplaceAll: String cr with: String lf) ])
				, (aTurn toolCalls asArray collect: [ :each | 'tool ' , (self canonical: (self comparableDataOf: each)) printString ]) ].
	theOthers := (aSession updates select: [ :each | #('plan' 'compaction_update') includes: each kind ])
		collect: [ :each | each kind , ' ' , (self canonical: (each data copy removeKey: 'sessionId' ifAbsent: [ nil ]; yourself)) printString ].
	^ theTurns , { theOthers asArray }
]

{ #category : #building }
GtLACPStoredSessionBuilder class >> replay: theUpdates times: theTimes into: aSession [
	"aSession fed the updates as a replay. Each update gets its record's time (ACP keeps the agent's times on stored turns) in this process only (GtLACPRecordedTime): every other process reads the clock as usual."
	aSession state: GtLACPSessionLoadingState new.
	theUpdates
		doWithIndex: [ :each :i | 
			| aTime |
			aTime := theTimes ifNotNil: [ theTimes at: i ].
			aTime
				ifNil: [ aSession receiveUpdate: each ]
				ifNotNil: [ GtLACPRecordedTime value: aTime during: [ aSession receiveUpdate: each ] ] ].
	aSession state: GtLACPSessionReadyState new.
	^ aSession
]

{ #category : #'adapter mapping' }
GtLACPStoredSessionBuilder class >> separatorOf: aFolderPath [
	"The path separator of a folder as the agent wrote it: \ for a Windows path (a drive letter, or \\ for a share), else /."
	(aFolderPath isString and: [ aFolderPath size >= 2 ]) ifFalse: [ ^ $/ ].
	((aFolderPath first isLetter and: [ (aFolderPath at: 2) = $: ]) or: [ aFolderPath beginsWith: '\\' ])
		ifTrue: [ ^ $\ ].
	^ $/
]

{ #category : #building }
GtLACPStoredSessionBuilder class >> sessionFrom: theUpdates times: theTimes [
	^ self replay: theUpdates times: theTimes into: GtLACPSession new
]

{ #category : #building }
GtLACPStoredSessionBuilder class >> sessionFromEntries: theEntries subagentsWithFiles: theIds compaction: aBoolean [
	^ self
		sessionFromEntries: theEntries
		subagentsWithFiles: theIds
		compaction: aBoolean
		cwd: (theEntries storedSession
				ifNotNil: [ :aStored | aStored recordedDirectoryPath ])
]

{ #category : #building }
GtLACPStoredSessionBuilder class >> sessionFromEntries: theEntries subagentsWithFiles: theIds compaction: aBoolean cwd: aDirectory [
	| aBuilder aSession |
	aBuilder := (self builderClassFor: theEntries) new cwd: aDirectory; setContent: theEntries subagentsWithFiles: theIds compaction: aBoolean.
	aSession := self sessionFrom: aBuilder updates times: aBuilder times.
	aBuilder attachNotificationsTo: aSession.
	^ aSession
]

{ #category : #building }
GtLACPStoredSessionBuilder class >> sessionFromStoredSession: aStoredSession [
	"The ACP session of a stored session, built from its entries without an adapter (Closed: no agent runs it); its sub-agents with a file of their own are child sessions of the adapter, so their calls are not root tool calls. It knows its remote id, folder and title, so continuing it is a resume (GtLStoredSession>>#continueAcpSessionBuiltBy:with:)."

	| aSession |
	aSession := self
			sessionFromEntries: aStoredSession readEntries
			subagentsWithFiles: aStoredSession subagentIdsWithFiles
			compaction: false.
	aSession remoteSessionId: aStoredSession sessionId.
	aSession directory: aStoredSession directory.
	aSession conversationTitle: aStoredSession title.
	aSession state: GtLACPSessionClosedState new.
	^ aSession
]

{ #category : #'instance creation' }
GtLACPStoredSessionBuilder class >> updatesFrom: aContent subagentsWithFiles: theIds compaction: aBoolean cwd: aDirectory [
	^ (self builderClassFor: aContent) new
		cwd: aDirectory;
		setContent: aContent subagentsWithFiles: theIds compaction: aBoolean;
		updates
]

{ #category : #adding }
GtLACPStoredSessionBuilder >> add: aDictionary [
	updates add: aDictionary.
	times add: currentTime
]

{ #category : #adding }
GtLACPStoredSessionBuilder >> addUserText: aString [
	self addUserText: aString messageId: currentUuid
]

{ #category : #adding }
GtLACPStoredSessionBuilder >> addUserText: aString messageId: anId [
	self flushCommand.
	self
		add: (Dictionary new
				at: 'sessionUpdate' put: 'user_message_chunk';
				at: 'messageId' put: anId;
				at: 'content' put: (Dictionary new at: 'type' put: 'text'; at: 'text' put: aString; yourself);
				yourself)
]

{ #category : #building }
GtLACPStoredSessionBuilder >> attachNotificationsTo: aSession [
	| theCalls |
	notifications ifEmpty: [ ^ self ].
	theCalls := Dictionary new.
	aSession turns do: [ :aTurn | aTurn toolCalls do: [ :each | theCalls at: each id put: each ] ].
	notifications
		do: [ :each |
			(theCalls at: each toolUseId ifAbsent: [ nil ])
				ifNotNil: [ :aCall |
					| aMeta |
					aMeta := (aCall data at: '_meta' ifAbsent: [ Dictionary new ]) copy.
					aMeta
						at: 'gt4llm'
						put: (Dictionary new
								at: 'taskNotification'
									put: (Dictionary new
											at: 'status' put: each status;
											at: 'summary' put: each taskSummary;
											at: 'result' put: each result;
											at: 'subagentTokens' put: each subagentTokens;
											at: 'time' put: each time printString;
											yourself);
								yourself).
					aCall updateFrom: (Dictionary new at: '_meta' put: aMeta; yourself) ] ]
]

{ #category : #initialization }
GtLACPStoredSessionBuilder >> cwd: aPathOrDirectory [
	"The session's folder as the agent wrote it (GtLStoredSession>>#recordedDirectoryPath): tool titles name the files under it by their relative path, and Codex file citations link to files under it, with the path rules of the agent's system. A folder given as a file reference is taken as this system prints it."

	cwd := (aPathOrDirectory isNil or: [ aPathOrDirectory isString ])
			ifTrue: [ aPathOrDirectory ]
			ifFalse: [ aPathOrDirectory asFileReference fullName ]
]

{ #category : #'adapter mapping' }
GtLACPStoredSessionBuilder >> displayPath: aPath [
	"toDisplayPath: relative to the session's folder when inside it, with the folder's own separator (path.relative on the agent's system)."

	| aSeparator |
	cwd ifNil: [ ^ aPath ].
	aSeparator := self class separatorOf: cwd.
	(aPath beginsWith: cwd , aSeparator asString)
		ifTrue: [ ^ aPath allButFirst: cwd size + 1 ].
	aPath = cwd ifTrue: [ ^ '' ].
	^ aPath
]

{ #category : #adding }
GtLACPStoredSessionBuilder >> flushCommand [
	pendingCommand ifNotNil: [ :aCommand | 
		pendingCommand := nil.
		self addUserText: aCommand key messageId: aCommand value ]
]

{ #category : #private }
GtLACPStoredSessionBuilder >> isHistory: anEntry [
	"Whether the adapter replays anEntry."

	^ self subclassResponsibility
]

{ #category : #'adapter mapping' }
GtLACPStoredSessionBuilder >> mcpTitleOf: aName [
	"mcp__<server>__<tool> is 'server: tool'."
	| aRest aSeparator |
	(aName beginsWith: 'mcp__') ifFalse: [ ^ nil ].
	aRest := aName allButFirst: 5.
	aSeparator := aRest indexOfSubCollection: '__'.
	aSeparator <= 1 ifTrue: [ ^ nil ].
	^ (aRest first: aSeparator - 1) , ': ' , (aRest allButFirst: aSeparator + 1)
]

{ #category : #private }
GtLACPStoredSessionBuilder >> messageIdOf: anEntry [
	"The id of the message anEntry belongs to, as the adapter names it."

	^ self subclassResponsibility
]

{ #category : #private }
GtLACPStoredSessionBuilder >> prepareReplay [
	"Before the first entry is visited, my content and sub-agents set: nothing here."
]

{ #category : #initialization }
GtLACPStoredSessionBuilder >> setContent: aContent subagentsWithFiles: theIds compaction: aBoolean [
	content := aContent.
	subagentsWithFiles := theIds asSet.
	compactionCapability := aBoolean.
	updates := OrderedCollection new.
	times := OrderedCollection new.
	toolNames := Dictionary new.
	notifications := OrderedCollection new.
	self prepareReplay.
	aContent entries
		do: [ :each |
			(self isHistory: each)
				ifTrue: [ currentUuid := self messageIdOf: each.
					currentTime := each time.
					self visitHistoryEntry: each ] ].
	self flushCommand
]

{ #category : #'adapter mapping' }
GtLACPStoredSessionBuilder >> string: aDictionary at: aKey [
	"inputString (content.js): the field when it is a non-empty string, else nil."
	| aValue |
	aValue := aDictionary at: aKey ifAbsent: [ nil ].
	^ (aValue isString and: [ aValue notEmpty ]) ifTrue: [ aValue ] ifFalse: [ nil ]
]

{ #category : #'adapter mapping' }
GtLACPStoredSessionBuilder >> textContent: aString [
	^ Dictionary new at: 'type' put: 'content'; at: 'content' put: (Dictionary new at: 'type' put: 'text'; at: 'text' put: aString; yourself); yourself
]

{ #category : #accessing }
GtLACPStoredSessionBuilder >> times [
	^ times
]

{ #category : #accessing }
GtLACPStoredSessionBuilder >> updates [
	^ updates
]

{ #category : #building }
GtLACPStoredSessionBuilder >> visitHistoryEntry: anEntry [
	anEntry accept: self
]

{ #category : #visiting }
GtLACPStoredSessionBuilder >> visitTaskNotification: anEntry [
	"The adapter shows no text for a task notification; it restores the task's state. A stored call keeps the notification in its _meta (its status stays the replay's)."
	anEntry isFinal ifTrue: [ notifications add: anEntry ]
]
