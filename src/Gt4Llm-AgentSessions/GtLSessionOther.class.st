"
I am content of a Claude Code answer that no decoder knows, kept so that nothing the agent wrote is lost silently.

{{gtMethod:GtLSessionOther>>#blockType}} is the type of the content block, or #empty for an assistant record with no content. A plain view of the conversation ({{gtMethod:GtLSessionEntries>>#conversationEntries}}) does not show me; the All entries view of {{gtClass:GtLSessionEntries}} does.
"
Class {
	#name : #GtLSessionOther,
	#superclass : #GtLSessionEntry,
	#instVars : [
		'recordType',
		'blockType'
	],
	#category : #'Gt4Llm-AgentSessions-Entries'
}

{ #category : #visiting }
GtLSessionOther >> accept: aVisitor [
	^ self dispatchTo: aVisitor selector: #visitOther:
]

{ #category : #accessing }
GtLSessionOther >> blockType [
	^ blockType
]

{ #category : #accessing }
GtLSessionOther >> blockType: anObject [
	blockType := anObject
]

{ #category : #testing }
GtLSessionOther >> isConversationEntry [
	^ false
]

{ #category : #accessing }
GtLSessionOther >> recordType [
	^ recordType
]

{ #category : #accessing }
GtLSessionOther >> recordType: anObject [
	recordType := anObject
]

{ #category : #accessing }
GtLSessionOther >> summary [
	^ recordType printString , ' ' , blockType printString
]
