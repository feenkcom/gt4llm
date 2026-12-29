"
I am the state of a subagent session whose connection was lost.
"
Class {
	#name : #GtLACPSessionDisconnectedState,
	#superclass : #GtLACPSessionState,
	#category : #'Gt4Llm-ACP-Session states'
}

{ #category : #presentation }
GtLACPSessionDisconnectedState >> badgeBackgroundColorIn: aStatusTheme [
	^ Color transparent
]

{ #category : #presentation }
GtLACPSessionDisconnectedState >> badgeColorIn: aStatusTheme [
	^ aStatusTheme failureBackgroundColor
]

{ #category : #testing }
GtLACPSessionDisconnectedState >> isDisconnected [
	^ true
]

{ #category : #accessing }
GtLACPSessionDisconnectedState >> name [
	^ #disconnected
]
