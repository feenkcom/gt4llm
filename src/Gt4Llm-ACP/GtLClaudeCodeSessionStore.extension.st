Extension { #name : #GtLClaudeCodeSessionStore }

{ #category : #'*Gt4Llm-ACP' }
GtLClaudeCodeSessionStore >> newClient [
	^ self configureClient: GtLACPClaudeCodeClient new
]
