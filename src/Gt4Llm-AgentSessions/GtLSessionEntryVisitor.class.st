"
I visit session entries, with one visit method per kind of entry.

A consumer turns entries into its own model (a conversation, a view) by subclassing me and overriding the visit methods of the kinds it takes; {{gtMethod:GtLSessionEntryVisitor>>#visitAll:}} visits a collection of entries. Every visit method falls back to {{gtMethod:GtLSessionEntryVisitor>>#visitEntry:}}, which does nothing, so a kind of entry added later breaks no consumer.

A consumer need not subclass me: an entry dispatches to any object ({{gtMethod:GtLSessionEntry>>#dispatchTo:selector:}}), calling the visit method of its kind when the object has it and visitEntry: otherwise, so such an object must have visitEntry:.
"
Class {
	#name : #GtLSessionEntryVisitor,
	#superclass : #Object,
	#category : #'Gt4Llm-AgentSessions-Entries'
}

{ #category : #visiting }
GtLSessionEntryVisitor >> visitAll: theEntries [
	theEntries do: [ :each | each accept: self ]
]

{ #category : #visiting }
GtLSessionEntryVisitor >> visitAnswer: anEntry [
	^ self visitEntry: anEntry
]

{ #category : #visiting }
GtLSessionEntryVisitor >> visitCompaction: anEntry [
	^ self visitEntry: anEntry
]

{ #category : #visiting }
GtLSessionEntryVisitor >> visitEntry: anEntry [
	^ nil
]

{ #category : #visiting }
GtLSessionEntryVisitor >> visitInfo: anEntry [
	^ self visitEntry: anEntry
]

{ #category : #visiting }
GtLSessionEntryVisitor >> visitNote: anEntry [
	^ self visitEntry: anEntry
]

{ #category : #visiting }
GtLSessionEntryVisitor >> visitOther: anEntry [
	^ self visitEntry: anEntry
]

{ #category : #visiting }
GtLSessionEntryVisitor >> visitPrompt: anEntry [
	^ self visitEntry: anEntry
]

{ #category : #visiting }
GtLSessionEntryVisitor >> visitSubagentLink: anEntry [
	^ self visitEntry: anEntry
]

{ #category : #visiting }
GtLSessionEntryVisitor >> visitTaskNotification: anEntry [
	^ self visitEntry: anEntry
]

{ #category : #visiting }
GtLSessionEntryVisitor >> visitThought: anEntry [
	^ self visitEntry: anEntry
]

{ #category : #visiting }
GtLSessionEntryVisitor >> visitTitle: anEntry [
	^ self visitEntry: anEntry
]

{ #category : #visiting }
GtLSessionEntryVisitor >> visitToolResult: anEntry [
	^ self visitEntry: anEntry
]

{ #category : #visiting }
GtLSessionEntryVisitor >> visitToolUse: anEntry [
	^ self visitEntry: anEntry
]

{ #category : #visiting }
GtLSessionEntryVisitor >> visitTurnEnd: anEntry [
	^ self visitEntry: anEntry
]

{ #category : #visiting }
GtLSessionEntryVisitor >> visitTurnStart: anEntry [
	^ self visitEntry: anEntry
]

{ #category : #visiting }
GtLSessionEntryVisitor >> visitUsage: anEntry [
	^ self visitEntry: anEntry
]
