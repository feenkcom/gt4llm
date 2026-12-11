Class {
	#name : #GtLConversationOverview,
	#superclass : #Object,
	#instVars : [
		'announcer',
		'internalSource',
		'additionalSources'
	],
	#category : #'Gt4LlmCore-UI - Registry'
}

{ #category : #private }
GtLConversationOverview class >> contributedSources [
	^ ((Pragma allNamed: #gtConversationOverviewSource in: self class)
		collect: [ :aPragma | self perform: aPragma methodSelector ])
		reject: [ :aSource | aSource isNil ]
]

{ #category : #'instance creation' }
GtLConversationOverview class >> forChatRegistry: aRegistry [
	^ self forChatRegistry: aRegistry additionalSources: self contributedSources
]

{ #category : #'instance creation' }
GtLConversationOverview class >> forChatRegistry: aRegistry additionalSources: someSources [
	^ self new
		chatRegistry: aRegistry;
		additionalSources: someSources;
		yourself
]

{ #category : #accessing }
GtLConversationOverview >> activityCounts [
	| counts |
	counts := Bag new.
	self sources
		do: [ :aSource | 
			aSource items
				do: [ :aConversation | 
					| activity |
					activity := aSource activityFor: aConversation.
					activity = #idle ifFalse: [ counts add: activity ] ] ].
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
GtLConversationOverview >> additionalSources: someSources [
	additionalSources do: [ :aSource | aSource unsubscribe: self ].
	additionalSources := someSources asArray.
	additionalSources do: [ :aSource | aSource subscribe: self ].
	self onSourceChanged: nil
]

{ #category : #accessing }
GtLConversationOverview >> announcer [
	^ announcer
]

{ #category : #accessing }
GtLConversationOverview >> canCreate [
	^ self sources anySatisfy: [ :aSource | aSource canCreate ]
]

{ #category : #accessing }
GtLConversationOverview >> chatRegistry [
	^ internalSource ifNotNil: [ internalSource registry ]
]

{ #category : #accessing }
GtLConversationOverview >> chatRegistry: aRegistry [
	self chatRegistry == aRegistry ifTrue: [ ^ self ].
	internalSource ifNotNil: [ internalSource unsubscribe: self ].
	internalSource := GtLInternalConversationOverviewSource new
			registry: aRegistry;
			yourself.
	internalSource subscribe: self.
	self onSourceChanged: nil
]

{ #category : #building }
GtLConversationOverview >> creationMenuFor: aHost [
	^ BrMenuItems new
		addItems: (self sources collect: [ :aSource | aSource creationMenuItemFor: aHost ]);
		yourself
]

{ #category : #accessing }
GtLConversationOverview >> entries [
	^ self entriesIncluding: nil
]

{ #category : #accessing }
GtLConversationOverview >> entriesIncluding: aLocalEntry [
	| entries |
	entries := OrderedCollection new.
	self sources
		do: [ :aSource | 
			aSource items
				do: [ :aConversation | 
					entries
						add: (GtLConversationOverviewEntry new
								source: aSource conversation: aConversation;
								yourself) ] ].
	aLocalEntry
		ifNotNil: [ (entries
				anySatisfy: [ :anEntry | anEntry conversation == aLocalEntry conversation ])
				ifFalse: [ entries add: aLocalEntry ] ].
	^ entries
		sorted: [ :a :b | 
			| aDate bDate |
			aDate := a lastChange.
			bDate := b lastChange.
			aDate = bDate
				ifTrue: [ a title asLowercase <= b title asLowercase ]
				ifFalse: [ aDate notNil and: [ bDate isNil or: [ aDate > bDate ] ] ] ]
]

{ #category : #accessing }
GtLConversationOverview >> hasConversations [
	^ self sources anySatisfy: [ :aSource | aSource items notEmpty ]
]

{ #category : #initialization }
GtLConversationOverview >> initialize [
	super initialize.
	announcer := Announcer new.
	additionalSources := #()
]

{ #category : #announcements }
GtLConversationOverview >> onSourceChanged: anAnnouncement [
	announcer announce: GtLConversationOverviewChanged new
]

{ #category : #accessing }
GtLConversationOverview >> sources [
	^ internalSource
		ifNil: [ additionalSources ]
		ifNotNil: [ {internalSource} , additionalSources ]
]
