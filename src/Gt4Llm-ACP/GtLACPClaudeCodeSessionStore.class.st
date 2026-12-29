"
Deprecated: use {{gtClass:GtLClaudeCodeSessionStore}}. I am the earlier name of {{gtClass:GtLClaudeCodeSessionStore}} in gt4llm, kept as its subclass so that code that names me keeps working; I will be removed in a later release.

My class side defines only {{gtMethod:GtLACPClaudeCodeSessionStore class>>#new}} and {{gtMethod:GtLACPClaudeCodeSessionStore class>>#isDeprecated}}: my {{gtMethod:GtLACPClaudeCodeSessionStore class>>#new}} answers the user's store ({{gtMethod:GtLSessionStore class>>#forUser}}), for the scripts that send it, where the layer's {{gtMethod:Behavior>>#new}} answers a store without a root. The layer's other factories ({{gtMethod:GtLSessionStore class>>#on:}}, {{gtMethod:GtLSessionStore class>>#forUser}}, {{gtMethod:GtLClaudeCodeSessionStore class>>#onFileOf:}}) do not send {{gtMethod:GtLACPClaudeCodeSessionStore class>>#new}}, so under my name they give what they say: never the user's store by {{gtMethod:GtLSessionStore class>>#on:}} or {{gtMethod:GtLClaudeCodeSessionStore class>>#onFileOf:}}.
"
Class {
	#name : #GtLACPClaudeCodeSessionStore,
	#superclass : #GtLClaudeCodeSessionStore,
	#category : #'Gt4Llm-ACP-Deprecated'
}

{ #category : #testing }
GtLACPClaudeCodeSessionStore class >> isDeprecated [
	^ true
]

{ #category : #'instance creation' }
GtLACPClaudeCodeSessionStore class >> new [
	"Released scripts and pages read the user's sessions with `GtLACPClaudeCodeSessionStore new read`."

	^ self forUser
]

{ #category : #classes }
GtLACPClaudeCodeSessionStore >> problemClass [
	"My old name's class, as before the move."

	^ GtLACPStoredSessionReadIssue
]

{ #category : #classes }
GtLACPClaudeCodeSessionStore >> queryClass [
	"My old name's class, as before the move."

	^ GtLACPStoredSessionQuery
]

{ #category : #classes }
GtLACPClaudeCodeSessionStore >> sourceClass [
	"My old name's class, as before the move."

	^ GtLACPStoredSessionSource
]

{ #category : #accessing }
GtLACPClaudeCodeSessionStore >> storedSessionClass [
	"The sessions of a store made by my old name have the old name too, so released code that checks their class keeps working."
	^ GtLACPClaudeCodeStoredSession
]
