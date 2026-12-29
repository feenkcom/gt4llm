"
Deprecated: use {{gtClass:GtLCodexSessionMetaRecord}}. I am the earlier name of {{gtClass:GtLCodexSessionMetaRecord}} in gt4llm, kept as its subclass so that code that names me keeps working; I will be removed in a later release.
"
Class {
	#name : #GtLACPCodexRolloutRecord,
	#superclass : #GtLCodexSessionMetaRecord,
	#category : #'Gt4Llm-ACP-Deprecated'
}

{ #category : #testing }
GtLACPCodexRolloutRecord class >> isDeprecated [
	^ true
]

{ #category : #classes }
GtLACPCodexRolloutRecord class >> problemClass [
	"My old name's class, as before the move."

	^ GtLACPStoredSessionReadIssue
]
