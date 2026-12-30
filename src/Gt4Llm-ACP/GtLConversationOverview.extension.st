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
	"A selected stored session opens its plain view, from disk, with my registry handed to it: its Continue action goes through that registry. No ACP session is made to view it."

	aStoredSession acpRegistry: self acpRegistry.
	^ aNavigationHost phlow spawnOrShowObject: aStoredSession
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
