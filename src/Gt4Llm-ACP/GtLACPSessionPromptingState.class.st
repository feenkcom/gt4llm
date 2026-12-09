Class {
	#name : #GtLACPSessionPromptingState,
	#superclass : #GtLACPSessionState,
	#category : #'Gt4Llm-ACP-Session states'
}

{ #category : #presentation }
GtLACPSessionPromptingState >> badgeColorIn: aStatusTheme [
	^ aStatusTheme activityBackgroundColor
]

{ #category : #testing }
GtLACPSessionPromptingState >> canCancel [
	^ session currentTurn notNil and: [ session currentTurn canCancel ]
]

{ #category : #testing }
GtLACPSessionPromptingState >> isPrompting [
	^ true
]

{ #category : #accessing }
GtLACPSessionPromptingState >> name [
	^ #prompting
]

{ #category : #prompting }
GtLACPSessionPromptingState >> promptFailed: aReason turn: aTurn [
	session currentTurn == aTurn ifFalse: [ ^ session ].
	aTurn fail: aReason.
	session
		state: (session connection isReady
				ifTrue: [ GtLACPSessionReadyState new ]
				ifFalse: [ GtLACPSessionFailedState new ])
]

{ #category : #prompting }
GtLACPSessionPromptingState >> promptSucceeded: result turn: aTurn [
	| reason |
	session currentTurn == aTurn ifFalse: [ ^ session ].
	reason := result at: 'stopReason'.
	(reason = 'end_turn' and: [ aTurn requiresWaitingForBackgroundWork ])
		ifTrue: [ ^ session waitForBackgroundWorkFor: aTurn stopReason: reason ].
	aTurn complete: reason.
	session state: GtLACPSessionReadyState new
]
