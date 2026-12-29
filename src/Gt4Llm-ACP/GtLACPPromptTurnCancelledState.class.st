"
I am the state of a prompt turn that the agent ended with the stop reason cancelled.
"
Class {
	#name : #GtLACPPromptTurnCancelledState,
	#superclass : #GtLACPPromptTurnFinishedState,
	#category : #'Gt4Llm-ACP-Turn states'
}

{ #category : #testing }
GtLACPPromptTurnCancelledState >> isCancelled [
	^ true
]

{ #category : #accessing }
GtLACPPromptTurnCancelledState >> name [
	^ #cancelled
]
