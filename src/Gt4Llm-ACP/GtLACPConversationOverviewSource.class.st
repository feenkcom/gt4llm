"
I present registered ACP sessions in the conversation overview and reuse their existing creation and session actions.
"
Class {
	#name : #GtLACPConversationOverviewSource,
	#superclass : #GtLConversationOverviewSource,
	#category : #'Gt4Llm-ACP-UI'
}

{ #category : #building }
GtLACPConversationOverviewSource class >> newStatusCell [
	^ GtLACPSessionStateElement new
]

{ #category : #accessing }
GtLACPConversationOverviewSource >> activityFor: aSession [
	| state |
	state := aSession presentationState.
	state isInputNeeded ifTrue: [ ^ #inputNeeded ].
	(#(new starting loading reopening prompting waitingForBackgroundWork)
		includes: state name) ifTrue: [ ^ #active ].
	^ state isReady ifTrue: [ #ready ] ifFalse: [ #idle ]
]

{ #category : #accessing }
GtLACPConversationOverviewSource >> announcementClasses [
	^ {GtLACPSessionRegistryAnnouncement}
]

{ #category : #building }
GtLACPConversationOverviewSource >> bindStatusCell: anElement for: aSession [
	anElement session: aSession
]

{ #category : #testing }
GtLACPConversationOverviewSource >> canCreate [
	^ self registry sessionClients isNotEmpty
]

{ #category : #ui }
GtLACPConversationOverviewSource >> contextMenuFor: aSession hostElement: anElement [
	^ self registry contextMenuForSession: aSession hostElement: anElement
]

{ #category : #ui }
GtLACPConversationOverviewSource >> creationMenuItemFor: aHostElement [
	^ BrMenuSubmenuItem new
		id: #'conversation-overview-new-acp-session';
		label: 'ACP session';
		submenu: (self registry
				newSessionDropdownFor: aHostElement
				clients: self registry sessionClients)
]

{ #category : #accessing }
GtLACPConversationOverviewSource >> items [
	^ self registry sessions
]

{ #category : #accessing }
GtLACPConversationOverviewSource >> lastChangeFor: aSession [
	^ aSession lastChange
]

{ #category : #accessing }
GtLACPConversationOverviewSource >> sourceLabelFor: aSession [
	^ aSession client ifNil: [ 'ACP' ] ifNotNil: [ :aClient | aClient displayName ]
]

{ #category : #accessing }
GtLACPConversationOverviewSource >> titleFor: aSession [
	^ aSession conversationTitle
]
