"
I exercise the search for stored sessions in the conversations overview: titles and ids of Claude Code and Codex sessions are found without loading them, and the preview of a session found reads no conversation ({{gtMethod:GtLACPStoredSessionSearchExamples>>#storedSessionSearchPreviewReadsNoConversation}}); a session found by the world's search opens on the stored session's viewer without starting an adapter ({{gtMethod:GtLACPStoredSessionSearchExamples>>#worldStoredSessionSearchOpensTheSessionViewer}}), and the sessions shown in its place get the overview's registry ({{gtMethod:GtLACPStoredSessionSearchExamples>>#openedSessionHandsItsRegistryToTheSessionsShownInItsPlace}}); a Continue whose load fails reports it and registers nothing. The stores read the fixture folders of {{gtClass:GtLStoredSessionFixtures}}.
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
	"A stored session selected in an overview opens on its viewer, with the overview's registry handed to it. Continue in the viewer's toolbar, with a load that fails, gives one notification from its own process, opens no chat and registers nothing, in the overview's registry or the image's; the client keeps no session, and the adapter was asked to load once."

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
	self assert: stored acpRegistry == registry.
	self assert: pager pages size equals: 2.
	self assert: transport sentMessages isEmpty.
	scripter click
		// #'acp-continue-stored-session';
		play.
	deadline := Time millisecondClockValue + 5000.
	[ stored continueFailures isEmpty
		and: [ Time millisecondClockValue < deadline ] ]
		whileTrue: [ (Delay forMilliseconds: 10) wait.
			scripter pulseUntilReady ].
	scripter pulseUntilReady.
	self assert: stored continueFailures size equals: 1.
	self
		assert: (stored continueFailures first beginsWith: 'Could not continue the session: ').
	self assert: pager pages size equals: 2.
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
GtLACPStoredSessionSearchExamples >> openedSessionHandsItsRegistryToTheSessionsShownInItsPlace [
	"The overview hands a stored session it opens its registry, and a preparation that hands the same registry to each session a viewer shows in its place (as the viewer's navigation does when it switches)."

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
	stored := store sessionWithId: self firstId.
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

{ #category : #fixtures }
GtLACPStoredSessionSearchExamples >> typeSearch: aString in: aScripter [
	aScripter do
		onSpaceRoot;
		// GtStreamingSpotterElement;
		action: [ :anElement | anElement spotter currentStep searchQuery: aString ];
		play
]

{ #category : #examples }
GtLACPStoredSessionSearchExamples >> worldStoredSessionSearchOpensTheSessionViewer [
	"A stored session found by the world's conversation search opens from disk in a tab of its own, on its viewer (whose title, #'stored-session-title', is the session's), with the overview's registry handed to it. No adapter starts and nothing is registered until Continue."

	<gtExample>
	| stored transport fixtureStore registry scripter world isOpenIn |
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
	isOpenIn := [ :anElement | 
		(anElement query // #'stored-session-title') all
			anySatisfy: [ :each | each text asString = stored title ] ].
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
		forCondition: [ world tabs tabs size = 2
					and: [ isOpenIn value: world tabs tabs second model root ] ]
			pulseDuring: 5 seconds;
		play.
	self assert: world tabs tabs size equals: 2.
	self assert: (isOpenIn value: world tabs tabs second model root).
	self assert: stored acpRegistry == registry.
	self assert: transport sentMessages isEmpty.
	self assert: registry sessions isEmpty ] ensure: [ stored newClient stop ].
	^ scripter
]
