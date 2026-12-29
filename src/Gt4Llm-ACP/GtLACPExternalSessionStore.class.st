"
Deprecated: use {{gtClass:GtLSessionStore}}. I am the earlier name of {{gtClass:GtLSessionStore}} in gt4llm, kept as its subclass so that code that names me keeps working; I will be removed in a later release.
"
Class {
	#name : #GtLACPExternalSessionStore,
	#superclass : #GtLSessionStore,
	#category : #'Gt4Llm-ACP-Deprecated'
}

{ #category : #testing }
GtLACPExternalSessionStore class >> isDeprecated [
	^ true
]

{ #category : #classes }
GtLACPExternalSessionStore >> problemClass [
	"My old name's class, as before the move."

	^ GtLACPStoredSessionReadIssue
]

{ #category : #classes }
GtLACPExternalSessionStore >> queryClass [
	"My old name's class, as before the move."

	^ GtLACPStoredSessionQuery
]

{ #category : #classes }
GtLACPExternalSessionStore >> sourceClass [
	"My old name's class, as before the move."

	^ GtLACPStoredSessionSource
]
