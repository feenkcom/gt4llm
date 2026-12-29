"
Deprecated: use {{gtClass:GtLStoredSession}}. I am the earlier name of {{gtClass:GtLStoredSession}} in gt4llm, kept as its subclass so that code that names me keeps working; I will be removed in a later release.
"
Class {
	#name : #GtLACPStoredSession,
	#superclass : #GtLStoredSession,
	#category : #'Gt4Llm-ACP-Deprecated'
}

{ #category : #testing }
GtLACPStoredSession class >> isDeprecated [
	^ true
]
