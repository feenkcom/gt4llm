"
Deprecated: use {{gtClass:GtLClaudeCodeMetadataRecord}}. I am the earlier name of {{gtClass:GtLClaudeCodeMetadataRecord}} in gt4llm, kept as its subclass so that code that names me keeps working; I will be removed in a later release.
"
Class {
	#name : #GtLACPClaudeCodeTranscriptRecord,
	#superclass : #GtLClaudeCodeMetadataRecord,
	#category : #'Gt4Llm-ACP-Deprecated'
}

{ #category : #testing }
GtLACPClaudeCodeTranscriptRecord class >> isDeprecated [
	^ true
]

{ #category : #classes }
GtLACPClaudeCodeTranscriptRecord class >> titleRecordClass [
	"My old name's class, as before the move."

	^ GtLACPClaudeCodeTitleRecord
]
