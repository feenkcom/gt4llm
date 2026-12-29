"
I hold root ACP sessions so that they can be found and inspected in one place. {{gtMethod:GtLACPSessionRegistry class>>#current}} is the shared instance.

Registration is explicit: sessions started directly on a client are not added to me. Use {{gtMethod:GtLACPSessionRegistry>>#newSessionWithClient:in:}}, {{gtMethod:GtLACPSessionRegistry>>#newClaudeCodeSessionIn:}} or {{gtMethod:GtLACPSessionRegistry>>#newCodexSessionIn:}} to start and register a session, or {{gtMethod:GtLACPSessionRegistry>>#registerSession:}} for one that already exists. A session that fails to start is not registered. Subagent sessions are rejected because they are reachable through their parent.

Removing a session does not close it, and closing a session does not remove it, so closed sessions stay listed and their conversations stay readable until they are removed.

I listen to the connections of my sessions and announce {{gtClass:GtLACPSessionRegistryChanged}} when their conversations change. Inspect me to see the sessions, their conversation tree and an overview by state. See {{gtClass:GtLACPSessionRegistryExamples}} for executable usage.
"
Class {
	#name : #GtLACPSessionRegistry,
	#superclass : #GtLACPObject,
	#instVars : [
		'announcer',
		'sessions',
		'storedSessionLoadLock'
	],
	#classVars : [
		'Current'
	],
	#category : #'Gt4Llm-ACP-Core'
}

{ #category : #accessing }
GtLACPSessionRegistry class >> current [
	Current ifNil: [ Current := self new ].
	^ Current
]

{ #category : #'as yet unclassified' }
GtLACPSessionRegistry class >> gtDefaultInspectorTool [
	^ GtPhlowCompositeTool new
		addTool: (GtClassCoderTool forClass: self);
		addTool: (GtPhlowTool default object: self);
		addTool: (GtLACPSessionRegistryTool forRegistry: self current)
]

{ #category : #views }
GtLACPSessionRegistry class >> gtSessionsFor: aView [
	<gtView>
	<gtClassView>
	^ aView forward
		title: 'Sessions';
		priority: 10;
		object: [ self current ];
		view: #gtSessionsFor:
]

{ #category : #accessing }
GtLACPSessionRegistry class >> resetCurrent [
	Current := nil
]

{ #category : #announcer }
GtLACPSessionRegistry >> announce: anAnnouncement [
	^ self announcer announce: anAnnouncement
]

{ #category : #private }
GtLACPSessionRegistry >> announceRemovedSession: aSession [
	self
		announce: (GtLACPSessionUnregistered new
				registry: self;
				session: aSession)
]

{ #category : #announcer }
GtLACPSessionRegistry >> announcer [
	^ announcer
]

{ #category : #'session clients' }
GtLACPSessionRegistry >> claudeCodeClientDescriptor [
	<gtACPClient>
	^ GtLACPClientDescriptor
		id: #GtLACPClaudeCodeClient
		name: 'Claude Code for GT'
		factory: [ | client |
			client := GtLACPClaudeCodeClient new.
			client configuration
				gtPageExplanation: 'Rules for Moldable Development for Glamorous Toolkit';
				gtPageExplanation: 'Rules for styling replies'.
			client ]
]

{ #category : #removing }
GtLACPSessionRegistry >> clearSessions [
	| removedSessions |
	removedSessions := sessions
			lock: [ :theSessions | 
				| aCopy |
				aCopy := theSessions copy.
				aCopy do: [ :each | each connection announcer unsubscribe: self ].
				theSessions removeAll.
				aCopy ].
	removedSessions do: [ :each | self announceRemovedSession: each ]
]

{ #category : #'session clients' }
GtLACPSessionRegistry >> codexClientDescriptor [
	<gtACPClient>
	^ GtLACPClientDescriptor
		id: #GtLACPCodexClient
		name: 'Codex for GT'
		factory: [ | client |
			client := GtLACPCodexClient new.
			client configuration
				gtPageExplanation: 'Rules for Moldable Development for Glamorous Toolkit';
				gtPageExplanation: 'Rules for styling replies'.
			client ]
]

{ #category : #'ui - actions' }
GtLACPSessionRegistry >> contextMenuForSession: aSession hostElement: anElement [
	| menu |
	menu := GtLACPSessionActionTarget
			menuItemsForObject: aSession
			hostElement: anElement.
	menu addItem: (self removeSessionMenuItemFor: aSession hostElement: anElement).
	^ menu
]

{ #category : #'gt - extensions' }
GtLACPSessionRegistry >> gtDefaultInspectorTool [
	^ GtPhlowCompositeTool new
		addTool: (GtLACPSessionRegistryTool forRegistry: self);
		addTool: super gtDefaultInspectorTool;
		name: 'ACP Sessions'
]

{ #category : #'gt - extensions' }
GtLACPSessionRegistry >> gtNewSessionFor: anAction [
	<gtAction>
	^ anAction dropdown
		id: #'acp-registry-new-session';
		addTarget: GtLACPSessionRegistryActionTarget;
		icon: BrGlamorousVectorIcons add;
		label: 'New session';
		priority: 1;
		menu: [ :aDropdown | self newSessionDropdownFor: aDropdown clients: self sessionClients ]
]

{ #category : #'gt - extensions' }
GtLACPSessionRegistry >> gtOverviewFor: aView [
	<gtView>
	<gtLlmView>
	^ aView columnedList
		title: 'By state';
		priority: 30;
		items: [ self sessionsByState ];
		column: 'State' text: #key;
		column: 'Sessions' text: [ :anAssociation | anAssociation value size ];
		send: [ :anAssociation | GtLACPSessionGroup withAll: anAssociation value ];
		updateWhen: GtLACPSessionRegistryAnnouncement in: [ self announcer ];
		actionUpdateButtonTooltip: 'Refresh overview'
]

{ #category : #'gt - extensions' }
GtLACPSessionRegistry >> gtRegistryActionsDropdownFor: anAction [
	<gtToolAction>
	(GtLACPSessionRegistryActionTarget actionsForObject: self)
		ifEmpty: [ ^ anAction noAction ].
	^ anAction dropdown
		tooltip: 'Registry actions';
		icon: BrGlamorousVectorIcons hamburger;
		id: #'acp-registry-actions';
		priority: 100;
		menuItemsForObject: self fromTarget: GtLACPSessionRegistryActionTarget
]

{ #category : #'gt - extensions' }
GtLACPSessionRegistry >> gtRemoveClosedSessionsFor: anAction [
	<gtAction>
	^ anAction button
		id: #'acp-registry-remove-closed-sessions';
		addTarget: GtLACPSessionRegistryActionTarget;
		icon: BrGlamorousVectorIcons remove;
		label: 'Remove closed sessions';
		priority: 30;
		action: [ self removeClosedSessions ]
]

{ #category : #'gt - extensions' }
GtLACPSessionRegistry >> gtSessionsFor: aView [
	<gtView>
	<gtLlmView>
	^ aView explicit
		title: 'Sessions';
		priority: 10;
		stencil: [ GtLACPSessionRegistrySessionsElement new registry: self ];
		actionUpdateButton
]

{ #category : #testing }
GtLACPSessionRegistry >> hasSessions [
	^ sessions lock: [ :theSessions | theSessions notEmpty ]
]

{ #category : #initialization }
GtLACPSessionRegistry >> initialize [
	super initialize.
	sessions := AsyncMutex for: OrderedCollection new.
	announcer := Announcer new
]

{ #category : #accessing }
GtLACPSessionRegistry >> lastSession [
	^ sessions
		lock: [ :theSessions | theSessions isEmpty ifTrue: [ nil ] ifFalse: [ theSessions last ] ]
]

{ #category : #private }
GtLACPSessionRegistry >> liveSessionForStoredSession: aStoredSession [
	| directory provider sessionId |
	directory := aStoredSession directory ifNil: [ ^ nil ].
	directory := directory asFileReference asAbsolute.
	provider := aStoredSession agentName.
	sessionId := aStoredSession sessionId.
	^ self sessions
		detect: [ :aSession | 
			(aSession remoteSessionId = sessionId and: [ aSession directory = directory ])
				and: [ (aSession isClosed not and: [ aSession isFailed not ])
						and: [ (aSession connection
								ifNil: [ false ]
								ifNotNil: [ :aConnection | aConnection isReady ])
								and: [ aSession client
										ifNil: [ false ]
										ifNotNil: [ :aClient | aClient displayName = provider ] ] ] ] ]
		ifNone: [ nil ]
]

{ #category : #'instance creation' }
GtLACPSessionRegistry >> newClaudeCodeSessionIn: aDirectory [
	^ self newSessionWithClient: GtLACPClaudeCodeClient new in: aDirectory
]

{ #category : #'instance creation' }
GtLACPSessionRegistry >> newCodexSessionIn: aDirectory [
	^ self newSessionWithClient: GtLACPCodexClient new in: aDirectory
]

{ #category : #'instance creation' }
GtLACPSessionRegistry >> newGTClaudeSessionIn: aDirectory [
	| client |
	client := GtLACPClaudeCodeClient new.
	client configuration systemPrompt
		gtPageExplanation: 'Rules for Moldable Development for Glamorous Toolkit';
		gtPageExplanation: 'Rules for styling replies'.
	^ self newSessionWithClient: client in: aDirectory
]

{ #category : #'instance creation' }
GtLACPSessionRegistry >> newGTCodexSessionIn: aDirectory [
	| client |
	client := GtLACPCodexClient new.
	client configuration systemPrompt
		gtPageExplanation: 'Rules for Moldable Development for Glamorous Toolkit';
		gtPageExplanation: 'Rules for styling replies'.
	^ self newSessionWithClient: client in: aDirectory
]

{ #category : #'private - interface' }
GtLACPSessionRegistry >> newSessionDropdownFor: aDropdown clients: aCollection [
	| aMenu |
	aMenu := BrMenuItems new.
	aCollection
		do: [ :aDescriptor | 
			aMenu
				addItem: (BrMenuSubmenuItem new
						id: aDescriptor id;
						label: aDescriptor name;
						submenu: (BrMenuExplicit new
								stencil: [ aDescriptor newClient newSessionDirectorySelectorFor: aDropdown registry: self ])) ].
	^ aMenu
]

{ #category : #'instance creation' }
GtLACPSessionRegistry >> newSessionWithClient: aClient in: aDirectory [
	^ self registerSession: (aClient startSessionIn: aDirectory)
]

{ #category : #'gt - extensions' }
GtLACPSessionRegistry >> newSessionWithClient: aClient in: aDirectory onCreated: aBlock [
	"Publish the pending session before remote creation completes."

	| aSession |
	[ aClient
		startSessionIn: aDirectory
		onCreated: [ :aNewSession | 
			aSession := self registerSession: aNewSession.
			aBlock value: aSession ] ]
		on: Error
		do: [ :ex | 
			aSession ifNotNil: [ self removeSession: aSession ].
			ex pass ].
	self
		announce: (GtLACPSessionRegistryChanged new
				registry: self;
				connection: aSession connection;
				sessions: {aSession}).
	^ aSession
]

{ #category : #private }
GtLACPSessionRegistry >> newStoredSessionStoreOfClass: aStoreClass [
	"The user's own store of that class (forUser: the root the environment names or the agent's default folder), for the stored sessions the registry's searches list."

	^ aStoreClass forUser
]

{ #category : #announcing }
GtLACPSessionRegistry >> onConversationTreeChanged: anAnnouncement [
	self
		announce: (GtLACPSessionRegistryChanged new
				registry: self;
				connection: anAnnouncement connection;
				sessions: (self sessions
						select: [ :each | 
							anAnnouncement connection isNil
								or: [ each connection == anAnnouncement connection ] ]))
]

{ #category : #adding }
GtLACPSessionRegistry >> registerSession: aSession [
	| isAdded |
	aSession requireRootSession.
	isAdded := sessions
			lock: [ :theSessions | 
				(theSessions identityIncludes: aSession)
					ifTrue: [ false ]
					ifFalse: [ theSessions add: aSession.
						self subscribeToConnectionOf: aSession.
						true ] ].
	isAdded
		ifTrue: [ self
				announce: (GtLACPSessionRegistered new
						registry: self;
						session: aSession) ].
	^ aSession
]

{ #category : #removing }
GtLACPSessionRegistry >> removeClosedSessions [
	(self sessions select: [ :each | each isClosed ])
		do: [ :each | self removeSession: each ]
]

{ #category : #removing }
GtLACPSessionRegistry >> removeSession: aSession [
	| removedSession |
	removedSession := sessions
			lock: [ :theSessions | 
				| aRemovedSession |
				aRemovedSession := theSessions remove: aSession ifAbsent: [ nil ].
				aRemovedSession
					ifNotNil: [ (theSessions anySatisfy: [ :each | each connection == aSession connection ])
							ifFalse: [ aSession connection announcer unsubscribe: self ] ].
				aRemovedSession ].
	removedSession ifNotNil: [ self announceRemovedSession: removedSession ]
]

{ #category : #'private - menus' }
GtLACPSessionRegistry >> removeSessionMenuItemFor: aSession hostElement: anElement [
	^ (GtPhlowAction noAction dropdown
		id: #'acp-remove-session';
		label: 'Remove from registry';
		icon: BrGlamorousVectorIcons remove;
		menuItemGroup: BrMenuItemGroupConfiguration removal;
		content: [ :anActionElement :aTargetElement :aMenu | 
			GtLACPRemoveSessionConfirmationStencil new
				registry: self;
				session: aSession;
				menuModel: aMenu;
				asElement ]) asMenuItem: [ :anItem | anItem ] withHostElement: anElement
]

{ #category : #'private - interface' }
GtLACPSessionRegistry >> sessionClients [
	| clientPragmas |
	clientPragmas := (Pragma allNamed: #gtACPClient in: GtLACPSessionRegistry)
			select: [ :aPragma | aPragma method numArgs = 0 ].
	^ (clientPragmas collect: [ :aPragma | self perform: aPragma method selector ])
		sorted: [ :first :second | first name <= second name ]
]

{ #category : #loading }
GtLACPSessionRegistry >> sessionForStoredSession: aStoredSession [
	"The one live session of aStoredSession, continued when there is none (sessionForStoredSession:configureClient:)."

	^ self sessionForStoredSession: aStoredSession configureClient: [ :aClient |  ]
]

{ #category : #loading }
GtLACPSessionRegistry >> sessionForStoredSession: aStoredSession configureClient: aBlock [
	"The one live session of aStoredSession: the one I have for it, else the stored session continued (GtLStoredSession>>#continueAcpSessionConfiguringClient:) and registered. aBlock gets the stored session's new client before the adapter starts (a timeout, a system prompt); it is not run when the session is already live."

	^ self storedSessionLoadLock
		critical: [ (self liveSessionForStoredSession: aStoredSession)
				ifNil: [ self
						registerSession: (aStoredSession continueAcpSessionConfiguringClient: aBlock) ] ]
]

{ #category : #accessing }
GtLACPSessionRegistry >> sessions [
	^ sessions lock: [ :theSessions | theSessions copy ]
]

{ #category : #examples }
GtLACPSessionRegistry >> sessionsByState [
	"Answer the total followed by one association per state in alphabetical order, for the overview view."

	| allSessions byState |
	allSessions := self sessions.
	byState := (allSessions
			groupedBy: [ :aSession | aSession presentationState name ]) associations
			sorted: [ :a :b | a key <= b key ].
	^ {'All' -> allSessions} , byState
]

{ #category : #private }
GtLACPSessionRegistry >> storedSessionLoadLock [
	^ storedSessionLoadLock
		ifNil: [ sessions
				lock: [ :theSessions | storedSessionLoadLock ifNil: [ storedSessionLoadLock := Mutex new ] ] ]
]

{ #category : #private }
GtLACPSessionRegistry >> subscribeToConnectionOf: aSession [
	(aSession connection announcer hasSubscriber: self) ifTrue: [ ^ self ].
	aSession connection announcer
		when: GtLACPConversationTreeChanged
		send: #onConversationTreeChanged:
		to: self
]

{ #category : #announcer }
GtLACPSessionRegistry >> subscribeToConversationOverview: anOverview [
	self announcer weak
		when: GtLACPSessionRegistryAnnouncement
		send: #onRegistryChanged:
		to: anOverview
]
