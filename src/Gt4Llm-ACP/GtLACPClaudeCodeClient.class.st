"
Agent Client Protocol v1 integration for Glamorous Toolkit. See GtLACPExamples for executable usage. A loaded session takes the title of my stored session, else of the session a lookup of its id finds in the root my environment names, else in the user's own store; I read no whole store.
"
Class {
	#name : #GtLACPClaudeCodeClient,
	#superclass : #GtLACPClient,
	#instVars : [
		'storedSession'
	],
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
GtLACPClaudeCodeClient >> loadSession: anId in: aDirectory connection: aConnection [
	"The loaded session takes the stored title when the agent sends none: claude-agent-acp sends no title on session/load."

	| session |
	session := super
			loadSession: anId
			in: aDirectory
			connection: aConnection.
	(self storedTitleOfSessionId: anId)
		ifNotNil: [ :title | 
			(session updates
				anySatisfy: [ :update | update kind = 'session_info_update' and: [ update data includesKey: 'title' ] ])
				ifFalse: [ session conversationTitle: title ] ].
	^ session
]

{ #category : #accessing }
GtLACPClaudeCodeClient >> sessionCreationMetadataFor: aConnection [
	| filters claudeCode |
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
	claudeCode := {'emitRawSDKMessages' -> filters} asDictionary.
	self configuration sdkOptions
		ifNotEmpty: [ :options | claudeCode at: 'options' put: options copy ].
	^ {'claudeCode' -> claudeCode} asDictionary
]

{ #category : #loading }
GtLACPClaudeCodeClient >> storeNamedByEnvironment [
	| path |
	path := self configuration environment
			ifNotNil: [ :anEnvironment | anEnvironment at: 'CLAUDE_CONFIG_DIR' ifAbsent: [ nil ] ].
	^ path isEmptyOrNil
		ifTrue: [ nil ]
		ifFalse: [ GtLClaudeCodeSessionStore on: path asFileReference ]
]

{ #category : #accessing }
GtLACPClaudeCodeClient >> storedSession [
	^ storedSession
]

{ #category : #accessing }
GtLACPClaudeCodeClient >> storedSession: aStoredSession [
	storedSession := aStoredSession
]

{ #category : #loading }
GtLACPClaudeCodeClient >> storedTitleOfSessionId: anId [
	"The stored title of the session anId: my stored session's when it is that one, else what a lookup of the id finds (targeted: never a read of a whole store) in the root my environment names (CLAUDE_CONFIG_DIR), else in the user's own store (usersStore), as a client made without either loads; nil when none has it."

	| found |
	found := (storedSession notNil and: [ storedSession sessionId = anId ])
			ifTrue: [ storedSession ]
			ifFalse: [ (self storeNamedByEnvironment ifNil: [ self usersStore ])
					storedSessionWithId: anId
					ifAbsent: [ nil ] ].
	^ found ifNotNil: [ :aStoredSession | aStoredSession title ifEmpty: [ nil ] ]
]

{ #category : #loading }
GtLACPClaudeCodeClient >> usersStore [
	"The user's own store, for the title of a session loaded by a client made without a stored session and without a root (GtLACPStoredSessionExamples>>#noExampleReadsTheUsersStore lets only this method make it)."

	^ GtLClaudeCodeSessionStore forUser
]
