"
I am a memory file store for examples whose files can be written but not opened for reading, as a file the user may not read: an example shows with me what reading such a file gives ({{gtMethod:GtLSessionFixtures>>#unopenableFileWithRecords:}}).
"
Class {
	#name : #GtLUnopenableMemoryStore,
	#superclass : #MemoryStore,
	#category : #'Gt4Llm-AgentSessions-Examples-Support'
}

{ #category : #private }
GtLUnopenableMemoryStore >> basicOpen: aPath writable: aBoolean [
	aBoolean ifFalse: [ ^ FileDoesNotExistException signal: aPath printString ].
	^ super basicOpen: aPath writable: aBoolean
]
