Extension { #name : #GtLConversationOverview }

{ #category : #'*Gt4Llm-ACP' }
GtLConversationOverview >> actOnStoredSessionSearch: anAnnouncement item: anItem button: aButton host: aHost [
	anAnnouncement beActed.
	(anItem isKindOf: GtLACPStoredSession)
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
		storeClass: GtLACPClaudeCodeSessionStore
		title: 'Claude Code sessions') priority: 10
]

{ #category : #'*Gt4Llm-ACP' }
GtLConversationOverview >> gtCodexStoredSessionsFor: aSearch [
	<gtSearch>
	^ (self
		storedSessionSearchFor: aSearch
		storeClass: GtLACPCodexSessionStore
		title: 'Codex sessions') priority: 20
]

{ #category : #'*Gt4Llm-ACP' }
GtLConversationOverview >> gtNewExternalAgentFor: anAction [
	<gtToolAction>
	^ anAction dropdown
		id: #'conversation-overview-new-acp-session';
		icon: BrGlamorousVectorIcons add;
		label: 'External';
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
	| registry notificationHost |
	registry := self acpRegistry.
	notificationHost := (aNavigationHost
			isKindOf: GtLHomeConversationNavigationElement)
			ifTrue: [ aNavigationHost worldElement ]
			ifFalse: [ aNavigationHost ].
	^ [ [ | aSession |
	aSession := registry sessionForStoredSession: aStoredSession.
	BlTaskAction
		enqueueElement: aNavigationHost
		action: [ aNavigationHost phlow spawnOrShowObject: aSession ] ]
		on: Error
		do: [ :anError | 
			| errorMessage |
			errorMessage := 'Could not load ACP session: ' , anError messageText.
			BlTaskAction
				enqueueElement: aNavigationHost
				action: [ notificationHost
						showNotification: (GtNotificationMessage new
								showNotifications;
								message: errorMessage) ] ] ] fork
]

{ #category : #'*Gt4Llm-ACP' }
GtLConversationOverview >> storedSessionSearchCache [
	^ storedSessionSearchCache
		ifNil: [ storedSessionSearchCache := AsyncMutex for: Dictionary new ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLConversationOverview >> storedSessionSearchFor: aSearch storeClass: aStoreClass title: aTitle [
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
		wantsToDisplayOnEmptyQuery: true
]
