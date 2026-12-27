Extension { #name : #GtLCodexSessionStore }

{ #category : #'*Gt4Llm-ACP' }
GtLCodexSessionStore >> newClient [
	^ self configureClient: GtLACPCodexClient new
]
