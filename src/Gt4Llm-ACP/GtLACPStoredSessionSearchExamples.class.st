"
I exercise the search for stored sessions in the conversations overview: titles and ids of Claude Code and Codex sessions are found without loading them, and the preview of a session found reads no conversation ({{gtMethod:GtLACPStoredSessionSearchExamples>>#storedSessionSearchPreviewReadsNoConversation}}); a session found by the world's search opens a tab at once with the execution that continues it ({{gtMethod:GtLStoredSession>>#acpSessionOrContinueExecution}}), which then shows its live ACP session and is named after it, and found again selects that tab; a session that cannot continue opens on the stored session's viewer, and the sessions shown in its place get the overview's registry ({{gtMethod:GtLACPStoredSessionSearchExamples>>#openedSessionHandsItsRegistryToTheSessionsShownInItsPlace}}); a continue whose load fails shows the error in its pane, and one that is terminated stops its connection; neither registers anything. The stores read the fixture folders of {{gtClass:GtLStoredSessionFixtures}}, and the adapter is an in-memory one ({{gtMethod:GtLACPExamples>>#transport}}), which can hold the load on a semaphore ({{gtMethod:GtLACPStoredSessionSearchExamples>>#transportWithLoadWaitingOn:}}): no agent process starts.
"
Class {
	#name : #GtLACPStoredSessionSearchExamples,
	#superclass : #GtLStoredSessionFixtures,
	#category : #'Gt4Llm-ACP-Examples'
}

{ #category : #fixtures }
GtLACPStoredSessionSearchExamples >> activateStoredSession: aStoredSession in: aScripter [
	aScripter doubleClick
		onSpaceRoot;
		// GtStreamingSpotterCandidateElement;
		@ [ :anElement | anElement candidate item == aStoredSession ];
		play
]

{ #category : #assertions }
GtLACPStoredSessionSearchExamples >> assertCandidates: someCandidates in: aScripter [
	| expected |
	expected := someCandidates asSet.
	aScripter wait
		onSpaceRoot;
		// GtStreamingSpotterElement;
		forElementCondition: [ :aSpotter | (self candidatesIn: aSpotter) = expected ]
			timeout: 5 seconds;
		play.
	aScripter assert
		onSpaceRoot;
		// GtStreamingSpotterElement;
		value: [ :aSpotter | self candidatesIn: aSpotter ] equals: expected;
		play
]

{ #category : #accessing }
GtLACPStoredSessionSearchExamples >> candidatesIn: aSpotter [
	^ ((aSpotter query // GtStreamingSpotterCandidateElement) all
		collect: [ :anElement | 
			| aStoredSession |
			aStoredSession := anElement candidate item.
			aStoredSession agentName -> aStoredSession sessionId ]) asSet
]

{ #category : #examples }
GtLACPStoredSessionSearchExamples >> closingTheContinuingTabTerminatesTheContinue [
	"The tab that continues a stored session found by the world's conversation search holds the promise of its execution: closed while the adapter loads the session, it terminates the execution, and nothing is registered"

	<gtExample>
	| stored gate transport fixtureStore registry scripter world tab execution |
	stored := GtLACPStoredSessionExamples new loadableStoredSession.
	stored acpRegistry: nil.
	gate := Semaphore new.
	transport := self transportWithLoadWaitingOn: gate.
	stored newClient transportFactory: [ :configuration :directory | transport ].
	fixtureStore := (GtLACPStoredSessionSearchStoreForExamples
			on: FileSystem memory root)
			storedSession: stored;
			yourself.
	registry := GtLACPStoredSessionSearchRegistryForExamples new
			stores: {GtLClaudeCodeSessionStore -> (GtLClaudeCodeSessionStore on: self claudeRoot).
					GtLCodexSessionStore -> fixtureStore} asDictionary;
			yourself.
	scripter := GtLWorldConversationOverviewDropdownExamples new
			scripterWithACPRegistry: registry.
	scripter extent: 1400 @ 900.
	scripter pulseUntilReady.
	world := scripter element.
	[ self openWorldStoredSessionSearchIn: scripter.
	self typeSearch: stored sessionId in: scripter.
	self activateStoredSession: stored in: scripter.
	scripter wait
		forCondition: [ world tabs tabs size = 2 and: [ (self loadRequestsOn: transport) size = 1 ] ]
			pulseDuring: 5 seconds;
		play.
	tab := world tabs tabs second.
	execution := self executionIn: tab model root children first.
	self assert: execution state isRunning.
	scripter doStep: [ :aStep | aStep block: [ world tabs removeTab: tab widget ] ].
	scripter wait
		forCondition: [ execution isFinished ] pulseDuring: 5 seconds;
		play.
	self
		assert: execution state class
		equals: GtPhlowPromiseExecutionTerminatedState.
	self assert: world tabs tabs size equals: 1.
	self assert: registry sessions isEmpty.
	self assert: stored newClient sessions isEmpty ]
		ensure: [ gate signal.
			stored newClient stop ].
	^ scripter
]

{ #category : #accessing }
GtLACPStoredSessionSearchExamples >> executionIn: anElement [
	"The execution that anElement shows: in its Execution tool while it runs, in an inspector once it finished"

	^ ((anElement query // GtPhlowMultipleViewsContentElement) all
		collect: [ :each | each toolContentModel phlowTool object ])
		, ((anElement query // GtInspector) all
				collect: [ :each | each objectHolder object ])
		detect: [ :each | each isKindOf: GtPhlowPromiseExecution ]
]

{ #category : #examples }
GtLACPStoredSessionSearchExamples >> failedContinueLeavesRegistryUnchanged [
	"A stored session selected in an overview opens, at once, the execution that continues it through the overview's registry. With a load that fails, the same pane shows the error, followed by the Execution tool; nothing is registered, in the overview's registry or the image's, the client keeps no session, and the adapter was asked to load once."

	<gtExample>
	| registry overview stored gate transport pager scripter execution imageCount |
	registry := GtLACPStoredSessionSearchRegistryForExamples new
			stores: Dictionary new;
			yourself.
	overview := GtLConversationOverview
			forChatRegistry: GtLChatRegistry new
			acpRegistry: registry.
	stored := GtLACPStoredSessionExamples new loadableStoredSession.
	stored acpRegistry: nil.
	gate := Semaphore new.
	transport := self transportWithFailingLoadWaitingOn: gate.
	stored newClient transportFactory: [ :configuration :directory | transport ].
	imageCount := (GtLACPSessionRegistry classPool at: #Current)
			ifNil: [ 0 ]
			ifNotNil: [ :anImageRegistry | anImageRegistry sessions size ].
	pager := GtPager createWrappedOn: (GtInspector forObject: overview).
	scripter := BlScripter new
			extent: 1600 @ 1000;
			element: pager;
			yourself.
	[ scripter pulseUntilReady.
	overview openStoredSession: stored from: (pager query // GtInspector) anyOne.
	scripter pulseUntilReady.
	execution := self executionIn: pager.
	self assert: pager pages size equals: 2.
	gate signal.
	scripter wait
		forCondition: [ execution isFinished ] pulseDuring: 5 seconds;
		play.
	scripter pulseUntilReady.
	self assert: stored acpRegistry == registry.
	self assert: (execution state result isKindOf: Error).
	self
		assert: (execution state result messageText asString
				includesSubstring: 'Fixture load failed').
	self assert: pager pages size equals: 2.
	self assert: (self toolTabLabelsIn: pager) last equals: 'Execution'.
	self assert: (pager query // GtLACPSessionToolElement) all isEmpty.
	self assert: registry sessions isEmpty.
	self
		assert: ((GtLACPSessionRegistry classPool at: #Current)
				ifNil: [ 0 ]
				ifNotNil: [ :anImageRegistry | anImageRegistry sessions size ])
		equals: imageCount.
	self assert: stored newClient sessions isEmpty.
	self assert: (self loadRequestsOn: transport) size equals: 1 ]
		ensure: [ gate signal.
			stored newClient stop ].
	^ execution
]

{ #category : #accessing }
GtLACPStoredSessionSearchExamples >> isStoredSession: aStoredSession shownIn: anElement [
	"Whether anElement shows aStoredSession: in an inspector, or on its viewer (an element of Gt4Llm-AgentSessions-UI that answers it as its storedSession)"

	((anElement query // GtInspector) all
		anySatisfy: [ :each | each objectHolder object == aStoredSession ])
		ifTrue: [ ^ true ].
	anElement
		allChildrenBreadthFirstDo: [ :each | 
			((each respondsTo: #storedSession) and: [ each storedSession == aStoredSession ])
				ifTrue: [ ^ true ] ].
	^ false
]

{ #category : #fixtures }
GtLACPStoredSessionSearchExamples >> loadRequestsOn: aTransport [
	^ aTransport sentMessages
		select: [ :each | (each at: 'method' ifAbsent: [ '' ]) = 'session/load' ]
]

{ #category : #fixtures }
GtLACPStoredSessionSearchExamples >> openWorldStoredSessionSearchIn: aScripter [
	aScripter click
		onSpaceRoot;
		// #'world-conversations-button';
		play.
	aScripter wait
		onPopover;
		// #'conversation-overview-search';
		forElementCondition: [ :aButton | aButton isAttachedToSceneGraph ]
			timeout: 5 seconds;
		play.
	aScripter click
		onPopover;
		// #'conversation-overview-search';
		play
]

{ #category : #examples }
GtLACPStoredSessionSearchExamples >> openedSessionHandsItsRegistryToTheSessionsShownInItsPlace [
	"The overview hands a stored session it opens its registry (one that cannot continue, here without a project folder, so that it opens on its viewer), and a preparation that hands the same registry to each session a viewer shows in its place (as the viewer's navigation does when it switches)."

	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
	| registry overview store stored other |
	registry := GtLACPStoredSessionSearchRegistryForExamples new
			stores: Dictionary new;
			yourself.
	overview := GtLConversationOverview
			forChatRegistry: GtLChatRegistry new
			acpRegistry: registry.
	store := (GtLClaudeCodeSessionStore on: self claudeRoot) read.
	stored := GtLClaudeCodeStoredSession new
			store: store;
			sessionId: self firstId;
			yourself.
	self assert: stored canContinue not.
	other := store sessionWithId: self secondId.
	overview openStoredSession: stored from: BlElement new.
	self assert: stored acpRegistry == registry.
	self assert: other acpRegistry ~~ registry.
	stored sessionPreparation value: other.
	self assert: other acpRegistry == registry.
	^ other
]

{ #category : #examples }
GtLACPStoredSessionSearchExamples >> storedSessionSearchFindsTitlesAndIdsWithoutLoading [
	<gtExample>
	| registry overview scripter |
	registry := GtLACPStoredSessionSearchRegistryForExamples new
			stores: {GtLClaudeCodeSessionStore
						-> (GtLClaudeCodeSessionStore on: self claudeRoot).
					GtLCodexSessionStore -> (GtLCodexSessionStore on: self codexRoot)}
					asDictionary;
			yourself.
	overview := GtLConversationOverview
			forChatRegistry: GtLChatRegistry new
			acpRegistry: registry.
	scripter := GtSpotterByScripterExamples new spotterElementOnStart: overview.
	scripter extent: 1000 @ 650.
	self typeSearch: 'readme check' in: scripter.
	self assertCandidates: {'Claude Code' -> self firstId} in: scripter.
	self typeSearch: 'current title' in: scripter.
	self assertCandidates: {'Codex' -> self firstId} in: scripter.
	self typeSearch: '11111111-1111' in: scripter.
	self
		assertCandidates: {'Claude Code' -> self firstId.
				'Codex' -> self firstId}
		in: scripter.
	self assert: registry sessions isEmpty.
	^ scripter
]

{ #category : #examples }
GtLACPStoredSessionSearchExamples >> storedSessionSearchPreviewReadsNoConversation [
	"Highlighting a stored session that the overview's search found previews its details: no conversation is read, nor any line beyond those listing read."

	<gtExample>
	<return: #BlScripter>
	| store registry overview scripter linesBefore |
	store := GtLCountingClaudeCodeSessionStore on: self claudeRoot.
	registry := GtLACPStoredSessionSearchRegistryForExamples new
			stores: {GtLClaudeCodeSessionStore -> store.
					GtLCodexSessionStore -> (GtLCodexSessionStore on: self codexRoot)}
					asDictionary;
			yourself.
	overview := GtLConversationOverview
			forChatRegistry: GtLChatRegistry new
			acpRegistry: registry.
	scripter := GtSpotterByScripterExamples new spotterElementOnStart: overview.
	scripter extent: 1000 @ 650.
	self typeSearch: 'readme check' in: scripter.
	self assertCandidates: {'Claude Code' -> self firstId} in: scripter.
	linesBefore := store sessions collect: [ :each | each linesRead ].
	scripter wait
		onSpaceRoot;
		forElementCondition: [ :aRoot | 
				(aRoot query // BrLabel) all
					anySatisfy: [ :each | each text asString = 'Session ID' ] ]
			timeout: 5 seconds;
		play.
	self
		assert: (store sessions
				allSatisfy: [ :each | 
					each readCount = 0
						and: [ each hasRawBytes not and: [ each hasParsedRecords not ] ] ]).
	self
		assert: (store sessions collect: [ :each | each linesRead ])
		equals: linesBefore.
	self assert: registry sessions isEmpty.
	^ scripter
]

{ #category : #examples }
GtLACPStoredSessionSearchExamples >> storedSessionThatCannotContinueOpensThePlainView [
	"A stored session that cannot be continued, a sub-agent or one whose project folder is unknown, opens from disk when selected in an overview, on its viewer when it has a conversation file (GtLFileStoredSession>>#gtDefaultInspectorTool), else on its plain view, with the overview's registry handed to it; nothing is registered."

	<gtExample>
	| registry overview subagent withoutFolder pager scripter |
	registry := GtLACPStoredSessionSearchRegistryForExamples new
			stores: Dictionary new;
			yourself.
	overview := GtLConversationOverview
			forChatRegistry: GtLChatRegistry new
			acpRegistry: registry.
	subagent := (GtLSessionFixtures new nestedSubagentStore sessionWithId: 's')
			subagentSessions detect: [ :each | each agentId = 'a1' ].
	withoutFolder := GtLClaudeCodeStoredSession new
			store: self claudeStore;
			sessionId: self firstId;
			yourself.
	pager := GtPager createWrappedOn: (GtInspector forObject: overview).
	scripter := BlScripter new
			extent: 1600 @ 1000;
			element: pager;
			yourself.
	scripter pulseUntilReady.
	{subagent.
		withoutFolder}
		do: [ :aStoredSession | 
			self assert: aStoredSession canContinue not.
			overview
				openStoredSession: aStoredSession
				from: (pager query // GtInspector) anyOne.
			scripter pulseUntilReady.
			self assert: pager pages size equals: 2.
			self assert: (self isStoredSession: aStoredSession shownIn: pager).
			self assert: aStoredSession acpRegistry == registry ].
	self assert: registry sessions isEmpty.
	^ scripter
]

{ #category : #accessing }
GtLACPStoredSessionSearchExamples >> tabLabelOf: aTool [
	^ (GtPhlowTitleLabelBuilder longLabel: [ aTool title ]) build asString
]

{ #category : #examples }
GtLACPStoredSessionSearchExamples >> terminatedContinueLeavesRegistryUnchanged [
	"Terminate, on the pane of the execution that continues a stored session, cancels it while the adapter loads the session: nothing is registered, the client keeps no session and its connection is stopped."

	<gtExample>
	| registry overview stored gate transport pager scripter execution |
	registry := GtLACPStoredSessionSearchRegistryForExamples new
			stores: Dictionary new;
			yourself.
	overview := GtLConversationOverview
			forChatRegistry: GtLChatRegistry new
			acpRegistry: registry.
	stored := GtLACPStoredSessionExamples new loadableStoredSession.
	gate := Semaphore new.
	transport := self transportWithLoadWaitingOn: gate.
	stored newClient transportFactory: [ :configuration :directory | transport ].
	pager := GtPager createWrappedOn: (GtInspector forObject: overview).
	scripter := BlScripter new
			extent: 1600 @ 1000;
			element: pager;
			yourself.
	[ scripter pulseUntilReady.
	overview openStoredSession: stored from: (pager query // GtInspector) anyOne.
	scripter pulseUntilReady.
	execution := self executionIn: pager.
	scripter wait
		forCondition: [ (self loadRequestsOn: transport) size = 1 ]
			pulseDuring: 5 seconds;
		play.
	self assert: execution state isRunning.
	scripter click
		// #terminate;
		play.
	scripter wait
		forCondition: [ execution isFinished ] pulseDuring: 5 seconds;
		play.
	self
		assert: execution state class
		equals: GtPhlowPromiseExecutionTerminatedState.
	self assert: registry sessions isEmpty.
	self assert: stored newClient sessions isEmpty.
	self
		assert: (stored newClient connections allSatisfy: [ :each | each isReady not ]) ]
		ensure: [ gate signal.
			stored newClient stop ].
	^ execution
]

{ #category : #accessing }
GtLACPStoredSessionSearchExamples >> toolTabLabelsIn: anElement [
	^ GtPhlowPromiseExecutionExamples new tabLabelsIn: anElement
]

{ #category : #fixtures }
GtLACPStoredSessionSearchExamples >> transportWithFailingLoadWaitingOn: aSemaphore [
	| transport respond |
	transport := GtLACPExamples new transport.
	respond := transport responder.
	transport
		responder: [ :aMessage :aTransport | 
			(aMessage at: 'method' ifAbsent: [ '' ]) = 'session/load'
				ifTrue: [ aSemaphore wait.
					aTransport
						receive: {'jsonrpc' -> '2.0'.
								'id' -> (aMessage at: 'id').
								'error'
									-> {'code' -> -32603.
											'message' -> 'Fixture load failed'} asDictionary} asDictionary ]
				ifFalse: [ respond value: aMessage value: aTransport ] ].
	^ transport
]

{ #category : #fixtures }
GtLACPStoredSessionSearchExamples >> transportWithLoadWaitingOn: aSemaphore [
	| transport respond |
	transport := GtLACPExamples new transport.
	respond := transport responder.
	transport
		responder: [ :aMessage :aTransport | 
			(aMessage at: 'method' ifAbsent: [ '' ]) = 'session/load'
				ifTrue: [ aSemaphore wait ].
			respond value: aMessage value: aTransport ].
	^ transport
]

{ #category : #fixtures }
GtLACPStoredSessionSearchExamples >> typeSearch: aString in: aScripter [
	aScripter do
		onSpaceRoot;
		// GtStreamingSpotterElement;
		action: [ :anElement | anElement spotter currentStep searchQuery: aString ];
		play
]

{ #category : #examples }
GtLACPStoredSessionSearchExamples >> worldStoredSessionSearchContinuesAndReusesOpenPane [
	"A stored session found by the world's conversation search opens a tab at once: while the adapter loads the session, the tab shows the execution that continues it and is named after it. Once loaded, the same tab shows the tools of the chat only, as if the session were spawned itself, and is named after it. Found again, its live session selects that tab: same chat, nothing loaded again."

	<gtExample>
	| stored gate transport fixtureStore registry scripter world tab pager execution session nativeTool |
	stored := GtLACPStoredSessionExamples new loadableStoredSession.
	stored acpRegistry: nil.
	gate := Semaphore new.
	transport := self transportWithLoadWaitingOn: gate.
	stored newClient transportFactory: [ :configuration :directory | transport ].
	fixtureStore := (GtLACPStoredSessionSearchStoreForExamples
			on: FileSystem memory root)
			storedSession: stored;
			yourself.
	registry := GtLACPStoredSessionSearchRegistryForExamples new
			stores: {GtLClaudeCodeSessionStore -> (GtLClaudeCodeSessionStore on: self claudeRoot).
					GtLCodexSessionStore -> fixtureStore} asDictionary;
			yourself.
	scripter := GtLWorldConversationOverviewDropdownExamples new
			scripterWithACPRegistry: registry.
	scripter extent: 1400 @ 900.
	scripter pulseUntilReady.
	world := scripter element.
	[ self openWorldStoredSessionSearchIn: scripter.
	self typeSearch: stored sessionId in: scripter.
	self assertCandidates: {stored agentName -> stored sessionId} in: scripter.
	self assert: transport sentMessages isEmpty.
	self activateStoredSession: stored in: scripter.
	scripter wait
		forCondition: [ world tabs tabs size = 2 and: [ (self loadRequestsOn: transport) size = 1 ] ]
			pulseDuring: 5 seconds;
		play.
	tab := world tabs tabs second.
	pager := tab model root children first.
	execution := self executionIn: pager.
	scripter wait
		forCondition: [ tab widget label asString = (self tabLabelOf: execution currentTool) ]
			pulseDuring: 5 seconds;
		play.
	self assert: execution state isRunning.
	self assert: (tab widget label asString includesSubstring: 'Continuing').
	self assert: (pager query // GtLACPSessionToolElement) all isEmpty.
	self assert: registry sessions isEmpty.
	gate signal.
	scripter wait
		forCondition: [ (pager query // GtLACPSessionToolElement) all notEmpty ]
			pulseDuring: 5 seconds;
		play.
	scripter pulseUntilReady.
	nativeTool := (pager query // GtLACPSessionToolElement) anyOne.
	session := nativeTool chat.
	self assert: execution state result == session.
	self assert: ((self toolTabLabelsIn: pager) includes: 'Execution') not.
	self assert: world tabs tabs size equals: 2.
	self
		assert: tab widget label asString
		equals: (self tabLabelOf: execution currentTool).
	self assert: tab widget label asString equals: session conversationTitle.
	self assert: registry sessions asArray equals: {session}.
	self assert: session remoteSessionId equals: stored sessionId.
	self assert: stored acpRegistry == registry.
	self assert: (self loadRequestsOn: transport) size equals: 1.
	scripter doStep: [ :aStep | aStep block: [ world tabs tabs first select ] ].
	self openWorldStoredSessionSearchIn: scripter.
	self typeSearch: stored sessionId in: scripter.
	self assertCandidates: {stored agentName -> stored sessionId} in: scripter.
	self activateStoredSession: stored in: scripter.
	scripter wait
		forCondition: [ tab isSelected ] pulseDuring: 5 seconds;
		play.
	self assert: tab isSelected.
	self assert: world tabs tabs size equals: 2.
	self assert: (pager query // GtLACPSessionToolElement) anyOne == nativeTool.
	self assert: nativeTool chat == session.
	self assert: registry sessions asArray equals: {session}.
	self assert: (self loadRequestsOn: transport) size equals: 1 ]
		ensure: [ gate signal.
			stored newClient stop ].
	^ scripter
]
