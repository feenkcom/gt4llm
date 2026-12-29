"
I am the state of a closed session while it is resumed with session/resume, without a replay, its stopped connection started again first. It becomes ready when the agent answers; a failure closes it again.
"
Class {
	#name : #GtLACPSessionReopeningState,
	#superclass : #GtLACPSessionState,
	#category : #'Gt4Llm-ACP-Session states'
}

{ #category : #testing }
GtLACPSessionReopeningState >> isReopening [
	^ true
]

{ #category : #accessing }
GtLACPSessionReopeningState >> name [
	^ #reopening
]
