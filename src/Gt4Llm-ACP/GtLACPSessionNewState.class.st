"
I am the state of a session that has not been created or loaded yet. {{gtMethod:GtLACPSessionState>>#create}} or {{gtMethod:GtLACPSessionState>>#load:}} moves it on.
"
Class {
	#name : #GtLACPSessionNewState,
	#superclass : #GtLACPSessionState,
	#category : #'Gt4Llm-ACP-Session states'
}

{ #category : #presentation }
GtLACPSessionNewState >> badgeBackgroundColorIn: aStatusTheme [
	^ Color transparent
]

{ #category : #testing }
GtLACPSessionNewState >> isNew [
	^ true
]

{ #category : #accessing }
GtLACPSessionNewState >> name [
	^ #new
]
