"
I am the state of a session closed in this image. It takes no prompt and cannot be closed again; {{gtMethod:GtLACPSessionClosedState>>#reopen}} resumes it, the only state that allows it. Answers of the agent that arrive later are ignored; a lost connection makes a subagent session disconnected and leaves a root session closed.
"
Class {
	#name : #GtLACPSessionClosedState,
	#superclass : #GtLACPSessionState,
	#category : #'Gt4Llm-ACP-Session states'
}

{ #category : #testing }
GtLACPSessionClosedState >> canClose [
	^ false
]

{ #category : #lifecycle }
GtLACPSessionClosedState >> connectionClosed [
	session isSubagent
		ifTrue: [ session state: GtLACPSessionDisconnectedState new ]
]

{ #category : #testing }
GtLACPSessionClosedState >> isClosed [
	^ true
]

{ #category : #accessing }
GtLACPSessionClosedState >> name [
	^ #closed
]

{ #category : #lifecycle }
GtLACPSessionClosedState >> operationFailed [
	^ session
]

{ #category : #lifecycle }
GtLACPSessionClosedState >> operationSucceeded [
	^ session
]

{ #category : #lifecycle }
GtLACPSessionClosedState >> reopen [
	^ session performReopen
]
