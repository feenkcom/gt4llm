"
I supply an in-memory ACP client to the Conversations creation menu examples.
"
Class {
	#name : #GtLACPConversationOverviewSessionRegistryForExamples,
	#superclass : #GtLACPSessionRegistry,
	#category : #'Gt4Llm-ACP-Examples'
}

{ #category : #accessing }
GtLACPConversationOverviewSessionRegistryForExamples >> sessionClients [
	^ {GtLACPClientDescriptor
			id: #GtLACPClaudeCodeClient
			name: 'Claude Code'
			factory: [ GtLACPSessionRegistryExamples new claudeClient ]}
]
