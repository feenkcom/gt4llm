"
Deprecated: use {{gtClass:GtLCodexSessionStore}}. I am the earlier name of {{gtClass:GtLCodexSessionStore}} in gt4llm, kept as its subclass so that code that names me keeps working; I will be removed in a later release.

My class side defines only {{gtMethod:GtLACPCodexSessionStore class>>#new}} and {{gtMethod:GtLACPCodexSessionStore class>>#isDeprecated}}: my {{gtMethod:GtLACPCodexSessionStore class>>#new}} answers the user's store ({{gtMethod:GtLSessionStore class>>#forUser}}), for the scripts that send it, where the layer's {{gtMethod:Behavior>>#new}} answers a store without a root. The layer's other factories ({{gtMethod:GtLSessionStore class>>#on:}}, {{gtMethod:GtLSessionStore class>>#forUser}}) do not send {{gtMethod:GtLACPCodexSessionStore class>>#new}}, so under my name they give what they say: never the user's store by {{gtMethod:GtLSessionStore class>>#on:}}.
"
Class {
	#name : #GtLACPCodexSessionStore,
	#superclass : #GtLCodexSessionStore,
	#category : #'Gt4Llm-ACP-Deprecated'
}

{ #category : #testing }
GtLACPCodexSessionStore class >> isDeprecated [
	^ true
]

{ #category : #'instance creation' }
GtLACPCodexSessionStore class >> new [
	"Released scripts and pages read the user's sessions with `GtLACPCodexSessionStore new read`."

	^ self forUser
]

{ #category : #classes }
GtLACPCodexSessionStore >> compressedRolloutRecordClass [
	"My old name's class, as before the move."

	^ GtLACPCodexCompressedRolloutRecord
]

{ #category : #classes }
GtLACPCodexSessionStore >> indexRecordClass [
	"My old name's class, as before the move."

	^ GtLACPCodexIndexRecord
]

{ #category : #classes }
GtLACPCodexSessionStore >> problemClass [
	"My old name's class, as before the move."

	^ GtLACPStoredSessionReadIssue
]

{ #category : #classes }
GtLACPCodexSessionStore >> queryClass [
	"My old name's class, as before the move."

	^ GtLACPStoredSessionQuery
]

{ #category : #classes }
GtLACPCodexSessionStore >> sessionMetaRecordClass [
	"My old name's class, as before the move."

	^ GtLACPCodexRolloutRecord
]

{ #category : #classes }
GtLACPCodexSessionStore >> sourceClass [
	"My old name's class, as before the move."

	^ GtLACPStoredSessionSource
]

{ #category : #accessing }
GtLACPCodexSessionStore >> storedSessionClass [
	"The sessions of a store made by my old name have the old name too."
	^ GtLACPCodexStoredSession
]
