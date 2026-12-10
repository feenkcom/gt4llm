Class {
	#name : #GtLConversationOverviewEntry,
	#superclass : #Object,
	#instVars : [
		'source',
		'conversation',
		'title',
		'sourceLabel',
		'activity',
		'lastChange'
	],
	#category : #'Gt4LlmCore-UI - Registry'
}

{ #category : #accessing }
GtLConversationOverviewEntry >> activity [
	^ activity
]

{ #category : #building }
GtLConversationOverviewEntry >> bindStatusCell: anElement [
	source bindStatusCell: anElement for: conversation
]

{ #category : #building }
GtLConversationOverviewEntry >> contextMenuFor: anElement [
	^ source contextMenuFor: conversation hostElement: anElement
]

{ #category : #accessing }
GtLConversationOverviewEntry >> conversation [
	^ conversation
]

{ #category : #accessing }
GtLConversationOverviewEntry >> lastChange [
	^ lastChange
]

{ #category : #accessing }
GtLConversationOverviewEntry >> source [
	^ source
]

{ #category : #accessing }
GtLConversationOverviewEntry >> source: aSource conversation: aConversation [
	source := aSource.
	conversation := aConversation.
	title := source titleFor: conversation.
	sourceLabel := source sourceLabelFor: conversation.
	activity := source activityFor: conversation.
	lastChange := source lastChangeFor: conversation
]

{ #category : #accessing }
GtLConversationOverviewEntry >> sourceLabel [
	^ sourceLabel
]

{ #category : #accessing }
GtLConversationOverviewEntry >> title [
	^ title
]
