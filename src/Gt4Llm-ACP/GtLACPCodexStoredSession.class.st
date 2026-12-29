"
Deprecated: use {{gtClass:GtLCodexStoredSession}}. I am the earlier name of {{gtClass:GtLCodexStoredSession}} in gt4llm, kept as its subclass so that code that names me keeps working; I will be removed in a later release.
"
Class {
	#name : #GtLACPCodexStoredSession,
	#superclass : #GtLCodexStoredSession,
	#category : #'Gt4Llm-ACP-Deprecated'
}

{ #category : #testing }
GtLACPCodexStoredSession class >> isDeprecated [
	^ true
]

{ #category : #classes }
GtLACPCodexStoredSession >> problemClass [
	"My old name's class, as before the move."

	^ GtLACPStoredSessionReadIssue
]

{ #category : #classes }
GtLACPCodexStoredSession >> rolloutLineClass [
	"My old name's class, as before the move."

	^ GtLACPCodexRolloutEntry
]
