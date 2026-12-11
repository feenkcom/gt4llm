Class {
	#name : #GtLACPSessionTool,
	#superclass : #GtPhlowTool,
	#instVars : [
		'session',
		'interactionToReveal'
	],
	#category : #'Gt4Llm-ACP-UI'
}

{ #category : #'instance creation' }
GtLACPSessionTool class >> forSession: aSession [
	^ self new session: aSession
]

{ #category : #converting }
GtLACPSessionTool >> asElementDo: aBlock [
	| element |
	element := GtLACPSessionToolElement new
			interactionToReveal: interactionToReveal;
			chat: self session;
			yourself.
	^ aBlock cull: element cull: self
]

{ #category : #testing }
GtLACPSessionTool >> hasPendingInteractionToReveal [
	^ interactionToReveal notNil and: [ interactionToReveal state = #pending ]
]

{ #category : #converting }
GtLACPSessionTool >> icon [
	^ BrGlamorousVectorIcons chat
]

{ #category : #accessing }
GtLACPSessionTool >> interactionToReveal: aRequest [
	interactionToReveal := aRequest
]

{ #category : #accessing }
GtLACPSessionTool >> name [
	^ 'ACP Session'
]

{ #category : #accessing }
GtLACPSessionTool >> object [
	^ self session
]

{ #category : #accessing }
GtLACPSessionTool >> object: aSession [
	self session: aSession
]

{ #category : #ui }
GtLACPSessionTool >> revealInteractionInPane: aPane [
	aPane
		toolElementDo: [ :anElement | self revealInteractionInToolElement: anElement ]
]

{ #category : #private }
GtLACPSessionTool >> revealInteractionInToolElement: anElement [
	self hasPendingInteractionToReveal ifFalse: [ ^ self ].
	(anElement isKindOf: GtLACPSessionToolElement)
		ifTrue: [ anElement chat == self session
				ifTrue: [ anElement revealInteraction: interactionToReveal ].
			^ self ].
	(anElement isKindOf: BrTabGroup) ifFalse: [ ^ self ].
	anElement tabs
		detect: [ :aTab | 
			| context |
			context := aTab widget phlow.
			context isToolLabel and: [ self session isConversationTool: context entity ] ]
		ifFound: [ :aTab | 
			aTab select.
			self revealInteractionInToolElement: aTab contentElement ]
]

{ #category : #accessing }
GtLACPSessionTool >> session [
	^ session
]

{ #category : #accessing }
GtLACPSessionTool >> session: aSession [
	session := aSession
]

{ #category : #converting }
GtLACPSessionTool >> tabLook [
	^ BrGlamorousTabSwitcherWithIconAptitude
]
