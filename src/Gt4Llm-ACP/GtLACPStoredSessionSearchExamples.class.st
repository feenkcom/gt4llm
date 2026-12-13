Class {
	#name : #GtLACPStoredSessionSearchExamples,
	#superclass : #GtLACPStoredSessionFixtures,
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
GtLACPStoredSessionSearchExamples >> failedStoredSessionLoadLeavesRegistryUnchanged [
	<gtExample>
	| registry stored transport respond error |
	registry := GtLACPSessionRegistry new.
	stored := GtLACPExternalSessionStoreExamples new loadableStoredSession.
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
	stored newClient transportFactory: [ :configuration :directory | transport ].
	[ error := [ registry sessionForStoredSession: stored.
		nil ] on: Error do: #yourself.
	self assert: error notNil.
	self assert: registry sessions isEmpty.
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
			stores: {GtLACPClaudeCodeSessionStore
						-> (GtLACPClaudeCodeSessionStore on: self claudeRoot).
					GtLACPCodexSessionStore -> (GtLACPCodexSessionStore on: self codexRoot)}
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

{ #category : #fixtures }
GtLACPStoredSessionSearchExamples >> typeSearch: aString in: aScripter [
	aScripter do
		onSpaceRoot;
		// GtStreamingSpotterElement;
		action: [ :anElement | anElement spotter currentStep searchQuery: aString ];
		play
]

{ #category : #examples }
GtLACPStoredSessionSearchExamples >> worldStoredSessionSearchReusesOpenPane [
	<gtExample>
	| stored transport fixtureStore registry scripter world tab pager session nativeTool |
	stored := GtLACPExternalSessionStoreExamples new loadableStoredSession.
	transport := GtLACPExamples new transport.
	stored newClient transportFactory: [ :configuration :directory | transport ].
	fixtureStore := GtLACPStoredSessionSearchStoreForExamples new
			storedSession: stored.
	registry := GtLACPStoredSessionSearchRegistryForExamples new
			stores: {GtLACPClaudeCodeSessionStore
						-> (GtLACPClaudeCodeSessionStore on: self claudeRoot).
					GtLACPCodexSessionStore -> fixtureStore} asDictionary;
			yourself.
	scripter := GtLWorldConversationOverviewDropdownExamples new
			scripterWithACPRegistry: registry.
	scripter extent: 1400 @ 900.
	scripter pulseUntilReady.
	world := scripter element.
	[ self openWorldStoredSessionSearchIn: scripter.
	self typeSearch: 'current title' in: scripter.
	self assertCandidates: {'Codex' -> stored sessionId} in: scripter.
	self assert: transport sentMessages isEmpty.
	self assert: registry sessions isEmpty.
	self activateStoredSession: stored in: scripter.
	scripter wait
		forCondition: [ (world query // GtLACPSessionToolElement) anyOne notNil ]
			pulseDuring: 5 seconds;
		play.
	scripter assert
		// GtLACPSessionToolElement;
		exists;
		play.
	self assert: world tabs tabs size equals: 2.
	tab := world tabs tabs second.
	pager := tab model root children first.
	nativeTool := (pager query // GtLACPSessionToolElement) anyOne.
	session := nativeTool chat.
	self assert: registry sessions asArray equals: {session}.
	self assert: session remoteSessionId equals: stored sessionId.
	GtLACPConversationOverviewExamples new
		assertConversationPager: pager
		maximized: false.
	self assert: (self loadRequestsOn: transport) size equals: 1.
	scripter doStep: [ :aStep | aStep block: [ world tabs tabs first select ] ].
	self openWorldStoredSessionSearchIn: scripter.
	self typeSearch: 'current title' in: scripter.
	self assertCandidates: {'Codex' -> stored sessionId} in: scripter.
	self activateStoredSession: stored in: scripter.
	scripter wait
		forCondition: [ tab isSelected ] pulseDuring: 5 seconds;
		play.
	scripter assert
		// tab widget id;
		satisfies: [ :aWidget | tab isSelected ];
		play.
	self assert: world tabs tabs size equals: 2.
	self assert: (pager query // GtLACPSessionToolElement) anyOne == nativeTool.
	self assert: nativeTool chat == session.
	self assert: registry sessions asArray equals: {session}.
	self assert: (self loadRequestsOn: transport) size equals: 1 ]
		ensure: [ stored newClient stop ].
	^ scripter
]
