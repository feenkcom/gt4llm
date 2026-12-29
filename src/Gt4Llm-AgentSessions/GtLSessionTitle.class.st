"
I am a title the file gives its session, with its kind.

My kind: #custom (a title the user gave), #ai (one Claude Code generated), #agentName (a record's agentName field, Claude Code), #summary (a summary, with {{gtMethod:GtLSessionTitle>>#leafUuid}}, the record it summarizes), #lastPrompt (Claude Code's last-prompt record) or #threadName (Codex's thread name). Which title a session shows is decided by its title rule ({{gtMethod:GtLSessionEntries>>#title}}), which takes #custom, #threadName, #ai and #summary, never #agentName or #lastPrompt.
"
Class {
	#name : #GtLSessionTitle,
	#superclass : #GtLSessionEntry,
	#instVars : [
		'kind',
		'text',
		'leafUuid'
	],
	#category : #'Gt4Llm-AgentSessions-Entries'
}

{ #category : #visiting }
GtLSessionTitle >> accept: aVisitor [
	^ self dispatchTo: aVisitor selector: #visitTitle:
]

{ #category : #testing }
GtLSessionTitle >> isTitleOfKind: aSymbol [
	^ self kind = aSymbol
]

{ #category : #accessing }
GtLSessionTitle >> kind [
	^ kind
]

{ #category : #accessing }
GtLSessionTitle >> kind: anObject [
	kind := anObject
]

{ #category : #accessing }
GtLSessionTitle >> leafUuid [
	^ leafUuid
]

{ #category : #accessing }
GtLSessionTitle >> leafUuid: anObject [
	leafUuid := anObject
]

{ #category : #accessing }
GtLSessionTitle >> summary [
	^ kind , ': ' , text printString
]

{ #category : #accessing }
GtLSessionTitle >> text [
	^ text
]

{ #category : #accessing }
GtLSessionTitle >> text: anObject [
	text := anObject
]
