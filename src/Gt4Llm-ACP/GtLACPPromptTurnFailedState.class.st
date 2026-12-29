"
I am the state of a prompt turn whose prompt request failed, that ran when the connection was lost, or whose subagent reported an error.
"
Class {
	#name : #GtLACPPromptTurnFailedState,
	#superclass : #GtLACPPromptTurnFinishedState,
	#category : #'Gt4Llm-ACP-Turn states'
}

{ #category : #testing }
GtLACPPromptTurnFailedState >> isFailed [
	^ true
]

{ #category : #accessing }
GtLACPPromptTurnFailedState >> name [
	^ #failed
]
