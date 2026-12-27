"
I read a JSON Lines file that grows, one JSON object per line, from where I stopped.

I am the line half of reading a session file; a {{gtClass:GtLSessionDecoder}} is the format half. Each call of {{gtMethod:GtLJsonLinesReader>>#nextBatchMaxBytes:}} reads only the bytes appended since the last one, at most the given number, in chunks of {{gtMethod:GtLJsonLinesReader>>#chunkSize}}, and answers a {{gtClass:GtLJsonLinesBatch}}. I take no lock and announce nothing: one reader per file, and the caller decides where the batch goes.

My rules:
- Lines are split by a {{gtClass:GtLLineSplitter}}, the one line rule of the layer: a last line without its newline waits as bytes until the newline comes ({{gtMethod:GtLJsonLinesReader>>#pendingBytes}}), so a UTF-8 character split between chunks is never decoded in halves, and a line of many chunks is joined once. A one-shot read ends with {{gtMethod:GtLJsonLinesReader>>#flushPending}}, which reads that last line too.
- Each line is decoded from UTF-8 and parsed on its own; a bad line is one {{gtClass:GtLReadProblem}}, never a failed read. A CR before the LF is dropped and empty lines are skipped.
- A file that got shorter, or whose first bytes changed (it was replaced), is read again from its start, and the batch says so.
- A call on a file whose size and modification time are those of my last read to the end does not open it; a file that does not exist (yet), or no file (that of a stored session without one), gives an unchanged batch.

{{gtMethod:GtLJsonLinesReader class>>#batchOfBytes:}} parses bytes already in memory by the same rules, for the detail views of a stored session ({{gtMethod:GtLFileStoredSession>>#allRecords}}); {{gtMethod:GtLJsonLinesReader class>>#batchOfLine:}} parses one line as {{gtClass:GtLByteLines}} gives it, for the Codex store's read of its index and of rollout headers. Listing a Claude Code session and finding a title parse their few lines on their own.
"
Class {
	#name : #GtLJsonLinesReader,
	#superclass : #Object,
	#instVars : [
		'file',
		'offset',
		'chunksRead',
		'firstBytes',
		'fileSize',
		'fileModification',
		'lineNumber',
		'chunkSize',
		'splitter'
	],
	#category : #'Gt4Llm-AgentSessions-Reading'
}

{ #category : #'instance creation' }
GtLJsonLinesReader class >> batchOfBytes: theBytes [
	"Every line of the bytes, parsed as a reader does, the last one even without its newline (GtLFileStoredSession>>#parseRecords and GtLSessionStore>>#readJsonLines:limit:do: use it)."
	| aReader aBatch aLast |
	aReader := self new setFile: nil.
	aBatch := GtLJsonLinesBatch new.
	aReader addBytes: theBytes into: aBatch.
	aLast := aReader flushPending.
	aLast recordsDo: [ :aRecord :aLine :anOffset | aBatch addRecord: aRecord line: aLine offset: anOffset ].
	aLast problems do: [ :each | aBatch addProblem: each ].
	^ aBatch
]

{ #category : #'instance creation' }
GtLJsonLinesReader class >> batchOfLine: theBytes [
	"One line whose newline was cut off (as GtLByteLines gives it), parsed as a whole line: a bad line is a problem of a line (#json, #notObject, #utf8), never of a torn last line. An empty line gives nothing."

	| aBatch |
	aBatch := GtLJsonLinesBatch new.
	(self new setFile: nil) addBytes: theBytes , #[10] into: aBatch.
	^ aBatch
]

{ #category : #accessing }
GtLJsonLinesReader class >> firstBytesSize [
	^ 1024
]

{ #category : #'instance creation' }
GtLJsonLinesReader class >> on: aFile [
	^ self new setFile: aFile
]

{ #category : #reading }
GtLJsonLinesReader >> addBytes: theBytes into: aBatch [
	"Each line the bytes complete is parsed into aBatch; a torn last line waits in my splitter (GtLLineSplitter) for its newline. An empty line is counted, not parsed."

	splitter
		addBytes: theBytes
		do: [ :aLine :anOffset | 
			lineNumber := lineNumber + 1.
			aLine ifNotEmpty: [ self parseLine: aLine offset: anOffset into: aBatch ] ]
]

{ #category : #accessing }
GtLJsonLinesReader >> chunkSize [
	^ chunkSize
]

{ #category : #accessing }
GtLJsonLinesReader >> chunkSize: anInteger [
	chunkSize := anInteger
]

{ #category : #accessing }
GtLJsonLinesReader >> chunksRead [
	"How many chunks I read since I was made."
	^ chunksRead ifNil: [ 0 ]
]

{ #category : #accessing }
GtLJsonLinesReader >> file [
	^ file
]

{ #category : #testing }
GtLJsonLinesReader >> fileExists [
	"Whether my file is there to read. A reader of no file, as of a stored session that has none, reads as a reader of a file that does not exist."

	^ file notNil and: [ file exists ]
]

{ #category : #accessing }
GtLJsonLinesReader >> firstBytes [
	"The first bytes of my file, kept to tell a replacement from an append."
	^ firstBytes
]

{ #category : #reading }
GtLJsonLinesReader >> flushPending [
	"The end of a one-shot read: a last line without its newline is parsed as a line; when it is no JSON object it is a #torn problem. A reader that follows a growing file never flushes: the rest of the line may still come."

	| aBatch |
	aBatch := GtLJsonLinesBatch new.
	splitter
		flushDo: [ :aLine :anOffset | 
			| aCount |
			lineNumber := lineNumber + 1.
			aCount := aBatch problems size.
			self parseLine: aLine offset: anOffset into: aBatch.
			aBatch problems size > aCount
				ifTrue: [ aBatch problems
						at: aBatch problems size
						put: (GtLReadProblem
								kind: #torn
								description: 'the last line has no newline and is no JSON object'
								line: lineNumber
								offset: anOffset
								size: aLine size) ] ].
	^ aBatch
]

{ #category : #views }
GtLJsonLinesReader >> gtReadingFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Reading';
		priority: 10;
		question: 'How far has this reader read its file (byte offset, lines, chunks), how much is left, is a torn last line waiting for its newline, and has the file changed since?';
		items: [ {'File' -> file.
				'File size' -> (self fileExists ifTrue: [ file size ] ifFalse: [ 'no file' ]).
				'Offset' -> offset.
				'Lines read' -> lineNumber.
				'Remaining bytes' -> self remainingBytes.
				'Torn last line (bytes)' -> self pendingBytes.
				'Line splitter' -> splitter.
				'Chunks read' -> self chunksRead.
				'Chunk size' -> chunkSize.
				'Changed since the last read to the end' -> self hasChanged} ];
		column: 'Property' text: [ :aRow | aRow key ] width: 260;
		column: 'Value' text: [ :aRow | aRow value gtDisplayString ];
		send: [ :aRow | aRow value ]
]

{ #category : #testing }
GtLJsonLinesReader >> hasChanged [
	self fileExists ifFalse: [ ^ false ].
	^ file size ~= fileSize or: [ file modificationTime ~= fileModification ]
]

{ #category : #testing }
GtLJsonLinesReader >> isAtEnd [
	^ self remainingBytes = 0
]

{ #category : #testing }
GtLJsonLinesReader >> isReplaced [
	firstBytes ifNil: [ ^ false ].
	offset = 0 ifTrue: [ ^ false ].
	^ (file binaryReadStreamDo: [ :aStream | aStream next: firstBytes size ]) ~= firstBytes
]

{ #category : #accessing }
GtLJsonLinesReader >> joinedByteCount [
	"The bytes joined from the parts of torn lines, the work a long line costs."

	^ splitter joinedByteCount
]

{ #category : #accessing }
GtLJsonLinesReader >> lineNumber [
	^ lineNumber
]

{ #category : #reading }
GtLJsonLinesReader >> nextBatchMaxBytes: aSize [
	"Reads at most aSize bytes appended since the last call (whole lines are parsed, a torn last one waits) and answers a GtLJsonLinesBatch. No lock: one reader per file, the caller decides where the batch goes."
	| aBatch aFileSize aBudget |
	aBatch := GtLJsonLinesBatch new.
	self hasChanged ifFalse: [ ^ aBatch beUnchanged; yourself ].
	aFileSize := file size.
	(aFileSize < offset or: [ self isReplaced ])
		ifTrue: [ self reset.
			aBatch beRestart ].
	aBudget := aSize.
	[ offset < aFileSize and: [ aBudget > 0 ] ]
		whileTrue: [ | theBytes |
			theBytes := file
					binaryReadStreamDo: [ :aStream | 
						aStream position: offset.
						aStream next: ((chunkSize min: aBudget) min: aFileSize - offset) ].
			theBytes isEmpty ifTrue: [ aBudget := 0 ].
			self noteFirstBytesOf: theBytes.
			offset := offset + theBytes size.
			aBudget := aBudget - theBytes size.
			chunksRead := self chunksRead + 1.
			aBatch addBytes: theBytes size.
			self addBytes: theBytes into: aBatch ].
	offset >= aFileSize
		ifTrue: [ fileSize := aFileSize.
			fileModification := file modificationTime ].
	^ aBatch
]

{ #category : #private }
GtLJsonLinesReader >> noteFirstBytesOf: theBytes [
	"Keeps the first bytes of the file (firstBytesSize), also when the first reads were shorter, so a replacement is found by as many bytes as the file had."
	| aCount |
	offset = 0 ifTrue: [ firstBytes := #[] ].
	(firstBytes notNil and: [ offset = firstBytes size and: [ firstBytes size < self class firstBytesSize ] ]) ifFalse: [ ^ self ].
	aCount := (self class firstBytesSize - firstBytes size) min: theBytes size.
	firstBytes := firstBytes , (theBytes first: aCount)
]

{ #category : #accessing }
GtLJsonLinesReader >> offset [
	^ offset
]

{ #category : #reading }
GtLJsonLinesReader >> parseLine: theBytes offset: anOffset into: aBatch [
	| aString aValue |
	aString := [ theBytes utf8Decoded ]
			on: Error
			do: [ :anError | 
				^ aBatch
					addProblem: (GtLReadProblem
							kind: #utf8
							description: 'not UTF-8'
							line: lineNumber
							offset: anOffset
							size: theBytes size) ].
	aValue := [ (NeoJSONReader on: aString readStream)
			mapClass: OrderedDictionary;
			next ]
			on: Error
			do: [ :anError | 
				^ aBatch
					addProblem: (GtLReadProblem
							kind: #json
							description: 'not JSON: ' , anError messageText asString
							line: lineNumber
							offset: anOffset
							size: theBytes size) ].
	aValue isDictionary
		ifFalse: [ ^ aBatch
				addProblem: (GtLReadProblem
						kind: #notObject
						description: 'a JSON value that is not an object'
						line: lineNumber
						offset: anOffset
						size: theBytes size) ].
	aBatch addRecord: aValue line: lineNumber offset: anOffset
]

{ #category : #accessing }
GtLJsonLinesReader >> pendingBytes [
	"The bytes of a torn last line, waiting for its newline."

	^ splitter pendingBytes
]

{ #category : #accessing }
GtLJsonLinesReader >> pendingPartCount [
	"The parts of a torn line kept until its newline: one per chunk it spans."

	^ splitter pendingPartCount
]

{ #category : #printing }
GtLJsonLinesReader >> printOn: aStream [
	aStream
		nextPutAll: 'JSON lines at ';
		print: offset;
		nextPutAll: ' of ';
		print: (self fileExists ifTrue: [ file size ] ifFalse: [ 0 ]);
		nextPutAll: ' bytes, line ';
		print: lineNumber
]

{ #category : #accessing }
GtLJsonLinesReader >> remainingBytes [
	self fileExists ifFalse: [ ^ 0 ].
	^ file size - offset max: 0
]

{ #category : #initialization }
GtLJsonLinesReader >> reset [
	offset := 0.
	splitter reset.
	firstBytes := nil.
	fileSize := nil.
	fileModification := nil.
	lineNumber := 0
]

{ #category : #initialization }
GtLJsonLinesReader >> setFile: aFile [
	file := aFile.
	chunkSize := 4 * 1024 * 1024.
	splitter := GtLLineSplitter new.
	self reset
]
