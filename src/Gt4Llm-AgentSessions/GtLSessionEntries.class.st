"
I am a session file read to its end, or a read that follows a growing file batch by batch ({{gtMethod:GtLSessionEntries>>#addBatch:}}): its entries in file order, with what a plain view of the session needs.

{{gtMethod:GtLSessionEntryReader>>#readAll}} makes me, and so does {{gtMethod:GtLFileStoredSession>>#readEntries}} of a stored session. A plain view of a session shows the conversation as its file says it, without any consumer's model: my Conversation view is one, and {{gtMethod:GtLSessionEntries>>#conversationEntries}} are the entries it shows (an entry says whether it belongs there with {{gtMethod:GtLSessionEntry>>#isConversationEntry}}). I answer:
- those entries (of left branches too), all entries of the main conversation ({{gtMethod:GtLSessionEntries>>#mainEntries}}) and those of a sub-agent ({{gtMethod:GtLSessionEntries>>#subagentEntriesOf:}}; {{gtMethod:GtLSessionEntries>>#subagentEntriesOfCall:}} also finds a sub-agent's own file when I was read from a stored session);
- the latest branch, the one Claude Code resumes ({{gtMethod:GtLSessionEntries>>#branches}}, a {{gtClass:GtLClaudeCodeBranches}}, which grow with the batches once found);
- the title under the one title rule of stored sessions ({{gtMethod:GtLSessionEntries>>#title}});
- the tokens per model of the main conversation, each request once and without the sub-agents ({{gtMethod:GtLSessionEntries>>#tokenCountsByModel}}; with them: {{gtMethod:GtLClaudeCodeStoredSession>>#tokenCountsByModelWithSubagents}}).

I also hold the records ({{gtClass:GtLSessionRecord}}), the problems of the lines that could not be read or the records that could not be decoded ({{gtClass:GtLReadProblem}}), the records counted by type and the time of the last record. My views: Conversation (it marks the entries a rewind left), All entries, Problems, Sub-agents, Reading and Record types.

{{gtExample:GtLSessionReadingExamples>>#claudeRecordsAsEntries|codeExpanded=false|previewExpanded=true|previewShow=#gtConversationFor:|previewHeight=250}}
"
Class {
	#name : #GtLSessionEntries,
	#superclass : #Object,
	#instVars : [
		'reader',
		'entries',
		'records',
		'problems',
		'recordCount',
		'recordTypes',
		'lastTime',
		'branches',
		'storedSession'
	],
	#category : #'Gt4Llm-AgentSessions-Reading'
}

{ #category : #tokens }
GtLSessionEntries class >> addCounts: aDictionary to: aTotal [
	aDictionary keysAndValuesDo: [ :aKey :aValue | aTotal at: aKey put: (aTotal at: aKey ifAbsent: [ 0 ]) + aValue ].
	^ aTotal
]

{ #category : #tokens }
GtLSessionEntries class >> addCountsByModel: aDictionary to: aTotal [
	aDictionary keysAndValuesDo: [ :aModel :theCounts | self addCounts: theCounts to: (aTotal at: aModel ifAbsentPut: [ Dictionary new ]) ].
	^ aTotal
]

{ #category : #'instance creation' }
GtLSessionEntries class >> on: anEntryReader [
	^ self new setReader: anEntryReader
]

{ #category : #tokens }
GtLSessionEntries class >> sumOfUsages: theUsages [
	| theCounts |
	theCounts := Dictionary new.
	theUsages do: [ :aUsage |
		self addCounts: aUsage counts to: (theCounts at: aUsage model ifAbsentPut: [ Dictionary new ]) ].
	^ theCounts
]

{ #category : #adding }
GtLSessionEntries >> addBatch: aBatch [
	"Adds one more batch of a read; the branches, once found, grow with it (GtLClaudeCodeBranches>>#addRecords:entries:)."

	aBatch isRestart ifTrue: [ self reset ].
	entries addAll: aBatch entries.
	records addAll: aBatch records.
	problems addAll: aBatch problems.
	recordCount := recordCount + aBatch recordCount.
	recordTypes addAll: aBatch recordTypes.
	aBatch lastTime ifNotNil: [ :aTime | lastTime := aTime ].
	branches
		ifNotNil: [ :theBranches | theBranches addRecords: aBatch records entries: aBatch entries ]
]

{ #category : #adding }
GtLSessionEntries >> addProblem: aReadProblem [
	problems add: aReadProblem
]

{ #category : #accessing }
GtLSessionEntries >> branches [
	^ branches ifNil: [ branches := self newBranches ]
]

{ #category : #accessing }
GtLSessionEntries >> conversationEntries [
	"What a plain view of the conversation shows: the main entries that are conversation (isConversationEntry:)."

	^ (self mainEntries select: [ :each | self isConversationEntry: each ]) asArray
]

{ #category : #accessing }
GtLSessionEntries >> entries [
	^ entries
]

{ #category : #accessing }
GtLSessionEntries >> entriesOfKind: aClass [
	^ entries select: [ :each | each isKindOf: aClass ]
]

{ #category : #accessing }
GtLSessionEntries >> firstPrompt [
	^ self mainEntries
		detect: [ :each | each isUserPrompt and: [ each text notEmpty ] ]
		ifNone: [ nil ]
]

{ #category : #accessing }
GtLSessionEntries >> format [
	"The format of the file I was read from (#claudeCode, #codex): a consumer may replay each agent's way."
	^ reader ifNotNil: [ :aReader | aReader formatName ]
]

{ #category : #views }
GtLSessionEntries >> gtConversationFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Conversation';
		priority: 10;
		question: 'What did the user and the agent say and do, in order, and which of it did a rewind or a retry leave off the latest branch?';
		items: [ self conversationEntries ];
		column: 'Line' text: [ :anEntry | anEntry line ] width: 50;
		column: 'Time'
			text: [ :anEntry | anEntry time ifNil: [ '' ] ifNotNil: [ :aTime | aTime asLocal asTime print24 ] ]
			width: 70;
		column: 'Branch'
			text: [ :anEntry | (self branches isOnLatestBranch: anEntry) ifTrue: [ '' ] ifFalse: [ 'left' ] ]
			width: 45;
		column: 'Kind' text: [ :anEntry | anEntry kindName ] width: 90;
		column: 'What' text: [ :anEntry | anEntry viewSummary ]
]

{ #category : #views }
GtLSessionEntries >> gtEntriesFor: aView [
	<gtView>
	^ (GtLSessionEntry entriesView: aView items: [ entries asArray ])
		title: 'All entries';
		priority: 20;
		question: 'Which entries were read from the file, of every kind: also session facts, undecoded content and the side chains of sub-agents?'
]

{ #category : #views }
GtLSessionEntries >> gtProblemsFor: aView [
	<gtView>
	problems ifEmpty: [ ^ aView empty ].
	^ (GtLReadProblem problemsView: aView items: [ problems asArray ])
		priority: 25;
		question: 'Which lines of the file could not be read, or which records not decoded, and why?'
]

{ #category : #views }
GtLSessionEntries >> gtReadingFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Reading';
		priority: 40;
		question: 'What did reading the file give: how many records, entries and problems, the title, the sub-agents and the branches left, and which file and format?';
		items: [ {'File' -> reader file.
				'Format' -> reader formatName.
				'Records' -> recordCount.
				'Entries' -> entries size.
				'Problems' -> problems size.
				'Torn last line, not read (bytes)' -> reader lines pendingBytes.
				'Last record time' -> lastTime.
				'Title (one rule)' -> self title.
				'Sub-agents' -> self subagentIds size.
				'Branches left' -> self branches leftBranchCount} ];
		column: 'Property' text: [ :aRow | aRow key ] width: 220;
		column: 'Value' text: [ :aRow | aRow value gtDisplayString ];
		send: [ :aRow | aRow value ]
]

{ #category : #views }
GtLSessionEntries >> gtRecordTypesFor: aView [
	<gtView>
	^ (GtLSessionRecord typesView: aView items: [ recordTypes ])
		priority: 45;
		question: 'Which record types does the file have and how many of each, also the types no decoder knows?'
]

{ #category : #views }
GtLSessionEntries >> gtSubagentsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Sub-agents';
		priority: 30;
		question: 'Which sub-agents ran inline in this file, as side chains, and how many entries has each?';
		items: [ self subagentIds asArray ];
		column: 'Agent' text: [ :anAgentId | anAgentId ];
		column: 'Entries' text: [ :anAgentId | (self subagentEntriesOf: anAgentId) size ] width: 70;
		send: [ :anAgentId | self subagentEntriesOf: anAgentId ]
]

{ #category : #initialization }
GtLSessionEntries >> initialize [
	super initialize.
	self reset
]

{ #category : #testing }
GtLSessionEntries >> isConversationEntry: anEntry [
	"Whether a plain view of a conversation shows anEntry (GtLSessionEntry>>#isConversationEntry)."
	^ anEntry isConversationEntry
]

{ #category : #accessing }
GtLSessionEntries >> isOnLatestBranch: anEntry [
	"Every branch is read; this tells the latest one (as Claude Code resumes it)."
	^ self branches isOnLatestBranch: anEntry
]

{ #category : #accessing }
GtLSessionEntries >> lastTime [
	^ lastTime
]

{ #category : #accessing }
GtLSessionEntries >> latestBranchEntries [
	^ entries select: [ :each | each isSubagentContent not and: [ self isOnLatestBranch: each ] ]
]

{ #category : #accessing }
GtLSessionEntries >> mainEntries [
	^ entries reject: [ :each | each isSubagentContent ]
]

{ #category : #private }
GtLSessionEntries >> newBranches [
	^ GtLClaudeCodeBranches records: records entries: entries
]

{ #category : #printing }
GtLSessionEntries >> printOn: aStream [
	aStream
		print: entries size;
		nextPutAll: (entries size = 1 ifTrue: [ ' entry' ] ifFalse: [ ' entries' ]);
		nextPutAll: ' from ';
		print: recordCount;
		nextPutAll: (' record' asPluralBasedOn: recordCount).
	reader file ifNotNil: [ :aFile | aStream nextPutAll: ' of '; nextPutAll: aFile fullName ]
]

{ #category : #accessing }
GtLSessionEntries >> problems [
	^ problems
]

{ #category : #accessing }
GtLSessionEntries >> reader [
	^ reader
]

{ #category : #accessing }
GtLSessionEntries >> recordCount [
	^ recordCount
]

{ #category : #accessing }
GtLSessionEntries >> recordTypes [
	^ recordTypes
]

{ #category : #accessing }
GtLSessionEntries >> records [
	^ records
]

{ #category : #initialization }
GtLSessionEntries >> reset [
	entries := OrderedCollection new.
	records := OrderedCollection new.
	problems := OrderedCollection new.
	recordCount := 0.
	recordTypes := Bag new.
	lastTime := nil.
	branches := nil
]

{ #category : #initialization }
GtLSessionEntries >> setReader: anEntryReader [
	reader := anEntryReader
]

{ #category : #accessing }
GtLSessionEntries >> storedSession [
	^ storedSession
]

{ #category : #accessing }
GtLSessionEntries >> storedSession: aStoredSession [
	storedSession := aStoredSession
]

{ #category : #accessing }
GtLSessionEntries >> subagentEntriesOf: anAgentId [
	^ entries select: [ :each | each isSubagentContent and: [ each agentId = anAgentId ] ]
]

{ #category : #accessing }
GtLSessionEntries >> subagentEntriesOfCall: aToolUseId [
	"A sub-agent's conversation, attached to the call that started it: an inline side chain's entries, else its own file's (a sidecar)."
	| aLink |
	aLink := (self entriesOfKind: GtLSessionSubagentLink) detect: [ :each | each toolUseId = aToolUseId and: [ each status = #inline ] ] ifNone: [ nil ].
	aLink ifNotNil: [ ^ self subagentEntriesOf: aLink agentId ].
	storedSession ifNil: [ ^ #() ].
	^ (storedSession subagentSessionOfCall: aToolUseId)
		ifNil: [ #() ]
		ifNotNil: [ :aSubagent | aSubagent readEntries entries ]
]

{ #category : #accessing }
GtLSessionEntries >> subagentIds [
	^ (entries select: [ :each | each isSubagentContent ] thenCollect: [ :each | each agentId ifNil: [ '(side chain)' ] ]) asSet asSortedCollection asArray
]

{ #category : #tokens }
GtLSessionEntries >> subagentTokenCountsByModel [
	"The tokens of inline side chains (sub-agents recorded in my file, older Claude Code), per model."
	^ self class sumOfUsages: ((self entriesOfKind: GtLSessionUsage) select: [ :each | each isSubagentContent ])
]

{ #category : #accessing }
GtLSessionEntries >> taskNotifications [
	^ self entriesOfKind: GtLSessionTaskNotification
]

{ #category : #accessing }
GtLSessionEntries >> title [
	"The one title rule of stored sessions. Entries read from a stored session show its list title (titleOfEntries:, so the list and the view agree: custom-title.json, other sessions skipped, the windows). Entries without one (a bare reader) use the same order over their entries: the latest title the user gave (custom title, Codex thread name), else the latest the agent gave, else the latest summary, else the latest slug (Claude Code, not a sidecar), else the first line of the first prompt."

	| theTitles |
	storedSession
		ifNotNil: [ :aSession | (aSession titleOfEntries: self) ifNotNil: [ :aTitle | ^ aTitle ] ].
	theTitles := (self entriesOfKind: GtLSessionTitle)
			select: [ :each | each text isString and: [ each text trimBoth notEmpty ] ].
	#(#(#custom #threadName) #(#ai) #(#summary))
		do: [ :theKinds | 
			theTitles reverse
				detect: [ :each | theKinds includes: each kind ]
				ifFound: [ :aTitle | ^ aTitle text ] ].
	(storedSession isNil or: [ storedSession takesSlugAsTitle ])
		ifTrue: [ ((self entriesOfKind: GtLSessionInfo) reverse
				detect: [ :each | 
					each name = #slug
						and: [ each value isString and: [ each value trimBoth notEmpty ] ] ]
				ifNone: [ nil ]) ifNotNil: [ :anInfo | ^ anInfo value ] ].
	^ self firstPrompt
		ifNotNil: [ :aPrompt | 
			aPrompt text lines
				ifEmpty: [ aPrompt text ]
				ifNotEmpty: [ :theLines | theLines first ] ]
]

{ #category : #tokens }
GtLSessionEntries >> tokenCountsByModel [
	"The tokens of my own conversation's requests, per model (input, output, cacheCreation, cacheRead), each request once: what Claude Code's /usage shows per model, without the sub-agents. Inline side-chain usage (older files) is left out, as sub-agent content."
	^ self class sumOfUsages: ((self entriesOfKind: GtLSessionUsage) reject: [ :each | each isSubagentContent ])
]
