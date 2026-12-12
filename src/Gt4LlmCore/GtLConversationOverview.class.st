Class {
	#name : #GtLConversationOverview,
	#superclass : #Object,
	#instVars : [
		'announcer',
		'chatRegistry',
		'acpRegistry',
		'connectionRegistry',
		'storedSessionSearchCache'
	],
	#category : #'Gt4LlmCore-UI - Registry'
}

{ #category : #'instance creation' }
GtLConversationOverview class >> forChatRegistry: aChatRegistry acpRegistry: anAcpRegistry [
	^ self new
		chatRegistry: aChatRegistry;
		acpRegistry: anAcpRegistry;
		yourself
]

{ #category : #accessing }
GtLConversationOverview >> acpRegistry [
	acpRegistry ifNil: [ self acpRegistry: GtLACPSessionRegistry current ].
	^ acpRegistry
]

{ #category : #accessing }
GtLConversationOverview >> acpRegistry: aRegistry [
	acpRegistry == aRegistry ifTrue: [ ^ self ].
	acpRegistry
		ifNotNil: [ :anOldRegistry | anOldRegistry announcer unsubscribe: self ].
	acpRegistry := aRegistry.
	storedSessionSearchCache := nil.
	acpRegistry
		ifNotNil: [ :aNewRegistry | aNewRegistry subscribeToConversationOverview: self ].
	self onRegistryChanged: nil
]

{ #category : #accessing }
GtLConversationOverview >> activityCounts [
	| counts |
	counts := Bag new.
	self chatRegistry chatSnapshot
		do: [ :aChat | aChat state isActive ifTrue: [ counts add: #active ] ].
	self acpRegistry sessions
		do: [ :aSession | 
			| activity |
			activity := aSession conversationOverviewActivity.
			activity = #idle ifFalse: [ counts add: activity ] ].
	^ counts
]

{ #category : #accessing }
GtLConversationOverview >> activitySummary [
	| counts active inputNeeded ready parts |
	counts := self activityCounts.
	active := counts occurrencesOf: #active.
	inputNeeded := counts occurrencesOf: #inputNeeded.
	ready := counts occurrencesOf: #ready.
	parts := OrderedCollection new.
	active > 0 ifTrue: [ parts add: active asString , ' active' ].
	inputNeeded > 0
		ifTrue: [ parts
				add: inputNeeded asString
						, (inputNeeded = 1 ifTrue: [ ' needs input' ] ifFalse: [ ' need input' ]) ].
	ready > 0 ifTrue: [ parts add: ready asString , ' ready' ].
	^ ', ' join: parts
]

{ #category : #accessing }
GtLConversationOverview >> activityTooltip [
	^ self activitySummary ifEmpty: [ 'Conversations' ]
]

{ #category : #accessing }
GtLConversationOverview >> announcer [
	^ announcer
]

{ #category : #accessing }
GtLConversationOverview >> canCreate [
	^ self canCreateInternalChat or: [ self acpRegistry sessionClients isNotEmpty ]
]

{ #category : #private }
GtLConversationOverview >> canCreateInternalChat [
	^ self connectionRegistry connectableConnections notEmpty
]

{ #category : #accessing }
GtLConversationOverview >> chatRegistry [
	chatRegistry ifNil: [ self chatRegistry: GtL registry ].
	^ chatRegistry
]

{ #category : #accessing }
GtLConversationOverview >> chatRegistry: aRegistry [
	chatRegistry == aRegistry ifTrue: [ ^ self ].
	chatRegistry
		ifNotNil: [ :anOldRegistry | anOldRegistry announcer unsubscribe: self ].
	chatRegistry := aRegistry.
	chatRegistry
		ifNotNil: [ :aNewRegistry | 
			{GtLChatAddedAnnouncement.
				GtLChatRemovedAnnouncement.
				GtLChatAnnouncement}
				do: [ :anAnnouncementClass | 
					aNewRegistry announcer weak
						when: anAnnouncementClass
						send: #onRegistryChanged:
						to: self ] ].
	self onRegistryChanged: nil
]

{ #category : #accessing }
GtLConversationOverview >> connectionRegistry [
	^ connectionRegistry ifNil: [ GtLConnectionRegistry instance ]
]

{ #category : #accessing }
GtLConversationOverview >> connectionRegistry: aConnectionRegistry [
	connectionRegistry := aConnectionRegistry
]

{ #category : #building }
GtLConversationOverview >> creationMenuFor: aHost [
	^ BrMenuItems new
		addItem: (self internalChatCreationMenuItemFor: aHost);
		addItem: (self acpRegistry conversationOverviewCreationMenuItemFor: aHost);
		yourself
]

{ #category : #accessing }
GtLConversationOverview >> entries [
	^ self entriesIncludingSession: nil
]

{ #category : #accessing }
GtLConversationOverview >> entriesIncludingSession: aLocalSession [
	| entries internalRegistry sessionRegistry sessions |
	entries := OrderedCollection new.
	internalRegistry := self chatRegistry.
	internalRegistry chatSnapshot
		do: [ :aChat | 
			entries
				add: (GtLInternalChatOverviewEntry forChat: aChat registry: internalRegistry) ].
	sessionRegistry := self acpRegistry.
	sessions := sessionRegistry sessions.
	(aLocalSession notNil and: [ (sessions identityIncludes: aLocalSession) not ])
		ifTrue: [ sessions := sessions copyWith: aLocalSession ].
	sessions
		do: [ :aSession | 
			entries
				add: (GtLACPSessionOverviewEntry forSession: aSession registry: sessionRegistry) ].
	^ entries
		sorted: [ :a :b | 
			| aDate bDate |
			aDate := a lastChange.
			bDate := b lastChange.
			aDate = bDate
				ifTrue: [ a title asLowercase <= b title asLowercase ]
				ifFalse: [ aDate notNil and: [ bDate isNil or: [ aDate > bDate ] ] ] ]
]

{ #category : #'gt - extensions' }
GtLConversationOverview >> gtNewConversationFor: anAction [
	<gtToolAction>
	^ anAction dropdown
		id: #'conversation-overview-new';
		icon: BrGlamorousVectorIcons add;
		label: 'New';
		priority: 1;
		menu: [ :anActionElement :aHostElement | self creationMenuFor: aHostElement navigationHost ]
]

{ #category : #accessing }
GtLConversationOverview >> hasConversations [
	^ self chatRegistry hasChats or: [ self acpRegistry hasSessions ]
]

{ #category : #initialization }
GtLConversationOverview >> initialize [
	super initialize.
	announcer := Announcer new
]

{ #category : #building }
GtLConversationOverview >> internalChatCreationElementFor: aHost [
	| anElement |
	anElement := self canCreateInternalChat
			ifTrue: [ GtLChatRegistryAddNewChatElement new
					registryViewModel: (self chatRegistry asViewModel
							connectionRegistry: self connectionRegistry;
							yourself);
					yourself ]
			ifFalse: [ GtLChatRegistryEmptyConnectionsElement new
					hExact: 360;
					vFitContent;
					yourself ].
	anElement padding: (BlInsets all: 10).
	anElement
		when: GtPhlowObjectToSpawn
		do: [ :anEvent | 
			anEvent consumed: true.
			aHost phlow spawnPreviousEvent: anEvent.
			anElement fireEvent: BrDropdownHideWish new ].
	^ anElement
]

{ #category : #building }
GtLConversationOverview >> internalChatCreationMenuItemFor: aHost [
	^ BrMenuSubmenuItem new
		id: #'conversation-overview-new-internal-chat';
		label: 'Internal chat';
		submenu: (BrMenuExplicit new stencil: [ self internalChatCreationElementFor: aHost ])
]

{ #category : #announcements }
GtLConversationOverview >> onRegistryChanged: anAnnouncement [
	announcer announce: GtLConversationOverviewChanged new
]
