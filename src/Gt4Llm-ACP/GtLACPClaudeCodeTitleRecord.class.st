"
Deprecated: use {{gtClass:GtLClaudeCodeTitleRecord}}. I am the earlier name of {{gtClass:GtLClaudeCodeTitleRecord}} in gt4llm, kept as its subclass so that code that names me keeps working; I will be removed in a later release.
"
Class {
	#name : #GtLACPClaudeCodeTitleRecord,
	#superclass : #GtLClaudeCodeTitleRecord,
	#category : #'Gt4Llm-ACP-Deprecated'
}

{ #category : #testing }
GtLACPClaudeCodeTitleRecord class >> isDeprecated [
	^ true
]

{ #category : #classes }
GtLACPClaudeCodeTitleRecord class >> titleRecordClass [
	"My old name's class, as before the move."

	^ GtLACPClaudeCodeTitleRecord
]
