"
I present the pending input of an ACP session. I snapshot the pending requests and delegate lifecycle behavior to the state the session had when I was created.
"
Class {
	#name : #GtLACPSessionInputNeededState,
	#superclass : #GtLACPSessionState,
	#instVars : [
		'lifecycleState',
		'pendingInteractions'
	],
	#category : #'Gt4Llm-ACP-Session states'
}

{ #category : #presentation }
GtLACPSessionInputNeededState >> asString [
	^ pendingInteractions size > 1
		ifTrue: [ 'input needed · ' , pendingInteractions size asString ]
		ifFalse: [ 'input needed' ]
]

{ #category : #actions }
GtLACPSessionInputNeededState >> backgroundWorkChanged [
	^ lifecycleState backgroundWorkChanged
]

{ #category : #presentation }
GtLACPSessionInputNeededState >> badgeColorIn: aStatusTheme [
	^ aStatusTheme notificationBadgeBackground
]

{ #category : #testing }
GtLACPSessionInputNeededState >> canCancel [
	^ lifecycleState canCancel
]

{ #category : #testing }
GtLACPSessionInputNeededState >> canClose [
	^ lifecycleState canClose
]

{ #category : #testing }
GtLACPSessionInputNeededState >> canPrompt [
	^ lifecycleState canPrompt
]

{ #category : #actions }
GtLACPSessionInputNeededState >> close [
	^ lifecycleState close
]

{ #category : #actions }
GtLACPSessionInputNeededState >> connectionClosed [
	^ lifecycleState connectionClosed
]

{ #category : #actions }
GtLACPSessionInputNeededState >> create [
	^ lifecycleState create
]

{ #category : #testing }
GtLACPSessionInputNeededState >> isClosed [
	^ lifecycleState isClosed
]

{ #category : #testing }
GtLACPSessionInputNeededState >> isDisconnected [
	^ lifecycleState isDisconnected
]

{ #category : #testing }
GtLACPSessionInputNeededState >> isFailed [
	^ lifecycleState isFailed
]

{ #category : #testing }
GtLACPSessionInputNeededState >> isInputNeeded [
	^ true
]

{ #category : #testing }
GtLACPSessionInputNeededState >> isLoading [
	^ lifecycleState isLoading
]

{ #category : #testing }
GtLACPSessionInputNeededState >> isNew [
	^ lifecycleState isNew
]

{ #category : #testing }
GtLACPSessionInputNeededState >> isObserving [
	^ lifecycleState isObserving
]

{ #category : #testing }
GtLACPSessionInputNeededState >> isPrompting [
	^ lifecycleState isPrompting
]

{ #category : #testing }
GtLACPSessionInputNeededState >> isReady [
	^ lifecycleState isReady
]

{ #category : #testing }
GtLACPSessionInputNeededState >> isReopening [
	^ lifecycleState isReopening
]

{ #category : #testing }
GtLACPSessionInputNeededState >> isStarting [
	^ lifecycleState isStarting
]

{ #category : #testing }
GtLACPSessionInputNeededState >> isUnknown [
	^ lifecycleState isUnknown
]

{ #category : #testing }
GtLACPSessionInputNeededState >> isWaitingForBackgroundWork [
	^ lifecycleState isWaitingForBackgroundWork
]

{ #category : #accessing }
GtLACPSessionInputNeededState >> lifecycleState [
	^ lifecycleState
]

{ #category : #initialization }
GtLACPSessionInputNeededState >> lifecycleState: aState pendingInteractions: aCollection [
	lifecycleState := aState.
	pendingInteractions := aCollection
]

{ #category : #actions }
GtLACPSessionInputNeededState >> load: anId [
	^ lifecycleState load: anId
]

{ #category : #accessing }
GtLACPSessionInputNeededState >> name [
	^ #inputNeeded
]

{ #category : #actions }
GtLACPSessionInputNeededState >> operationFailed [
	^ lifecycleState operationFailed
]

{ #category : #actions }
GtLACPSessionInputNeededState >> operationSucceeded [
	^ lifecycleState operationSucceeded
]

{ #category : #accessing }
GtLACPSessionInputNeededState >> pendingInteractions [
	^ pendingInteractions
]

{ #category : #actions }
GtLACPSessionInputNeededState >> promptContent: blocks [
	^ lifecycleState promptContent: blocks
]

{ #category : #actions }
GtLACPSessionInputNeededState >> promptFailed: aReason turn: aTurn [
	^ lifecycleState promptFailed: aReason turn: aTurn
]

{ #category : #actions }
GtLACPSessionInputNeededState >> promptSucceeded: aResult turn: aTurn [
	^ lifecycleState promptSucceeded: aResult turn: aTurn
]

{ #category : #actions }
GtLACPSessionInputNeededState >> reopen [
	^ lifecycleState reopen
]

{ #category : #accessing }
GtLACPSessionInputNeededState >> session [
	^ lifecycleState session
]

{ #category : #accessing }
GtLACPSessionInputNeededState >> session: aSession [
	lifecycleState session: aSession
]
