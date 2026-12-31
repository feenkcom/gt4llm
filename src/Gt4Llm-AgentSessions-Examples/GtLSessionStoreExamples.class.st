"
I test how a store finds the sessions that Claude Code and Codex keep in their folders, and how a query picks the sessions of one project.

Most examples read the small folders of my superclass {{gtClass:GtLStoredSessionFixtures}}; the others write their own in a memory file system. They cover:
- reading a store: {{gtMethod:GtLSessionStore>>#read}} finds its sessions with their title, project folder and times, without keeping the conversation ({{gtMethod:GtLSessionStoreExamples>>#claudeStore}}); a store made to look up one session has not read its folder ({{gtMethod:GtLSessionStoreExamples>>#aStoreHasReadOnlyOnceItReadItsFolder}})
- a store has read once its read is done, not while it runs, so that a session asked for meanwhile is not taken from a part of the folder ({{gtMethod:GtLSessionStoreExamples>>#aStoreHasReadOnceItsReadIsDone}})
- the text a search for sessions matches names the title, project folder, id, time and agent of a session ({{gtMethod:GtLSessionStoreExamples>>#searchTextNamesTitleFolderIdTimeAndAgent}}), its time in local time to the minute, as a viewer shows it ({{gtMethod:GtLSessionStoreExamples>>#searchTextShowsTheTimeAsAViewerShowsIt}})
- a Codex rollout (a thread's file) is read only up to its header, the session_meta record ({{gtMethod:GtLSessionStoreExamples>>#codexHeaderStopsBeforeConversation}})
- queries: {{gtMethod:GtLSessionStore>>#forDirectory:}} picks the sessions of one project (never of nil) and those whose project is not known yet, and a session is found by its id ({{gtMethod:GtLSessionStoreExamples>>#codexProjectQuery}})
- what can be wrong on disk: a missing folder, a broken line, a file whose name disagrees with the id inside it; each is an issue of the store or of its session, never a failed read
- the store's own issues read no session file, and checking all its sessions keeps none of their files ({{gtMethod:GtLSessionStoreExamples>>#aStoreChecksItsSessionsOnlyWhenAsked}})
- the Check every session action of a store's Read problems view opens the check of all its sessions in the next pane ({{gtMethod:GtLSessionStoreExamples>>#readProblemsCheckEverySessionOnDemand}})
- the check names the store and what it found, lists the problems, or says that none of the sessions it checked has one ({{gtMethod:GtLSessionStoreExamples>>#checkingEverySessionSaysWhenNoneHasAProblem}})
- reading again: a file first seen half written is listed with an unknown project and an issue; read again once complete, it is in its project and the issue is gone ({{gtMethod:GtLSessionStoreExamples>>#reloadCompletesPartialTranscript}})
- every list of sessions shows in a row's context menu the item its session gives for that list, and hides it when the session gives none ({{gtMethod:GtLSessionStoreExamples>>#sessionsListsShowTheSessionsListActions}})
- the inspector views of a store, a query, a stored session, a source and an issue render ({{gtMethod:GtLSessionStoreExamples>>#allDiscoveryViews}})

{{gtExample:GtLSessionStoreExamples>>#claudeStore|codeExpanded=false|previewExpanded=true|previewShow=#gtSessionsFor:|previewHeight=150}}

{{gtExample:GtLSessionStoreExamples>>#codexProjectQuery|codeExpanded=false|previewExpanded=true|previewShow=#gtUnresolvedFor:|previewHeight=150}}
"
Class {
	#name : #GtLSessionStoreExamples,
	#superclass : #GtLStoredSessionFixtures,
	#category : #'Gt4Llm-AgentSessions-Examples-Stores'
}

{ #category : #examples }
GtLSessionStoreExamples >> aQueryNeedsAFolder [
	"A session whose records name no project folder has a nil directory. Asking the store for the sessions of that nil folder is refused with an error that says why and where such sessions are, not answered as a folder without sessions."

	<gtExample>
	<return: #GtLClaudeCodeSessionStore>
	| aStore aMessage |
	aStore := self claudeStore.
	aMessage := [ aStore forDirectory: nil.
		nil ] on: Error do: [ :anError | anError messageText ].
	self assert: (aMessage includesSubstring: 'needs a project folder, and got nil').
	self assert: (aMessage includesSubstring: 'unresolvedSessions').
	^ aStore
]

{ #category : #examples }
GtLSessionStoreExamples >> aStoreChecksItsSessionsOnlyWhenAsked [
	"A store's issues, which its Read problems view lists, are its own and read no session file: a bad line in a transcript is an issue of that session, in its own Read problems view. sessionIssues checks every session when asked: it reads each file whole and keeps none of them, so that the check of a large store does not keep its files in the image."

	<gtExample>
	<return: #GtLClaudeCodeSessionStore>
	| root file store theIssues |
	root := self claudeRoot.
	file := root / 'projects' / 'broken' / 'broken-line.jsonl'.
	file parent ensureCreateDirectory.
	file
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: (STONJSON
						toString: {'sessionId' -> 'broken-line'.
								'cwd' -> self projectDirectory fullName.
								'timestamp' -> '2026-10-30T13:00:00Z'} asDictionary);
				lf;
				nextPutAll: '{broken JSON';
				lf ].
	store := (GtLClaudeCodeSessionStore on: root) read.
	self assert: store issues isEmpty.
	self assert: (store allSessions noneSatisfy: [ :aSession | aSession hasRawBytes or: [ aSession hasParsedRecords ] ]).
	theIssues := store sessionIssues.
	self assert: (theIssues collect: [ :anIssue | anIssue file -> anIssue lineNumber ]) asArray equals: { file -> 2 }.
	self assert: ((store sessionWithId: 'broken-line') issues collect: [ :anIssue | anIssue lineNumber ]) asArray equals: #(2).
	self assert: (store allSessions noneSatisfy: [ :aSession | aSession hasRawBytes or: [ aSession hasParsedRecords ] ]).
	^ store
]

{ #category : #examples }
GtLSessionStoreExamples >> aStoreHasReadOnceItsReadIsDone [
	"While a store reads its folder it has not read it yet: only the finished read makes its sessions the list of what the folder holds."

	<gtExample>
	<return: #GtLCountingClaudeCodeSessionStore>
	| aStore aGate aDone |
	aStore := GtLCountingClaudeCodeSessionStore on: self claudeRoot.
	aGate := Semaphore new.
	aDone := Semaphore new.
	aStore readGate: aGate.
	[ [ aStore read.
	aDone signal ] forkAt: Processor activePriority + 1.
	self assert: aStore readGate isNil.
	self assert: aStore hasRead not ] ensure: [ aGate signal ].
	self assert: (aDone waitTimeoutMilliseconds: 5000) not.
	self assert: aStore hasRead.
	self assert: aStore sessions notEmpty.
	^ aStore
]

{ #category : #examples }
GtLSessionStoreExamples >> aStoreHasReadOnlyOnceItReadItsFolder [
	"A store has read its folder once it was sent read: its sessions are then the list of what the folder holds. The store a Claude Code session gets when it is made on its file, and the one a Codex thread gets when it is looked up by its id, have not: they hold that one session, or none."

	<gtExample>
	<return: #GtLClaudeCodeSessionStore>
	| aStore aClaudeSession aCodexSession |
	aStore := GtLClaudeCodeSessionStore on: self claudeRoot.
	self assert: aStore hasRead not.
	aStore read.
	self assert: aStore hasRead.
	aClaudeSession := GtLClaudeCodeStoredSession
			on: (aStore sessionWithId: self firstId) file.
	self assert: aClaudeSession store hasRead not.
	self assert: aClaudeSession store sessions isEmpty.
	aCodexSession := (GtLCodexSessionStore on: self codexRoot)
			storedSessionWithId: self firstId
			ifAbsent: [ nil ].
	self assert: aCodexSession store hasRead not.
	self assert: aCodexSession store allSessions asArray equals: {aCodexSession}.
	^ aStore
]

{ #category : #examples }
GtLSessionStoreExamples >> allDiscoveryViews [
	<gtExample>
	<return: #GtLStoredSessionQuery>
	| codex claude query objects |
	codex := self codexStore.
	claude := self claudeStore.
	query := codex forDirectory: self projectDirectory.
	objects := {codex.
			claude.
			query.
			codex sessions first.
			codex sessions first sources first.
			codex issues first}.
	self assertViewsFor: objects.
	^ query
]

{ #category : #examples }
GtLSessionStoreExamples >> checkingEverySessionListsTheirProblems [
	"The check of a Codex store's sessions finds the compressed rollout of a thread. Its print string, the title of the pane that shows it, names the store and what was found; its Session problems view lists one row per problem. The store's own Read problems view, which lists its own issue, has the action that opens the check."

	<gtExample>
	<return: #GtLSessionStoreCheck>
	| aStore aCheck aView |
	aStore := self codexStore.
	self assert: ((self rowsShownBy: (aStore gtIssuesFor: GtPhlowView empty)) collect: [ :anIssue | anIssue description ]) equals: (aStore issues collect: [ :anIssue | anIssue description ]) asArray.
	self assert: ((aStore gtIssuesFor: GtPhlowView empty) actions anySatisfy: [ :each | each label asString = 'Check every session' ]).
	aCheck := aStore checkSessions.
	self assert: aCheck sessionCount equals: aStore allSessions size.
	self
		assert: aCheck printString
		equals: 'Session problems of ' , aStore printString , ': ' , aStore allSessions size printString , ' sessions checked, 1 problem'.
	aView := aCheck gtProblemsFor: GtPhlowView empty.
	self assert: aView title asString equals: 'Session problems'.
	self
		assert: ((self rowsShownBy: aView) collect: [ :anIssue | anIssue description ])
		equals: #('Compressed rollout: identity read from filename; metadata not decoded').
	^ aCheck
]

{ #category : #examples }
GtLSessionStoreExamples >> checkingEverySessionSaysWhenNoneHasAProblem [
	"When no session of a store has a problem, the check says so, with how many sessions it checked, in its print string and in its Session problems view, rather than show an empty list."

	<gtExample>
	<return: #GtLSessionStoreCheck>
	| aStore aCheck aView |
	aStore := self claudeStore.
	aCheck := aStore checkSessions.
	self assert: aCheck problems isEmpty.
	self assert: aCheck sessionCount equals: 2.
	self assert: aCheck printString equals: 'Session problems of ' , aStore printString , ': 2 sessions checked, no problem'.
	aView := aCheck gtProblemsFor: GtPhlowView empty.
	self assert: aView title asString equals: 'Session problems'.
	self assert: aView textBuilder value asString equals: 'All 2 sessions were checked, and none has a problem.'.
	self assert: (GtPhlowViewTester new testView: aView) isOk.
	^ aCheck
]

{ #category : #examples }
GtLSessionStoreExamples >> claudeProjectQuery [
 <gtExample>
 <return: #GtLStoredSessionQuery>
 | query |
 query := self claudeStore forDirectory: self projectDirectory.
 self assert: query sessions size equals: 1.
 self assert: query sessions first sessionId equals: self firstId.
 self assert: query unresolvedSessions isEmpty.
 ^ query
]

{ #category : #examples }
GtLSessionStoreExamples >> claudeStore [
	<gtExample>
	<return: #GtLClaudeCodeSessionStore>
	| store session |
	store := (GtLClaudeCodeSessionStore on: self claudeRoot) read.
	self assert: store sessions size equals: 2.
	self assert: store issues isEmpty.
	session := store sessions detect: [ :each | each sessionId = self firstId ].
	self assert: session directory equals: self projectDirectory.
	self assert: session title equals: 'Readme check'.
	self assert: (session sources first metadata includesKey: 'message') not.
	self assert: session class equals: GtLClaudeCodeStoredSession.
	self assert: store allSessions equals: store sessions.
	^ store
]

{ #category : #examples }
GtLSessionStoreExamples >> codexHeaderStopsBeforeConversation [
	<gtExample>
	<return: #GtLCodexSessionStore>
	| root file store |
	root := FileSystem memory root / 'codex'.
	file := root / 'sessions' / ('rollout-example-' , self firstId , '.jsonl').
	file parent ensureCreateDirectory.
	file
		binaryWriteStreamDo: [ :stream | 
			stream
				nextPutAll: (STONJSON
						toString: {'type' -> 'session_meta'.
								'payload'
									-> {'id' -> self firstId.
											'cwd' -> (self projectDirectory / 'Révision 🦊') fullName.
											'timestamp' -> '2026-11-01T10:00:00Z'} asDictionary} asDictionary)
						utf8Encoded;
				nextPut: 10;
				nextPutAll: #[255 254 123 98 114 111 107 101 110] ].
	store := (GtLCodexSessionStore on: root) read.
	self assert: store issues isEmpty.
	self
		assert: (store sessionWithId: self firstId) directory
		equals: self projectDirectory / 'Révision 🦊'.
	^ store
]

{ #category : #examples }
GtLSessionStoreExamples >> codexProjectQuery [
 <gtExample>
 <return: #GtLStoredSessionQuery>
 | query |
 query := self codexStore forDirectory: self projectDirectory.
 self assert: query sessions size equals: 1.
 self assert: query sessions first sessionId equals: self firstId.
 self assert: query unresolvedSessions size equals: 2.
 ^ query
]

{ #category : #examples }
GtLSessionStoreExamples >> codexStore [
	<gtExample>
	<return: #GtLCodexSessionStore>
	| store session |
	store := (GtLCodexSessionStore on: self codexRoot) read.
	self assert: store sessions size equals: 4.
	session := store sessions detect: [ :each | each sessionId = self firstId ].
	self assert: session title equals: 'Current title'.
	self assert: session directory equals: self projectDirectory.
	self assert: session sources size equals: 3.
	self assert: session createdAt notNil.
	self assert: session updatedAt notNil.
	self assert: store issues size equals: 1.
	self assert: store sessionIssues size equals: 1.
	self assert: session class equals: GtLCodexStoredSession.
	^ store
]

{ #category : #examples }
GtLSessionStoreExamples >> conditionalSessionLookup [
	<gtExample>
	<return: #Array>
	| stores |
	stores := {self claudeStore.
			self codexStore}.
	stores
		do: [ :store | 
			| count present absent result |
			count := store sessions size.
			present := 0.
			absent := 0.
			result := store
					sessionWithId: self firstId
					ifPresent: [ :session | 
						present := present + 1.
						self assert: session == (store sessionWithId: self firstId).
						nil ]
					ifAbsent: [ absent := absent + 1.
						#missing ].
			self assert: result isNil.
			self assert: present equals: 1.
			self assert: absent equals: 0.
			result := store
					sessionWithId: 'missing'
					ifPresent: [ :session | present := present + 1 ]
					ifAbsent: [ absent := absent + 1.
						#missing ].
			self assert: result equals: #missing.
			self assert: present equals: 1.
			self assert: absent equals: 1.
			self assert: store sessions size equals: count ].
	^ stores
]

{ #category : #examples }
GtLSessionStoreExamples >> filenameIdentityConflictIsReported [
 <gtExample>
 <return: #GtLClaudeCodeSessionStore>
 | root file store |
 root := self claudeRoot.
 file := root / 'projects' / 'conflict' / 'wrong-id.jsonl'.
 self writeRecords: { {
  'sessionId' -> self secondId. 'cwd' -> self projectDirectory fullName } asDictionary } to: file.
 store := (GtLClaudeCodeSessionStore on: root) read.
 self assert: (store sessions detect: [ :session | session sessionId = 'wrong-id' ]) directory isNil.
 self assert: (store sessionIssues anySatisfy: [ :issue |
  issue description includesSubstring: 'Session ID disagrees' ]).
 ^ store
]

{ #category : #examples }
GtLSessionStoreExamples >> malformedRecordIsReported [
 <gtExample>
 <return: #GtLCodexSessionStore>
 | root file store |
 root := self codexRoot.
 file := root / 'sessions' / 'rollout-partial.jsonl'.
 file writeStreamDo: [ :stream |
  stream nextPutAll: '{broken JSON'; lf.
  stream nextPutAll: (STONJSON toString: {
   'type' -> 'session_meta'. 'payload' -> {
    'id' -> 'recovered'. 'cwd' -> self projectDirectory fullName.
    'timestamp' -> '2026-10-30T15:00:00Z' } asDictionary } asDictionary); lf ].
 store := (GtLCodexSessionStore on: root) read.
 self assert: (store sessions anySatisfy: [ :each | each sessionId = 'recovered' ]).
 self assert: (store issues anySatisfy: [ :issue | issue file = file and: [ issue lineNumber = 1 ] ]).
 ^ store
]

{ #category : #examples }
GtLSessionStoreExamples >> missingStorage [
 <gtExample>
 <return: #GtLCodexSessionStore>
 | root codex claude |
 root := FileSystem memory root / 'absent'.
 codex := (GtLCodexSessionStore on: root) read.
 claude := (GtLClaudeCodeSessionStore on: root) read.
 self assert: codex sessions isEmpty.
 self assert: claude sessions isEmpty.
 self assert: codex issues size equals: 1.
 self assert: claude issues size equals: 1.
 ^ codex
]

{ #category : #examples }
GtLSessionStoreExamples >> readProblemsCheckEverySessionOnDemand [
	"The Read problems view of a store lists its own issues, or says that it has none, and reads no session file. Its Check every session action opens, in the next pane, the check of the store's sessions, made when the action runs: here it finds a record of another session in a Claude Code transcript, and keeps nothing of the files it read."

	<gtExample>
	<return: #GtLSessionStoreCheck>
	| aStore aView anAction anElement theSpawned |
	aStore := (GtLClaudeCodeSessionStore on: self filenameIdentityConflictIsReported rootDirectory) read.
	aView := aStore gtIssuesFor: GtPhlowView empty.
	self assert: (GtPhlowViewTester new testView: aView) isOk.
	self assert: aStore issues isEmpty.
	self assert: (aView textBuilder value asString includesSubstring: 'checked on demand, with Check every session').
	self assert: (aStore allSessions noneSatisfy: [ :aSession | aSession hasRawBytes or: [ aSession hasParsedRecords ] ]).
	anAction := aView actions detect: [ :each | each label asString = 'Check every session' ].
	anElement := BlElement new.
	anElement when: GtPhlowObjectToSpawn do: [ :anEvent | theSpawned := anEvent tool object ].
	anAction actionBlock cull: anElement.
	self assert: (theSpawned isKindOf: GtLSessionStoreCheck).
	self assert: theSpawned store == aStore.
	self assert: ((theSpawned problems collect: [ :anIssue | anIssue description ]) includes: 'Session ID disagrees with transcript filename').
	self assert: (theSpawned problems collect: [ :anIssue | anIssue description ]) equals: (aStore sessionIssues collect: [ :anIssue | anIssue description ]) asArray.
	self assert: (aStore allSessions noneSatisfy: [ :aSession | aSession hasRawBytes or: [ aSession hasParsedRecords ] ]).
	^ theSpawned
]

{ #category : #examples }
GtLSessionStoreExamples >> reloadCompletesPartialTranscript [
 <gtExample>
 <return: #GtLStoredSessionQuery>
 | root file store query |
 root := FileSystem memory root / 'claude'.
 file := root / 'projects' / 'encoded' / (self firstId, '.jsonl').
 file parent ensureCreateDirectory.
 file writeStreamDo: [ :stream | stream nextPutAll: '{"sessionId":' ].
 store := (GtLClaudeCodeSessionStore on: root) read.
 query := store forDirectory: self projectDirectory.
 self assert: query sessions isEmpty.
 self assert: query unresolvedSessions size equals: 1.
 self assert: store issues isEmpty.
 self assert: store sessionIssues notEmpty.
 self writeRecords: { {
  'sessionId' -> self firstId. 'cwd' -> self projectDirectory fullName.
  'timestamp' -> '2026-10-30T13:00:00Z' } asDictionary } to: file.
 store read.
 self assert: query sessions size equals: 1.
 self assert: query unresolvedSessions isEmpty.
 self assert: store sessionIssues isEmpty.
 ^ query
]

{ #category : #examples }
GtLSessionStoreExamples >> searchTextNamesTitleFolderIdTimeAndAgent [
	"The text a search for sessions matches holds a session's title, project folder, id, last update to the minute and agent, all of them read when the session was listed: making it reads no conversation."

	<gtExample>
	<return: #GtLCodexStoredSession>
	| aSession aText |
	aSession := self codexStore sessionWithId: self firstId.
	aText := aSession searchText.
	{'Current title'.
		self projectDirectory fullName.
		self firstId.
		aSession timeText.
		'Codex'} do: [ :each | self assert: (aText includesSubstring: each) ].
	self assert: aSession hasRawBytes not.
	self assert: aSession hasParsedRecords not.
	^ aSession
]

{ #category : #examples }
GtLSessionStoreExamples >> searchTextShowsTheTimeAsAViewerShowsIt [
	"A session's time is its last update, else its creation, in local time to the minute (timeText): the time its viewer shows, which a search for sessions matches. Codex writes its times in UTC."

	<gtExample>
	<return: #GtLCodexStoredSession>
	| aSession |
	aSession := self codexStore sessionWithId: self firstId.
	self assert: aSession updatedAt offset equals: Duration zero.
	self assert: aSession timeText equals: aSession updatedAt asLocal printToMinute.
	self assert: (aSession searchText includesSubstring: aSession timeText).
	^ aSession
]

{ #category : #examples }
GtLSessionStoreExamples >> sessionsListsShowTheSessionsListActions [
	"A row's context menu, in every list of sessions, has the actions of its session whose target is GtLStoredSessionsListTarget, and only those: a consumer adds its item there with a <gtAction> method of the session. The fixture session's item shows on the rows of the sessions with a title, and on no other row."

	<gtExample>
	<return: #GtLStoredSessionQuery>
	| aStore aQuery aLabel |
	aStore := (GtLExampleListedCodexStore on: self codexRoot) read.
	aQuery := aStore forDirectory: self projectDirectory.
	aLabel := GtLExampleListedCodexSession showTitleLabel.
	{ (aStore gtSessionsFor: GtPhlowView empty) -> aStore sessions.
		(aQuery gtUnresolvedFor: GtPhlowView empty) -> aQuery unresolvedSessions }
		do: [ :aListAndSessions | 
			| aList theShown |
			aList := aListAndSessions key.
			self
				assert: (aList contextMenuActions collect: [ :each | each target asPhlowTarget ]) asArray
				equals: { GtLStoredSessionsListTarget default }.
			theShown := aListAndSessions value
					collect: [ :aSession | 
						| theLabels |
						theLabels := self menuLabelsOf: aList for: aSession.
						self
							assert: theLabels
							equals: ((GtLStoredSessionsListTarget default phlowActionsForObject: aSession)
									collect: [ :each | each label asString ]).
						self assert: (theLabels includes: aLabel) equals: aSession title isEmptyOrNil not.
						theLabels includes: aLabel ].
			self assert: theShown asSet equals: #(true false) asSet ].
	^ aQuery
]
