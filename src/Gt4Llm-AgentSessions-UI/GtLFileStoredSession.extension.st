Extension { #name : #GtLFileStoredSession }

{ #category : #'*Gt4Llm-AgentSessions-UI' }
GtLFileStoredSession >> gtDefaultInspectorTool [
	"A stored session with a conversation file opens on its chat (GtLStoredSessionTool), then on its plain inspector views; one without a file only on those."

	self hasConversationFile ifFalse: [ ^ super gtDefaultInspectorTool ].
	^ GtPhlowCompositeTool new
		addTool: (GtLStoredSessionTool forStoredSession: self);
		addTool: super gtDefaultInspectorTool;
		name: self agentName , ': ' , self titleOrId
]
