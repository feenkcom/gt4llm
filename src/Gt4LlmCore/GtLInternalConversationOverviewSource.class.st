Class {
	#name : #GtLInternalConversationOverviewSource,
	#superclass : #GtLConversationOverviewSource,
	#instVars : [
		'connectionRegistry'
	],
	#category : #'Gt4LlmCore-UI - Registry'
}

{ #category : #building }
GtLInternalConversationOverviewSource class >> newStatusCell [
	^ GtLChatStateLabelElement new
]

{ #category : #accessing }
GtLInternalConversationOverviewSource >> activityFor: aChat [
	^ aChat state isActive ifTrue: [ #active ] ifFalse: [ #idle ]
]

{ #category : #announcements }
GtLInternalConversationOverviewSource >> announcementClasses [
	^ {GtLChatAddedAnnouncement.
		GtLChatRemovedAnnouncement.
		GtLChatAnnouncement}
]

{ #category : #building }
GtLInternalConversationOverviewSource >> bindStatusCell: aBadge for: aChat [
	aBadge state: aChat state
]

{ #category : #accessing }
GtLInternalConversationOverviewSource >> canCreate [
	^ self connectionRegistry connectableConnections notEmpty
]

{ #category : #accessing }
GtLInternalConversationOverviewSource >> connectionRegistry [
	^ connectionRegistry ifNil: [ GtLConnectionRegistry instance ]
]

{ #category : #accessing }
GtLInternalConversationOverviewSource >> connectionRegistry: aConnectionRegistry [
	connectionRegistry := aConnectionRegistry
]

{ #category : #building }
GtLInternalConversationOverviewSource >> contextMenuFor: aChat hostElement: anElement [
	^ self registry contextMenuFor: aChat hostElement: anElement
]

{ #category : #building }
GtLInternalConversationOverviewSource >> contextMenuForConversations: someChats hostElement: anElement [
	^ self registry
		contextMenuFor: (GtLChatRegistryGroup withAll: someChats)
		hostElement: anElement
]

{ #category : #building }
GtLInternalConversationOverviewSource >> creationElementFor: aHost [
	| anElement |
	anElement := self canCreate
			ifTrue: [ GtLChatRegistryAddNewChatElement new
					registryViewModel: (self registry asViewModel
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
GtLInternalConversationOverviewSource >> creationMenuItemFor: aHost [
	^ BrMenuSubmenuItem new
		id: #'conversation-overview-new-internal-chat';
		label: 'Internal chat';
		submenu: (BrMenuExplicit new stencil: [ self creationElementFor: aHost ])
]

{ #category : #accessing }
GtLInternalConversationOverviewSource >> items [
	^ self registry chatSnapshot
]

{ #category : #accessing }
GtLInternalConversationOverviewSource >> lastChangeFor: aChat [
	^ aChat lastUpdate
]

{ #category : #accessing }
GtLInternalConversationOverviewSource >> sourceLabelFor: aChat [
	^ 'Internal chat'
]

{ #category : #accessing }
GtLInternalConversationOverviewSource >> titleFor: aChat [
	^ aChat firstMessage
		ifNil: [ 'New chat' ]
		ifNotNil: [ aChat gtLimitedDisplayString lines
				ifEmpty: [ 'New chat' ]
				ifNotEmpty: [ :lines | lines first ] ]
]
