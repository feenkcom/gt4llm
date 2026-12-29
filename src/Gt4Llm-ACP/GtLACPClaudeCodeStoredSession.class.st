"
Deprecated: use {{gtClass:GtLClaudeCodeStoredSession}}. I am the earlier name of {{gtClass:GtLClaudeCodeStoredSession}} in gt4llm, kept as its subclass so that code that names me keeps working; I will be removed in a later release.
"
Class {
	#name : #GtLACPClaudeCodeStoredSession,
	#superclass : #GtLClaudeCodeStoredSession,
	#category : #'Gt4Llm-ACP-Deprecated'
}

{ #category : #testing }
GtLACPClaudeCodeStoredSession class >> isDeprecated [
	^ true
]

{ #category : #'instance creation' }
GtLACPClaudeCodeStoredSession class >> storeClass [
	"on: aFile makes the store of the file's root by my old name too."
	^ GtLACPClaudeCodeSessionStore
]

{ #category : #classes }
GtLACPClaudeCodeStoredSession >> metadataRecordClass [
	"My old name's class, as before the move."

	^ GtLACPClaudeCodeTranscriptRecord
]

{ #category : #classes }
GtLACPClaudeCodeStoredSession >> problemClass [
	"My old name's class, as before the move."

	^ GtLACPStoredSessionReadIssue
]

{ #category : #classes }
GtLACPClaudeCodeStoredSession >> sourceClass [
	"My old name's class, as before the move."

	^ GtLACPStoredSessionSource
]
