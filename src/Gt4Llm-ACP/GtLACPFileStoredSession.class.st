"
Deprecated: use {{gtClass:GtLFileStoredSession}}. I am the earlier name of {{gtClass:GtLFileStoredSession}} in gt4llm, kept as its subclass so that code that names me keeps working; I will be removed in a later release.
"
Class {
	#name : #GtLACPFileStoredSession,
	#superclass : #GtLFileStoredSession,
	#category : #'Gt4Llm-ACP-Deprecated'
}

{ #category : #testing }
GtLACPFileStoredSession class >> isDeprecated [
	^ true
]

{ #category : #classes }
GtLACPFileStoredSession >> problemClass [
	"My old name's class, as before the move."

	^ GtLACPStoredSessionReadIssue
]
