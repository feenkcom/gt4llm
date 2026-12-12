Class {
	#name : #GtLConversationOverviewEntry,
	#superclass : #Object,
	#instVars : [
		'conversation',
		'title',
		'sourceLabel',
		'activity',
		'lastChange',
		'registry'
	],
	#category : #'Gt4LlmCore-UI - Registry'
}

{ #category : #building }
GtLConversationOverviewEntry class >> newStatusCell [
	^ self subclassResponsibility
]

{ #category : #accessing }
GtLConversationOverviewEntry >> activity [
	^ activity
]

{ #category : #building }
GtLConversationOverviewEntry >> bindStatusCell: anElement [
	self subclassResponsibility
]

{ #category : #building }
GtLConversationOverviewEntry >> contextMenuForSelection: someEntries hostElement: anElement [
	^ self subclassResponsibility
]

{ #category : #accessing }
GtLConversationOverviewEntry >> conversation [
	^ conversation
]

{ #category : #accessing }
GtLConversationOverviewEntry >> conversation: aConversation title: aTitle sourceLabel: aLabel activity: anActivity lastChange: aTimestamp [
	conversation := aConversation.
	title := aTitle.
	sourceLabel := aLabel.
	activity := anActivity.
	lastChange := aTimestamp
]

{ #category : #accessing }
GtLConversationOverviewEntry >> lastChange [
	^ lastChange
]

{ #category : #initialization }
GtLConversationOverviewEntry >> registry: aRegistry [
	registry := aRegistry
]

{ #category : #accessing }
GtLConversationOverviewEntry >> sourceLabel [
	^ sourceLabel
]

{ #category : #accessing }
GtLConversationOverviewEntry >> title [
	^ title
]
