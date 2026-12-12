"
I present an internal chat and its actions in the conversation overview.
"
Class {
	#name : #GtLInternalChatOverviewEntry,
	#superclass : #GtLConversationOverviewEntry,
	#category : #'Gt4LlmCore-UI - Registry'
}

{ #category : #'instance creation' }
GtLInternalChatOverviewEntry class >> forChat: aChat registry: aRegistry [
	| title |
	title := aChat firstMessage
			ifNil: [ 'New chat' ]
			ifNotNil: [ aChat gtLimitedDisplayString lines
					ifEmpty: [ 'New chat' ]
					ifNotEmpty: [ :lines | lines first ] ].
	^ self new
		registry: aRegistry;
		conversation: aChat
			title: title
			sourceLabel: 'Internal chat'
			activity: (aChat state isActive ifTrue: [ #active ] ifFalse: [ #idle ])
			lastChange: aChat lastUpdate;
		yourself
]

{ #category : #building }
GtLInternalChatOverviewEntry class >> newStatusCell [
	^ GtLChatStateLabelElement new
]

{ #category : #building }
GtLInternalChatOverviewEntry >> bindStatusCell: anElement [
	anElement state: conversation state
]

{ #category : #building }
GtLInternalChatOverviewEntry >> contextMenuForSelection: someEntries hostElement: anElement [
	(someEntries size > 1
		and: [ (someEntries identityIncludes: self)
				and: [ someEntries
						allSatisfy: [ :anEntry | anEntry isKindOf: GtLInternalChatOverviewEntry ] ] ])
		ifTrue: [ ^ registry
				contextMenuFor: (GtLChatRegistryGroup withAll: (someEntries collect: #conversation))
				hostElement: anElement ].
	^ registry contextMenuFor: conversation hostElement: anElement
]
