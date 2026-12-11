"
I present the Conversations index of an ACP session tool and follow the internal chat registry of the world that displays me.
"
Class {
	#name : #GtLACPConversationIndexElement,
	#superclass : #GtLConversationOverviewElement,
	#instVars : [
		'worldElement'
	],
	#category : #'Gt4Llm-ACP-UI'
}

{ #category : #private }
GtLACPConversationIndexElement >> bindToWorld: aWorld [
	worldElement := aWorld.
	aWorld announcer weak
		when: GtWorldElementChatRegistryChangedAnnouncement
		send: #onWorldChatRegistryChanged:
		to: self.
	self overview chatRegistry: aWorld llmChatRegistry
]

{ #category : #'private - accessing' }
GtLACPConversationIndexElement >> currentSession [
	^ navigationHost ifNotNil: [ :aTool | aTool chat ]
]

{ #category : #'private - accessing' }
GtLACPConversationIndexElement >> displayedEntries [
	| aSession aSource |
	aSession := self currentSession ifNil: [ ^ super displayedEntries ].
	aSource := self overview sources
			detect: [ :anOverviewSource | anOverviewSource isKindOf: GtLACPConversationOverviewSource ]
			ifNone: [ GtLConversationOverview acpConversationSource ].
	^ self overview
		entriesIncluding: (GtLConversationOverviewEntry new
				source: aSource conversation: aSession;
				yourself)
]

{ #category : #initialization }
GtLACPConversationIndexElement >> initialize [
	super initialize.
	self padding: (BlInsets all: 5)
]

{ #category : #accessing }
GtLACPConversationIndexElement >> navigationHost: aTool [
	super navigationHost: aTool.
	self refresh
]

{ #category : #'private - building' }
GtLACPConversationIndexElement >> newList [
	| aList |
	aList := super newList.
	aList
		when: BrSelectionChanged
		do: [ :anEvent | self onIndexSelectionChanged: anEvent ].
	^ aList
]

{ #category : #'scene graph' }
GtLACPConversationIndexElement >> onAddedToSceneGraph [
	super onAddedToSceneGraph.
	self background: self theme default navigationBackground.
	self
		withAllParentsDetect: [ :aParent | aParent isKindOf: GtWorldElement ]
		ifFound: [ :aWorld | self bindToWorld: aWorld ]
		ifNone: [ self overview chatRegistry: GtL registry ]
]

{ #category : #'private - event handling' }
GtLACPConversationIndexElement >> onIndexSelectionChanged: anEvent [
	anEvent
		selectedDo: [ :anInterval | 
			| aConversation |
			aConversation := (list items at: anInterval first ifAbsent: [ ^ self ])
					conversation.
			((aConversation isKindOf: GtLACPSession)
				and: [ anEvent sourceEvent isKindOf: BlClickEvent ])
				ifTrue: [ self navigationHost switchToSession: aConversation ]
				ifFalse: [ self syncCurrentSessionSelection ] ].
	list selectedIndices ifNotEmpty: [ ^ self ].	"Selecting a different row can deselect the current row before selecting the next one."
	BlTaskAction
		enqueueElement: list
		action: [ list selectedIndices ifEmpty: [ self syncCurrentSessionSelection ] ]
]

{ #category : #'scene graph' }
GtLACPConversationIndexElement >> onRemovedFromSceneGraph [
	worldElement ifNotNil: [ :aWorld | aWorld announcer unsubscribe: self ].
	worldElement := nil.
	super onRemovedFromSceneGraph
]

{ #category : #private }
GtLACPConversationIndexElement >> onWorldChatRegistryChanged: anAnnouncement [
	BlTaskAction
		enqueueElement: self
		action: [ worldElement
				ifNotNil: [ :aWorld | self overview chatRegistry: aWorld llmChatRegistry ] ]
]

{ #category : #'private - event handling' }
GtLACPConversationIndexElement >> openConversationForDoubleClick: anEvent in: aList [
	| aSourceEvent anIndex aConversation |
	aSourceEvent := anEvent sourceEvent ifNil: [ ^ self ].
	anIndex := aSourceEvent currentTarget constraints infinite holder
			dataSourcePosition.
	aConversation := (aList items at: anIndex ifAbsent: [ ^ self ]) conversation.
	(aConversation isKindOf: GtLACPSession)
		ifFalse: [ self navigationHost phlow spawnOrShowObject: aConversation ]
]

{ #category : #updating }
GtLACPConversationIndexElement >> refresh [
	super refresh.
	self syncCurrentSessionSelection
]

{ #category : #'private - updating' }
GtLACPConversationIndexElement >> syncCurrentSessionSelection [
	| aSession anIndex |
	aSession := self currentSession.
	anIndex := list items
			findFirst: [ :anEntry | anEntry conversation == aSession ].
	anIndex = 0 ifTrue: [ list deselectAll ] ifFalse: [ list selectOne: anIndex ]
]
