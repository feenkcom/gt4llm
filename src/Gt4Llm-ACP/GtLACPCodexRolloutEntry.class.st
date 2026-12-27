"
Deprecated: use GtLCodexRolloutLine. I am the earlier name of GtLCodexRolloutLine in gt4llm, kept as its subclass so that code that names me keeps working; I will be removed in a later release.
"
Class {
	#name : #GtLACPCodexRolloutEntry,
	#superclass : #GtLCodexRolloutLine,
	#category : #'Gt4Llm-ACP-Deprecated'
}

{ #category : #testing }
GtLACPCodexRolloutEntry class >> isDeprecated [
	^ true
]
