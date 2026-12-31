Extension { #name : #GtLConversationOverview }

{ #category : #'*Gt4Llm-ACP' }
GtLConversationOverview >> actOnStoredSessionSearch: anAnnouncement item: anItem button: aButton host: aHost [
	anAnnouncement beActed.
	(anItem isKindOf: GtLStoredSession)
		ifTrue: [ self openStoredSession: anItem from: aHost navigationHost ]
		ifFalse: [ aButton phlow spawnTool: anAnnouncement toolToSend ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLConversationOverview >> beginStoredSessionSearch [
	storedSessionSearchCache := AsyncMutex for: Dictionary new
]

{ #category : #'*Gt4Llm-ACP' }
GtLConversationOverview >> gtClaudeCodeStoredSessionsFor: aSearch [
	<gtSearch>
	^ (self
		storedSessionSearchFor: aSearch
		storeClass: GtLClaudeCodeSessionStore
		title: 'Claude Code sessions') priority: 10
]

{ #category : #'*Gt4Llm-ACP' }
GtLConversationOverview >> gtCodexStoredSessionsFor: aSearch [
	<gtSearch>
	^ (self
		storedSessionSearchFor: aSearch
		storeClass: GtLCodexSessionStore
		title: 'Codex sessions') priority: 20
]

{ #category : #'*Gt4Llm-ACP' }
GtLConversationOverview >> gtNewExternalAgentFor: anAction [
	<gtToolAction>
	^ anAction dropdown
		id: #'conversation-overview-new-acp-session';
		icon: BrGlamorousVectorIcons add;
		label: 'External agent';
		withDropdownIndicator;
		tooltip: 'Create a conversation with an external agent';
		priority: 1;
		menu: [ :anActionElement :aHostElement | 
			| registry |
			registry := self acpRegistry.
			registry
				newSessionDropdownFor: aHostElement navigationHost
				clients: registry sessionClients ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLConversationOverview >> gtSearchStoredAcpSessionsFor: anAction [
	<gtToolAction>
	^ anAction explicit
		id: #'conversation-overview-search';
		priority: 10;
		stencil: [ :aHost | 
			GtSpotterDropdownButtonStencil new
				label: 'Conversations';
				tooltip: 'Search stored conversations';
				valuable: [ self beginStoredSessionSearch.
					self ];
				actOn: [ :anAnnouncement :anItem :aButton | 
					self
						actOnStoredSessionSearch: anAnnouncement
						item: anItem
						button: aButton
						host: aHost ];
				asElement ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLConversationOverview >> openStoredSession: aStoredSession from: aNavigationHost [
	"A selected stored session that can continue opens at once on what continues it (GtLStoredSession>>#acpSessionOrContinueExecution); one that cannot opens from disk in the inspector (on its viewer when Gt4Llm-AgentSessions-UI is loaded). My registry is handed to it and to each session that viewer shows in its place: their Continue action goes through that registry."

	| aRegistry |
	aRegistry := self acpRegistry.
	aStoredSession
		acpRegistry: aRegistry;
		sessionPreparation: [ :aSession | aSession acpRegistry: aRegistry ].
	^ aNavigationHost phlow
		spawnOrShowObject: (aStoredSession canContinue
				ifTrue: [ aStoredSession acpSessionOrContinueExecution ]
				ifFalse: [ aStoredSession ])
]

{ #category : #'*Gt4Llm-ACP' }
GtLConversationOverview >> storedSessionSearchCache [
	^ storedSessionSearchCache
		ifNil: [ storedSessionSearchCache := AsyncMutex for: Dictionary new ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLConversationOverview >> storedSessionSearchFor: aSearch storeClass: aStoreClass title: aTitle [
	"The stored sessions of one agent, found by title or id; a result's preview is its details, so that highlighting it reads no conversation (GtLStoredSession>>#searchPreviewElement)."

	| registry snapshots |
	registry := self acpRegistry.
	snapshots := self storedSessionSearchCache.
	^ aSearch list
		title: aTitle;
		items: [ snapshots
				lock: [ :itemsByStore | 
					itemsByStore
						at: aStoreClass
						ifAbsentPut: [ (registry newStoredSessionStoreOfClass: aStoreClass) read sessions ] ] ];
		itemName: [ :aSession | 
			| title |
			title := aSession title.
			title isEmptyOrNil ifTrue: [ aSession sessionId ] ifFalse: [ title ] ];
		filterBySubstring: [ :aSession | (aSession title ifNil: [ '' ]) , ' ' , aSession sessionId ];
		previewElement: [ :aSession | aSession searchPreviewElement ];
		wantsToDisplayOnEmptyQuery: true
]
