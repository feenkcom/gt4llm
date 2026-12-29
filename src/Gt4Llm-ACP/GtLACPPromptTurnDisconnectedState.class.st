"
I am the state of a subagent's prompt turn that ran when the connection was lost.
"
Class {
	#name : #GtLACPPromptTurnDisconnectedState,
	#superclass : #GtLACPPromptTurnFinishedState,
	#category : #'Gt4Llm-ACP-Turn states'
}

{ #category : #testing }
GtLACPPromptTurnDisconnectedState >> isDisconnected [
	^ true
]

{ #category : #accessing }
GtLACPPromptTurnDisconnectedState >> name [
	^ #disconnected
]
