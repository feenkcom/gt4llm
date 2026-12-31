"
I am the conversation of one stored session as its viewer shows it: turn by turn, each turn a prompt and what the agent did until the next one ({{gtClass:GtLSessionChatTurn}}).

I am made from the entries of a read of the session's file ({{gtMethod:GtLFileStoredSession>>#readEntries}}, a {{gtClass:GtLSessionEntries}}): `GtLSessionChat on: aStoredSession readEntries`. {{gtClass:GtLSessionChatBuilder}} makes my turns from the conversation entries. I read nothing by myself, except my session's sub-agents' files the first time a call's sub-agents are asked for; they are read again, outside my lock, when they changed ({{gtMethod:GtLSessionChat>>#refreshSubagentSessions}}): when I am made, and after each read of a consumer that follows the file.
- I can grow: `GtLSessionChat growingOn: aStoredSession` ({{gtMethod:GtLSessionChat class>>#growingOn:}}) starts me empty, knowing my session as a chat of one read does, and a consumer that follows the file gives me each batch my entries' reader reads (`aChat entries reader nextBatchMaxBytes: aSize`, then {{gtMethod:GtLSessionChat>>#addBatch:}}). I visit only the batch's entries, and a turn I had stays the same object. Without the left branches I build my turns again only when the file was replaced or the batch moved an entry read before on or off the latest branch. The stored-session viewer reads the file once and never grows me.
- My lock ({{gtMethod:GtLSessionChat>>#critical:}}) guards my turns: I grow under it, and what reads them, my element too, takes it. It must be reentrant ({{gtMethod:GtLSessionChat>>#lock:}}).
- My run ({{gtMethod:GtLSessionChat>>#run}}, a {{gtClass:GtLSessionChatRun}}) says what the file does not: what a turn says of its answer ({{gtMethod:GtLSessionChat>>#stateOf:}}, a {{gtClass:GtLSessionChatTurnState}}), a turn of a prompt the file does not show yet ({{gtMethod:GtLSessionChat>>#shownTurns}}), and what a tool call's row adds. Mine by default is the run of a stored file, where nothing runs.
- I show the latest branch, the one the agent resumes, or also what a rewind or a retry left, which my Chat view marks. {{gtMethod:GtLSessionChat>>#withLeftBranches:}} answers my companion of the other choice, of the same entries, lock and run, which grows with me: an element's Left branches toggle shows one or the other and changes neither, so that the other views of the file keep what they show. Finding the branch as the file grows costs what a batch holds ({{gtClass:GtLClaudeCodeBranches}}), so I ask every entry's branch of the file's branches.
- {{gtMethod:GtLSessionChat>>#subagentsOfCall:}} finds what a tool call started, to open as its own chat: a sub-agent's file (a Claude Code sidecar), found with the links I hold, or a side chain of my file, as a chat of mine on that sub-agent ({{gtMethod:GtLSessionChat class>>#onSubagent:of:}}); a Workflow call that runs and has no result yet has the agents of the runs that no link names and that started after it. {{gtMethod:GtLSessionChat>>#subagents}} lists them all, Codex's child threads too.

My views with the pragma `gtLStoredSessionToolView` are the tabs of the stored session's viewer ({{gtClass:GtLStoredSessionToolElement}}): Chat ({{gtClass:GtLSessionChatElement}}), Turns, Tool calls, Sub-agents and Read problems.

{{gtExample:GtLSessionChatExamples>>#realShapeChatHasATurnPerPrompt|codeExpanded=false|previewExpanded=true|previewShow=#gtChatFor:|previewHeight=400}}
"
Class {
	#name : #GtLSessionChat,
	#superclass : #Object,
	#instVars : [
		'entries',
		'agentId',
		'includesLeftBranches',
		'turns',
		'builder',
		'lock',
		'run',
		'companion',
		'agentName',
		'subagentLinks'
	],
	#category : #'Gt4Llm-AgentSessions-UI-Chat'
}

{ #category : #accessing }
GtLSessionChat class >> cut: aString to: aNumber [
	"aString, at most aNumber characters, with an ellipsis when it is cut (GtLSessionEntry class>>#cut:to:)."

	^ GtLSessionEntry cut: aString to: aNumber
]

{ #category : #'instance creation' }
GtLSessionChat class >> growingOn: aStoredSession [
	"An empty chat of aStoredSession's file, to grow with the batches that its entries' reader reads (addBatch:, GtLFileStoredSession>>#newGrowingEntries): it knows its session, so it names its agent, finds the sub-agents' files and takes its title as a chat of one read does."

	^ self on: aStoredSession newGrowingEntries
]

{ #category : #'instance creation' }
GtLSessionChat class >> growingWith: anEntryReader [
	"An empty chat of the file anEntryReader reads from its start, to grow with the batches it reads (addBatch:), for a format gt4llm has no stored session of a file for: it does not know its session, so its consumer names its agent (agentName:)."

	^ self on: (GtLSessionEntries on: anEntryReader)
]

{ #category : #accessing }
GtLSessionChat class >> leftMark [
	"What marks a step of the work that a rewind or a retry left."

	^ 'left'
]

{ #category : #text }
GtLSessionChat class >> leftText [
	^ 'Left by a rewind or a retry'
]

{ #category : #accessing }
GtLSessionChat class >> lineOf: aString [
	"aString as one line of a row or a caption: line breaks as spaces, at most 200 characters, with an ellipsis when it is cut."

	^ self
		cut: (((aString ifNil: [ '' ]) copyReplaceAll: String cr with: ' ')
				copyReplaceAll: String lf
				with: ' ')
		to: 200
]

{ #category : #'instance creation' }
GtLSessionChat class >> on: anEntries [
	^ self on: anEntries includingLeftBranches: false
]

{ #category : #'instance creation' }
GtLSessionChat class >> on: anEntries includingLeftBranches: aBoolean [
	"A chat of anEntries; its stored session reads its sub-agents' files again if they changed since it read them (refreshSubagentSessions), so that a chat made again of the same stored session finds them as they are."

	^ (self new
		setEntries: anEntries
		agentId: nil
		includingLeftBranches: aBoolean)
		refreshSubagentSessions;
		yourself
]

{ #category : #'instance creation' }
GtLSessionChat class >> onSubagent: anAgentId of: anEntries [
	"The chat of a sub-agent kept inline in the file of anEntries, as a side chain."

	^ self new
		setEntries: anEntries
		agentId: anAgentId
		includingLeftBranches: false
]

{ #category : #growing }
GtLSessionChat >> addBatch: aBatch [
	"Grows with the next batch of a read that follows my file, read by my entries' reader (growingOn:). Answers my turns that changed or started, in order, and all my turns when I built them again. I build them again when the file was replaced, or, without the left branches, when the batch moved an entry read before on or off the latest branch (hasMovedEntriesReadBefore); otherwise I visit only the batch's entries, and a turn I had stays the same object. With the left branches, a batch that moves entries read before changes which of my turns are on the latest branch: I answer all my turns then. My companion with or without the left branches (withLeftBranches:) grows too. I keep no data of a pasted image or document, since I live for as long as my consumer follows the file (GtLSessionPrompt>>#forgetAttachmentData). Under my lock. The stored-session viewer never sends it: a consumer that follows the file does, and updates the elements that show me (GtLSessionChatElement>>#update)."

	aBatch isUnchanged ifTrue: [ ^ #() ].
	aBatch entries do: [ :each | each forgetAttachmentData ].
	^ self
		critical: [ | theChanged |
			entries addBatch: aBatch.
			theChanged := self growWith: aBatch.
			companion ifNotNil: [ :aCompanion | aCompanion growWith: aBatch ].
			theChanged ]
]

{ #category : #accessing }
GtLSessionChat >> agentId [
	"The side chain I show, or nil for the main conversation of my file."

	^ agentId
]

{ #category : #accessing }
GtLSessionChat >> agentName [
	"The agent that wrote my file, as the agent's cards name it: my stored session's, else the name my consumer gave (agentName:), else Agent."

	^ self storedSession
		ifNil: [ agentName ifNil: [ 'Agent' ] ]
		ifNotNil: [ :aSession | aSession agentName ]
]

{ #category : #accessing }
GtLSessionChat >> agentName: aString [
	"The name of my agent when I do not know my stored session (growingWith:), as its consumer knows the agent."

	agentName := aString
]

{ #category : #private }
GtLSessionChat >> build [
	builder := GtLSessionChatBuilder new.
	turns := builder startOn: self.
	builder continueWith: self shownEntries
]

{ #category : #locking }
GtLSessionChat >> critical: aBlock [
	"Runs aBlock under my lock: what grows me (addBatch:) and what reads my turns from another process, as my element does, take it. The lock is reentrant (lock:)."

	^ lock critical: aBlock
]

{ #category : #accessing }
GtLSessionChat >> emptyReason [
	"Why I have no turn, in one line, or nil when I have turns: the file is gone or empty, or what it holds could not be read."

	| aFile |
	turns ifNotEmpty: [ ^ nil ].
	aFile := self storedSession ifNotNil: [ :aSession | aSession file ].
	(aFile notNil and: [ aFile exists not ]) ifTrue: [ ^ 'The file is gone' ].
	(aFile notNil and: [ aFile size = 0 ]) ifTrue: [ ^ 'The file is empty' ].
	entries problems
		detect: [ :each | each isUnreadableFile ]
		ifFound: [ :aProblem | ^ aProblem description ].
	entries problems
		ifNotEmpty: [ :theProblems | 
			^ theProblems size printString
				, (theProblems size = 1 ifTrue: [ ' problem' ] ifFalse: [ ' problems' ])
				, ' while reading the file: see Read problems' ].
	^ 'The file holds no conversation'
]

{ #category : #accessing }
GtLSessionChat >> entries [
	^ entries
]

{ #category : #'sub-agents' }
GtLSessionChat >> entriesOfSubagent: aSubagent [
	"What aSubagent of mine wrote, as a plain view of a conversation shows it: a stored session's conversation entries (a sidecar's, read when asked), else those of its side chain in my file."

	(aSubagent isKindOf: GtLStoredSession)
		ifTrue: [ ^ aSubagent readEntries conversationEntries ].
	^ ((entries subagentEntriesOf: aSubagent agentId)
		select: [ :each | entries isConversationEntry: each ]) asArray
]

{ #category : #private }
GtLSessionChat >> growWith: aBatch [
	"Grows my turns with aBatch, which my entries took already (addBatch:); the sub-agent links I kept are found again (subagentLinks)."

	| theChanged |
	subagentLinks := nil.
	(aBatch isRestart
		or: [ includesLeftBranches not and: [ self hasMovedEntriesReadBefore ] ])
		ifTrue: [ self build.
			^ turns asArray ].
	theChanged := builder
			continueWith: (aBatch entries select: [ :each | self shows: each ]).
	(includesLeftBranches and: [ self hasMovedEntriesReadBefore ])
		ifTrue: [ ^ turns asArray ].
	^ theChanged
]

{ #category : #views }
GtLSessionChat >> gtChatFor: aView [
	<gtView>
	<gtLStoredSessionToolView>
	^ aView explicit
		title: 'Chat';
		priority: 1;
		question: 'What did the user ask and the agent answer, turn by turn, and what did the agent do in each turn?';
		stencil: [ GtLSessionChatElement new chat: self ]
]

{ #category : #views }
GtLSessionChat >> gtProblemsFor: aView [
	<gtView>
	<gtLStoredSessionToolView>
	entries problems ifEmpty: [ ^ aView empty ].
	^ aView forward
		title: 'Read problems';
		priority: 5;
		question: 'Which lines of the file could not be read, or which records not decoded, and why?';
		object: [ entries ];
		view: #gtProblemsFor:
]

{ #category : #views }
GtLSessionChat >> gtSubagentsFor: aView [
	<gtView>
	<gtLStoredSessionToolView>
	self subagents ifEmpty: [ ^ aView empty ].
	^ aView columnedList
		title: 'Sub-agents';
		priority: 4;
		question: 'Which sub-agents did this session start, from their own files or kept inline in its file?';
		items: [ self subagents ];
		column: 'Sub-agent' text: [ :aSubagent | aSubagent title ];
		send: [ :aSubagent | self prepared: aSubagent ]
]

{ #category : #views }
GtLSessionChat >> gtToolCallsFor: aView [
	<gtView>
	<gtLStoredSessionToolView>
	^ aView columnedList
		title: 'Tool calls';
		priority: 3;
		question: 'Which tools did the agent call, in which turn, with what input, and how did each call end?';
		items: [ self toolCalls asArray ];
		column: 'Turn'
			text: [ :aCall | aCall turn index ]
			width: 50;
		column: 'Tool'
			text: [ :aCall | aCall name ]
			width: 140;
		column: 'Input' text: [ :aCall | aCall inputSummary ];
		column: 'Status'
			text: [ :aCall | aCall status ]
			width: 90
]

{ #category : #views }
GtLSessionChat >> gtTurnsFor: aView [
	<gtView>
	<gtLStoredSessionToolView>
	^ aView columnedList
		title: 'Turns';
		priority: 2;
		question: 'Which turns does the conversation have: when, with which prompt, how much work, which answer, and what does each say of its answer (stateOf:)?';
		items: [ self critical: [ self shownTurns ] ];
		column: '#'
			text: [ :aTurn | aTurn index ]
			width: 40;
		column: 'Time'
			text: [ :aTurn | 
				aTurn time
					ifNil: [ '' ]
					ifNotNil: [ :aTime | GtLStoredSession timeTextOf: aTime ] ]
			width: 120;
		column: 'Prompt' text: [ :aTurn | aTurn promptLine ];
		column: 'Work' text: [ :aTurn | aTurn workSummary ];
		column: 'Answer' text: [ :aTurn | aTurn answerLine ];
		column: 'State'
			text: [ :aTurn | (self stateOf: aTurn) kind ]
			width: 150
]

{ #category : #testing }
GtLSessionChat >> hasMovedEntriesReadBefore [
	"Whether the last batch moved a record of an earlier batch on or off the latest branch (GtLClaudeCodeBranches>>#movedRecords), so that its entries go to other turns: a rewind or a retry. A sub-agent's side chain is never left."

	agentId ifNotNil: [ ^ false ].
	^ entries branches movedRecords notEmpty
]

{ #category : #testing }
GtLSessionChat >> includesLeftBranches [
	^ includesLeftBranches
]

{ #category : #initialization }
GtLSessionChat >> initialize [
	super initialize.
	lock := Mutex new
]

{ #category : #testing }
GtLSessionChat >> isOnLatestBranch: anEntry [
	"Whether anEntry of my turns is on the latest branch of my file. The branches are found once and grow with the batches, so asking costs a lookup."

	^ entries isOnLatestBranch: anEntry
]

{ #category : #accessing }
GtLSessionChat >> leftBranchCount [
	"How many branches a rewind or a retry left in my file."

	agentId ifNotNil: [ ^ 0 ].
	^ entries branches leftBranchCount
]

{ #category : #locking }
GtLSessionChat >> lock [
	^ lock
]

{ #category : #locking }
GtLSessionChat >> lock: aLock [
	"The lock my growth and the readers of my turns take (critical:): the one of the consumer that grows me, else my own. It must be reentrant, as a Mutex is: reading a turn under it reads its parts under it again. My companion takes it too."

	lock := aLock.
	companion ifNotNil: [ :aCompanion | aCompanion privateLock: aLock ]
]

{ #category : #accessing }
GtLSessionChat >> noticeText [
	"The line shown above my turns, or nil: why I have none, or what my run says."

	^ self run noticeIn: self
]

{ #category : #'sub-agents' }
GtLSessionChat >> prepared: aSubagent [
	"aSubagent to open from me: a stored session (a sidecar, a child thread) prepared as my stored session was (GtLStoredSession>>#prepareOther:); a side chain as it is."

	(aSubagent isKindOf: GtLStoredSession) ifFalse: [ ^ aSubagent ].
	^ self storedSession
		ifNil: [ aSubagent ]
		ifNotNil: [ :aSession | aSession prepareOther: aSubagent ]
]

{ #category : #printing }
GtLSessionChat >> printOn: aStream [
	aStream
		print: turns size;
		nextPutAll: (turns size = 1 ifTrue: [ ' turn, ' ] ifFalse: [ ' turns, ' ]);
		print: self toolCallCount;
		nextPutAll: (self toolCallCount = 1 ifTrue: [ ' tool call' ] ifFalse: [ ' tool calls' ])
]

{ #category : #private }
GtLSessionChat >> privateLock: aLock [
	lock := aLock
]

{ #category : #private }
GtLSessionChat >> privateRun: aRun [
	run := aRun
]

{ #category : #reading }
GtLSessionChat >> readOffset [
	"How far my entries' own reader read my file (readUpTo:), 0 without one."

	^ entries reader ifNil: [ 0 ] ifNotNil: [ :aReader | aReader offset ]
]

{ #category : #reading }
GtLSessionChat >> readUpTo: anOffset [
	"Grows me with the batches my entries' own reader reads from where it is up to anOffset of my file: a chat made after its consumer read part of the file catches up with what the consumer read, and from then on both grow with the same batches (addBatch:). Each batch is added under my lock, so a view waits for one batch at most; the reading itself takes no lock, so the caller keeps any other reader of the file from moving meanwhile. Answers the bytes read."

	| aReader aStart |
	aReader := entries reader ifNil: [ ^ 0 ].
	aStart := aReader offset.
	[ aReader offset < anOffset ]
		whileTrue: [ | aBatch |
			aBatch := aReader
					nextBatchMaxBytes: (anOffset - aReader offset min: aReader chunkSize).
			(aBatch isUnchanged or: [ aBatch bytes = 0 and: [ aBatch isRestart not ] ])
				ifTrue: [ ^ aReader offset - aStart ].
			self addBatch: aBatch.
			Processor yield ].
	^ aReader offset - aStart
]

{ #category : #'sub-agents' }
GtLSessionChat >> refreshSubagentSessions [
	"My stored session reads its sub-agents' files again when they changed since it read them (GtLFileStoredSession>>#refreshSubagentSessions), outside my lock: a consumer that follows my file sends it after each read, and a chat made of a stored session sends it once (GtLSessionChat class>>#on:includingLeftBranches:). So a view that counts or names a call's sub-agents (subagentsOfCall:) reads no file. Answers whether they changed; a folder removed while it is read is read at the next send."

	agentId ifNotNil: [ ^ false ].
	^ self storedSession
		ifNil: [ false ]
		ifNotNil: [ :aSession | 
			[ aSession refreshSubagentSessions ]
				on: FileSystemError
				do: [ :anError | anError return: false ] ]
]

{ #category : #accessing }
GtLSessionChat >> run [
	"What a running agent adds to me (GtLSessionChatRun); nothing runs by default."

	^ run ifNil: [ run := GtLSessionChatRun new ]
]

{ #category : #accessing }
GtLSessionChat >> run: aRun [
	"What a running agent adds to me and to my companion (GtLSessionChatRun)."

	run := aRun.
	companion ifNotNil: [ :aCompanion | aCompanion privateRun: aRun ]
]

{ #category : #initialization }
GtLSessionChat >> setCompanion: aChat [
	"I show the same entries as aChat, with the other choice of left branches: we share the lock and the run, and each grows the other (addBatch:)."

	companion := aChat.
	lock := aChat lock.
	run := aChat run
]

{ #category : #initialization }
GtLSessionChat >> setEntries: anEntries agentId: anAgentId includingLeftBranches: aBoolean [
	entries := anEntries.
	agentId := anAgentId.
	includesLeftBranches := aBoolean.
	self build
]

{ #category : #accessing }
GtLSessionChat >> shownEntries [
	"The entries my turns are made of, in file order (shows:)."

	^ entries entries select: [ :each | self shows: each ]
]

{ #category : #accessing }
GtLSessionChat >> shownSummary [
	"What the line above my turns says: how many turns show, the turn of a prompt my file does not show yet too, and how many tool calls."

	| aCount |
	aCount := self shownTurns size.
	^ aCount printString
		, (aCount = 1 ifTrue: [ ' turn, ' ] ifFalse: [ ' turns, ' ])
		, self toolCallCount printString
		, (self toolCallCount = 1 ifTrue: [ ' tool call' ] ifFalse: [ ' tool calls' ])
]

{ #category : #accessing }
GtLSessionChat >> shownTurns [
	"My turns and, after them, the turn of a prompt my run's agent was given that my file does not show yet."

	^ (self run pendingTurnIn: self)
		ifNil: [ turns asArray ]
		ifNotNil: [ :aTurn | turns asArray copyWith: aTurn ]
]

{ #category : #testing }
GtLSessionChat >> shows: anEntry [
	"Whether my turns are made of anEntry: a conversation entry of my file's main conversation, or of my side chain, on the latest branch unless I include the left ones."

	anEntry isConversationEntry ifFalse: [ ^ false ].
	(agentId
		ifNil: [ anEntry isSubagentContent not ]
		ifNotNil: [ anEntry isSubagentContent and: [ anEntry agentId = agentId ] ])
		ifFalse: [ ^ false ].
	^ includesLeftBranches or: [ entries isOnLatestBranch: anEntry ]
]

{ #category : #'sub-agents' }
GtLSessionChat >> startOfTheRunningWorkflowAfter: aToolCall [
	"The time of my next Workflow call after aToolCall that runs without a result, nil when there is none: the runs that start from then on are its own."

	| theLater |
	aToolCall time ifNil: [ ^ nil ].
	theLater := self toolCalls
			select: [ :each | 
				each isRunningWorkflow
					and: [ each time notNil and: [ each time > aToolCall time ] ] ].
	^ theLater
		inject: nil
		into: [ :aFirst :each | 
			(aFirst isNil or: [ each time < aFirst ])
				ifTrue: [ each time ]
				ifFalse: [ aFirst ] ]
]

{ #category : #accessing }
GtLSessionChat >> stateOf: aTurn [
	"What aTurn says of its answer (GtLSessionChatTurnState), as my run knows it."

	^ self run stateOf: aTurn in: self
]

{ #category : #accessing }
GtLSessionChat >> storedSession [
	^ entries storedSession
]

{ #category : #'sub-agents' }
GtLSessionChat >> subagentLinks [
	"The sub-agent links of my entries (GtLSessionSubagentLink), kept until I grow (growWith:), so that the sub-agents of each call (subagentsOfCall:) are found without going over my entries."

	^ subagentLinks
		ifNil: [ subagentLinks := (entries entriesOfKind: GtLSessionSubagentLink) asArray ]
]

{ #category : #'sub-agents' }
GtLSessionChat >> subagents [
	"My sub-agents, each to open as its own chat: the stored sessions of those with a file of their own (Claude Code sidecars, Codex child threads among the threads its store read), then the chats of the side chains in my file."

	| theSessions theSideChains |
	agentId ifNotNil: [ ^ #() ].
	theSessions := self storedSession
			ifNil: [ #() ]
			ifNotNil: [ :aSession | aSession subagentSessions asArray ].
	theSideChains := (entries entries
			select: [ :each | each isSubagentContent and: [ each agentId notNil ] ]
			thenCollect: [ :each | each agentId ]) asSet asSortedCollection asArray
			collect: [ :anAgentId | self class onSubagent: anAgentId of: entries ].
	^ theSessions , theSideChains
]

{ #category : #'sub-agents' }
GtLSessionChat >> subagentsOfCall: aToolCall [
	"What aToolCall started, each to open as its own chat: the chat of its side chain in my file, else the stored sessions of its sub-agents' own files, found with the links I hold (GtLFileStoredSession>>#subagentSessionsOfCall:withLinks:) among those my stored session read (refreshSubagentSessions); empty when none is found. A Workflow call that runs and has no result yet has the agents of the runs that no link names and that started after it, before the next such call (GtLFileStoredSession>>#subagentSessionsOfUnnamedRunsWithLinks:from:to:)."

	| theLinks anInlineLink |
	theLinks := self subagentLinks.
	anInlineLink := theLinks
			detect: [ :each | each status = #inline and: [ each toolUseId = aToolCall toolUseId ] ]
			ifNone: [ nil ].
	anInlineLink
		ifNotNil: [ ^ {self class onSubagent: anInlineLink agentId of: entries} ].
	^ self storedSession
		ifNil: [ #() ]
		ifNotNil: [ :aSession | 
			| theFound |
			theFound := (aSession
					subagentSessionsOfCall: aToolCall toolUseId
					withLinks: [ theLinks ]) asArray.
			(theFound isEmpty and: [ aToolCall isRunningWorkflow ])
				ifTrue: [ (aSession
						subagentSessionsOfUnnamedRunsWithLinks: theLinks
						from: aToolCall time
						to: (self startOfTheRunningWorkflowAfter: aToolCall)) asArray ]
				ifFalse: [ theFound ] ]
]

{ #category : #accessing }
GtLSessionChat >> title [
	"The title the stored session's list shows, else that of my entries; a side chain's names its sub-agent."

	agentId ifNotNil: [ ^ 'Sub-agent ' , agentId asString ].
	^ self storedSession
		ifNil: [ entries title ifNil: [ '' ] ]
		ifNotNil: [ :aSession | aSession title ]
]

{ #category : #'sub-agents' }
GtLSessionChat >> tokensUsedBy: aSubagent [
	"The tokens aSubagent's own requests used, with those of its own sub-agents, as its file records them and Claude Code's /usage counts them; nil for a side chain, whose requests my file counts."

	(aSubagent isKindOf: GtLClaudeCodeStoredSession) ifFalse: [ ^ nil ].
	^ aSubagent tokenCountsByModelWithSubagents
		inject: 0
		into: [ :aSum :theCounts | aSum + (theCounts inject: 0 into: [ :aModelSum :each | aModelSum + each ]) ]
]

{ #category : #accessing }
GtLSessionChat >> toolCallCount [
	^ turns inject: 0 into: [ :aSum :aTurn | aSum + aTurn toolCalls size ]
]

{ #category : #accessing }
GtLSessionChat >> toolCalls [
	^ turns flatCollect: [ :aTurn | aTurn toolCalls ]
]

{ #category : #accessing }
GtLSessionChat >> turnOfPrompt: aString at: aDateAndTime [
	"The turn of a prompt the agent was given at aDateAndTime that my file does not show yet: a prompt without a record of the file, after my turns."

	^ GtLSessionChatTurn new
		setChat: self
		index: turns size + 1
		prompt: (GtLSessionPrompt new
				record: (GtLSessionRecord new
						time: aDateAndTime;
						yourself);
				kind: #prompt;
				text: aString;
				yourself)
]

{ #category : #accessing }
GtLSessionChat >> turns [
	^ turns
]

{ #category : #accessing }
GtLSessionChat >> withLeftBranches: aBoolean [
	"The chat of my entries with or without what a rewind or a retry left: myself when I am so, else my companion, made the first time it is asked for and grown with me from then on (addBatch:), with my lock and my run. An element shows either one (its Left branches toggle) and changes neither, so that the other views of my file keep what they show."

	aBoolean = includesLeftBranches ifTrue: [ ^ self ].
	^ self
		critical: [ companion
				ifNil: [ companion := self class new
							setCompanion: self;
							setEntries: entries
								agentId: agentId
								includingLeftBranches: aBoolean;
							yourself ] ]
]
