"
Deprecated: use {{gtClass:GtLStoredSessionQuery}}. I am the earlier name of {{gtClass:GtLStoredSessionQuery}} in gt4llm, kept as its subclass so that code that names me keeps working; I will be removed in a later release.
"
Class {
	#name : #GtLACPStoredSessionQuery,
	#superclass : #GtLStoredSessionQuery,
	#category : #'Gt4Llm-ACP-Deprecated'
}

{ #category : #testing }
GtLACPStoredSessionQuery class >> isDeprecated [
	^ true
]
