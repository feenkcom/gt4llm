"
I am Claude Code's notice that a background task stopped or reported progress.

A background task is an Agent call run in the background, a background Bash command, a workflow or a monitor. Claude Code hands my notice to the model as a `<task-notification>` text, in a queued_command attachment ({{gtMethod:GtLSessionTaskNotification>>#source}} #queued) or a user record (#user).

{{gtMethod:GtLSessionTaskNotification>>#toolUseId}} links me to the call that started the task: the notice's own `<tool-use-id>`, else the call whose result named my task id (a Bash result's backgroundTaskId, a result's taskId, an Agent result's agentId). A status (completed, failed, killed, stopped) makes me final ({{gtMethod:GtLSessionTaskNotification>>#isFinal}}); without one I report a task that still runs. For an Agent task, {{gtMethod:GtLSessionTaskNotification>>#result}} is the sub-agent's final answer and subagentTokens its tokens.
"
Class {
	#name : #GtLSessionTaskNotification,
	#superclass : #GtLSessionEntry,
	#instVars : [
		'taskId',
		'toolUseId',
		'status',
		'taskSummary',
		'outputFile',
		'result',
		'subagentTokens',
		'toolUses',
		'durationMs',
		'source',
		'isLinkedByTag'
	],
	#category : #'Gt4Llm-AgentSessions-Entries'
}

{ #category : #visiting }
GtLSessionTaskNotification >> accept: aVisitor [
	^ self dispatchTo: aVisitor selector: #visitTaskNotification:
]

{ #category : #accessing }
GtLSessionTaskNotification >> durationMs [
	^ durationMs
]

{ #category : #accessing }
GtLSessionTaskNotification >> durationMs: anObject [
	durationMs := anObject
]

{ #category : #views }
GtLSessionTaskNotification >> gtResultFor: aView [
	<gtView>
	self resultText isEmpty ifTrue: [ ^ aView empty ].
	^ aView textEditor
		title: 'Result';
		priority: 1;
		question: 'What did the background task give: the sub-agent''s answer, else the task''s summary?';
		text: [ self resultText ]
]

{ #category : #testing }
GtLSessionTaskNotification >> isFailed [
	^ #('failed' 'killed' 'stopped' 'error') includes: status
]

{ #category : #testing }
GtLSessionTaskNotification >> isFinal [
	"Whether my task stopped: a notification without a status reports a task that still runs."
	^ status notNil
]

{ #category : #accessing }
GtLSessionTaskNotification >> isLinkedByTag [
	^ isLinkedByTag
]

{ #category : #accessing }
GtLSessionTaskNotification >> isLinkedByTag: anObject [
	isLinkedByTag := anObject
]

{ #category : #accessing }
GtLSessionTaskNotification >> outputFile [
	^ outputFile
]

{ #category : #accessing }
GtLSessionTaskNotification >> outputFile: anObject [
	outputFile := anObject
]

{ #category : #accessing }
GtLSessionTaskNotification >> result [
	^ result
]

{ #category : #accessing }
GtLSessionTaskNotification >> result: anObject [
	result := anObject
]

{ #category : #accessing }
GtLSessionTaskNotification >> resultText [
	"What the task gave: the sub-agent's answer, else the summary."
	^ result ifNil: [ taskSummary ifNil: [ '' ] ]
]

{ #category : #accessing }
GtLSessionTaskNotification >> source [
	^ source
]

{ #category : #accessing }
GtLSessionTaskNotification >> source: anObject [
	source := anObject
]

{ #category : #accessing }
GtLSessionTaskNotification >> status [
	^ status
]

{ #category : #accessing }
GtLSessionTaskNotification >> status: anObject [
	status := anObject
]

{ #category : #accessing }
GtLSessionTaskNotification >> subagentTokens [
	^ subagentTokens
]

{ #category : #accessing }
GtLSessionTaskNotification >> subagentTokens: anObject [
	subagentTokens := anObject
]

{ #category : #accessing }
GtLSessionTaskNotification >> summary [
	^ (status ifNil: [ 'running' ]) , ' ' , toolUseId printString , ' ' , (taskSummary ifNil: [ '' ])
]

{ #category : #accessing }
GtLSessionTaskNotification >> taskId [
	^ taskId
]

{ #category : #accessing }
GtLSessionTaskNotification >> taskId: anObject [
	taskId := anObject
]

{ #category : #accessing }
GtLSessionTaskNotification >> taskSummary [
	^ taskSummary
]

{ #category : #accessing }
GtLSessionTaskNotification >> taskSummary: anObject [
	taskSummary := anObject
]

{ #category : #accessing }
GtLSessionTaskNotification >> toolUseId [
	^ toolUseId
]

{ #category : #accessing }
GtLSessionTaskNotification >> toolUseId: anObject [
	toolUseId := anObject
]

{ #category : #accessing }
GtLSessionTaskNotification >> toolUses [
	^ toolUses
]

{ #category : #accessing }
GtLSessionTaskNotification >> toolUses: anObject [
	toolUses := anObject
]
