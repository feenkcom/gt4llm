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
