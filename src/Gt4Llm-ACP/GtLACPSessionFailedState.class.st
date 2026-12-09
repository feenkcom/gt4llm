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
