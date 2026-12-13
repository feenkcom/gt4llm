"
I present an ACP session and its actions in the conversation overview.
"
Class {
	#name : #GtLACPSessionOverviewEntry,
	#superclass : #GtLConversationOverviewEntry,
	#category : #'Gt4Llm-ACP-UI'
}

{ #category : #'instance creation' }
GtLACPSessionOverviewEntry class >> forSession: aSession registry: aRegistry [
	^ self new
		registry: aRegistry;
		conversation: aSession
			title: aSession conversationTitle
			sourceLabel: (aSession client
					ifNil: [ 'ACP' ]
					ifNotNil: [ :aClient | aClient displayName ])
			activity: aSession conversationOverviewActivity
			lastChange: aSession lastChange;
		yourself
]

{ #category : #building }
GtLACPSessionOverviewEntry class >> newStatusCell [
	^ GtLACPSessionStateElement new
]

{ #category : #building }
GtLACPSessionOverviewEntry >> bindStatusCell: anElement [
	anElement session: conversation
]

{ #category : #building }
GtLACPSessionOverviewEntry >> contextMenuForSelection: someEntries hostElement: anElement [
	^ registry contextMenuForSession: conversation hostElement: anElement
]
