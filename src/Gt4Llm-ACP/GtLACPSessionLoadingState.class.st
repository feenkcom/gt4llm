"
I am the state of a session while session/load replays a stored conversation into it. It becomes ready when the agent answers, failed otherwise.
"
Class {
	#name : #GtLACPSessionLoadingState,
	#superclass : #GtLACPSessionState,
	#category : #'Gt4Llm-ACP-Session states'
}

{ #category : #presentation }
GtLACPSessionLoadingState >> badgeColorIn: aStatusTheme [
	^ aStatusTheme failureBackgroundColor
]

{ #category : #testing }
GtLACPSessionLoadingState >> isLoading [
	^ true
]

{ #category : #accessing }
GtLACPSessionLoadingState >> name [
	^ #loading
]
