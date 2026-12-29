"
I am the state of a session that takes a prompt: the only state in which {{gtMethod:GtLACPSessionReadyState>>#promptContent:}} starts a turn.
"
Class {
	#name : #GtLACPSessionReadyState,
	#superclass : #GtLACPSessionState,
	#category : #'Gt4Llm-ACP-Session states'
}

{ #category : #presentation }
GtLACPSessionReadyState >> badgeColorIn: aStatusTheme [
	^ aStatusTheme successBackgroundColor
]

{ #category : #testing }
GtLACPSessionReadyState >> canPrompt [
	^ true
]

{ #category : #testing }
GtLACPSessionReadyState >> isReady [
	^ true
]

{ #category : #accessing }
GtLACPSessionReadyState >> name [
	^ #ready
]

{ #category : #prompting }
GtLACPSessionReadyState >> promptContent: blocks [
	^ session performPromptContent: blocks
]
