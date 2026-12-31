"
I exercise the search for stored sessions in the conversations overview: titles and ids of Claude Code and Codex sessions are found without loading them; a session found by the world's search continues into its live ACP session, and found again selects that session's tab; a session that cannot continue opens its plain view; and a continue whose load fails reports it and registers nothing. The stores read the fixture folders of {{gtClass:GtLStoredSessionFixtures}}, and the adapter is an in-memory one ({{gtMethod:GtLACPExamples>>#transport}}): no agent process starts.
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
GtLACPStoredSessionSearchExamples >> failedContinueLeavesRegistryUnchanged [
	"A stored session selected in an overview continues through the overview's registry. With a load that fails, it gives one notification from its own process, opens nothing and registers nothing, in the overview's registry or the image's; the client keeps no session, and the adapter was asked to load once."

	<gtExample>
	| registry overview stored transport respond pager scripter deadline imageCount |
	registry := GtLACPStoredSessionSearchRegistryForExamples new
			stores: Dictionary new;
			yourself.
	overview := GtLConversationOverview
			forChatRegistry: GtLChatRegistry new
			acpRegistry: registry.
	stored := GtLACPStoredSessionExamples new loadableStoredSession.
	stored acpRegistry: nil.
	transport := self transportWithFailingLoad.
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
	deadline := Time millisecondClockValue + 5000.
	[ stored continueFailures isEmpty
		and: [ Time millisecondClockValue < deadline ] ]
		whileTrue: [ (Delay forMilliseconds: 10) wait.
			scripter pulseUntilReady ].
	scripter pulseUntilReady.
	self assert: stored acpRegistry == registry.
	self assert: stored continueFailures size equals: 1.
	self
		assert: (stored continueFailures first beginsWith: 'Could not continue the session: ').
	self assert: pager pages size equals: 1.
	self assert: registry sessions isEmpty.
	self
		assert: ((GtLACPSessionRegistry classPool at: #Current)
				ifNil: [ 0 ]
				ifNotNil: [ :anImageRegistry | anImageRegistry sessions size ])
		equals: imageCount.
	self assert: stored newClient sessions isEmpty.
	self assert: (self loadRequestsOn: transport) size equals: 1 ]
		ensure: [ stored newClient stop ].
	^ registry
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
GtLACPStoredSessionSearchExamples >> storedSessionThatCannotContinueOpensThePlainView [
	"A stored session that cannot be continued, a sub-agent or one whose project folder is unknown, opens its plain view when selected in an overview, with the overview's registry handed to it; nothing is registered."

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
			self
				assert: ((pager query // GtInspector) all
						anySatisfy: [ :each | each objectHolder object == aStoredSession ]).
			self assert: aStoredSession acpRegistry == registry ].
	self assert: registry sessions isEmpty.
	^ scripter
]

{ #category : #fixtures }
GtLACPStoredSessionSearchExamples >> transportWithFailingLoad [
	| transport respond |
	transport := GtLACPExamples new transport.
	respond := transport responder.
	transport
		responder: [ :aMessage :aTransport | 
			(aMessage at: 'method' ifAbsent: [ '' ]) = 'session/load'
				ifTrue: [ aTransport
						receive: {'jsonrpc' -> '2.0'.
								'id' -> (aMessage at: 'id').
								'error'
									-> {'code' -> -32603.
											'message' -> 'Fixture load failed'} asDictionary} asDictionary ]
				ifFalse: [ respond value: aMessage value: aTransport ] ].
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
	"A stored session found by the world's conversation search continues: its live ACP session opens in a tab of its own, loaded once. Found again, it selects that tab: same chat, nothing loaded again."

	<gtExample>
	| stored transport fixtureStore registry scripter world tab pager session nativeTool |
	stored := GtLACPStoredSessionExamples new loadableStoredSession.
	stored acpRegistry: nil.
	transport := GtLACPExamples new transport.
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
	self assert: registry sessions isEmpty.
	self activateStoredSession: stored in: scripter.
	scripter wait
		forCondition: [ (world query // GtLACPSessionToolElement) anyOne notNil ]
			pulseDuring: 5 seconds;
		play.
	self assert: world tabs tabs size equals: 2.
	tab := world tabs tabs second.
	pager := tab model root children first.
	nativeTool := (pager query // GtLACPSessionToolElement) anyOne.
	session := nativeTool chat.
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
		ensure: [ stored newClient stop ].
	^ scripter
]
