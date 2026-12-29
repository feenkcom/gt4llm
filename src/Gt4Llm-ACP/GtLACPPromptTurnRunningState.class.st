"
I am the state of a prompt turn while the agent works on it: the only state in which the turn can be cancelled.
"
Class {
	#name : #GtLACPPromptTurnRunningState,
	#superclass : #GtLACPPromptTurnActiveState,
	#category : #'Gt4Llm-ACP-Turn states'
}

{ #category : #testing }
GtLACPPromptTurnRunningState >> canCancel [
	^ true
]

{ #category : #lifecycle }
GtLACPPromptTurnRunningState >> cancel [
	^ turn performCancel
]

{ #category : #testing }
GtLACPPromptTurnRunningState >> isRunning [
	^ true
]

{ #category : #accessing }
GtLACPPromptTurnRunningState >> name [
	^ #running
]
