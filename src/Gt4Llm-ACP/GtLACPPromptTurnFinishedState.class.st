"
I am the abstract state of a prompt turn that has ended: answered (completed, idle or replayed), cancelled, failed, disconnected or closed. A finished turn cannot be cancelled. When a turn ends by itself (complete, fail, close, disconnect or idle), its {{gtMethod:GtLACPPromptTurn>>#finishedAt}} is set and its pending permissions and questions are cancelled or abandoned; in any of my states the turn drops its Claude Code background work ({{gtMethod:GtLACPPromptTurn>>#state:}}).
"
Class {
	#name : #GtLACPPromptTurnFinishedState,
	#superclass : #GtLACPPromptTurnState,
	#category : #'Gt4Llm-ACP-Turn states'
}

{ #category : #testing }
GtLACPPromptTurnFinishedState class >> isAbstract [
	^ self == GtLACPPromptTurnFinishedState
]

{ #category : #testing }
GtLACPPromptTurnFinishedState >> isFinished [
	^ true
]
