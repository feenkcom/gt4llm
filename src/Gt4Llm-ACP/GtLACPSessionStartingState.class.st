"
I am the state of a session while session/new runs. It becomes ready when the agent answers, failed otherwise.
"
Class {
	#name : #GtLACPSessionStartingState,
	#superclass : #GtLACPSessionState,
	#category : #'Gt4Llm-ACP-Session states'
}

{ #category : #presentation }
GtLACPSessionStartingState >> badgeColorIn: aStatusTheme [
	^ aStatusTheme failureBackgroundColor
]

{ #category : #testing }
GtLACPSessionStartingState >> isStarting [
	^ true
]

{ #category : #accessing }
GtLACPSessionStartingState >> name [
	^ #starting
]
