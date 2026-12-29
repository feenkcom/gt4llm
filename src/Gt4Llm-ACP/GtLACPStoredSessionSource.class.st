"
Deprecated: use {{gtClass:GtLStoredSessionSource}}. I am the earlier name of {{gtClass:GtLStoredSessionSource}} in gt4llm, kept as its subclass so that code that names me keeps working; I will be removed in a later release.
"
Class {
	#name : #GtLACPStoredSessionSource,
	#superclass : #GtLStoredSessionSource,
	#category : #'Gt4Llm-ACP-Deprecated'
}

{ #category : #testing }
GtLACPStoredSessionSource class >> isDeprecated [
	^ true
]
