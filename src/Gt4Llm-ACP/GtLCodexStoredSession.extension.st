Extension { #name : #GtLCodexStoredSession }

{ #category : #'*Gt4Llm-ACP' }
GtLCodexStoredSession >> newClient [
	^ store
		ifNil: [ GtLACPCodexClient new ]
		ifNotNil: [ :aStore | aStore newClient ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLCodexStoredSession >> noteOfLoadWithoutResume [
	"Codex continues by resume where the adapter offers it; an adapter without it loads the session by replay, as Load does, and the session says so."

	^ 'loaded by a replay (session/load): the Codex adapter cannot resume this session (session/resume), which would go on without a replay'
]
