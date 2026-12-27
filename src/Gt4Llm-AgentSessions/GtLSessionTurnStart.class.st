"
I am the start of a turn as Codex records it (task_started), with the turn's id and the model's context window.

The Claude Code decoder makes none: there a turn starts with the user's prompt.
"
Class {
	#name : #GtLSessionTurnStart,
	#superclass : #GtLSessionEntry,
	#instVars : [
		'turnId',
		'contextWindow'
	],
	#category : #'Gt4Llm-AgentSessions-Entries'
}

{ #category : #visiting }
GtLSessionTurnStart >> accept: aVisitor [
	^ self dispatchTo: aVisitor selector: #visitTurnStart:
]

{ #category : #accessing }
GtLSessionTurnStart >> contextWindow [
	^ contextWindow
]

{ #category : #accessing }
GtLSessionTurnStart >> contextWindow: anObject [
	contextWindow := anObject
]

{ #category : #testing }
GtLSessionTurnStart >> isTurnStart [
	^ true
]

{ #category : #accessing }
GtLSessionTurnStart >> summary [
	^ turnId printString
]

{ #category : #accessing }
GtLSessionTurnStart >> turnId [
	^ turnId
]

{ #category : #accessing }
GtLSessionTurnStart >> turnId: anObject [
	turnId := anObject
]
