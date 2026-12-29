"
I am the state of a subagent's prompt turn that its parent reported idle without a stop reason.
"
Class {
	#name : #GtLACPPromptTurnIdleState,
	#superclass : #GtLACPPromptTurnAnsweredState,
	#category : #'Gt4Llm-ACP-Turn states'
}

{ #category : #testing }
GtLACPPromptTurnIdleState >> isIdle [
	^ true
]

{ #category : #accessing }
GtLACPPromptTurnIdleState >> name [
	^ #idle
]
