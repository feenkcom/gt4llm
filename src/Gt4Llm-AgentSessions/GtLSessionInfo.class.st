"
I am a fact about the session that its file states, such as the agent's version or the model.

{{gtMethod:GtLSessionInfo>>#name}} is #version, #agentColor or #slug (Claude Code), or #cwd, #version or #model (Codex). A decoder gives me only when the fact changes ({{gtClass:GtLSessionDecoder}}). A plain view of the conversation ({{gtMethod:GtLSessionEntries>>#conversationEntries}}) does not show me.
"
Class {
	#name : #GtLSessionInfo,
	#superclass : #GtLSessionEntry,
	#instVars : [
		'name',
		'value'
	],
	#category : #'Gt4Llm-AgentSessions-Entries'
}

{ #category : #visiting }
GtLSessionInfo >> accept: aVisitor [
	^ self dispatchTo: aVisitor selector: #visitInfo:
]

{ #category : #testing }
GtLSessionInfo >> isConversationEntry [
	^ false
]

{ #category : #testing }
GtLSessionInfo >> isInfoNamed: aSymbol [
	^ self name = aSymbol
]

{ #category : #accessing }
GtLSessionInfo >> name [
	^ name
]

{ #category : #accessing }
GtLSessionInfo >> name: anObject [
	name := anObject
]

{ #category : #accessing }
GtLSessionInfo >> summary [
	^ name , ' = ' , value printString
]

{ #category : #accessing }
GtLSessionInfo >> value [
	^ value
]

{ #category : #accessing }
GtLSessionInfo >> value: anObject [
	value := anObject
]
