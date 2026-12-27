"
I link a tool call to the sub-agent it started.

The Claude Code decoder makes me in three cases:
- the result of an Agent or Task call that names its agent (toolUseResult agentId), with the agent's description, status, tokens, tool uses and duration; {{gtMethod:GtLSessionSubagentLink>>#isAsync}} when it runs in the background;
- the result of a Workflow call: status #workflowRun, and my agentId is the run's id;
- the start of a side chain, a sub-agent kept inline in the session's file: status #inline, not shown in a plain view of the conversation ({{gtMethod:GtLSessionEntries>>#conversationEntries}}); the call is the decoder's best match and may be nil ({{gtClass:GtLClaudeCodeDecoder}}).

A sub-agent with a file of its own (a sidecar) names its call itself too ({{gtMethod:GtLClaudeCodeSubagentSession>>#toolUseId}}), unless it is one of a workflow's agents. A Codex sub-agent is a thread of its own ({{gtMethod:GtLCodexStoredSession>>#subagentSessions}}), not linked by an entry.

{{gtMethod:GtLSessionSubagentLink>>#totalTokens}} is Claude Code's figure for the sub-agent: the tokens of its last request, its final context, not all it used.
"
Class {
	#name : #GtLSessionSubagentLink,
	#superclass : #GtLSessionEntry,
	#instVars : [
		'toolUseId',
		'agentId',
		'description',
		'status',
		'totalTokens',
		'isAsync',
		'toolUses',
		'durationMs'
	],
	#category : #'Gt4Llm-AgentSessions-Entries'
}

{ #category : #visiting }
GtLSessionSubagentLink >> accept: aVisitor [
	^ self dispatchTo: aVisitor selector: #visitSubagentLink:
]

{ #category : #accessing }
GtLSessionSubagentLink >> agentId [
	^ agentId
]

{ #category : #accessing }
GtLSessionSubagentLink >> agentId: anObject [
	agentId := anObject
]

{ #category : #accessing }
GtLSessionSubagentLink >> description [
	^ description
]

{ #category : #accessing }
GtLSessionSubagentLink >> description: anObject [
	description := anObject
]

{ #category : #accessing }
GtLSessionSubagentLink >> durationMs [
	^ durationMs
]

{ #category : #accessing }
GtLSessionSubagentLink >> durationMs: anObject [
	durationMs := anObject
]

{ #category : #accessing }
GtLSessionSubagentLink >> isAsync [
	^ isAsync
]

{ #category : #accessing }
GtLSessionSubagentLink >> isAsync: anObject [
	isAsync := anObject
]

{ #category : #testing }
GtLSessionSubagentLink >> isConversationEntry [
	^ self status ~= #inline
]

{ #category : #testing }
GtLSessionSubagentLink >> isSubagentLink [
	^ true
]

{ #category : #accessing }
GtLSessionSubagentLink >> status [
	^ status
]

{ #category : #accessing }
GtLSessionSubagentLink >> status: anObject [
	status := anObject
]

{ #category : #accessing }
GtLSessionSubagentLink >> summary [
	^ toolUseId printString , ' -> ' , agentId printString
]

{ #category : #accessing }
GtLSessionSubagentLink >> toolUseId [
	^ toolUseId
]

{ #category : #accessing }
GtLSessionSubagentLink >> toolUseId: anObject [
	toolUseId := anObject
]

{ #category : #accessing }
GtLSessionSubagentLink >> toolUses [
	^ toolUses
]

{ #category : #accessing }
GtLSessionSubagentLink >> toolUses: anObject [
	toolUses := anObject
]

{ #category : #accessing }
GtLSessionSubagentLink >> totalTokens [
	"Claude Code's per-sub-agent tokens (the Agent result's totalTokens): the input, cache and output tokens of the sub-agent's last request, so its final context, not what it used in all."
	^ totalTokens
]

{ #category : #accessing }
GtLSessionSubagentLink >> totalTokens: anObject [
	totalTokens := anObject
]
