"
I present a Conversations card and bind internal chats to the world containing the card.
"
Class {
	#name : #GtLHomeConversationOverviewElement,
	#superclass : #GtLConversationOverviewElement,
	#instVars : [
		'worldElement'
	],
	#category : #'Gt4LlmCore-UI - Registry'
}

{ #category : #initialization }
GtLHomeConversationOverviewElement >> addResizeAptitude: aResizerAptitude [
	aResizerAptitude
		resizerDo: [ :aResizer | 
			self
				addAptitude: (BrLazyStyleCommonAptitude new
						default: [ :aStyle | aStyle do: [ :aWidget | aResizer visibility: BlVisibility hidden ] ];
						hovered: [ :aStyle | 
							aStyle
								do: [ :aWidget | aResizer visibility: BlVisibility visible ]
								after: [ :aWidget | aResizer visibility: BlVisibility hidden ] ]) ].
	self addAptitude: aResizerAptitude
]

{ #category : #private }
GtLHomeConversationOverviewElement >> bindToWorld: aWorldElement [
	worldElement := aWorldElement.
	self
		navigationHost: (GtLHomeConversationNavigationElement new
				worldElement: aWorldElement;
				yourself).
	worldElement announcer weak
		when: GtWorldElementChatRegistryChangedAnnouncement
		send: #onWorldChatRegistryChanged:
		to: self.
	self syncWorldRegistry
]

{ #category : #initialization }
GtLHomeConversationOverviewElement >> initialize [
	super initialize.
	self
		id: #'home-conversation-overview';
		hExact: 480;
		vExact: 400;
		background: self theme default contentBackground;
		padding: (BlInsets
				top: 10
				left: 10
				bottom: 5
				right: 10);
		addAptitude: BrShadowAptitude new.
	self addResizeAptitude: BrGlamorousWithHorizontalResizerAptitude new beRight.
	self addResizeAptitude: BrGlamorousWithVerticalResizerAptitude new beBottom.
	self
		when: GtPhlowObjectToSpawn
		do: [ :anEvent | worldElement ifNotNil: [ self navigationHost onGtPhlowObjectToSpawn: anEvent ] ]
]

{ #category : #building }
GtLHomeConversationOverviewElement >> newFooter [
	^ super newFooter
		cellSpacing: 5;
		yourself
]

{ #category : #hooks }
GtLHomeConversationOverviewElement >> onAddedToSceneGraph [
	super onAddedToSceneGraph.
	self
		withAllParentsDetect: [ :eachParent | eachParent isKindOf: GtWorldElement ]
		ifFound: [ :aWorldElement | self bindToWorld: aWorldElement ]
		ifNone: [  ]
]

{ #category : #hooks }
GtLHomeConversationOverviewElement >> onRemovedFromSceneGraph [
	worldElement
		ifNotNil: [ :aWorldElement | aWorldElement announcer unsubscribe: self ].
	worldElement := nil.
	self navigationHost: nil.
	super onRemovedFromSceneGraph
]

{ #category : #private }
GtLHomeConversationOverviewElement >> onWorldChatRegistryChanged: anAnnouncement [
	BlTaskAction
		enqueueElement: self
		action: [ anAnnouncement worldElement == worldElement ifTrue: [ self syncWorldRegistry ] ]
]

{ #category : #private }
GtLHomeConversationOverviewElement >> syncWorldRegistry [
	self overview chatRegistry: worldElement llmChatRegistry
]
