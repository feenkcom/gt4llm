"
I exercise the ACP contribution to the conversation overview with private registries and in-memory sessions.
"
Class {
	#name : #GtLACPConversationOverviewSourceExamples,
	#superclass : #Object,
	#category : #'Gt4Llm-ACP-Examples'
}

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> activitySummaryFollowsRegistry [
	<gtExample>
	| registry source overview changes readySession context session secondSession |
	registry := GtLACPSessionRegistry new.
	source := GtLACPConversationOverviewSource new registry: registry.
	overview := GtLConversationOverview
			forChatRegistry: GtLChatRegistry new
			additionalSources: {source}.
	changes := OrderedCollection new.
	overview announcer
		when: GtLConversationOverviewChanged
		do: [ changes add: overview activitySummary ]
		for: self.
	readySession := GtLACPSessionRegistryExamples new newSessionIn: registry.
	self assert: changes last equals: '1 ready'.
	readySession close.
	self assert: changes last isEmpty.
	context := GtLACPAttentionExamples new nestedContext.
	session := context at: 'session'.
	registry registerSession: session.
	self assert: changes last equals: '1 needs input'.
	secondSession := GtLACPAttentionExamples new nestedContext at: 'session'.
	registry registerSession: secondSession.
	self assert: changes last equals: '2 need input'.
	secondSession close.
	self assert: changes last equals: '1 needs input'.
	(context at: 'request') decline.
	self assert: changes last equals: '1 active'.
	session close.
	self assert: changes last isEmpty.
	^ overview
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> activityTransitions [
	<gtExample>
	| registry source session |
	registry := GtLACPSessionRegistry new.
	source := GtLACPConversationOverviewSource new registry: registry.
	session := GtLACPSessionRegistryExamples new newSessionIn: registry.
	self assert: (source activityFor: session) equals: #ready.
	session prompt: 'Show the running state'.
	self assert: (source activityFor: session) equals: #active.
	session close.
	self assert: session isClosed.
	self assert: source items asArray equals: {session}.
	self assert: (source activityFor: session) equals: #idle.
	session := GtLACPBackgroundWorkExamples new sessionWaitingForBackgroundWork.
	registry registerSession: session.
	self assert: (source activityFor: session) equals: #active.
	session close.
	self assert: (source activityFor: session) equals: #idle.
	^ source
]

{ #category : #support }
GtLACPConversationOverviewSourceExamples >> assertConversationPager: aPager maximized: anExpectedFlag [
	| isTreePager maximizedElementId |
	isTreePager := aPager isKindOf: GtTreePager.
	maximizedElementId := isTreePager
			ifTrue: [ #'tree-pager--maximized-toolbar' ]
			ifFalse: [ GtPagerMaximizedPageElementId ].
	self
		assert: (aPager query // maximizedElementId) anyOne notNil
		equals: anExpectedFlag.
	(isTreePager and: [ anExpectedFlag not ])
		ifTrue: [ self
				assert: (aPager query // GtTreePagerPaneElement // GtTreePagerPaneContentElement) anyOne
						notNil ]
]

{ #category : #asserting }
GtLACPConversationOverviewSourceExamples >> assertIndexSelectionIn: aScripter session: aSession [
	aScripter assert
		// #'acp-conversations-index';
		// #'conversation-overview-list';
		value: [ :aList | (aList selectedItems collect: #conversation) asArray ]
			equals: {aSession};
		play
]

{ #category : #asserting }
GtLACPConversationOverviewSourceExamples >> assertIndexSessionsIn: aScripter ordered: someSessions [
	aScripter assert
		// #'acp-conversations-index';
		// #'conversation-overview-list';
		value: [ :aList | 
				((aList items collect: #conversation)
					select: [ :each | each isKindOf: GtLACPSession ]) asArray ]
			equals: someSessions;
		play
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> badgeOpensNestedRequest [
	<gtExample>
	| context registry source overview element scripter opened session request |
	context := GtLACPAttentionExamples new nestedContext.
	session := context at: 'session'.
	request := context at: 'request'.
	registry := GtLACPSessionRegistry new.
	registry registerSession: session.
	source := GtLACPConversationOverviewSource new registry: registry.
	overview := GtLConversationOverview
			forChatRegistry: GtLChatRegistry new
			additionalSources: {source}.
	opened := OrderedCollection new.
	element := (GtLConversationOverviewElement forOverview: overview)
			when: GtPhlowObjectToSpawn do: [ :anEvent | opened add: anEvent tool ];
			yourself.
	scripter := BlScripter new
			extent: 1600 @ 1000;
			model: overview;
			element: (GtPagerSettings usedPager createWrappedOn: element);
			yourself.
	scripter pulseUntilReady.
	scripter clickStep: [ :step | step id: #'acp-session-state-marker' ].
	scripter pulseUntilReady.
	self assert: opened size equals: 1.
	self assert: opened first session == session.
	GtLACPAttentionScripterExamples new
		assertInteraction: request
		visibleIn: scripter.
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> closingRemovesNestedInputActivity [
	<gtExample>
	| source session |
	source := self sourceWithInputNeeded.
	session := source items first.
	session close.
	self assert: session isClosed.
	self assert: source items asArray equals: {session}.
	self assert: (source activityFor: session) equals: #idle.
	^ source
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> creationDirectoryPicker [
	<gtExample>
	| registry source overview scripter |
	registry := GtLACPSessionRegistry new.
	source := GtLACPConversationOverviewSource new registry: registry.
	overview := GtLConversationOverview
			forChatRegistry: GtLChatRegistry new
			additionalSources: {source}.
	scripter := BlScripter new
			extent: 1000 @ 800;
			model: overview;
			element: (GtLConversationOverviewElement forOverview: overview);
			yourself.
	scripter menuStep
		openDropdownWithId: #'conversation-overview-new';
		assertMenuContainerExist;
		play.
	scripter menuStep
		hoverMenuItemWithId: #'conversation-overview-new-acp-session';
		onPopover;
		play.
	GtLACPSessionRegistryScripterExamples new
		directoryPickerIn: scripter
		clientClass: GtLACPCodexClient.
	self assert: registry sessions isEmpty.
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> creationMenu [
	<gtExample>
	| registry source item |
	registry := GtLACPSessionRegistry new.
	source := GtLACPConversationOverviewSource new registry: registry.
	self assert: source items isEmpty.
	self assert: source canCreate.
	item := source creationMenuItemFor: BlElement new.
	self assert: item labelModel text asString equals: 'ACP session'.
	self
		assert: (item submenu items collect: #id) asArray
		equals: (registry sessionClients collect: #id) asArray.
	^ item
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> homeBadgeRestoresPaneAndRevealsRequest [
	<gtExample>
	| scripter world tab pager composite tool |
	scripter := self homeReusesExistingSessionPane.
	world := scripter element.
	tab := world tabs tabs second.
	pager := tab model root children first.
	composite := (pager query // BrTabGroup) all
			detect: [ :aGroup | 
				aGroup viewModel tabs
					anySatisfy: [ :aTab | aTab tabLabel text asString = 'ACP Session' ] ].
	tool := (pager query // GtLACPSessionToolElement) anyOne.
	scripter
		doStep: [ :step | 
			step
				block: [ composite viewModel tabs second select.
					pager maximized ] ].
	scripter pulseUntilReady.
	self assert: composite viewModel tabs second isSelected.
	self assertConversationPager: pager maximized: true.
	scripter doStep: [ :step | step block: [ world tabs tabs first select ] ].
	self assertConversationPager: pager maximized: true.
	scripter click
		// #'home-conversation-overview';
		// #'acp-session-state-marker';
		play.
	self assert: world tabs tabs size equals: 2.
	self assert: tab isSelected.
	self assert: tab model root children first == pager.
	self assertConversationPager: pager maximized: false.
	self assert: composite viewModel tabs first isSelected.
	self assert: (pager query // GtLACPSessionToolElement) anyOne == tool.
	GtLACPAttentionScripterExamples new
		assertInteraction: (scripter model at: 'request')
		visibleIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> homeCardOffersConnectionSetup [
	<gtExample>
	| scripter |
	scripter := self homeCardWithoutInternalConnections.
	scripter doStep: [ :aStep | aStep block: [ scripter extent: 800 @ 600 ] ].
	scripter menuStep
		openDropdownWithId: #'conversation-overview-new';
		assertMenuContainerExist;
		play.
	scripter assert
		onPopover;
		// #'conversation-overview-new-acp-session';
		exists;
		play.
	scripter menuStep
		hoverMenuItemWithId: #'conversation-overview-new-internal-chat';
		onPopover;
		play.
	scripter assert
		onSpaceRoot;
		// GtLChatRegistryEmptyConnectionsElement;
		// BrButton;
		@ [ :aButton | aButton label asString = 'Setup LLM connections' ];
		exists;
		play.
	scripter assert
		onSpaceRoot;
		// GtLChatRegistryAddNewChatElement;
		notExists;
		play.
	self assert: scripter model entries isEmpty.
	^ scripter
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> homeCardWithoutInternalConnections [
	<gtExample>
	| connections acpRegistry overview card scripter |
	connections := GtLConnectionRegistry new.
	connections clearConnections.
	acpRegistry := GtLACPSessionRegistry new.
	overview := GtLConversationOverview
			forChatRegistry: GtLChatRegistry new
			additionalSources: {GtLACPConversationOverviewSource new
						registry: acpRegistry;
						yourself}.
	overview sources first connectionRegistry: connections.
	card := (GtHomeMultiCardGetStartedSection new
			conversationOverviewCardFor: [ overview ]) asElement.
	scripter := BlScripter new
			extent: 530 @ 450;
			element: card;
			model: overview;
			yourself.
	self assert: connections connectableConnections isEmpty.
	self assert: overview entries isEmpty.
	scripter assert
		// #empty;
		value: [ :aLabel | 
				{aLabel visibility isVisible.
					aLabel text asString} ]
			equals: {true.
					'No conversations yet'};
		play.
	scripter assert
		// #'conversation-overview-new';
		exists;
		play.
	^ scripter
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> homeCreationOpensNormalPaneAfterCardDetaches [
	<gtExample>
	| registry source chatRegistry card world scripter host session pager |
	registry := GtLACPSessionRegistry new.
	source := GtLACPConversationOverviewSource new registry: registry.
	chatRegistry := GtLChatRegistry new.
	card := (GtHomeMultiCardGetStartedSection new
			conversationOverviewCardFor: [ GtLConversationOverview
					forChatRegistry: chatRegistry
					additionalSources: {source} ]) asElement.
	world := GtWorldElement new llmChatRegistry: chatRegistry.
	world home
		removeChildren;
		addChild: card.
	scripter := BlScripter new
			extent: 1100 @ 800;
			element: world;
			yourself.
	scripter pulseUntilReady.
	host := card navigationHost.
	self assert: host worldElement == world.
	scripter doStep: [ :step | step block: [ card removeFromParent ] ].
	self assert: card isAttachedToSceneGraph not.
	self assert: card navigationHost == card.
	scripter
		doStep: [ :step | 
			step
				block: [ session := registry
							newSessionWithClient: GtLACPSessionRegistryExamples new claudeClient
							in: FileLocator temp
							onCreated: [ :aSession | 
								host
									enqueueTask: (BlTaskAction new action: [ host phlow spawnObject: aSession ]) ] ] ].
	scripter pulseUntilReady.
	self assert: session isReady.
	self assert: world tabs tabs size equals: 2.
	pager := world tabs tabs second model root children first.
	self
		assert: (pager query // GtTreePagerPaneElement // GtTreePagerPaneContentElement) anyOne
				notNil.
	self assert: (pager query // #'tree-pager--maximized-toolbar') anyOne isNil.
	self assert: (pager query // GtLACPSessionToolElement) anyOne chat == session.
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> homeReusesExistingSessionPane [
	<gtExample>
	| scripter world card host session tab pager tool |
	scripter := self
			worldWithHomeOverviewOn: GtLACPAttentionExamples new nestedContext.
	world := scripter element.
	card := (world query // #'home-conversation-overview') anyOne.
	host := card navigationHost.
	session := scripter model at: 'session'.
	self openSessionFromHomeIn: scripter.
	self assert: world tabs tabs size equals: 2.
	tab := world tabs tabs second.
	pager := tab model root children first.
	tool := (pager query // GtLACPSessionToolElement) anyOne.
	self assert: tool chat == session.
	self assertConversationPager: pager maximized: false.
	scripter doStep: [ :step | step block: [ pager maximized ] ].
	scripter pulseUntilReady.
	self assertConversationPager: pager maximized: true.
	scripter doStep: [ :step | step block: [ world tabs tabs first select ] ].
	self assertConversationPager: pager maximized: true.
	self assert: world tabs tabs first isSelected.
	self openSessionFromHomeIn: scripter.
	self assert: world tabs tabs size equals: 2.
	self assert: tab isSelected.
	self assert: tab model root children first == pager.
	self assertConversationPager: pager maximized: false.
	self assert: (pager query // GtLACPSessionToolElement) anyOne == tool.
	self assert: card isAttachedToSceneGraph not.
	scripter
		doStep: [ :step | 
			step
				block: [ host
						enqueueTask: (BlTaskAction new action: [ host phlow spawnObject: session ]) ] ].
	scripter pulseUntilReady.
	self assert: world tabs tabs size equals: 2.
	self assert: tab isSelected.
	self assert: (pager query // GtLACPSessionToolElement) anyOne == tool.
	^ scripter
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> lastChangeIncludesNestedActivity [
	<gtExample>
	| context registry source session child old lastChanges |
	context := GtLACPAttentionExamples new nestedContext.
	session := context at: 'session'.
	child := context at: 'grandchild'.
	registry := GtLACPSessionRegistry new.
	registry registerSession: session.
	source := GtLACPConversationOverviewSource new registry: registry.
	old := DateAndTime now - 1 hour.
	child recordChangeAt: old.
	lastChanges := OrderedCollection new.
	registry announcer
		when: GtLACPSessionRegistryChanged
		do: [ lastChanges add: (source lastChangeFor: session) ]
		for: self.
	(context at: 'request') decline.
	self assert: lastChanges first > old.
	self assert: (source lastChangeFor: session) equals: child lastChange.
	^ source
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> lastChangeTracksSessionChanges [
	<gtExample>
	| registry source session old |
	registry := GtLACPSessionRegistry new.
	source := GtLACPConversationOverviewSource new registry: registry.
	session := registry
			newSessionWithClient: GtLACPSessionRegistryExamples new claudeClient
			in: FileLocator temp
			onCreated: [ :aSession | 
				self assert: aSession isNew.
				self assert: (source lastChangeFor: aSession) notNil ].
	old := DateAndTime now - 1 hour.
	session recordChangeAt: old.
	session prompt: 'Start the fixture work'.
	self assert: (source lastChangeFor: session) > old.
	session recordChangeAt: old.
	GtLACPExamples new
		sendUpdate: {'sessionUpdate' -> 'agent_message_chunk'.
				'content'
					-> {'type' -> 'text'.
							'text' -> 'Working'} asDictionary} asDictionary
		to: session.
	self assert: (source lastChangeFor: session) >= session updates last timestamp.
	session recordChangeAt: old.
	session close.
	self assert: (source lastChangeFor: session) > old.
	^ source
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> lastChangeUsesRecordedEvidenceForExistingSession [
	<gtExample>
	| session timestamp turn |
	session := GtLACPSession new.
	session instVarNamed: #lastChange put: nil.
	self assert: session lastChange isNil.
	timestamp := DateAndTime fromString: '2026-01-01T12:00:00Z'.
	session updates add: (GtLACPSessionUpdate new timestamp: timestamp).
	self assert: session lastChange equals: timestamp.
	turn := GtLACPPromptTurn new
			startedAt: timestamp - 1 minute;
			finishedAt: timestamp + 1 minute;
			yourself.
	session turns add: turn.
	self assert: session lastChange equals: turn finishedAt.
	self assert: (session instVarNamed: #lastChange) isNil.
	^ session
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> nativeSessionIndexShowsAndOpensConversations [
	<gtExample>
	| scripter world acpRegistry session chat pager host sidebar titleContainer index list entry |
	scripter := self worldCreationOpensNormalPane.
	world := scripter element.
	acpRegistry := scripter model.
	session := acpRegistry lastSession.
	chat := world llmChatRegistry lastChat.
	chat
		addUserMessage: (GtLModelUserMessage new
				string: 'Indexed internal inquiry';
				yourself).
	pager := world tabs tabs second model root children first.
	self assert: (world query // #'acp-conversations-index-toggle') anyOne isNil.
	host := (world query // #'acp-conversations-index-host') anyOne.
	self assert: host visibility equals: BlVisibility gone.
	self assert: (world query // #'acp-conversations-index') anyOne isNil.
	scripter doStep: [ :step | step block: [ pager maximized ] ].
	scripter pulseUntilReady.
	self assertConversationPager: pager maximized: true.
	sidebar := (world query // #'acp-conversations-index') anyOne.
	self assert: host visibility isVisible.
	self assert: sidebar parent == host.
	titleContainer := (world query // GtLACPSessionToolElement // #titleContainer)
			anyOne.
	self assert: sidebar visibility isVisible.
	self assert: sidebar bounds inSpace right <= titleContainer bounds inSpace left.
	scripter click
		// BrButton;
		@ [ :aButton | 
			(pager isKindOf: GtTreePager)
				ifTrue: [ aButton label asString = 'Minimize pane' ]
				ifFalse: [ aButton parent parent
						ifNotNil: [ :anElement | anElement id = GtPagerMaximizedPageElementId asBlocElementId ]
						ifNil: [ false ] ] ];
		play.
	self assertConversationPager: pager maximized: false.
	self assert: host visibility equals: BlVisibility gone.
	self assert: sidebar parent == host.
	scripter doStep: [ :step | step block: [ pager maximized ] ].
	scripter pulseUntilReady.
	self assert: host visibility isVisible.
	self assert: sidebar parent == host.
	self assert: (world query // #'acp-conversations-index') anyOne == sidebar.
	index := (world query // #'acp-conversations-index'
			// GtLConversationOverviewElement) anyOne.
	self assert: index overview chatRegistry == world llmChatRegistry.
	scripter
		doStep: [ :step | 
			step
				block: [ index overview
						additionalSources: {GtLACPConversationOverviewSource new registry: acpRegistry} ] ].
	scripter assert
		// #'acp-conversations-index';
		// #'conversation-overview-list';
		value: [ :aList | (aList items collect: #conversation) asSet ]
			equals: (world llmChatRegistry chats copyWith: session) asSet;
		play.
	list := (index query // #'conversation-overview-list') anyOne.
	entry := list items detect: [ :anEntry | anEntry conversation == chat ].
	scripter click
		// #'acp-conversations-index';
		// #'conversation-overview-list';
		// BrLabel;
		@ [ :aLabel | aLabel text asString = 'New chat' ];
		play.
	self assertIndexSelectionIn: scripter session: session.
	scripter doubleClick
		// #'acp-conversations-index';
		// #'conversation-overview-list';
		// BrLabel;
		@ [ :aLabel | aLabel text asString = entry title ];
		play.
	scripter assert
		// GtPhlowChatToolElement;
		satisfies: [ :aTool | aTool chat == chat ];
		play.
	(pager isKindOf: GtTreePager)
		ifTrue: [ self assertConversationPager: pager maximized: false.
			self assert: host visibility equals: BlVisibility gone.
			self assert: sidebar parent == host ].
	^ scripter
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> nativeSessionIndexSwitchesSessionInPlace [
	<gtExample>
	| scripter world registry original alternative referenceTime tab pager pane nativeTool host sidebar index spawnEvents composite |
	scripter := self worldCreationOpensNormalPane.
	world := scripter element.
	registry := scripter model.
	original := registry lastSession.
	alternative := GtLACPSessionRegistryExamples new newSessionIn: registry.
	referenceTime := DateAndTime now - 1 hour.
	original
		conversationTitle: 'Initial index session';
		recordChangeAt: referenceTime.
	alternative
		conversationTitle: 'Alternate index session';
		recordChangeAt: referenceTime + 1 minute.
	tab := world tabs tabs second.
	pager := tab model root children first.
	pane := pager pages first.
	nativeTool := (pager query // GtLACPSessionToolElement) anyOne.
	host := (nativeTool query // #'acp-conversations-index-host') anyOne.
	self assert: host visibility equals: BlVisibility gone.
	scripter doStep: [ :step | step block: [ pager maximized ] ].
	scripter pulseUntilReady.
	sidebar := (world query // #'acp-conversations-index') anyOne.
	self assert: host visibility isVisible.
	self assert: sidebar parent == host.
	index := (world query // #'acp-conversations-index'
			// GtLConversationOverviewElement) anyOne.
	scripter
		doStep: [ :step | 
			step
				block: [ index overview
						additionalSources: {GtLACPConversationOverviewSource new registry: registry} ] ].
	self
		assertIndexSessionsIn: scripter
		ordered: {alternative.
				original}.
	self assertIndexSelectionIn: scripter session: original.
	scripter
		doStep: [ :step | step block: [ original conversationTitle: 'Updated initial index session' ] ].
	self
		assertIndexSessionsIn: scripter
		ordered: {original.
				alternative}.
	self assertIndexSelectionIn: scripter session: original.
	scripter do
		action: [ :aList | 
			aList
				selectOne: (aList items findFirst: [ :anEntry | anEntry conversation == alternative ]) ];
		// #'acp-conversations-index';
		// #'conversation-overview-list';
		play.
	self assertIndexSelectionIn: scripter session: original.
	scripter do
		action: [ :aList | aList deselectAll ];
		// #'acp-conversations-index';
		// #'conversation-overview-list';
		play.
	self assertIndexSelectionIn: scripter session: original.
	self assert: nativeTool chat == original.
	spawnEvents := OrderedCollection new.
	nativeTool
		when: GtPhlowObjectToSpawn
		do: [ :anEvent | spawnEvents add: anEvent ].
	scripter click
		// #'acp-conversations-index';
		// #'conversation-overview-list';
		// BrLabel;
		@ [ :aLabel | aLabel text asString = alternative conversationTitle ];
		play.
	self assertIndexSelectionIn: scripter session: alternative.
	self assert: nativeTool chat == alternative.
	self assert: spawnEvents isEmpty.
	self assert: world tabs tabs size equals: 2.
	self assert: world tabs tabs second == tab.
	self assert: tab isSelected.
	self assert: tab model root children first == pager.
	self assert: pager pages asArray equals: {pane}.
	self assert: (pager query // GtLACPSessionToolElement) anyOne == nativeTool.
	self assertConversationPager: pager maximized: true.
	scripter assert
		// tab widget id;
		value: [ :aTab | 
				{aTab label asString.
					aTab model title asString} ]
			equals: {alternative conversationTitle.
					alternative conversationTitle};
		play.
	scripter click
		// BrButton;
		@ [ :aButton | 
			(pager isKindOf: GtTreePager)
				ifTrue: [ aButton label asString = 'Minimize pane' ]
				ifFalse: [ aButton parent parent
						ifNotNil: [ :anElement | anElement id = GtPagerMaximizedPageElementId asBlocElementId ]
						ifNil: [ false ] ] ];
		play.
	self assertConversationPager: pager maximized: false.
	self assert: host visibility equals: BlVisibility gone.
	self assert: sidebar parent == host.
	scripter doStep: [ :step | step block: [ world tabs tabs first select ] ].
	scripter click
		onSpaceRoot;
		// #'world-conversations-button';
		play.
	scripter doubleClick
		onPopover;
		// #'conversation-overview-list';
		// BrLabel;
		@ [ :aLabel | aLabel text asString = alternative conversationTitle ];
		play.
	self assert: world tabs tabs size equals: 2.
	self assert: tab isSelected.
	self assert: (pager query // GtLACPSessionToolElement) anyOne == nativeTool.
	scripter doStep: [ :step | step block: [ pager maximized ] ].
	self assertIndexSelectionIn: scripter session: alternative.
	self assert: host visibility isVisible.
	self assert: sidebar parent == host.
	self assert: (world query // #'acp-conversations-index') anyOne == sidebar.
	self assert: nativeTool chat == alternative.
	composite := (pager query // BrTabGroup) all
			detect: [ :aGroup | 
				aGroup viewModel tabs
					anySatisfy: [ :aTab | aTab tabLabel text asString = 'ACP Session' ] ].
	scripter
		doStep: [ :step | step block: [ composite viewModel tabs second select ] ].
	scripter assert
		// GtInspector;
		value: [ :anInspector | anInspector object ] equals: alternative;
		play.
	scripter
		doStep: [ :step | step block: [ composite viewModel tabs first select ] ].
	self assertIndexSelectionIn: scripter session: alternative.
	^ scripter
]

{ #category : #support }
GtLACPConversationOverviewSourceExamples >> openSessionFromHomeIn: aScripter [
	aScripter doubleClick
		// #'home-conversation-overview';
		// #'conversation-overview-list';
		// BrLabel;
		@ [ :aLabel | aLabel text asString = 'Fixture ACP session' ];
		play
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> pendingRevealSelectsMatchedAcpTab [
	<gtExample>
	| context session request incomingTool matchedTool unrelatedTool inspectorTool nestedTool compositeTool pager scripter world tab outerGroup innerGroup foundPane foundTool |
	context := GtLACPAttentionExamples new nestedContext.
	session := context at: 'session'.
	request := context at: 'request'.
	incomingTool := GtLACPSessionTool forSession: session.
	incomingTool interactionToReveal: request.
	matchedTool := GtLACPSessionTool forSession: session.
	unrelatedTool := GtLACPSessionTool forSession: GtLACPExamples new session.
	self
		assert: unrelatedTool toolTabIdentifier
		equals: matchedTool toolTabIdentifier.
	nestedTool := GtPhlowCompositeTool new
			name: 'Sessions';
			addTool: unrelatedTool;
			addTool: matchedTool;
			yourself.
	inspectorTool := GtInspectorTool forObject: session.
	compositeTool := GtPhlowCompositeTool new
			name: 'Pending request example';
			addTool: inspectorTool;
			addTool: nestedTool;
			yourself.
	pager := GtTreePager createWrappedOn: compositeTool.
	scripter := GtWorldPreviewerExamples new scripterWithBackgroundPager: pager.
	scripter extent: 1400 @ 900.
	world := scripter element.
	tab := world tabs tabs second.
	scripter doStep: [ :aStep | aStep block: [ tab select ] ].
	scripter pulseUntilReady.
	outerGroup := (pager query // BrTabGroup) all
			detect: [ :aGroup | aGroup tabs first widget phlow entity == inspectorTool ].
	self assert: outerGroup tabs first isSelected.
	scripter
		doStep: [ :aStep | 
			aStep
				block: [ world tabs tabs first select.
					GtLConversationOverviewElement
						existingPaneForConversationTool: incomingTool
						inWorld: world
						ifFound: [ :aPane :aNativeTool | 
							foundPane := aPane.
							foundTool := aNativeTool.
							aPane select.
							incomingTool revealInteractionInPane: aPane matchedTool: aNativeTool ] ] ].
	scripter pulseUntilReady.
	self assert: foundTool == matchedTool.
	self assert: foundPane paneModel phlowTool == compositeTool.
	self assert: world tabs tabs size equals: 2.
	self assert: tab isSelected.
	self assert: outerGroup tabs second isSelected.
	innerGroup := outerGroup tabs second contentElement.
	self assert: innerGroup tabs first widget phlow entity == unrelatedTool.
	self assert: innerGroup tabs second isSelected.
	self assert: innerGroup tabs second contentElement phlow entity == matchedTool.
	GtLACPAttentionScripterExamples new
		assertInteraction: request
		visibleIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> sessionActions [
	<gtExample>
	| registry source session menu |
	registry := GtLACPSessionRegistry new.
	source := GtLACPConversationOverviewSource new registry: registry.
	session := GtLACPSessionRegistryExamples new newSessionIn: registry.
	menu := source contextMenuFor: session hostElement: BlElement new.
	self
		assert: (menu items anySatisfy: [ :each | each id = #'acp-close-session' ]).
	session close.
	menu := source contextMenuFor: session hostElement: BlElement new.
	self
		assert: (menu items anySatisfy: [ :each | each id = #'acp-reopen-session' ]).
	self
		assert: (menu items anySatisfy: [ :each | each id = #'acp-remove-session' ]).
	^ menu
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> sourceWithInputNeeded [
	<gtExample>
	| context registry source session statusCell |
	context := GtLACPAttentionExamples new nestedContext.
	session := context at: 'session'.
	registry := GtLACPSessionRegistry new.
	registry registerSession: session.
	source := GtLACPConversationOverviewSource new registry: registry.
	self assert: source items asArray equals: {session}.
	self assert: (source titleFor: session) equals: session conversationTitle.
	self
		assert: (source sourceLabelFor: session)
		equals: session client displayName.
	self assert: (source activityFor: session) equals: #inputNeeded.
	statusCell := source class newStatusCell.
	source bindStatusCell: statusCell for: session.
	self
		assert: (statusCell query // #'acp-session-state-label') anyOne text asString
		equals: 'input needed'.
	^ source
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> worldCreationOpensNormalPane [
	<gtExample>
	| scripter world dropdown registry picker session tab pager |
	scripter := GtLWorldConversationOverviewDropdownExamples new openedDropdown.
	world := scripter element.
	dropdown := (world query // GtLWorldConversationOverviewDropdown) anyOne.
	registry := GtLACPConversationOverviewSessionRegistryForExamples new.
	dropdown overview
		additionalSources: {GtLACPConversationOverviewSource new registry: registry}.
	scripter model: registry.
	scripter menuStep
		openDropdownWithId: #'conversation-overview-new';
		onPopover;
		play.
	scripter menuStep
		hoverMenuItemWithId: #'conversation-overview-new-acp-session';
		onPopover;
		play.
	picker := GtLACPSessionRegistryScripterExamples new.
	picker
		directoryPickerIn: scripter clientClass: GtLACPClaudeCodeClient;
		selectDirectoryIn: scripter;
		startSessionInRegistryDropdown: scripter.
	session := registry lastSession.
	self assert: session client class equals: GtLACPClaudeCodeClient.
	scripter assert
		// GtLACPSessionToolElement;
		satisfies: [ :aTool | aTool chat == session ];
		play.
	self assert: world tabs tabs size equals: 2.
	tab := world tabs tabs second.
	self assert: tab isSelected.
	pager := tab model root children first.
	self assertConversationPager: pager maximized: false.
	scripter assert
		onSpaceRoot;
		// BrMenuSteppedElement;
		notExists;
		play.
	^ scripter
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> worldDropdownBadgeReusesPaneAndRevealsRequest [
	<gtExample>
	| context session registry scripter world tab pager pane tool composite |
	context := GtLACPAttentionExamples new nestedContext.
	session := context at: 'session'.
	session conversationTitle: 'Pending ACP session'.
	registry := GtLACPSessionRegistry new.
	registry registerSession: session.
	scripter := GtLWorldConversationOverviewDropdownExamples new
			scripterWithACPRegistry: registry.
	world := scripter element.
	scripter click
		onSpaceRoot;
		// #'world-conversations-button';
		play.
	scripter doubleClick
		onPopover;
		// #'conversation-overview-list';
		// BrLabel;
		@ [ :aLabel | aLabel text asString = session conversationTitle ];
		play.
	self assert: world tabs tabs size equals: 2.
	tab := world tabs tabs second.
	self assert: tab isSelected.
	pager := tab model root children first.
	pane := pager pages first.
	self assertConversationPager: pager maximized: false.
	scripter doStep: [ :step | step block: [ pager maximized ] ].
	scripter pulseUntilReady.
	self assertConversationPager: pager maximized: true.
	tool := (pager query // GtLACPSessionToolElement) anyOne.
	self assert: tool chat == session.
	composite := (pager query // BrTabGroup) all
			detect: [ :aGroup | 
				aGroup viewModel tabs
					anySatisfy: [ :aTab | aTab tabLabel text asString = 'ACP Session' ] ].
	scripter
		doStep: [ :step | step block: [ composite viewModel tabs second select ] ].
	scripter pulseUntilReady.
	self assert: composite viewModel tabs second isSelected.
	scripter doStep: [ :step | step block: [ world tabs tabs first select ] ].
	self assert: world tabs tabs first isSelected.
	scripter click
		onSpaceRoot;
		// #'world-conversations-button';
		play.
	scripter click
		onPopover;
		// #'acp-session-state-marker';
		play.
	self assert: world tabs tabs size equals: 2.
	self assert: world tabs tabs second == tab.
	self assert: tab isSelected.
	self assert: tab model root children first == pager.
	self assert: pager pages asArray equals: {pane}.
	self assertConversationPager: pager maximized: true.
	self assert: composite viewModel tabs first isSelected.
	self assert: (pager query // GtLACPSessionToolElement) anyOne == tool.
	GtLACPAttentionScripterExamples new
		assertInteraction: (context at: 'request')
		visibleIn: scripter.
	scripter assert
		onSpaceRoot;
		// BrMenuSteppedElement;
		notExists;
		play.
	^ scripter
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> worldDropdownReusesBareAcpPane [
	<gtExample>
	| session registry scripter world bareSpace inspectorSpace bareTab |
	session := GtLACPExamples new session.
	session conversationTitle: 'ACP conversation already open'.
	registry := GtLACPSessionRegistry new.
	registry registerSession: session.
	scripter := GtLWorldConversationOverviewDropdownExamples new
			scripterWithACPRegistry: registry.
	world := scripter element.
	bareSpace := BlScripterSpace new
			title: 'Bare ACP conversation';
			addChild: (GtTreePager createWrappedOn: (GtLACPSessionTool forSession: session));
			yourself.
	inspectorSpace := BlScripterSpace new
			title: 'Inspector for the same ACP session';
			addChild: (GtTreePager createWrappedOn: (GtInspectorTool forObject: session));
			yourself.
	scripter
		doStep: [ :step | 
			step
				block: [ world showSpace: bareSpace select: false.
					bareTab := world tabs tabs second.
					world showSpace: inspectorSpace select: false ] ].
	self assert: world tabs tabs first isSelected.
	self assert: world tabs tabs second model == inspectorSpace.
	scripter click
		onSpaceRoot;
		// #'world-conversations-button';
		play.
	scripter doubleClick
		onPopover;
		// #'conversation-overview-list';
		// BrLabel;
		@ [ :aLabel | aLabel text asString = session conversationTitle ];
		play.
	self assert: world tabs tabs size equals: 3.
	self assert: bareTab isSelected.
	scripter assert
		// GtLACPSessionToolElement;
		satisfies: [ :aTool | aTool chat == session ];
		play.
	^ scripter
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> worldDropdownReusesExistingSessionPane [
	<gtExample>
	| scripter world registry session originalTab originalTool |
	scripter := self worldCreationOpensNormalPane.
	world := scripter element.
	registry := scripter model.
	session := registry lastSession.
	originalTab := world tabs tabs second.
	originalTool := (originalTab model root query // GtLACPSessionToolElement)
			anyOne.
	self assert: originalTool chat == session.
	scripter
		doStep: [ :aStep | 
			aStep
				block: [ session conversationTitle: 'Reopen this ACP session'.
					world tabs tabs first select ] ].
	self assert: originalTab isSelected not.
	scripter click
		onSpaceRoot;
		// #'world-conversations-button';
		play.
	scripter doubleClick
		onPopover;
		// #'conversation-overview-list';
		// BrLabel;
		@ [ :aLabel | aLabel text asString = 'Reopen this ACP session' ];
		play.
	scripter
		checkStep: [ :aStep | aStep value: [ :aWorld | aWorld tabs tabs size ] equals: 2 ].
	self assert: originalTab isSelected.
	self assert: registry sessions size equals: 1.
	scripter assert
		// GtLACPSessionToolElement;
		satisfies: [ :aTool | aTool == originalTool and: [ aTool chat == session ] ];
		play.
	self
		assertConversationPager: originalTab model root children first
		maximized: false.
	^ scripter
]

{ #category : #examples }
GtLACPConversationOverviewSourceExamples >> worldSessionTabUsesConversationAppearance [
	<gtExample>
	| scripter session tab expectedIcon assertAppearance |
	scripter := self worldCreationOpensNormalPane.
	session := scripter model lastSession.
	tab := scripter element tabs tabs second.
	expectedIcon := BrGlamorousVectorIcons chat asElement.
	assertAppearance := [ :aTitle | 
		scripter assert
			onSpaceRoot;
			// tab widget id;
			value: [ :aTab | 
					| icon |
					icon := aTab icon asElement.
					{aTab label asString.
						aTab model title asString.
						icon geometry class.
						icon border width} ]
				equals: {aTitle.
						aTitle.
						expectedIcon geometry class.
						expectedIcon border width};
			play ].
	assertAppearance value: session conversationTitle.
	scripter
		doStep: [ :step | 
			step
				block: [ tab widget icon: BrGlamorousVectorIcons noIcon.
					session conversationTitle: 'Renamed fixture session' ] ].
	assertAppearance value: 'Renamed fixture session'.
	self assert: scripter element tabs tabs second == tab.
	self assert: tab isSelected.
	scripter
		doStep: [ :step | step block: [ scripter element tabs tabs first select ] ].
	scripter
		doStep: [ :step | step block: [ session conversationTitle: 'Renamed background session' ] ].
	assertAppearance value: 'Renamed background session'.
	self assert: scripter element tabs tabs first isSelected.
	self assert: scripter element tabs tabs second == tab.
	^ scripter
]

{ #category : #support }
GtLACPConversationOverviewSourceExamples >> worldWithHomeOverviewOn: aContext [
	| registry source chats card world scripter |
	registry := GtLACPSessionRegistry new.
	registry
		registerSession: ((aContext at: 'session') conversationTitle: 'Fixture ACP session').
	source := GtLACPConversationOverviewSource new registry: registry.
	chats := GtLChatRegistry new.
	card := (GtHomeMultiCardGetStartedSection new
			conversationOverviewCardFor: [ GtLConversationOverview forChatRegistry: chats additionalSources: {source} ])
			asElement.
	world := GtWorldElement new llmChatRegistry: chats.
	world home
		removeChildren;
		addChild: card.
	scripter := BlScripter new
			extent: 1400 @ 900;
			model: aContext;
			element: world;
			yourself.
	scripter pulseUntilReady.
	^ scripter
]
