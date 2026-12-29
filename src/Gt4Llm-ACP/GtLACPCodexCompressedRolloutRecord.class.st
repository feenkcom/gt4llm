"
Deprecated: use {{gtClass:GtLCodexCompressedRolloutRecord}}. I am the earlier name of {{gtClass:GtLCodexCompressedRolloutRecord}} in gt4llm, kept as its subclass so that code that names me keeps working; I will be removed in a later release.
"
Class {
	#name : #GtLACPCodexCompressedRolloutRecord,
	#superclass : #GtLCodexCompressedRolloutRecord,
	#category : #'Gt4Llm-ACP-Deprecated'
}

{ #category : #testing }
GtLACPCodexCompressedRolloutRecord class >> isDeprecated [
	^ true
]

{ #category : #classes }
GtLACPCodexCompressedRolloutRecord class >> problemClass [
	"My old name's class, as before the move."

	^ GtLACPStoredSessionReadIssue
]
