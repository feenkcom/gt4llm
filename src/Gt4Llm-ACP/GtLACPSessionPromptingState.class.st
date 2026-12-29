"
I am the state of a session while its current turn runs; the turn can be cancelled while it allows it. The agent's answer completes the turn and makes the session ready, or makes it wait for background work when the agent ends the turn with end_turn while the turn has some. A failed prompt leaves the session ready when the connection is, failed otherwise. A subagent session is prompting while its parent reports it at work.
"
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
