"
I am the lines of a file, or of bytes in memory, read one chunk at a time.

Listing sessions reads only a few lines of each file (the first records that name a project folder, the head of a Codex rollout, the two ends of a transcript for its title), so I read a chunk only when the lines before it did not suffice. {{gtMethod:GtLByteLines>>#do:}} gives each line to a block, which sends {{gtMethod:GtLByteLines>>#stop}}, or returns, once it has what it needs; the file is closed either way. A line is a ByteString of its bytes, not decoded, so that a search for an ASCII key such as `""cwd""` needs no decoding; whoever parses the line decodes it from UTF-8. A {{gtClass:GtLLineSplitter}} splits them, by the line rule of the whole layer.

{{gtMethod:GtLByteLines class>>#onFile:}} reads a file, {{gtMethod:GtLByteLines class>>#onBytes:}} bytes in memory. I can read only the first bytes of my source ({{gtMethod:GtLByteLines>>#firstBytes:}}) or only its last ones ({{gtMethod:GtLByteLines>>#lastBytes:}}), one window at a time (the one set last replaces the other), as a title rule reads its windows: a line that such a window cuts is left out, and a line that starts exactly where the last bytes start is whole and kept. A file that cannot be read gives no more lines and a {{gtMethod:GtLByteLines>>#readError}}, never an error of the traversal; a stored session makes it one issue ({{gtMethod:GtLFileStoredSession>>#readLines:do:}}).

My Traversal view says what I read and how (the source, its chunks, which part of it) and how my last traversal ended (a stop, a read error); my Lines view shows the lines a whole traversal gives, decoded:
{{gtExample:GtLByteLinesExamples>>#theLastBytesLeaveOutTheirCutFirstLine|codeExpanded=false|previewExpanded=true|previewShow=#gtLinesFor:|previewHeight=150}}
"
Class {
	#name : #GtLByteLines,
	#superclass : #Object,
	#instVars : [
		'bytes',
		'file',
		'chunkSize',
		'headSize',
		'tailSize',
		'isStopped',
		'readError'
	],
	#category : #'Gt4Llm-AgentSessions-Reading'
}

{ #category : #'instance creation' }
GtLByteLines class >> onBytes: theBytes [
	"The lines of bytes in memory: a ByteArray, or a ByteString of bytes."

	^ self new setBytes: theBytes
]

{ #category : #'instance creation' }
GtLByteLines class >> onFile: aFile [
	"The lines of a file, read when they are traversed; a file that cannot be read gives a readError."

	^ self new setFile: aFile asFileReference
]

{ #category : #accessing }
GtLByteLines >> chunkSize: anInteger [
	chunkSize := anInteger
]

{ #category : #traversing }
GtLByteLines >> do: aBlock [
	"aBlock gets each line, in order: a ByteString of its bytes (not decoded: a search for an ASCII key needs no decoding), without its LF or CRLF; an empty line too. The source is read one chunk at a time, until its end (or the end of firstBytes:), a stop, or a read error (readError)."

	| aSplitter aSize anEnd skipsLine aChunk |
	isStopped := false.
	readError := nil.
	aSplitter := GtLLineSplitter new.
	self
		streamDo: [ :aStream |
			[ aSize := aStream size.
			anEnd := headSize ifNil: [ aSize ] ifNotNil: [ headSize min: aSize ].
			skipsLine := self startsInsideALine: aStream size: aSize ]
				on: Error
				do: [ :anError | readError := anError ].
			[ readError isNil and: [ (aChunk := self nextChunkFrom: aStream upTo: anEnd) notNil ] ]
				whileTrue: [ aSplitter
						addBytes: aChunk
						do: [ :aLine :anOffset |
							skipsLine
								ifTrue: [ skipsLine := false ]
								ifFalse: [ aBlock value: aLine.
									isStopped ifTrue: [ ^ self ] ] ] ].
			(readError isNil and: [ anEnd = aSize ])
				ifTrue: [ aSplitter flushDo: [ :aLine :anOffset | skipsLine ifFalse: [ aBlock value: aLine ] ] ] ]
]

{ #category : #accessing }
GtLByteLines >> firstBytes: aCount [
	"Read only the first aCount bytes, instead of the last ones of lastBytes:; when the source goes on after them, the line their end cuts is left out."

	headSize := aCount.
	tailSize := nil
]

{ #category : #views }
GtLByteLines >> gtLinesFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Lines';
		priority: 10;
		question: 'Which lines does a whole traversal of this source give, with its settings (only the first or the last bytes, a cut line left out), how long is each and what does it say?';
		items: [ self viewLines ];
		column: 'Index' text: [ :aRow | aRow first ] width: 50;
		column: 'Bytes' text: [ :aRow | aRow second size ] width: 70;
		column: 'Text' text: [ :aRow | self viewTextOfBytes: aRow second ];
		send: [ :aRow | self viewTextOfBytes: aRow second ]
]

{ #category : #views }
GtLByteLines >> gtTraversalFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Traversal';
		priority: 5;
		question: 'What do these lines come from (a file or bytes in memory, how many bytes), read in which chunks, which part of the source (all of it, only its first or its last bytes), and did the last traversal stop early or end in a read error?';
		items: [ {'Source' -> (bytes ifNil: [ file ] ifNotNil: [ 'bytes in memory' ]).
				'Source size (bytes)' -> (bytes ifNil: [ [ file size ] on: Error do: [ :anError | 'cannot be read' ] ] ifNotNil: [ bytes size ]).
				'Chunk size (bytes)' -> chunkSize.
				'Reads' -> self viewPartRead.
				'Last traversal stopped by its block' -> isStopped.
				'Last traversal''s read error' -> (readError ifNil: [ 'none' ])} ];
		column: 'Property' text: [ :aRow | aRow key ] width: 220;
		column: 'Value' text: [ :aRow | aRow value gtDisplayString ];
		send: [ :aRow | aRow value ]
]

{ #category : #initialization }
GtLByteLines >> initialize [
	super initialize.
	chunkSize := 64 * 1024.
	isStopped := false
]

{ #category : #accessing }
GtLByteLines >> lastBytes: aCount [
	"Read only the last aCount bytes, instead of the first ones of firstBytes:; when they start inside a line (the byte before them is no LF), that cut line is left out."

	tailSize := aCount.
	headSize := nil
]

{ #category : #traversing }
GtLByteLines >> lines [
	"Every line do: gives, in a collection."

	| theLines |
	theLines := OrderedCollection new.
	self do: [ :aLine | theLines add: aLine ].
	^ theLines
]

{ #category : #private }
GtLByteLines >> nextChunkFrom: aStream upTo: anEnd [
	"The next chunk before the position anEnd, read into a ByteString of its bytes (not decoded); nil at anEnd, or when it cannot be read (a readError)."

	| aCount |
	aCount := chunkSize min: anEnd - aStream position.
	aCount <= 0 ifTrue: [ ^ nil ].
	^ [ | aChunk aRead |
	aChunk := String new: aCount.
	aRead := aStream readInto: aChunk startingAt: 1 count: aCount.
	aRead = 0
		ifTrue: [ nil ]
		ifFalse: [ aRead = aCount ifTrue: [ aChunk ] ifFalse: [ aChunk first: aRead ] ] ]
		on: Error
		do: [ :anError |
			readError := anError.
			nil ]
]

{ #category : #printing }
GtLByteLines >> printOn: aStream [
	aStream nextPutAll: 'lines of '.
	bytes
		ifNil: [ aStream nextPutAll: file fullName ]
		ifNotNil: [ aStream
				print: bytes size;
				nextPutAll: (' byte' asPluralBasedOn: bytes size);
				nextPutAll: ' in memory' ].
	headSize ifNotNil: [ aStream nextPutAll: ', only the first '; print: headSize; nextPutAll: (' byte' asPluralBasedOn: headSize) ].
	tailSize ifNotNil: [ aStream nextPutAll: ', only the last '; print: tailSize; nextPutAll: (' byte' asPluralBasedOn: tailSize) ].
	isStopped ifTrue: [ aStream nextPutAll: ', stopped' ].
	readError ifNotNil: [ aStream nextPutAll: ', cannot be read' ]
]

{ #category : #accessing }
GtLByteLines >> readError [
	"The error that ended reading the source (it cannot be opened or read), or nil."

	^ readError
]

{ #category : #initialization }
GtLByteLines >> setBytes: theBytes [
	bytes := theBytes
]

{ #category : #initialization }
GtLByteLines >> setFile: aFile [
	file := aFile
]

{ #category : #accessing }
GtLByteLines >> sourceSize [
	"The size of my source in bytes; 0 when the file cannot tell it (a traversal then ends in a readError)."

	bytes ifNotNil: [ ^ bytes size ].
	^ [ file size ] on: Error do: [ :anError | 0 ]
]

{ #category : #private }
GtLByteLines >> startsInsideALine: aStream size: aSize [
	"Positions aStream where reading starts (the last tailSize bytes, else the start) and answers whether a line was already going on there: the byte before the start is no LF."

	| aStart |
	tailSize ifNil: [ ^ false ].
	aStart := aSize - tailSize.
	aStart <= 0 ifTrue: [ ^ false ].
	aStream position: aStart - 1.
	^ aStream next asInteger ~= 10
]

{ #category : #traversing }
GtLByteLines >> stop [
	"Sent from the block of do:, ends the traversal after the current line. A block may also leave do: by a return; the file is closed either way."

	isStopped := true
]

{ #category : #private }
GtLByteLines >> streamDo: aBlock [
	"aBlock gets a binary read stream on my source, closed after it; a file that cannot be opened is a readError."

	| aStream |
	bytes ifNotNil: [ ^ aBlock value: bytes readStream ].
	aStream := [ file binaryReadStream ]
			on: Error
			do: [ :anError |
				readError := anError.
				^ self ].
	[ aBlock value: aStream ] ensure: [ aStream close ]
]

{ #category : #views }
GtLByteLines >> viewLines [
	"The lines of a whole traversal, numbered in the order it gives them; a copy of me traverses, so my stop and read error stay those of my own last traversal."

	^ self copy lines asArray withIndexCollect: [ :aLine :anIndex | {anIndex. aLine} ]
]

{ #category : #views }
GtLByteLines >> viewPartRead [
	headSize ifNotNil: [ ^ 'the first ' , headSize printString , ' bytes, without a last line their end cuts' ].
	tailSize ifNotNil: [ ^ 'the last ' , tailSize printString , ' bytes, without a first line their start cuts' ].
	^ 'the whole source'
]

{ #category : #views }
GtLByteLines >> viewTextOfBytes: theBytes [
	^ [ theBytes asByteArray utf8Decoded ] on: Error do: [ :anError | theBytes asString ]
]
