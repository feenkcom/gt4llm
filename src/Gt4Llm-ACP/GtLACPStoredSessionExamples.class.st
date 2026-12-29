"
I test how ACP uses the sessions that agents stored on disk ({{gtClass:GtLStoredSession}}).

They cover:
- the clients: a stored session's client gets the store's root and restores the stored title ({{gtMethod:GtLACPStoredSessionExamples>>#storesGiveTheirClients}})
- Continue: it goes through the registry of live ACP sessions ({{gtClass:GtLACPSessionRegistry}}), opens the chat of the one live session, and resumes the session when the adapter can, else loads it ({{gtMethod:GtLACPStoredSessionExamples>>#continueOpensTheOneLiveSession}})
- where Continue is offered: among a session's actions, and in the context menu of a row of the sessions list, only for a session that names its project folder ({{gtMethod:GtLACPStoredSessionExamples>>#continueFromTheSessionsListOpensTheChat}})
- Load and its scripts: a script that knows only a session's id finds it in the store that has it and loads it ({{gtMethod:GtLACPStoredSessionExamples>>#storesFindASessionByIdInTheStoreThatHasIt}})
- refusals: an invalid session cannot continue or load, a sub-agent's session belongs to its parent's conversation, and a failed Continue stops its connection ({{gtMethod:GtLACPStoredSessionExamples>>#invalidStoredSessionsCannotContinue}})
- safety: no example reads the user's own sessions ({{gtMethod:GtLACPStoredSessionExamples>>#noExampleReadsTheUsersStore}})
- the deprecated store and session names of {{gtPackage:Gt4Llm-ACP}}, their own tests while those classes exist ({{gtMethod:GtLACPStoredSessionExamples>>#oldNamesMakeTheirOldClasses}}, {{gtMethod:GtLACPStoredSessionExamples>>#oldStoreNamesGiveTheUsersStoreByNew}})

I run on the fixture stores of my superclass {{gtClass:GtLStoredSessionFixtures}}, and my clients talk to a recorded adapter transport: no adapter process or agent starts.

{{gtExample:GtLACPStoredSessionExamples>>#aStoreShowsOneListOfItsSessions|codeExpanded=false|previewExpanded=true|previewShow=#gtLiveFor:|previewHeight=200}}
"
Class {
	#name : #GtLACPStoredSessionExamples,
	#superclass : #GtLStoredSessionFixtures,
	#category : #'Gt4Llm-ACP-Examples'
}

{ #category : #examples }
GtLACPStoredSessionExamples >> aClientReadsOnlyItsOwnRoot [
	"A loaded session's title comes from the client's stored session, else from a lookup of the id in the root that the client's environment names, as the agent image's ACP Continue sets it, else from a lookup in the user's own store (here an empty one in memory). No method of the client reads a whole store; only usersStore names the user's own."
	<gtExample>
	| root client stored selectors |
	client := GtLACPClaudeCodeClientForExamples withAnEmptyUsersStore.
	client configuration environment: Dictionary new.
	self assert: (client storedTitleOfSessionId: self firstId) isNil.
	client configuration environment: {'CLAUDE_CONFIG_DIR' -> ''} asDictionary.
	self assert: (client storedTitleOfSessionId: self firstId) isNil.
	stored := self claudeStore sessionWithId: self firstId.
	client storedSession: stored.
	self
		assert: (client storedTitleOfSessionId: self firstId)
		equals: 'Readme check'.
	client storedSession: nil.
	root := (FileLocator temp / ('gt-acp-claude-' , UUID new asString36))
			asFileReference.
	[ self
		writeRecords: {{'type' -> 'custom-title'.
					'sessionId' -> self firstId.
					'customTitle' -> 'Own root title'} asDictionary}
		to: root / 'projects' / 'a-folder' / (self firstId , '.jsonl').
	client configuration
		environment: {'CLAUDE_CONFIG_DIR' -> root fullName} asDictionary.
	self
		assert: (client storedTitleOfSessionId: self firstId)
		equals: 'Own root title'.
	self assert: (client storedTitleOfSessionId: self secondId) isNil.
	self assert: (client storedTitleOfSessionId: '../' , self firstId) isNil ]
		ensure: [ root ensureDeleteAll ].
	selectors := ((GtLACPClaudeCodeClient methods
			reject: [ :each | each selector = #usersStore ])
			flatCollect: [ :each | each messages ]) asSet.
	self
		assert: (selectors
				includesAny: #(#forUser #defaultDirectory #read #readSince: #readSinceCutoff:))
				not.
	^ client
]

{ #category : #examples }
GtLACPStoredSessionExamples >> aStoreShowsOneListOfItsSessions [
	"A store has one list of its sessions, the layer's. Gt4Llm-ACP's Continue is in the context menu of its rows, as it is among the actions of a session, and only for a session it can continue: one that names its project folder."

	<gtExample>
	<return: #GtPhlowColumnedListView>
	| aStore theTitles aList anUnresolved |
	aStore := self claudeStore.
	theTitles := ((aStore class allMethods select: [ :each | each hasPragmaNamed: #gtView ])
			collect: [ :each | (aStore perform: each selector with: GtPhlowView empty) title ])
			select: [ :each | each notNil and: [ each asString includesSubstring: 'essions' ] ].
	self assert: theTitles asArray equals: #('Sessions').
	aList := aStore gtSessionsFor: GtPhlowView empty.
	aStore sessions
		do: [ :aSession | self assert: (self menuLabelsOf: aList for: aSession) equals: #('Continue') ].
	anUnresolved := (self codexStore forDirectory: self projectDirectory) unresolvedSessions first.
	self assert: anUnresolved directory isNil.
	self assert: (self menuLabelsOf: aList for: anUnresolved) isEmpty.
	self assertViewsFor: { aStore. aStore forDirectory: self projectDirectory. aStore sessions first }.
	^ aList
]

{ #category : #examples }
GtLACPStoredSessionExamples >> anExampleNeverGetsTheUsersStore [
	"The user's own store is refused to every example and test, at the one place its folder is computed (GtLSessionStore>>#defaultDirectory): an example that reaches it fails instead of reading the user's sessions. The static check (noExampleReadsTheUsersStore) finds most such examples before they run."

	<gtExample>
	| theRefusals |
	theRefusals := {GtLClaudeCodeSessionStore.
			GtLCodexSessionStore}
			collect: [ :aStoreClass | 
				[ aStoreClass forUser.
				nil ] on: Error do: [ :anError | anError return: anError messageText ] ].
	self
		assert: (theRefusals
				allSatisfy: [ :each | each notNil and: [ each includesSubstring: 'give the store a root with on:' ] ]).
	^ theRefusals
]

{ #category : #examples }
GtLACPStoredSessionExamples >> codexSessionWithAChildThreadContinuesByResume [
	"A Codex thread whose store also holds a child thread (a spawned agent naming it as its parent) is built from its rollout and continued by resume: its child is a session of its own, not a sub-agent file to leave out of the replay."

	<gtExample>
	| aRoot aDay aFolder aParentId aChildId aStore aStored aSession theMethods |
	aRoot := FileSystem memory root / 'codex'.
	aDay := (aRoot / 'sessions' / '2026' / '12' / '01') ensureCreateDirectory.
	aFolder := FileLocator temp asFileReference asAbsolute fullName.
	aParentId := '11111111-1111-4111-8111-111111111111'.
	aChildId := '22222222-2222-4222-8222-222222222222'.
	aDay / ('rollout-2026-12-01T10-00-00-' , aParentId , '.jsonl')
		writeStreamDo: [ :aStream | 
			{ '{"timestamp":"2026-12-01T10:00:00Z","type":"session_meta","payload":{"id":"' , aParentId , '","cwd":' , (STONJSON toString: aFolder) , ',"timestamp":"2026-12-01T10:00:00Z","source":"cli"}}'.
			'{"timestamp":"2026-12-01T10:00:01Z","type":"response_item","payload":{"type":"message","role":"user","content":[{"type":"input_text","text":"Review the change."}]}}'.
			'{"timestamp":"2026-12-01T10:00:02Z","type":"response_item","payload":{"type":"message","role":"assistant","content":[{"type":"output_text","text":"Reviewed."}]}}' }
				do: [ :each | aStream nextPutAll: each; lf ] ].
	aDay / ('rollout-2026-12-01T10-01-00-' , aChildId , '.jsonl')
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: '{"timestamp":"2026-12-01T10:01:00Z","type":"session_meta","payload":{"id":"' , aChildId , '","cwd":' , (STONJSON toString: aFolder) , ',"timestamp":"2026-12-01T10:01:00Z","source":{"subagent":{"thread_spawn":{"parent_thread_id":"' , aParentId , '"}}}}}';
				lf ].
	aStore := (GtLCodexSessionStore on: aRoot) read.
	aStored := aStore sessionWithId: aParentId.
	self assert: (aStored subagentSessions collect: [ :each | each sessionId ]) asArray equals: { aChildId }.
	self assert: aStored subagentIdsWithFiles isEmpty.
	self assert: (aStored newAcpSession turns collect: [ :each | each messages size ]) asArray equals: #(2).
	aSession := aStored
			continueAcpSessionConfiguringClient: [ :aClient | 
				aClient
					transportFactory: [ :aConfiguration :aDirectory | 
						GtLACPSystemPromptExamples new
							transportWithSessionCapabilities: { 'resume' -> Dictionary new } asDictionary ] ].
	[ self assert: aSession isReady.
	self assert: aSession remoteSessionId equals: aParentId.
	theMethods := aSession connection transport sentMessages collect: [ :each | each at: 'method' ifAbsent: [ nil ] ].
	self assert: (theMethods includes: 'session/resume').
	self assert: (theMethods includes: 'session/load') not.
	self assert: aSession turns size equals: 1 ] ensure: [ aSession client stop ].
	^ aSession
]

{ #category : #examples }
GtLACPStoredSessionExamples >> continueActionOpensTheChatOfTheOneLiveSession [
	"Continue when the adapter cannot resume: clicking the stored session's Continue opens, from a process of its own, the chat of the session its registry keeps for it, with no rendering errors; a second Continue answers the same session."

	<gtExample>
	| stored pager scripter tool deadline aFirst |
	stored := self loadableStoredSession.
	pager := GtPager createWrappedOn: (GtInspector forObject: stored).
	scripter := BlScripter new
			extent: 1600 @ 1000;
			model: stored;
			element: pager;
			yourself.
	[ scripter pulseUntilReady.
	scripter click
		// #'acp-continue-stored-session';
		play.
	deadline := Time millisecondClockValue + 5000.
	[ pager pages size < 2 and: [ Time millisecondClockValue < deadline ] ]
		whileTrue: [ (Delay forMilliseconds: 10) wait.
			scripter pulseUntilReady ].
	self assert: pager pages size equals: 2.
	tool := (pager query // GtLACPSessionToolElement) anyOne.
	self assert: tool chat remoteSessionId equals: stored sessionId.
	self assert: tool chat isReady.
	self assert: tool chat client == stored newClient.
	self
		assert: (tool query // GtLACPChatElement) anyOne viewModel session == tool chat.
	self assert: (stored acpRegistry sessions includes: tool chat).
	aFirst := tool chat.
	self assert: (stored acpSessionIn: stored acpRegistry) == aFirst.
	self assert: stored acpRegistry sessions size equals: 1.
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter ]
		ensure: [ stored newClient stop ].
	^ scripter
]

{ #category : #examples }
GtLACPStoredSessionExamples >> continueActionResumesTheSessionBuiltFromTheFile [
	"Continue when the adapter resumes, as both real adapters do: the chat that opens is the session built from the file (its turns, built once), made the client's own (in its sessions, with its system prompt, which session/resume sends); nothing is loaded by replay."

	<gtExample>
	| stored pager scripter tool deadline aChat aPrompt theParameters |
	stored := self resumableStoredSession.
	aPrompt := GtLACPSystemPrompt append: 'Run the tests.'.
	stored newClient configuration systemPrompt: aPrompt.
	pager := GtPager createWrappedOn: (GtInspector forObject: stored).
	scripter := BlScripter new
			extent: 1600 @ 1000;
			model: stored;
			element: pager;
			yourself.
	[ scripter pulseUntilReady.
	scripter click
		// #'acp-continue-stored-session';
		play.
	deadline := Time millisecondClockValue + 5000.
	[ pager pages size < 2 and: [ Time millisecondClockValue < deadline ] ]
		whileTrue: [ (Delay forMilliseconds: 10) wait.
			scripter pulseUntilReady ].
	self assert: pager pages size equals: 2.
	tool := (pager query // GtLACPSessionToolElement) anyOne.
	aChat := tool chat.
	self assert: aChat isReady.
	self assert: aChat remoteSessionId equals: stored sessionId.
	self assert: stored builtSessionCount equals: 1.
	self assert: aChat turns notEmpty.
	self assert: (stored newClient sessions includes: aChat).
	self assert: aChat systemPrompt asDictionary equals: aPrompt asDictionary.
	theParameters := GtLACPSystemPromptExamples new
			parametersFor: 'session/resume'
			in: aChat connection transport.
	self assert: (theParameters at: 'systemPrompt') equals: aPrompt asDictionary.
	self
		assert: (aChat connection transport sentMessages
				noneSatisfy: [ :each | (each at: 'method' ifAbsent: [ '' ]) = 'session/load' ]).
	self assert: stored acpRegistry sessions asArray equals: {aChat}.
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter ]
		ensure: [ stored newClient stop ].
	^ scripter
]

{ #category : #examples }
GtLACPStoredSessionExamples >> continueByReplayBuildsNoSessionFirst [
	"An agent that cannot resume loads the session by replay: Continue then builds no ACP session from the file first (it would be thrown away)."
	<gtExample>
	| stored aSession |
	stored := self loadableStoredSession.
	[ aSession := stored continueAcpSession.
	self assert: aSession isReady.
	self assert: stored builtSessionCount equals: 0 ]
		ensure: [ stored newClient stop ].
	^ aSession
]

{ #category : #examples }
GtLACPStoredSessionExamples >> continueByReplayStartsTheAdapterOnce [
	"When the adapter cannot resume, Continue loads on the connection that read the capabilities: the adapter starts once."

	<gtExample>
	| stored aCount aSession |
	stored := self loadableStoredSession.
	aCount := 0.
	stored newClient
		transportFactory: [ :configuration :directory | 
			aCount := aCount + 1.
			GtLACPExamples new transport ].
	[ aSession := stored continueAcpSession.
	self assert: aSession isReady.
	self assert: aCount equals: 1.
	self assert: (stored newClient sessions includes: aSession) ]
		ensure: [ stored newClient stop ].
	^ aSession
]

{ #category : #examples }
GtLACPStoredSessionExamples >> continueByResumeIsTheClientsSession [
	"Continue is configured (the block gets the client before the adapter starts: a timeout, a system prompt), and a resumed session is the client's own, as one it makes: in its sessions, with its system prompt (sent in session/resume), in the folder made absolute; the adapter starts once, the connection that read the capabilities resumes."

	<gtExample>
	| stored aPrompt aSession theParameters aFactory aCount |
	stored := self resumableStoredSession.
	aFactory := stored newClient transportFactory.
	aCount := 0.
	stored newClient
		transportFactory: [ :aConfiguration :aDirectory | 
			aCount := aCount + 1.
			aFactory value: aConfiguration value: aDirectory ].
	aPrompt := GtLACPSystemPrompt append: 'Run the tests.'.
	[ aSession := stored
			acpSessionIn: stored acpRegistry
			configureClient: [ :aClient | 
				aClient configuration
					requestTimeout: 180;
					systemPrompt: aPrompt ].
	self assert: aSession isReady.
	self assert: stored builtSessionCount equals: 1.
	self assert: aCount equals: 1.
	self assert: aSession connection requestTimeout equals: 180.
	self assert: (stored newClient sessions includes: aSession).
	self assert: aSession systemPrompt asDictionary equals: aPrompt asDictionary.
	self assert: aSession directory isAbsolute.
	theParameters := GtLACPSystemPromptExamples new
			parametersFor: 'session/resume'
			in: aSession connection transport.
	self assert: (theParameters at: 'systemPrompt') equals: aPrompt asDictionary.
	self assert: (theParameters at: 'sessionId') equals: stored sessionId ]
		ensure: [ stored newClient stop ].
	^ aSession
]

{ #category : #examples }
GtLACPStoredSessionExamples >> continueFromTheSessionsListOpensTheChat [
	"Continue from the context menu of a row of the list of sessions opens the chat of that session in the next page, as the Continue button of a session does: the menu closes on the click, and the chat opens later from a process of its own, from the row."

	<gtExample>
	<return: #BlScripter>
	| stored list pager scripter deadline tool |
	stored := self loadableStoredSession.
	list := GtLStoredSession sessionsView: GtPhlowView empty items: [ {stored} ].
	pager := GtPager createWrappedOn: (list asElementDo: [ :anElement | anElement ]).
	scripter := BlScripter new
			extent: 1600 @ 1000;
			model: stored;
			element: pager;
			yourself.
	[ scripter pulseUntilReady.
	scripter menuStep
		label: 'Open the context menu of the session';
		openContextMenu;
		onPhlowCellWithString: stored sessionId;
		play.
	scripter menuStep
		clickMenuItemWithLabel: 'Continue';
		onMenuContainer;
		play.
	deadline := Time millisecondClockValue + 5000.
	[ pager pages size < 2 and: [ Time millisecondClockValue < deadline ] ]
		whileTrue: [ (Delay forMilliseconds: 10) wait.
			scripter pulseUntilReady ].
	self assert: pager pages size equals: 2.
	tool := (pager query // GtLACPSessionToolElement) anyOne.
	self assert: tool chat remoteSessionId equals: stored sessionId.
	self assert: tool chat isReady.
	self assert: (stored acpRegistry sessions includes: tool chat).
	self assert: stored continueFailures isEmpty.
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter ]
		ensure: [ stored newClient stop ].
	^ scripter
]

{ #category : #examples }
GtLACPStoredSessionExamples >> continueOpensTheOneLiveSession [
	"The stored session's Continue action opens the chat of the one live session the registry keeps for it."
	<gtExample>
	| stored aRegistry aSession aSecond |
	stored := self loadableStoredSession.
	aRegistry := GtLACPSessionRegistry new.
	[ aSession := stored acpSessionIn: aRegistry.
	self assert: aSession isReady.
	self assert: aSession remoteSessionId equals: stored sessionId.
	self assert: (aRegistry sessions includes: aSession).
	aSecond := stored acpSessionIn: aRegistry.
	self assert: aSecond == aSession.
	self assert: aRegistry sessions size equals: 1 ]
		ensure: [ stored newClient stop ].
	^ aSession
]

{ #category : #examples }
GtLACPStoredSessionExamples >> continueScriptOfASessionFoundFromItsFileReadsTheFile [
	"A session opened from its file (GtLClaudeCodeStoredSession on:) has a store whose root is only found from the file, which Continue does not name to the client: its Continue script reads the session from the file too, so the script continues the session as Continue does. A store given its root looks the id up in that root."

	<gtExample>
	| aRoot aFile aStored aScript |
	aRoot := FileSystem memory root / 'work'.
	aFile := aRoot / 'projects' / 'app' / (self firstId , '.jsonl').
	self
		writeRecords: { { 'type' -> 'user'. 'sessionId' -> self firstId. 'cwd' -> '/tmp' } asDictionary }
		to: aFile.
	aStored := GtLClaudeCodeStoredSession on: aFile.
	self assert: aStored store isRootFoundFromFile.
	aScript := aStored continueScript.
	self
		assert: aScript lines first
		equals: 'stored := GtLClaudeCodeStoredSession on: ' , aFile fullName printString , ' asFileReference.'.
	self assert: (aScript includesSubstring: 'storedSessionWithId:') not.
	self
		assert: ((GtLClaudeCodeSessionStore on: aRoot) read sessionWithId: self firstId) continueScript lines first
		equals: 'stored := (GtLClaudeCodeSessionStore on: ' , aRoot fullName printString , ' asFileReference) storedSessionWithId: ' , self firstId printString , ' ifAbsent: [ nil ].'.
	^ aScript
]

{ #category : #examples }
GtLACPStoredSessionExamples >> failedContinueStopsTheConnection [
	"When Continue fails after the adapter started, the adapter's connection is stopped and the client keeps no session: when building the session fails (resume), and when the agent's session/load fails after the client made its session (load)."

	<gtExample>
	| stored aClient anError aLoadable aTransport aRespond aLoadClient |
	stored := self resumableStoredSession.
	aClient := stored newClient.
	[ anError := [ stored
			continueAcpSessionBuiltBy: [ self error: 'Building failed' ]
			with: aClient.
		nil ] on: Error do: [ :each | each ].
	self assert: anError messageText equals: 'Building failed'.
	self assert: aClient connections notEmpty.
	self assert: (aClient connections allSatisfy: [ :each | each isStopped ]).
	self assert: aClient sessions isEmpty ] ensure: [ aClient stop ].
	aLoadable := self loadableStoredSession.
	aTransport := GtLACPExamples new transport.
	aRespond := aTransport responder.
	aTransport
		responder: [ :aMessage :aTarget | 
			(aMessage at: 'method' ifAbsent: [ '' ]) = 'session/load'
				ifTrue: [ aTarget
						receive: {'jsonrpc' -> '2.0'.
								'id' -> (aMessage at: 'id').
								'error'
									-> {'code' -> -32603.
											'message' -> 'Fixture load failed'} asDictionary} asDictionary ]
				ifFalse: [ aRespond value: aMessage value: aTarget ] ].
	aLoadClient := aLoadable newClient.
	aLoadClient transportFactory: [ :aConfiguration :aDirectory | aTransport ].
	[ anError := [ aLoadable
			continueAcpSessionBuiltBy: [ self error: 'Not built on load' ]
			with: aLoadClient.
		nil ] on: Error do: [ :each | each ].
	self assert: anError notNil.
	self assert: (anError messageText includesSubstring: 'Not built') not.
	self assert: (aLoadClient connections allSatisfy: [ :each | each isStopped ]).
	self assert: aLoadClient sessions isEmpty ] ensure: [ aLoadClient stop ].
	^ aClient
]

{ #category : #examples }
GtLACPStoredSessionExamples >> invalidStoredSessionsCannotContinue [
	"A stored session without its folder, or with a folder that is gone, is not continued: the error says so before any adapter starts, as Load refuses them (invalidStoredSessionsCannotLoad)."

	<gtExample>
	| stores |
	stores := {self claudeStore.
			self codexStore}.
	stores
		do: [ :store | 
			| stored noAdapter |
			stored := store sessionWithId: self firstId.
			noAdapter := [ :aClient | 
				aClient
					transportFactory: [ :configuration :directory | self error: 'no adapter may start' ] ].
			self directory: nil forStoredSession: stored.
			self
				assert: ([ stored continueAcpSessionConfiguringClient: noAdapter.
					false ]
						on: Error
						do: [ :error | error messageText includesSubstring: 'directory is unknown' ]).
			self directory: FileSystem memory root / 'missing' forStoredSession: stored.
			self
				assert: ([ stored continueAcpSessionConfiguringClient: noAdapter.
					false ]
						on: Error
						do: [ :error | error messageText includesSubstring: 'directory no longer exists' ]) ].
	^ stores
]

{ #category : #examples }
GtLACPStoredSessionExamples >> invalidStoredSessionsCannotLoad [
	"a stored session without its folder, or with a folder that is gone, is not loaded; the error says so."
	<gtExample>
	| stores |
	stores := {self claudeStore.
			self codexStore}.
	stores
		do: [ :store | 
			| stored |
			stored := store sessionWithId: self firstId.
			self directory: nil forStoredSession: stored.
			self
				assert: ([ stored load.
					false ]
						on: Error
						do: [ :error | error messageText includesSubstring: 'directory is unknown' ]).
			self directory: FileSystem memory root / 'missing' forStoredSession: stored.
			self
				assert: ([ stored load.
					false ]
						on: Error
						do: [ :error | error messageText includesSubstring: 'directory no longer exists' ]) ].
	^ stores
]

{ #category : #examples }
GtLACPStoredSessionExamples >> loadScriptGivesItsClientTheStoredTitle [
	"The Load script hands its client the stored session, as newClient does, so that the loaded session gets the stored title also from the user's default store, whose root the script does not name. The script is run up to the load, which would start the agent, and the load is made with a fixture transport; a fixture store whose default folder is a temporary folder stands for the user's store."

	<gtExample>
	| root store stored script client session |
	root := (FileLocator temp / ('gt-acp-claude-' , UUID new asString36))
			asFileReference.
	[ self
		writeRecords: {{'type' -> 'user'.
					'sessionId' -> self firstId.
					'cwd' -> root fullName} asDictionary.
				{'type' -> 'custom-title'.
					'sessionId' -> self firstId.
					'customTitle' -> 'Default store title'} asDictionary}
		to: root / 'projects' / 'a-folder' / (self firstId , '.jsonl').
	store := (GtLClaudeCodeSessionStoreForExamples on: root)
			homeDirectory: root;
			yourself.
	stored := store read sessionWithId: self firstId.
	self assert: store clientEnvironment isEmpty.
	script := stored loadSessionScript.
	self assert: (script includesSubstring: 'CLAUDE_CONFIG_DIR') not.
	client := Smalltalk compiler
			bindings: (Dictionary new
					at: #client put: nil;
					yourself);
			evaluate: (script copyFrom: 1 to: (script indexOfSubCollection: 'session := client') - 1)
					, 'client'.
	self
		assert: (client configuration environment includesKey: 'CLAUDE_CONFIG_DIR') not.
	self assert: client storedSession file equals: stored file.
	client
		transportFactory: [ :configuration :directory | GtLACPExamples new transport ].
	session := client loadSession: self firstId in: root.
	self assert: session conversationTitle equals: 'Default store title' ]
		ensure: [ client ifNotNil: [ client stop ].
			root ensureDeleteAll ].
	^ script
]

{ #category : #examples }
GtLACPStoredSessionExamples >> loadWithoutAStoredSessionTakesTheTitleFromTheUsersStore [
	"A Claude Code client made without a stored session and without a root, as a caller that knows neither makes it, gives a loaded session the title the user's own store has for it, found by its id without reading the whole store; a fixture store in memory stands for the user's store."

	<gtExample>
	| aRoot aStore aClient aSession |
	aRoot := FileSystem memory root / 'claude'.
	self
		writeRecords: { { 'type' -> 'user'. 'sessionId' -> self firstId. 'cwd' -> '/tmp' } asDictionary.
				{ 'type' -> 'custom-title'. 'sessionId' -> self firstId. 'customTitle' -> 'Title of the user''s store' } asDictionary }
		to: aRoot / 'projects' / 'a-folder' / (self firstId , '.jsonl').
	aStore := (GtLClaudeCodeSessionStoreForExamples on: aRoot) homeDirectory: aRoot; yourself.
	aClient := GtLACPClaudeCodeClientForExamples new usersStore: aStore; yourself.
	self assert: aClient storedSession isNil.
	self assert: (aClient configuration environment includesKey: 'CLAUDE_CONFIG_DIR') not.
	self assert: (aClient storedTitleOfSessionId: self firstId) equals: 'Title of the user''s store'.
	self assert: (aClient storedTitleOfSessionId: self secondId) isNil.
	aClient transportFactory: [ :aConfiguration :aDirectory | GtLACPExamples new transport ].
	[ aSession := aClient loadSession: self firstId in: FileLocator temp asFileReference asAbsolute.
	self assert: aSession conversationTitle equals: 'Title of the user''s store' ] ensure: [ aClient stop ].
	^ aSession
]

{ #category : #support }
GtLACPStoredSessionExamples >> loadableStoredSession [
	"A Claude Code stored session of the fixture store whose client talks to a recorded adapter (no process) that cannot resume: its folder exists, and it was opened with a registry of its own (as an overview hands it its registry)."
	| store stored client |
	store := self claudeStore.
	stored := GtLACPFixtureStoredSession new
		store: store;
		sessionId: self firstId;
		file: (store sessionWithId: self firstId) file;
		directory: FileLocator temp asFileReference asAbsolute;
		yourself.
	client := stored newClientWithoutFixture.
	client transportFactory: [ :configuration :directory | GtLACPExamples new transport ].
	stored client: client.
	stored acpRegistry: GtLACPSessionRegistry new.
	^ stored
]

{ #category : #examples }
GtLACPStoredSessionExamples >> loadedClaudeSessionRestoresStoredTitle [
	"A Claude Code session loaded through the client its stored session made has the stored title; the client looks up nothing itself."
	<gtExample>
	| stored session |
	stored := self loadableStoredSession.
	[ session := stored newClient loadSession: stored sessionId in: stored directory.
	self assert: session isReady.
	self assert: session conversationTitle equals: stored title ]
		ensure: [ stored newClient stop ].
	^ session
]

{ #category : #assertions }
GtLACPStoredSessionExamples >> method: aMethod sends: selectors toOneOf: classNames [
	"Whether aMethod sends one of selectors to a class named by one of classNames, written as the receiver."

	^ self
		method: aMethod
		sends: selectors
		toOneOf: classNames
		withArgumentSuchThat: [ :anArgument | true ]
]

{ #category : #assertions }
GtLACPStoredSessionExamples >> method: aMethod sends: selectors toOneOf: classNames withArgumentSuchThat: aBlock [
	"Whether aMethod sends one of selectors to a class named by one of classNames, written as the receiver, with an argument for which aBlock answers true (a unary message has none, so aBlock is not asked)."

	^ aMethod ast allChildren
		anySatisfy: [ :aNode | 
			aNode isMessage
				and: [ (selectors includes: aNode selector)
						and: [ aNode receiver isVariable
								and: [ (classNames includes: aNode receiver name asSymbol)
										and: [ aNode arguments isEmpty or: [ aNode arguments anySatisfy: aBlock ] ] ] ] ] ]
]

{ #category : #examples }
GtLACPStoredSessionExamples >> noExampleReadsTheUsersStore [
	"No example can read the user's own sessions. The user's store is what forUser gives (and new of a store class that defines its own new to answer the user's store, as the deprecated store names of Gt4Llm-ACP do), or one on the user's folder, so no method of the classes with examples, or of the classes they name, sends forUser, or such a new, to a store class that reads as the stores do (a fixture store that reads its own way is left out), nor on: with a folder found from the user's home or from a store's default folder. Only the layer's forUser sends defaultDirectory, and only the stores' defaults send defaultDirectoryInHome. A Claude Code client made without a stored session and without a root takes a loaded session's title from the user's store: GtLACPClaudeCodeClient>>#usersStore is the one method that may make it, and only storedTitleOfSessionId: sends it; examples give a client a stored session or a root, or a user's store of their own (GtLACPClaudeCodeClientForExamples). The registry's store factory, which sends forUser, is reached by examples only through GtLACPStoredSessionSearchRegistryForExamples, which gives its own stores. A static check cannot see a store class or a folder reached through a variable, a helper named only by a helper, nor an example that opens the world's Spotter on the image's registry."

	<gtExample>
	| packages packageClasses exampleClasses scannedClasses methods storeClasses storeNames namesWithTheirOwnNew storeMethods creations userFolderSelectors userFolders searchSelectors searchExamples unguarded |
	packages := PackageOrganizer default packages
			select: [ :each | each name beginsWith: 'Gt4Llm' ].
	packageClasses := (packages flatCollect: [ :each | each definedClasses ]) asSet.
	exampleClasses := packageClasses
			select: [ :aClass | aClass methods anySatisfy: [ :aMethod | aMethod hasPragmaNamed: #gtExample ] ].
	scannedClasses := exampleClasses asSet.
	exampleClasses
		do: [ :aClass | 
			aClass methods , aClass class methods
				do: [ :aMethod | 
					scannedClasses
						addAll: (aMethod referencedClasses
								select: [ :each | packageClasses includes: each instanceSide ]
								thenCollect: [ :each | each instanceSide ]) ] ].
	scannedClasses := (scannedClasses
			flatCollect: [ :aClass | aClass withAllSuperclasses select: [ :each | packageClasses includes: each ] ])
			asSet.
	methods := scannedClasses
			flatCollect: [ :aClass | aClass methods , aClass class methods ].
	storeClasses := (GtLSessionStore withAllSubclasses
			select: [ :aClass | (aClass lookupSelector: #read) methodClass == GtLSessionStore ])
			asSet.
	storeNames := (storeClasses collect: [ :aClass | aClass name ]) asSet.
	namesWithTheirOwnNew := (storeClasses
			select: [ :aClass | (aClass class lookupSelector: #new) methodClass instanceSide includesBehavior: GtLSessionStore ]
			thenCollect: [ :aClass | aClass name ]) asSet.
	storeMethods := methods
			select: [ :aMethod | aMethod referencedClasses anySatisfy: [ :each | storeClasses includes: each ] ].
	creations := storeMethods
			select: [ :aMethod | 
				(self
					method: aMethod
					sends: #(#forUser)
					toOneOf: storeNames)
					or: [ self
							method: aMethod
							sends: #(#new)
							toOneOf: namesWithTheirOwnNew ] ].
	creations := creations
			reject: [ :aMethod | 
				(aMethod methodClass == GtLACPClaudeCodeClient
					and: [ aMethod selector = #usersStore ])
					or: [ aMethod methodClass == self class
							and: [ #(#anExampleNeverGetsTheUsersStore #oldStoreNamesGiveTheUsersStoreByNew) includes: aMethod selector ] ] ].
	self
		assert: ((SystemNavigation default allSendersOf: #usersStore)
				select: [ :each | (packages includes: each package) and: [ each methodClass ~= self class ] ]
				thenCollect: [ :each | each printString ]) asArray
		equals: {(GtLACPClaudeCodeClient >> #storedTitleOfSessionId:) printString}.
	self
		assert: creations isEmpty
		description: [ 'Stores of the user made in ' , creations asArray printString ].
	userFolderSelectors := #(#home #defaultDirectory #defaultDirectoryInHome #forUser).
	userFolders := storeMethods
			select: [ :aMethod | 
				self
					method: aMethod
					sends: #(#on:)
					toOneOf: storeNames
					withArgumentSuchThat: [ :anArgument | 
						anArgument allChildren
							anySatisfy: [ :aNode | 
								(aNode isMessage and: [ userFolderSelectors includes: aNode selector ])
									or: [ aNode isLiteralNode and: [ aNode value = 'HOME' ] ] ] ] ].
	self
		assert: userFolders isEmpty
		description: [ 'Stores on the user''s folder made in ' , userFolders asArray printString ].
	self
		assert: ((SystemNavigation default allSendersOf: #defaultDirectory)
				select: [ :each | 
					(packages includes: each package)
						and: [ each messages includes: #defaultDirectory ] ]) asSet
		equals: {GtLSessionStore class >> #forUser} asSet.
	self
		assert: ((SystemNavigation default allSendersOf: #defaultDirectoryInHome)
				select: [ :each | 
					(packages includes: each package)
						and: [ each messages includes: #defaultDirectoryInHome ] ]
				thenCollect: [ :each | each methodClass ]) asSet
		equals: {GtLSessionStore} asSet.
	searchSelectors := #(#gtClaudeCodeStoredSessionsFor: #gtCodexStoredSessionsFor: #storedSessionSearchFor:storeClass:title: #newStoredSessionStoreOfClass: #typeSearch:in: #spotterElementOnStart:).
	searchExamples := methods
			select: [ :aMethod | 
				(aMethod hasPragmaNamed: #gtExample)
					and: [ aMethod messages includesAny: searchSelectors ] ].
	unguarded := searchExamples
			reject: [ :aMethod | aMethod referencedClasses includes: GtLACPStoredSessionSearchRegistryForExamples ].
	self
		assert: unguarded isEmpty
		description: [ 'Searches on the image''s registry in ' , unguarded asArray printString ].
	self
		assert: ((SystemNavigation default allImplementorsOf: #newStoredSessionStoreOfClass:)
				collect: [ :each | each methodClass ]) asSet
		equals: {GtLACPSessionRegistry.
				GtLACPStoredSessionSearchRegistryForExamples} asSet.
	^ Dictionary new
		at: #methodsParsed put: methods size;
		at: #classesScanned put: scannedClasses size;
		at: #storeClassesGuarded put: storeNames asSortedCollection asArray;
		at: #storeClassesWithTheirOwnNew put: namesWithTheirOwnNew asSortedCollection asArray;
		at: #searchExamples put: searchExamples asArray;
		yourself
]

{ #category : #examples }
GtLACPStoredSessionExamples >> oldNamesMakeTheirOldClasses [
	"A store made by an old GtLACP… name makes the old classes all the way down, as before the move to Gt4Llm-AgentSessions: its sessions, their metadata, title and rollout records, sources, read problems and queries. Released code that checks their classes keeps working; the layer's names make the layer's classes. Sessions are taken by id: the order of a store follows file times, which can be equal."

	<gtExample>
	| aClaude aCodex aSession aTitled aFile aCodexSession |
	aClaude := (GtLACPClaudeCodeSessionStore on: self claudeRoot) read.
	aSession := aClaude sessionWithId: self secondId.
	self assert: aSession class equals: GtLACPClaudeCodeStoredSession.
	self
		assert: (aSession records collect: [ :each | each class ]) asSet asArray
		equals: {GtLACPClaudeCodeTranscriptRecord}.
	self
		assert: (aSession sources collect: [ :each | each class ]) asArray
		equals: {GtLACPStoredSessionSource}.
	self
		assert: (aClaude forDirectory: self projectDirectory) class
		equals: GtLACPStoredSessionQuery.
	aFile := self claudeRoot / 'projects' / 'titled' / (self secondId , '.jsonl').
	aFile ensureCreateFile.
	aFile
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: '{"type":"custom-title","customTitle":"Old name","sessionId":"' , self firstId
						, '"}';
				lf ].
	aTitled := GtLACPClaudeCodeStoredSession on: aFile.
	self
		assert: (aTitled titleRecords collect: [ :each | each class ]) asArray
		equals: {GtLACPClaudeCodeTitleRecord}.
	self
		assert: (aTitled issues collect: [ :each | each class ]) asSet asArray
		equals: {GtLACPStoredSessionReadIssue}.
	aCodex := (GtLACPCodexSessionStore on: self codexRoot) read.
	aCodexSession := aCodex sessionWithId: self firstId.
	self assert: aCodexSession class equals: GtLACPCodexStoredSession.
	self
		assert: (aCodex sessions
				flatCollect: [ :each | each metadataRecords collect: [ :aRecord | aRecord class ] ])
				asSet
		equals: {GtLACPCodexRolloutRecord.
				GtLACPCodexIndexRecord.
				GtLACPCodexCompressedRolloutRecord} asSet.
	self
		assert: (aCodexSession allRecords collect: [ :each | each class ]) asSet asArray
		equals: {GtLACPCodexRolloutEntry}.
	self
		assert: (aCodex issues collect: [ :each | each class ]) asSet asArray
		equals: {GtLACPStoredSessionReadIssue}.
	self
		assert: (((GtLCodexSessionStore on: self codexRoot) read sessionWithId: self firstId)
				allRecords collect: [ :each | each class ]) asSet asArray
		equals: {GtLCodexRolloutLine}.
	^ aClaude
]

{ #category : #examples }
GtLACPStoredSessionExamples >> oldStoreNamesGiveTheUsersStoreByNew [
	"The deprecated GtLACPClaudeCodeSessionStore and GtLACPCodexSessionStore answer new with the user's store, as before the move, for the released scripts and pages that send `GtLACPClaudeCodeSessionStore new read`; the layer's new answers a store without a root. An example never gets the user's store (GtLSessionStore>>#defaultDirectory refuses it before anything is read), so here new of an old name is refused exactly as its forUser is. on: and onFileOf: of an old name give a store of the root they are given or find, never the user's: the layer's factories do not send new, so an old name overrides new alone."

	<gtExample>
	<return: #Dictionary>
	| theRefusals aClaudeRoot aCodexRoot anElsewhereFile |
	self assert: GtLClaudeCodeSessionStore new rootDirectory isNil.
	self assert: GtLCodexSessionStore new rootDirectory isNil.
	theRefusals := Dictionary new
			at: #claudeCodeNew put: (self refusalOf: [ GtLACPClaudeCodeSessionStore new ]);
			at: #claudeCodeForUser put: (self refusalOf: [ GtLACPClaudeCodeSessionStore forUser ]);
			at: #codexNew put: (self refusalOf: [ GtLACPCodexSessionStore new ]);
			at: #codexForUser put: (self refusalOf: [ GtLACPCodexSessionStore forUser ]);
			yourself.
	self assert: ((theRefusals at: #claudeCodeNew) includesSubstring: 'the user''s own Claude Code sessions').
	self assert: (theRefusals at: #claudeCodeNew) equals: (theRefusals at: #claudeCodeForUser).
	self assert: ((theRefusals at: #codexNew) includesSubstring: 'the user''s own Codex sessions').
	self assert: (theRefusals at: #codexNew) equals: (theRefusals at: #codexForUser).
	aClaudeRoot := self claudeRoot.
	self assert: (GtLACPClaudeCodeSessionStore on: aClaudeRoot) rootDirectory equals: aClaudeRoot.
	aCodexRoot := self codexRoot.
	self assert: (GtLACPCodexSessionStore on: aCodexRoot) rootDirectory equals: aCodexRoot.
	anElsewhereFile := FileSystem memory root / 'elsewhere.jsonl'.
	anElsewhereFile ensureCreateFile.
	self assert: (GtLACPClaudeCodeStoredSession on: anElsewhereFile) store rootDirectory isNil.
	self assert: (GtLACPClaudeCodeStoredSession on: anElsewhereFile) store class equals: GtLACPClaudeCodeSessionStore.
	self assert: GtLACPClaudeCodeSessionStore class selectors asSet equals: #(#new #isDeprecated) asSet.
	self assert: GtLACPCodexSessionStore class selectors asSet equals: #(#new #isDeprecated) asSet.
	^ theRefusals
]

{ #category : #private }
GtLACPStoredSessionExamples >> refusalOf: aBlock [
	"The message of the error aBlock signals, or nil when it signals none."

	^ [ aBlock value.
	nil ] on: Error do: [ :anError | anError return: anError messageText ]
]

{ #category : #examples }
GtLACPStoredSessionExamples >> registryLoadsACodexSessionWhoseAdapterCannotResumeWithANote [
	"A caller opens a stored Codex session through the registry (sessionForStoredSession:, here with its client configured to a fixture adapter without session/resume): the session is loaded by a replay and registered, and its note says why it was not resumed. Opened again, the registry answers the same live session."

	<gtExample>
	| aRegistry aStored aSession |
	aRegistry := GtLACPSessionRegistry new.
	aStored := self codexStore sessionWithId: self firstId.
	self
		directory: FileLocator temp asFileReference asAbsolute
		forStoredSession: aStored.
	aSession := aRegistry
			sessionForStoredSession: aStored
			configureClient: [ :aClient | 
				aClient
					transportFactory: [ :aConfiguration :aDirectory | GtLACPExamples new transport ] ].
	[ self assert: aSession isReady.
	self assert: (aRegistry sessions includes: aSession).
	self
		assert: (aSession connection transport sentMessages
				anySatisfy: [ :each | (each at: 'method' ifAbsent: [ '' ]) = 'session/load' ]).
	self
		assert: (aSession connection transport sentMessages
				noneSatisfy: [ :each | (each at: 'method' ifAbsent: [ '' ]) = 'session/resume' ]).
	self assert: (aSession note includesSubstring: 'cannot resume this session').
	self
		assert: (aRegistry
				sessionForStoredSession: aStored
				configureClient: [ :aClient | self error: 'a live session is not continued again' ])
				== aSession ] ensure: [ aSession client stop ].
	^ aSession
]

{ #category : #support }
GtLACPStoredSessionExamples >> resumableStoredSession [
	"loadableStoredSession, but its adapter resumes and takes a system prompt (what both real adapters take is the resume branch: codex-acp 2.14.1 advertises sessionCapabilities.resume), and its file holds one turn."
	| stored aFile |
	stored := self loadableStoredSession.
	aFile := FileSystem memory root / (stored sessionId , '.jsonl').
	aFile writeStreamDo: [ :aStream |
		{ '{"type":"user","uuid":"r-u1","parentUuid":null,"sessionId":"' , stored sessionId , '","message":{"role":"user","content":"Resume me."}}'.
		'{"type":"assistant","uuid":"r-a1","parentUuid":"r-u1","sessionId":"' , stored sessionId , '","message":{"id":"m-r1","type":"message","role":"assistant","content":[{"type":"text","text":"Resumed."}]}}' }
			do: [ :each | aStream nextPutAll: each; lf ] ].
	stored file: aFile.
	stored newClient transportFactory: [ :configuration :directory |
		GtLACPSystemPromptExamples new transportWithSessionCapabilities: { 'systemPrompt' -> Dictionary new. 'resume' -> Dictionary new } asDictionary ].
	^ stored
]

{ #category : #examples }
GtLACPStoredSessionExamples >> rootFoundFromAFileIsNotNamedToTheClient [
	"A session file's store, found from where the file is, reads from the folder above projects/<folder>/, but does not name that folder to the client: any folder with a projects folder qualifies, and Claude Code run on a folder without its login would not work. The client then uses the agent's own folder, as it did before stores named their root. A root given with on: is named."

	<gtExample>
	| root file stored |
	root := FileSystem memory root / 'work'.
	file := root / 'projects' / 'app' / (self firstId , '.jsonl').
	file ensureCreateFile.
	stored := GtLClaudeCodeStoredSession on: file.
	self assert: stored store rootDirectory equals: root.
	self assert: stored store clientEnvironment isEmpty.
	self
		assert: (stored newClient configuration environment includesKey: 'CLAUDE_CONFIG_DIR')
				not.
	self
		assert: ((String
				streamContents: [ :aStream | stored printClientConfigurationScriptOn: aStream ])
				includesSubstring: 'CLAUDE_CONFIG_DIR') not.
	self
		assert: ((GtLClaudeCodeSessionStore on: root) clientEnvironment
				at: 'CLAUDE_CONFIG_DIR')
		equals: root fullName.
	^ stored
]

{ #category : #examples }
GtLACPStoredSessionExamples >> storeRootReachesTheClient [
	"A stored session's client gets the store's root in its environment, so that the agent loads the session from that store, and a Claude Code client knows its stored session. The agents' own default folders are not named: the agent finds them itself, and naming Claude Code's would move where it keeps its settings and login. A fixture store whose default folder is a memory folder stands for the user's store."

	<gtExample>
	| claude stored client codex codexClient home |
	claude := self claudeStore.
	stored := claude sessionWithId: self firstId.
	client := stored newClient.
	self
		assert: (client configuration environment at: 'CLAUDE_CONFIG_DIR')
		equals: claude rootDirectory fullName.
	self assert: client storedSession == stored.
	self
		assert: (stored loadSessionScript
				includesSubstring: 'client configuration environment at: ''CLAUDE_CONFIG_DIR'' put: '
						, claude rootDirectory fullName printString).
	codex := self codexStore.
	codexClient := (codex sessionWithId: self firstId) newClient.
	self
		assert: (codexClient configuration environment at: 'CODEX_HOME')
		equals: codex rootDirectory fullName.
	self
		assert: (codex newClient configuration environment at: 'CODEX_HOME')
		equals: codex rootDirectory fullName.
	home := FileSystem memory root / '.claude'.
	self
		assert: ((GtLClaudeCodeSessionStoreForExamples on: home)
				homeDirectory: home;
				clientEnvironment) isEmpty.
	^ client
]

{ #category : #examples }
GtLACPStoredSessionExamples >> storedSessionLoadActionOpensChat [
	"the stored session's Load action (beside Continue) loads it by replay and opens its chat, registered in the session's registry; with no rendering errors."
	<gtExample>
	| stored pager scripter tool deadline |
	stored := self loadableStoredSession.
	pager := GtPager createWrappedOn: (GtInspector forObject: stored).
	scripter := BlScripter new
			extent: 1600 @ 1000;
			model: stored;
			element: pager;
			yourself.
	[ scripter pulseUntilReady.
	scripter click
		// #'acp-load-stored-session';
		play.
	deadline := Time millisecondClockValue + 5000.
	[ pager pages size < 2 and: [ Time millisecondClockValue < deadline ] ]
		whileTrue: [ (Delay forMilliseconds: 10) wait.
			scripter pulseUntilReady ].
	self assert: pager pages size equals: 2.
	tool := (pager query // GtLACPSessionToolElement) anyOne.
	self assert: tool chat remoteSessionId equals: stored sessionId.
	self assert: tool chat isReady.
	self assert: tool chat client == stored newClient.
	self
		assert: (tool query // GtLACPChatElement) anyOne viewModel session == tool chat.
	self assert: (stored acpRegistry sessions includes: tool chat).
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter ]
		ensure: [ stored newClient stop ].
	^ scripter
]

{ #category : #examples }
GtLACPStoredSessionExamples >> storesContinueSessionsInTheRecordedDirectory [
	"Continue as storesLoadSessionsUsingRecordedDirectory loads: a Claude Code session whose adapter cannot resume is loaded in its recorded folder, through the client its stored session makes, configured first (a 180 s timeout); so is a Codex session, whose note says that it was loaded because the adapter cannot resume."

	<gtExample>
	| store session recordedDirectory request aCodex aCodexSession |
	store := self claudeStore.
	recordedDirectory := FileLocator temp asFileReference asAbsolute.
	self
		directory: recordedDirectory
		forStoredSession: (store sessionWithId: self firstId).
	session := (store sessionWithId: self firstId)
			continueAcpSessionConfiguringClient: [ :client | 
				client configuration requestTimeout: 180.
				client
					transportFactory: [ :configuration :directory | 
						self assert: directory equals: recordedDirectory.
						GtLACPExamples new transport ] ].
	[ self assert: session isReady.
	self assert: session remoteSessionId equals: self firstId.
	self assert: session directory equals: recordedDirectory.
	self assert: session client class equals: GtLACPClaudeCodeClient.
	self assert: session connection requestTimeout equals: 180.
	request := session connection transport sentMessages
			detect: [ :message | (message at: 'method' ifAbsent: [ '' ]) = 'session/load' ].
	self assert: ((request at: 'params') at: 'sessionId') equals: self firstId.
	self
		assert: ((request at: 'params') at: 'cwd')
		equals: recordedDirectory fullName ] ensure: [ session client stop ].
	aCodex := self codexStore.
	self
		directory: recordedDirectory
		forStoredSession: (aCodex sessionWithId: self firstId).
	aCodexSession := (aCodex sessionWithId: self firstId)
			continueAcpSessionConfiguringClient: [ :client | 
				client
					transportFactory: [ :configuration :directory | GtLACPExamples new transport ] ].
	[ self assert: aCodexSession isReady.
	self assert: aCodexSession directory equals: recordedDirectory.
	self
		assert: (aCodexSession connection transport sentMessages
				anySatisfy: [ :message | (message at: 'method' ifAbsent: [ '' ]) = 'session/load' ]).
	self assert: (aCodexSession note includesSubstring: 'cannot resume').
	self assert: session note isNil ] ensure: [ aCodexSession client stop ].
	^ session
]

{ #category : #examples }
GtLACPStoredSessionExamples >> storesFindASessionByIdInTheStoreThatHasIt [
	"A script that knows only a session's id looks it up in both stores, the user's Claude Code and Codex stores, with GtLSessionStore>>#sessionWithId:ifPresent:. Each store answers only the sessions it read, so the id is found once, in the store that has it, which loads it in its recorded folder through the client its session makes, configured first (a 180 s timeout). An id that no store has is found in none."

	<gtExample>
	<return: #GtLACPSession>
	| aCodexRoot anId recordedDirectory stores found aStore session |
	anId := '44444444-4444-4444-8444-444444444444'.
	recordedDirectory := FileLocator temp asFileReference asAbsolute.
	aCodexRoot := self codexRoot.
	self
		writeRecords: {{'type' -> 'session_meta'.
					'payload'
						-> {'id' -> anId.
								'cwd' -> recordedDirectory fullName.
								'timestamp' -> '2026-10-31T10:00:00Z'} asDictionary} asDictionary}
		to: aCodexRoot / 'sessions' / '2026' / '10' / '31' / ('rollout-2026-10-31T10-00-00-' , anId , '.jsonl').
	stores := {(GtLClaudeCodeSessionStore on: self claudeRoot) read.
			(GtLCodexSessionStore on: aCodexRoot) read}.
	found := OrderedCollection new.
	stores
		do: [ :each | each sessionWithId: anId ifPresent: [ :aStoredSession | found add: each -> aStoredSession ] ].
	self assert: found size equals: 1.
	self assert: found first key == stores second.
	self
		assert: (stores
				noneSatisfy: [ :each | (each sessionWithId: 'no-such-session' ifPresent: [ :aStoredSession | aStoredSession ]) notNil ]).
	aStore := found first key.
	session := aStore
			loadSession: found first value sessionId
			configureClient: [ :client | 
				client configuration requestTimeout: 180.
				client
					transportFactory: [ :configuration :directory | 
						self assert: directory equals: recordedDirectory.
						GtLACPExamples new transport ] ].
	[ self assert: session isReady.
	self assert: session remoteSessionId equals: anId.
	self assert: session directory equals: recordedDirectory.
	self assert: session client class equals: GtLACPCodexClient.
	self assert: session connection requestTimeout equals: 180 ] ensure: [ session client stop ].
	^ session
]

{ #category : #examples }
GtLACPStoredSessionExamples >> storesGiveTheirClients [
	"The clients of the stores' sessions: Claude Code's knows its stored session (its title comes from it, it reads no store) and its root; Codex's names its root."
	<gtExample>
	<return: #Array>
	| aClaude aCodex aClient |
	aClaude := (GtLClaudeCodeSessionStore on: self claudeRoot) read.
	aCodex := (GtLCodexSessionStore on: self codexRoot) read.
	self assert: aClaude newClient class equals: GtLACPClaudeCodeClient.
	self assert: aCodex newClient class equals: GtLACPCodexClient.
	aClient := (aClaude sessionWithId: self firstId) newClient.
	self assert: aClient storedSession == (aClaude sessionWithId: self firstId).
	self assert: (aClient configuration environment at: 'CLAUDE_CONFIG_DIR') equals: self claudeRoot fullName.
	self assert: ((aCodex sessionWithId: self firstId) newClient configuration environment at: 'CODEX_HOME') equals: self codexRoot fullName.
	^ { aClaude. aCodex }
]

{ #category : #examples }
GtLACPStoredSessionExamples >> storesLoadSessionsUsingRecordedDirectory [
	"both stores load a session by id in its recorded folder, through the client their sessions make, configured first (a 180 s timeout). The clients read no store, so this reads no user store."

	<gtExample>
	| stores loaded |
	stores := {self claudeStore.
			self codexStore}.
	loaded := OrderedCollection new.
	stores
		do: [ :store | 
			| session recordedDirectory request |
			recordedDirectory := FileLocator temp asFileReference asAbsolute.
			self
				directory: recordedDirectory
				forStoredSession: (store sessionWithId: self firstId).
			session := store
					loadSession: self firstId
					configureClient: [ :client | 
						client configuration requestTimeout: 180.
						client
							transportFactory: [ :configuration :directory | 
								self assert: directory equals: recordedDirectory.
								GtLACPExamples new transport ] ].
			[ self assert: session isReady.
			self assert: session remoteSessionId equals: self firstId.
			self assert: session directory equals: recordedDirectory.
			self assert: session client class equals: store newClient class.
			self assert: session connection requestTimeout equals: 180.
			request := session connection transport sentMessages
					detect: [ :message | (message at: 'method' ifAbsent: [ '' ]) = 'session/load' ].
			self assert: ((request at: 'params') at: 'sessionId') equals: self firstId.
			self
				assert: ((request at: 'params') at: 'cwd')
				equals: recordedDirectory fullName.
			loaded add: session ] ensure: [ session client stop ] ].
	^ loaded
]

{ #category : #examples }
GtLACPStoredSessionExamples >> subagentSessionBelongsToItsParentsConversation [
	"A Claude Code sub-agent with a file of its own carries its parent's session id, so it offers no Continue or Load (they would continue the parent's conversation with the sub-agent's part of it): no action, no script, an error that names the parent session. Its Details name its parent; the parent continues as usual."

	<gtExample>
	| aParent aSub anError |
	aParent := GtLSessionFixtures new nestedSubagentStore sessionWithId: 's'.
	aSub := aParent subagentSessions detect: [ :each | each agentId = 'a1' ].
	self assert: aSub sessionId equals: 's'.
	self assert: aSub parentSession == aParent.
	self assert: (aSub gtContinueFor: GtPhlowAction noAction) class equals: GtPhlowNoAction.
	self assert: (aSub gtLoadFor: GtPhlowAction noAction) class equals: GtPhlowNoAction.
	self assert: aSub continueScript isNil.
	self assert: aSub loadSessionScript isNil.
	anError := [ aSub continueAcpSessionConfiguringClient: [ :aClient | ]. nil ]
			on: Error
			do: [ :each | each messageText ].
	self assert: (anError includesSubstring: 'parent session ''s''').
	self assert: aSub printString equals: 'Claude Code sub-agent a1 of session s'.
	self assert: (aParent gtContinueFor: GtPhlowAction noAction) class ~= GtPhlowNoAction.
	self assertViewsFor: { aSub }.
	^ aSub
]
