"
Agent Client Protocol v1 integration for Glamorous Toolkit. See GtLACPExamples for executable usage.
"
Class {
	#name : #GtLACPClaudeCodeClient,
	#superclass : #GtLACPClient,
	#category : #'Gt4Llm-ACP-Core'
}

{ #category : #accessing }
GtLACPClaudeCodeClient >> defaultConfiguration [
 ^ GtLACPClaudeCodeClientConfiguration new
]

{ #category : #accessing }
GtLACPClaudeCodeClient >> displayName [
 ^ 'Claude Code'
]

{ #category : #loading }
GtLACPClaudeCodeClient >> loadSession: anId in: aDirectory [
	| session store |
	session := super loadSession: anId in: aDirectory.
	store := GtLACPClaudeCodeSessionStore new.
	self configuration environment
		at: 'CLAUDE_CONFIG_DIR'
		ifPresent: [ :path | store rootDirectory: (path ifEmpty: [ FileLocator home / '.claude' ]) ].
	store read
		sessionWithId: anId
		ifPresent: [ :storedSession | 
			storedSession title
				ifNotEmpty: [ :title | 
					(session updates
						anySatisfy: [ :update | update kind = 'session_info_update' and: [ update data includesKey: 'title' ] ])
						ifFalse: [ session conversationTitle: title ] ] ]
		ifAbsent: [  ].
	^ session
]

{ #category : #accessing }
GtLACPClaudeCodeClient >> sessionCreationMetadataFor: aConnection [
	| filters |
	(aConnection agentInfo at: 'name' ifAbsent: [ nil ])
		= '@agentclientprotocol/claude-agent-acp'
		ifFalse: [ ^ super sessionCreationMetadataFor: aConnection ].
	filters := #('background_tasks_changed' 'session_state_changed' 'task_notification')
			collect: [ :subtype | 
				{'type' -> 'system'.
					'subtype' -> subtype} asDictionary ].
	filters := filters
			copyWith: {'type' -> 'result'.
					'origin' -> 'task-notification'} asDictionary.
	^ {'claudeCode' -> {'emitRawSDKMessages' -> filters} asDictionary} asDictionary
]
