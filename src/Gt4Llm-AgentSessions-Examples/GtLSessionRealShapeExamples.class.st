"
I test the reading of Claude Code files in the shapes seen in real ones, which small hand-made files easily miss.

My files come from {{gtMethod:GtLSessionFixtures>>#realShapeRecords}} and {{gtMethod:GtLSessionFixtures>>#nestedSubagentStore}} of my superclass {{gtClass:GtLSessionFixtures}}, or are built in the example. They cover:
- the entries of a real-shaped conversation: parallel tool calls each get their own result, a background Agent call's result arrives later as a task notification, and a prompt typed while the agent worked is a queued command ({{gtMethod:GtLSessionRealShapeExamples>>#realShapeEntries}})
- odd records: a background command, a compaction, record types without uuid and a type the decoder does not know are read too
- an error of the API, written as an assistant record, is an answer marked as an error ({{gtMethod:GtLSessionRealShapeExamples>>#anApiErrorIsAnAnswerMarkedAsAnError}})
- branches: parallel blocks and a compaction whose logical parent is not in the file stay on the latest branch, and a retried answer is left off it, also in a file being followed ({{gtMethod:GtLSessionRealShapeExamples>>#realShapeBranches}})
- sub-agents in sidecar files (`<session id>/subagents/agent-<agent id>.jsonl`, a workflow's in `<session id>/subagents/workflows/<run>/`, each with its `.meta.json`): their ids, a sub-agent nested in another, and a workflow's agent with its title are read ({{gtMethod:GtLSessionRealShapeExamples>>#nestedAndWorkflowSubagents}})
- the sub-agents a call started are found with the links of entries already read, the file not read again ({{gtMethod:GtLSessionRealShapeExamples>>#subagentsOfACallFoundWithLinksAlreadyRead}})
- each sub-agent below a session is listed once
- what a client that follows one conversation asks of a store without reading it: the conversation's file and stored session by id ({{gtMethod:GtLSessionRealShapeExamples>>#storeLookupsWithoutAStoreRead}})
- one bad byte loses its line only, when a stored session parses all its lines for its detail views ({{gtMethod:GtLSessionRealShapeExamples>>#oneBadByteLosesItsLineOnly}})

{{gtExample:GtLSessionRealShapeExamples>>#realShapeBranches|codeExpanded=false|previewExpanded=true|previewShow=#gtConversationFor:|previewHeight=300}}

{{gtExample:GtLSessionRealShapeExamples>>#everySubagentBelowASessionIsListedOnce|codeExpanded=false|previewExpanded=true|previewShow=#gtItemsFor:|previewHeight=150}}
"
Class {
	#name : #GtLSessionRealShapeExamples,
	#superclass : #GtLSessionFixtures,
	#category : #'Gt4Llm-AgentSessions-Examples-Reading'
}

{ #category : #examples }
GtLSessionRealShapeExamples >> anApiErrorIsAnAnswerMarkedAsAnError [
	"Claude Code writes an error of its API, such as a request that failed, as an assistant record with isApiErrorMessage set: its text is an answer marked as an error, and the other answers are not."

	<gtExample>
	<return: #GtLSessionEntries>
	| aContent |
	aContent := (GtLSessionEntryReader
			claudeCodeOn: (self fileWithRecords: self apiErrorRecords)) readAll.
	self
		assert: ((aContent entriesOfKind: GtLSessionAnswer) collect: [ :each | each isError ])
				asArray
		equals: #(true false).
	^ aContent
]

{ #category : #accessing }
GtLSessionRealShapeExamples >> branchesFollowAGrowingFile [
	"While following: a retry appended later leaves the answer before it."
	<gtExample>
	<return: #GtLClaudeCodeBranches>
	| aFile aReader aBranches theFirst |
	aFile := self fileWithRecords: {
		self record: 'user' uuid: 'u1' parent: nil message: 'Hi.'.
		(self record: 'assistant' uuid: 'a1' parent: 'u1' message: nil) at: 'message' put: (self assistantMessage: 'm1' blocks: {self text: 'First try.'}); yourself}.
	aReader := GtLSessionEntryReader claudeCodeOn: aFile.
	aBranches := GtLClaudeCodeBranches records: #() entries: #().
	aBranches addBatch: (aReader nextBatchMaxBytes: 1000000).
	theFirst := (aBranches leftRecords) size.
	self assert: theFirst equals: 0.
	aFile writeStreamDo: [ :aStream | aStream setToEnd. aStream nextPutAll: (self lineOf: ((self record: 'assistant' uuid: 'a2' parent: 'u1' message: nil) at: 'message' put: (self assistantMessage: 'm2' blocks: {self text: 'Second try.'}); yourself)); lf ].
	aBranches addBatch: (aReader nextBatchMaxBytes: 1000000).
	self assert: (aBranches leftRecords collect: [ :each | each uuid ]) asArray equals: #('a1').
	self assert: aBranches leftBranchCount equals: 1.
	^ aBranches
]

{ #category : #examples }
GtLSessionRealShapeExamples >> everySubagentBelowASessionIsListedOnce [
	"Every sub-agent below a session, nested and workflow ones too, each once, from one list of the root's sidecar files: below the root all three, below the sub-agent a1 the sub-agent its own call started, below that one none."

	<gtExample>
	<return: #Array>
	| aRoot theIds aFirst |
	aRoot := self nestedSubagentStore sessionWithId: 's'.
	theIds := [ :aSession | (aSession allSubagentSessions collect: [ :each | each agentId ]) asArray ].
	self assert: (theIds value: aRoot) equals: #('a1' 'a2' 'w1').
	aFirst := aRoot subagentSessions detect: [ :each | each agentId = 'a1' ].
	self assert: (theIds value: aFirst) equals: #('a2').
	self assert: (theIds value: (aRoot subagentSessions detect: [ :each | each agentId = 'a2' ])) equals: #().
	^ aRoot allSubagentSessions
]

{ #category : #accessing }
GtLSessionRealShapeExamples >> nestedAndWorkflowSubagents [
	"Sidecars: a sub-agent's own id is agentId, its sessionId the conversation's (its records carry it); a nested one is found from its parent sub-agent too; a workflow's agent (meta without toolUseId nor description) belongs to the Workflow call whose result named its run folder, and its title comes from its first prompt."
	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
	| aSession theSubagents aNested aWorkflowAgent |
	aSession := self nestedSubagentStore sessionWithId: 's'.
	theSubagents := aSession subagentSessions.
	self assert: (theSubagents collect: [ :each | each agentId ]) asArray equals: #('a1' 'a2' 'w1').
	self assert: (theSubagents collect: [ :each | each sessionId ]) asSet asArray equals: #('s').
	aNested := aSession subagentSessionOfCall: 'call-b'.
	self assert: aNested parentAgentId equals: 'a1'.
	self assert: ((aSession subagentSessionOfCall: 'call-a') subagentSessionOfCall: 'call-b') agentId equals: 'a2'.
	self assert: ((aSession subagentSessionOfCall: 'call-a') subagentSessions collect: [ :each | each agentId ]) asArray equals: #('a2').
	aWorkflowAgent := theSubagents detect: [ :each | each agentId = 'w1' ].
	self assert: aWorkflowAgent workflowRun equals: 'run1'.
	self assert: aWorkflowAgent title equals: 'Step.'.
	self assert: ((aSession subagentSessionsOfCall: 'call-w') collect: [ :each | each agentId ]) asArray equals: #('w1').
	self assert: ((aSession subagentSessionsOfCall: 'call-a') collect: [ :each | each agentId ]) asArray equals: #('a1').
	self assert: (aNested readEntries entries noneSatisfy: [ :each | each isSubagentContent ]).
	self assert: ((aSession readEntries subagentEntriesOfCall: 'call-a') anySatisfy: [ :each | (each isKindOf: GtLSessionToolUse) and: [ each toolUseId = 'call-b' ] ]).
	^ aSession
]

{ #category : #accessing }
GtLSessionRealShapeExamples >> oneBadByteLosesItsLineOnly [
	"The full parse of a stored session decodes each line on its own."
	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
	| aFile aSession |
	aFile := self memoryFile.
	aFile binaryWriteStreamDo: [ :aStream |
		aStream nextPutAll: (self lineOf: self promptRecord) utf8Encoded; nextPut: 10.
		aStream nextPutAll: #[123 34 97 34 58 34 255 34 125]; nextPut: 10.
		aStream nextPutAll: (self lineOf: self promptRecord) utf8Encoded; nextPut: 10 ].
	aSession := GtLClaudeCodeStoredSession on: aFile.
	self assert: aSession recordCount equals: 2.
	self assert: ((aSession issues collect: [ :each | each lineNumber ]) reject: [ :each | each isNil ]) asArray equals: #(2).
	^ aSession
]

{ #category : #accessing }
GtLSessionRealShapeExamples >> parallelBlocksOffTheChainStayOnTheBranch [
	"Two parallel Agent calls of one answer (one message id, one record per block), the chain going on from the first result: the second block's record and its result (with the sub-agent link) are off the parentUuid chain yet on the branch; only the retried answer is left."
	<gtExample>
	<return: #GtLSessionEntries>
	| theRecords aContent |
	theRecords := {
		self record: 'user' uuid: 'u1' parent: nil message: 'Ask two agents.'.
		(self record: 'assistant' uuid: 'a1' parent: 'u1' message: nil) at: 'message' put: (self assistantMessage: 'm1' blocks: {self toolUse: 'c1' name: 'Agent'}); yourself.
		(self record: 'assistant' uuid: 'a2' parent: 'a1' message: nil) at: 'message' put: (self assistantMessage: 'm1' blocks: {self toolUse: 'c2' name: 'Agent'}); yourself.
		(self record: 'user' uuid: 'r1' parent: 'a1' message: {self toolResult: 'c1'})
			at: 'toolUseResult' put: (Dictionary new at: 'status' put: 'async_launched'; at: 'agentId' put: 'ag1'; yourself); yourself.
		(self record: 'user' uuid: 'r2' parent: 'a2' message: {self toolResult: 'c2'})
			at: 'toolUseResult' put: (Dictionary new at: 'status' put: 'async_launched'; at: 'agentId' put: 'ag2'; yourself); yourself.
		(self record: 'assistant' uuid: 'x1' parent: 'r1' message: nil) at: 'message' put: (self assistantMessage: 'm2' blocks: {self text: 'A retried answer.'}); yourself.
		(self record: 'assistant' uuid: 'a3' parent: 'r1' message: nil) at: 'message' put: (self assistantMessage: 'm3' blocks: {self text: 'Both are running.'}); yourself }.
	aContent := (GtLSessionEntryReader claudeCodeOn: (self fileWithRecords: theRecords)) readAll.
	self assert: aContent branches leftBranchCount equals: 1.
	self assert: (aContent branches leftRecords collect: [ :each | each uuid ]) asArray equals: #('x1').
	self assert: ((aContent latestBranchEntries select: [ :each | each isKindOf: GtLSessionSubagentLink ]) collect: [ :each | each agentId ]) asArray equals: #('ag1' 'ag2').
	^ aContent
]

{ #category : #accessing }
GtLSessionRealShapeExamples >> realShapeBranches [
	"Parallel tool results and the compaction whose logical parent is not in the file stay on the branch; the retried answer is the one left branch."
	<gtExample>
	<return: #GtLSessionEntries>
	| aContent theLeft |
	aContent := self realShapeEntries.
	self assert: aContent branches leftBranchCount equals: 1.
	theLeft := aContent entries reject: [ :each | aContent isOnLatestBranch: each ].
	self assert: (theLeft collect: [ :each | each uuid ]) asSet asArray equals: #('x1').
	self assert: ((aContent latestBranchEntries select: [ :each | each isKindOf: GtLSessionToolResult ]) collect: [ :each | each toolUseId ]) asArray equals: #('t1' 't2' 'call-agent' 'call-bash').
	^ aContent
]

{ #category : #accessing }
GtLSessionRealShapeExamples >> realShapeEntries [
	<gtExample>
	<return: #GtLSessionEntries>
	| aContent theNotifications |
	aContent := (GtLSessionEntryReader claudeCodeOn: (self fileWithRecords: self realShapeRecords)) readAll.
	self assert: (aContent entriesOfKind: GtLSessionToolResult) size equals: (aContent entriesOfKind: GtLSessionToolUse) size.
	self assert: ((aContent entriesOfKind: GtLSessionPrompt) collect: [ :each | each kind ]) asArray equals: #(#prompt #queued #compactSummary #prompt).
	theNotifications := aContent taskNotifications.
	self assert: (theNotifications collect: [ :each | each toolUseId ]) asArray equals: #('call-agent' 'call-bash').
	self assert: (theNotifications collect: [ :each | each isLinkedByTag ]) asArray equals: #(true false).
	self assert: theNotifications first result equals: 'Found 3 files.'.
	self assert: theNotifications first subagentTokens equals: 1234.
	self assert: theNotifications last isFailed.
	self assert: (aContent entriesOfKind: GtLSessionSubagentLink) first isAsync.
	self assert: (aContent recordTypes occurrencesOf: 'a-type-not-known-yet') equals: 1.
	self assert: (aContent recordTypes occurrencesOf: 'api-request-blob') equals: 1.
	self assert: aContent problems isEmpty.
	self assert: aContent title equals: 'Looking around'.
	^ aContent
]

{ #category : #accessing }
GtLSessionRealShapeExamples >> storeLookupsWithoutAStoreRead [
	"What a client that follows one conversation asks: the file of its conversation, the copies of an id, the latest one first."

	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
	| aStore aSession |
	aStore := GtLClaudeCodeSessionStore on: self nestedSubagentStore rootDirectory.
	aSession := aStore storedSessionWithId: 's' ifAbsent: [ nil ].
	self assert: aSession file basename equals: 's.jsonl'.
	self
		assert: (aStore storedSessionWithId: 'none' ifAbsent: [ #absent ])
		equals: #absent.
	self
		assert: (aStore sessionFileOf: 's' inProjectOf: '/tmp/p' asFileReference)
		equals: aSession file.
	self assert: (aStore storedSessionOn: aSession file) title equals: 'Delegate.'.
	^ aSession
]

{ #category : #examples }
GtLSessionRealShapeExamples >> subagentsOfACallFoundWithLinksAlreadyRead [
	"A consumer that has read a session's entries finds the sub-agents of a call with the links it holds: an Agent call's sidecar names its call, so the links are not even asked for; a Workflow call's agents are found by the run its link names. The session's file is not read again."

	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
	| aSession theLinks |
	aSession := self nestedSubagentStore sessionWithId: 's'.
	theLinks := aSession readEntries entriesOfKind: GtLSessionSubagentLink.
	self
		assert: ((aSession
				subagentSessionsOfCall: 'call-a'
				withLinks: [ self error: 'an Agent call with a sidecar needs no links' ])
				collect: [ :each | each agentId ]) asArray
		equals: #('a1').
	self
		assert: ((aSession subagentSessionsOfCall: 'call-w' withLinks: [ theLinks ])
				collect: [ :each | each agentId ]) asArray
		equals: #('w1').
	self
		assert: (aSession subagentSessionsOfCall: 'no-call' withLinks: [ theLinks ]) isEmpty.
	^ aSession
]
