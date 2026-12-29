"
I am the abstract state of a prompt turn that still runs. Closing the session closes the turn, a lost connection fails it (a subagent's turn is disconnected instead), and a reset of a subagent's live state makes it observed.
"
Class {
	#name : #GtLACPPromptTurnActiveState,
	#superclass : #GtLACPPromptTurnState,
	#category : #'Gt4Llm-ACP-Turn states'
}

{ #category : #testing }
GtLACPPromptTurnActiveState class >> isAbstract [
	^ self == GtLACPPromptTurnActiveState
]

{ #category : #lifecycle }
GtLACPPromptTurnActiveState >> close [
	^ turn performClose
]

{ #category : #lifecycle }
GtLACPPromptTurnActiveState >> connectionClosed: aReason [
	^ turn performFail: aReason
]

{ #category : #lifecycle }
GtLACPPromptTurnActiveState >> disconnect [
	^ turn performDisconnect
]

{ #category : #testing }
GtLACPPromptTurnActiveState >> isActive [
	^ true
]

{ #category : #lifecycle }
GtLACPPromptTurnActiveState >> observe [
	turn state: GtLACPPromptTurnObservedState new
]
