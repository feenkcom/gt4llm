"
I am the state of a root session whose creation, load or connection failed, or whose prompt failed while its connection was no longer ready. It takes no prompt and cannot be reopened; it can be closed.
"
Class {
	#name : #GtLACPSessionFailedState,
	#superclass : #GtLACPSessionState,
	#category : #'Gt4Llm-ACP-Session states'
}

{ #category : #presentation }
GtLACPSessionFailedState >> badgeColorIn: aStatusTheme [
	^ aStatusTheme errorBackgroundColor
]

{ #category : #testing }
GtLACPSessionFailedState >> isFailed [
	^ true
]

{ #category : #accessing }
GtLACPSessionFailedState >> name [
	^ #failed
]
