"
I am the state of a prompt turn rebuilt from the agent's replay of a stored conversation (session/load), or made for agent updates that arrive before any prompt of this image.
"
Class {
	#name : #GtLACPPromptTurnReplayedState,
	#superclass : #GtLACPPromptTurnAnsweredState,
	#category : #'Gt4Llm-ACP-Turn states'
}

{ #category : #testing }
GtLACPPromptTurnReplayedState >> isReplayed [
	^ true
]

{ #category : #accessing }
GtLACPPromptTurnReplayedState >> name [
	^ #replayed
]
