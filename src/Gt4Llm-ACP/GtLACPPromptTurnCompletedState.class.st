"
I am the state of a prompt turn that the agent ended with a stop reason other than cancelled, such as end_turn or max_tokens.
"
Class {
	#name : #GtLACPPromptTurnCompletedState,
	#superclass : #GtLACPPromptTurnAnsweredState,
	#category : #'Gt4Llm-ACP-Turn states'
}

{ #category : #testing }
GtLACPPromptTurnCompletedState >> isCompleted [
	^ true
]

{ #category : #accessing }
GtLACPPromptTurnCompletedState >> name [
	^ #completed
]
