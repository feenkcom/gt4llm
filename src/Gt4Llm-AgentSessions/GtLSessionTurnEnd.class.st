"
I am the end of a turn as the file records it, with its reason.

A turn is #completed by Codex's task_complete (with the turn's last message) or Claude Code's turn_duration (with the turn's duration), and #interrupted by Codex's turn_aborted.
"
Class {
	#name : #GtLSessionTurnEnd,
	#superclass : #GtLSessionEntry,
	#instVars : [
		'turnId',
		'reason',
		'lastMessage',
		'durationMs'
	],
	#category : #'Gt4Llm-AgentSessions-Entries'
}

{ #category : #visiting }
GtLSessionTurnEnd >> accept: aVisitor [
	^ self dispatchTo: aVisitor selector: #visitTurnEnd:
]

{ #category : #accessing }
GtLSessionTurnEnd >> durationMs [
	^ durationMs
]

{ #category : #accessing }
GtLSessionTurnEnd >> durationMs: anObject [
	durationMs := anObject
]

{ #category : #accessing }
GtLSessionTurnEnd >> lastMessage [
	^ lastMessage
]

{ #category : #accessing }
GtLSessionTurnEnd >> lastMessage: anObject [
	lastMessage := anObject
]

{ #category : #accessing }
GtLSessionTurnEnd >> reason [
	^ reason
]

{ #category : #accessing }
GtLSessionTurnEnd >> reason: anObject [
	reason := anObject
]

{ #category : #accessing }
GtLSessionTurnEnd >> summary [
	^ reason printString
]

{ #category : #accessing }
GtLSessionTurnEnd >> turnId [
	^ turnId
]

{ #category : #accessing }
GtLSessionTurnEnd >> turnId: anObject [
	turnId := anObject
]
