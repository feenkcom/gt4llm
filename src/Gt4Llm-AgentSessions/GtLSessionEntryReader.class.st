"
I read one session file into entries, a bounded number of bytes at a time, as the agent appends to it.

I join the two halves of reading: a {{gtClass:GtLJsonLinesReader}} gives the records appended since my last call, and my decoder ({{gtClass:GtLSessionDecoder}}, the file's format) turns them into entries ({{gtClass:GtLSessionEntry}}).
- {{gtMethod:GtLSessionEntryReader>>#nextBatchMaxBytes:}} reads at most that many bytes and answers a {{gtClass:GtLSessionEntryBatch}}: what a consumer that follows a growing file applies to its model.
- {{gtMethod:GtLSessionEntryReader>>#readAll}} reads to the end, with the same code, and collects the batches in a {{gtClass:GtLSessionEntries}}. It is a one-shot read: it also reads a last line without its newline, so do not follow the file with the same reader afterwards.
- {{gtMethod:GtLSessionEntryReader class>>#claudeCodeOn:}} and {{gtMethod:GtLSessionEntryReader class>>#codexOn:}} make a reader of a format; a stored session gives one with {{gtMethod:GtLFileStoredSession>>#newEntryReader}}.

I take no lock and announce nothing: the consumer calls me from its own process and applies each batch under its own lock, if it has one. A record that cannot be decoded is a #decode problem of its line ({{gtClass:GtLReadProblem}}) and changes nothing for the records after it ({{gtMethod:GtLSessionDecoder>>#forgetRecord}}). In the example below, lines 1 and 3 fail to decode: the facts and the usage they held come from the next records that hold them (lines 2 and 4).

{{gtExample:GtLSessionReadingExamples>>#aRecordThatFailsToDecodeChangesNothingForTheRecordsAfterIt|codeExpanded=false|previewExpanded=true|previewShow=#gtEntriesFor:|previewHeight=180}}
"
Class {
	#name : #GtLSessionEntryReader,
	#superclass : #Object,
	#instVars : [
		'lines',
		'decoder'
	],
	#category : #'Gt4Llm-AgentSessions-Reading'
}

{ #category : #'instance creation' }
GtLSessionEntryReader class >> claudeCodeOn: aFile [
	^ self on: aFile decoder: GtLClaudeCodeDecoder new
]

{ #category : #'instance creation' }
GtLSessionEntryReader class >> codexOn: aFile [
	^ self on: aFile decoder: GtLCodexDecoder new
]

{ #category : #'instance creation' }
GtLSessionEntryReader class >> on: aFile decoder: aDecoder [
	^ self new setLines: (GtLJsonLinesReader on: aFile) decoder: aDecoder
]

{ #category : #private }
GtLSessionEntryReader >> batchOfLines: aLineBatch [
	"Each record is decoded on its own: one whose fields have an unexpected type is a #decode problem of its line, what it changed of the decoder's state is undone, and the other records of the batch are kept."

	| aBatch |
	aBatch := GtLSessionEntryBatch fromLines: aLineBatch.
	aLineBatch isRestart ifTrue: [ decoder reset ].
	aLineBatch
		recordsDo: [ :aRecord :aLine :anOffset | 
			aBatch
				decodeLine: aLine
				offset: anOffset
				with: [ [ decoder
						decode: aRecord
						line: aLine
						offset: anOffset
						into: aBatch ] ifCurtailed: [ decoder forgetRecord ] ] ].
	^ aBatch
]

{ #category : #accessing }
GtLSessionEntryReader >> chunkSize [
	^ lines chunkSize
]

{ #category : #accessing }
GtLSessionEntryReader >> chunkSize: anInteger [
	lines chunkSize: anInteger
]

{ #category : #accessing }
GtLSessionEntryReader >> chunksRead [
	^ lines chunksRead
]

{ #category : #accessing }
GtLSessionEntryReader >> decoder [
	^ decoder
]

{ #category : #accessing }
GtLSessionEntryReader >> file [
	^ lines file
]

{ #category : #accessing }
GtLSessionEntryReader >> formatName [
	^ decoder formatName
]

{ #category : #views }
GtLSessionEntryReader >> gtReadingFor: aView [
	<gtView>
	^ aView forward
		title: 'Reading';
		priority: 10;
		question: 'How far has this reader read its session file, how much is left, and has the file changed since?';
		object: [ lines ];
		view: #gtReadingFor:
]

{ #category : #testing }
GtLSessionEntryReader >> isAtEnd [
	^ lines isAtEnd
]

{ #category : #accessing }
GtLSessionEntryReader >> lines [
	^ lines
]

{ #category : #reading }
GtLSessionEntryReader >> nextBatchMaxBytes: aSize [
	^ self batchOfLines: (lines nextBatchMaxBytes: aSize)
]

{ #category : #accessing }
GtLSessionEntryReader >> offset [
	"How far I read, in bytes."
	^ lines offset
]

{ #category : #accessing }
GtLSessionEntryReader >> pendingBytes [
	^ lines pendingBytes
]

{ #category : #printing }
GtLSessionEntryReader >> printOn: aStream [
	aStream
		nextPutAll: 'entry reader (';
		nextPutAll: self formatName;
		nextPutAll: ') of ';
		nextPutAll: (self file ifNil: [ 'no file' ] ifNotNil: [ :aFile | aFile fullName ]);
		nextPutAll: ', read to byte ';
		print: self offset
]

{ #category : #reading }
GtLSessionEntryReader >> readAll [
	"The one-shot read: everything appended since the last call, as a GtLSessionEntries; a last line without its newline is read too (or is a #torn problem). A file that cannot be opened or read is one #unreadable problem."

	| aContent |
	aContent := GtLSessionEntries on: self.
	[ [ | aBatch |
	aBatch := self nextBatchMaxBytes: lines chunkSize.
	aContent addBatch: aBatch.
	aBatch bytes > 0 and: [ self isAtEnd not ] ] whileTrue.
	lines pendingBytes > 0
		ifTrue: [ aContent addBatch: (self batchOfLines: lines flushPending) ] ]
		on: FileException , FileSystemError
		do: [ :anError | 
			aContent
				addProblem: (GtLReadProblem
						kind: #unreadable
						description: 'The file cannot be opened or read'
						line: nil
						offset: nil
						size: nil) ].
	^ aContent
]

{ #category : #accessing }
GtLSessionEntryReader >> remainingBytes [
	"What is left to read, in bytes."
	^ lines remainingBytes
]

{ #category : #initialization }
GtLSessionEntryReader >> setLines: aLinesReader decoder: aDecoder [
	lines := aLinesReader.
	decoder := aDecoder
]
