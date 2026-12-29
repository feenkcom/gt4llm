"
I am the GT tool that shows an ACP session as a chat ({{gtClass:GtLACPSessionToolElement}}), titled with its conversation title; a session's inspector opens with me first. An input-needed notification opens me with the pending permission request or question to reveal. Once the chat is shown, I scroll it to that interaction; when the pane already shows a chat of the same session, I use that chat.
"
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

{ #category : #accessing }
GtLACPSessionTool class >> icon [
	^ BrGlamorousVectorIcons chat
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

{ #category : #private }
GtLACPSessionTool >> conversationToolElementIn: anElement matchingTool: aMatchedTool [
	^ aMatchedTool
		ifNotNil: [ self
				conversationToolElementIn: anElement
				resolvingTool: [ :aTool | 
					aTool
						ifNotNil: [ aTool conversationToolMatching: [ :aCandidate | aCandidate == aMatchedTool ] ] ] ]
]

{ #category : #private }
GtLACPSessionTool >> conversationToolElementIn: anElement resolvingTool: aBlock [
	(anElement isKindOf: GtLACPSessionToolElement)
		ifTrue: [ | tool |
			tool := anElement phlow entity.
			^ (tool notNil and: [ (aBlock value: tool) == tool ])
				ifTrue: [ anElement ]
				ifFalse: [ nil ] ].
	(anElement isKindOf: BrTabGroup) ifFalse: [ ^ nil ].
	anElement tabs
		do: [ :aTab | 
			| toolElement |
			toolElement := aTab
					cachedContentElementDo: [ :anExistingElement | self conversationToolElementIn: anExistingElement resolvingTool: aBlock ]
					ifAbsent: [ | context |
						context := aTab widget phlow.
						context isToolLabel
							ifTrue: [ (aBlock value: context entity)
									ifNotNil: [ :aMatch | 
										aTab select.
										self
											conversationToolElementIn: aTab contentElement
											matchingTool: aMatch ] ] ].
			toolElement
				ifNotNil: [ aTab select.
					^ toolElement ] ].
	^ nil
]

{ #category : #accessing }
GtLACPSessionTool >> conversationToolMatching: aBlock [
	^ (aBlock value: self) ifTrue: [ self ] ifFalse: [ nil ]
]

{ #category : #testing }
GtLACPSessionTool >> hasPendingInteractionToReveal [
	^ interactionToReveal notNil and: [ interactionToReveal state = #pending ]
]

{ #category : #converting }
GtLACPSessionTool >> icon [
	^ self class icon
]

{ #category : #accessing }
GtLACPSessionTool >> interactionToReveal: aRequest [
	interactionToReveal := aRequest
]

{ #category : #testing }
GtLACPSessionTool >> matchesConversationTool: aTool [
	^ self class == aTool class and: [ self session == aTool session ]
]

{ #category : #testing }
GtLACPSessionTool >> matchingConversationToolIn: aTool [
	^ aTool
		ifNotNil: [ aTool
				conversationToolMatching: [ :aCandidate | self matchesConversationTool: aCandidate ] ]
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
GtLACPSessionTool >> revealInteractionInPane: aPane matchedTool: aMatchedTool [
	self hasPendingInteractionToReveal ifFalse: [ ^ self ].
	aPane
		toolElementDo: [ :anElement | self revealInteractionInToolElement: anElement matchedTool: aMatchedTool ]
]

{ #category : #private }
GtLACPSessionTool >> revealInteractionInToolElement: anElement matchedTool: aMatchedTool [
	| request toolElement |
	request := interactionToReveal.
	(request isNil or: [ request state ~= #pending ]) ifTrue: [ ^ self ].
	toolElement := self
			conversationToolElementIn: anElement
			matchingTool: aMatchedTool.
	toolElement
		ifNil: [ toolElement := self
					conversationToolElementIn: anElement
					resolvingTool: [ :aTool | self matchingConversationToolIn: aTool ] ].
	toolElement
		ifNotNil: [ BlTaskAction
				enqueueElement: toolElement
				action: [ (request state = #pending
						and: [ toolElement chat == request session rootSession ])
						ifTrue: [ toolElement revealInteraction: request ] ] ]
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

{ #category : #accessing }
GtLACPSessionTool >> title [
	^ self session
		ifNil: [ self name ]
		ifNotNil: [ :aSession | aSession conversationTitle ]
]
