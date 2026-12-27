Extension { #name : #GtLClaudeCodeSubagentSession }

{ #category : #'*Gt4Llm-ACP' }
GtLClaudeCodeSubagentSession >> checkedDirectory [
	"Continue and Load go on with a conversation; my id is my parent's conversation, and my entries are only my own part of it."
	^ self error: 'A sub-agent is part of the conversation of its parent session ' , self sessionId printString , ': continue or load that session'
]

{ #category : #'*Gt4Llm-ACP' }
GtLClaudeCodeSubagentSession >> continueScript [
	^ nil
]

{ #category : #'*Gt4Llm-ACP' }
GtLClaudeCodeSubagentSession >> gtContinueFor: anAction [
	"A sub-agent belongs to its parent's conversation: Continue that session."
	<gtAction>
	^ anAction noAction
]

{ #category : #'*Gt4Llm-ACP' }
GtLClaudeCodeSubagentSession >> gtLoadFor: anAction [
	"A sub-agent belongs to its parent's conversation: Load that session."
	<gtAction>
	^ anAction noAction
]

{ #category : #'*Gt4Llm-ACP' }
GtLClaudeCodeSubagentSession >> loadSessionScript [
	^ nil
]
