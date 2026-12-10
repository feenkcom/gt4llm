Class {
	#name : #GtLConversationOverviewSource,
	#superclass : #Object,
	#instVars : [
		'registry'
	],
	#category : #'Gt4LlmCore-UI - Registry'
}

{ #category : #building }
GtLConversationOverviewSource >> contextMenuForConversations: someConversations hostElement: anElement [
	^ nil
]

{ #category : #accessing }
GtLConversationOverviewSource >> lastChangeFor: aConversation [
	^ nil
]

{ #category : #accessing }
GtLConversationOverviewSource >> registry [
	^ registry
]

{ #category : #accessing }
GtLConversationOverviewSource >> registry: aRegistry [
	registry := aRegistry
]

{ #category : #announcements }
GtLConversationOverviewSource >> subscribe: aSubscriber [
	self announcementClasses
		do: [ :aClass | 
			self registry announcer weak
				when: aClass
				send: #onSourceChanged:
				to: aSubscriber ]
]

{ #category : #announcements }
GtLConversationOverviewSource >> unsubscribe: aSubscriber [
	self registry announcer unsubscribe: aSubscriber
]
