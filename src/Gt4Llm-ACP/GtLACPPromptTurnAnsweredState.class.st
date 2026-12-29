"
I am the abstract state of a prompt turn that ended with the agent's reply. My {{gtMethod:GtLACPPromptTurnAnsweredState>>#finalMessage}} is the last agent message, or none when that message is only the reply given before background tasks finished.
"
Class {
	#name : #GtLACPPromptTurnAnsweredState,
	#superclass : #GtLACPPromptTurnFinishedState,
	#category : #'Gt4Llm-ACP-Turn states'
}

{ #category : #testing }
GtLACPPromptTurnAnsweredState class >> isAbstract [
	^ self == GtLACPPromptTurnAnsweredState
]

{ #category : #accessing }
GtLACPPromptTurnAnsweredState >> finalMessage [
	| answer |
	answer := turn lastAgentMessage.
	^ answer == turn foregroundReply ifTrue: [ nil ] ifFalse: [ answer ]
]
