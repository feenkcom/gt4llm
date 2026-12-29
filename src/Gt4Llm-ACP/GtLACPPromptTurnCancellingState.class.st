"
I am the state of a prompt turn after a cancel was sent, until the agent answers the prompt; a cancelled stop reason then makes it cancelled.
"
Class {
	#name : #GtLACPPromptTurnCancellingState,
	#superclass : #GtLACPPromptTurnActiveState,
	#category : #'Gt4Llm-ACP-Turn states'
}

{ #category : #testing }
GtLACPPromptTurnCancellingState >> isCancelling [
	^ true
]

{ #category : #accessing }
GtLACPPromptTurnCancellingState >> name [
	^ #cancelling
]
