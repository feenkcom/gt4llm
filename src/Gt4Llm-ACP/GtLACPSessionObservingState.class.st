"
I am the state of a subagent session whose work this image has not seen confirmed: a child just reported, a child of a session that was loaded or reopened, or one whose reported state is not known. The session takes no prompt; the parent's next report of its work moves it on.
"
Class {
	#name : #GtLACPSessionObservingState,
	#superclass : #GtLACPSessionState,
	#category : #'Gt4Llm-ACP-Session states'
}

{ #category : #presentation }
GtLACPSessionObservingState >> badgeBackgroundColorIn: aStatusTheme [
	^ Color transparent
]

{ #category : #testing }
GtLACPSessionObservingState >> isObserving [
	^ true
]

{ #category : #accessing }
GtLACPSessionObservingState >> name [
	^ #observing
]
