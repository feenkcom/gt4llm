"
I test the lines of a file or of bytes read in chunks ({{gtClass:GtLByteLines}}).

The line rule is shared with the reader of growing files ({{gtClass:GtLLineSplitter}}).

The edge cases of reading lines one chunk at a time:
- line ends: a CRLF split between two chunks ends one line, a lone CR does not end a line, and a CR that ends the bytes is left out ({{gtMethod:GtLByteLinesExamples>>#crlfSplitBetweenChunksEndsOneLine}})
- chunks: a line longer than a chunk is joined once, and a UTF-8 character split between chunks is whole in its line ({{gtMethod:GtLByteLinesExamples>>#aLineLongerThanAChunkIsJoinedOnce}})
- windows: the first bytes leave out the line their end cuts, the last bytes leave out their cut first line, and the window set last replaces the other ({{gtMethod:GtLByteLinesExamples>>#theLastBytesLeaveOutTheirCutFirstLine}})
- a last line without its newline is a line of a whole source ({{gtMethod:GtLByteLinesExamples>>#lastLineWithoutNewline}})
- a stop ends the traversal after the current line, and a file that cannot be read, also one named by a path, is a read error, not a failure ({{gtMethod:GtLByteLinesExamples>>#aFileThatCannotBeReadIsAReadError}})
"
Class {
	#name : #GtLByteLinesExamples,
	#superclass : #Object,
	#category : #'Gt4Llm-AgentSessions-Examples-Reading'
}

{ #category : #examples }
GtLByteLinesExamples >> aFileThatCannotBeReadIsAReadError [
	"A file that cannot be opened gives no lines and a readError, never an error of the traversal; the caller makes it an issue. onFile: takes its argument as a file, also a path given as a string, never as bytes."

	<gtExample>
	<return: #GtLByteLines>
	| theLines aPathOnly |
	theLines := GtLByteLines onFile: FileSystem memory / 'missing.jsonl'.
	self assert: theLines lines isEmpty.
	self assert: theLines readError notNil.
	aPathOnly := GtLByteLines onFile: '/no/such/folder/missing.jsonl'.
	self assert: aPathOnly lines isEmpty.
	self assert: aPathOnly readError notNil.
	^ theLines
]

{ #category : #examples }
GtLByteLinesExamples >> aLineLongerThanAChunkIsJoinedOnce [
	"A line that spans chunks waits as one part per chunk and is joined once its newline comes, so it costs its size, not its size squared."

	<gtExample>
	<return: #GtLLineSplitter>
	| aSplitter theLines |
	aSplitter := GtLLineSplitter new.
	theLines := OrderedCollection new.
	#('abc' 'def' 'gh' ) do: [ :aChunk | aSplitter addBytes: aChunk asByteArray do: [ :aLine :anOffset | theLines add: aLine -> anOffset ] ].
	self assert: theLines isEmpty.
	self assert: aSplitter pendingPartCount equals: 3.
	self assert: aSplitter pendingBytes equals: 8.
	aSplitter addBytes: #[105 10 106 10] do: [ :aLine :anOffset | theLines add: aLine -> anOffset ].
	self assert: theLines asArray equals: { 'abcdefghi' asByteArray -> 0. 'j' asByteArray -> 10 }.
	self assert: aSplitter joinedByteCount equals: 9.
	self assert: aSplitter pendingPartCount equals: 0.
	^ aSplitter
]

{ #category : #examples }
GtLByteLinesExamples >> aLoneCarriageReturnDoesNotEndALine [
	"Only an LF ends a line, as in JSON Lines: a CR elsewhere stays in its line (inside a JSON line it is whitespace), except a CR before the LF, or one that ends the bytes."

	<gtExample>
	<return: #GtLByteLines>
	| theLines aCr |
	aCr := String with: Character cr.
	self
		assert: (self linesOf: (GtLByteLines onBytes: 'a' , aCr , aCr , String lf , 'b' , aCr))
		equals: { 'a' , aCr. 'b' }.
	theLines := GtLByteLines onBytes: #[97 13 98 10 10 99].
	self assert: (self linesOf: theLines) equals: { 'a' , aCr , 'b'. ''. 'c' }.
	^ theLines
]

{ #category : #examples }
GtLByteLinesExamples >> crlfSplitBetweenChunksEndsOneLine [
	"A CR at the end of a chunk and its LF at the start of the next end one line; a CR before an LF is not part of the line."

	<gtExample>
	<return: #GtLByteLines>
	| theLines |
	theLines := (GtLByteLines onBytes: #[97 98 13 10 99 100 13 10])
			chunkSize: 3;
			yourself.
	self assert: (self linesOf: theLines) equals: #('ab' 'cd').
	^ theLines
]

{ #category : #examples }
GtLByteLinesExamples >> lastLineWithoutNewline [
	"A last line without its newline is a line of a whole source. The first bytes of a longer source (firstBytes:) leave out the line their end cuts; when they reach the end of the source, nothing is cut."

	<gtExample>
	<return: #GtLByteLines>
	| theLines |
	theLines := GtLByteLines onBytes: ('a' , String lf , 'bc') asByteArray.
	self assert: (self linesOf: theLines) equals: #('a' 'bc').
	theLines firstBytes: 3.
	self assert: (self linesOf: theLines) equals: #('a').
	theLines firstBytes: 4.
	self assert: (self linesOf: theLines) equals: #('a' 'bc').
	^ theLines
]

{ #category : #private }
GtLByteLinesExamples >> linesOf: theLines [
	"The lines, decoded as UTF-8 to compare them."

	^ (theLines lines collect: [ :aLine | aLine asByteArray utf8Decoded ]) asArray
]

{ #category : #examples }
GtLByteLinesExamples >> oneWindowReplacesTheOther [
	"firstBytes: and lastBytes: each read one window of the source: the one set last replaces the other, so a traversal never reads a window of both."

	<gtExample>
	<return: #GtLByteLines>
	| theBytes theLines |
	theBytes := 'aaa' , String lf , 'bbb' , String lf , 'ccc' , String lf , 'ddd'.
	theLines := GtLByteLines onBytes: theBytes.
	theLines firstBytes: 12.
	theLines lastBytes: 12.
	self assert: (self linesOf: theLines) equals: #('bbb' 'ccc' 'ddd').
	theLines firstBytes: 4.
	self assert: (self linesOf: theLines) equals: #('aaa').
	self assert: theLines printString equals: 'lines of 15 bytes in memory, only the first 4 bytes'.
	^ theLines
]

{ #category : #examples }
GtLByteLinesExamples >> stopEndsAfterTheCurrentLine [
	"A stop sent from the block ends the traversal after that line: the lines after it are not given, and the file is closed."

	<gtExample>
	<return: #GtLByteLines>
	| aFile theLines theSeen |
	aFile := FileSystem memory / 'stop.jsonl'.
	aFile writeStreamDo: [ :aStream | 1 to: 5 do: [ :i | aStream print: i; lf ] ].
	theLines := GtLByteLines onFile: aFile.
	theSeen := OrderedCollection new.
	theLines do: [ :aLine | 
		theSeen add: aLine.
		aLine = '2' ifTrue: [ theLines stop ] ].
	self assert: theSeen asArray equals: #('1' '2').
	self assert: theLines readError isNil.
	^ theLines
]

{ #category : #examples }
GtLByteLinesExamples >> theLastBytesLeaveOutTheirCutFirstLine [
	"lastBytes: reads only the end of the source; its first line, cut by where that end starts, is left out. A line that starts exactly there (the byte before is an LF) is whole and kept. When the end is the whole source, nothing is cut."

	<gtExample>
	<return: #GtLByteLines>
	| aFile theLines |
	aFile := FileSystem memory / 'tail.jsonl'.
	aFile writeStreamDo: [ :aStream | aStream nextPutAll: 'first line'; lf; nextPutAll: 'second'; lf; nextPutAll: 'third'; lf ].
	theLines := (GtLByteLines onFile: aFile)
			lastBytes: 6;
			yourself.
	self assert: (self linesOf: theLines) equals: #('third').
	theLines lastBytes: 100.
	self assert: (self linesOf: theLines) equals: #('first line' 'second' 'third').
	theLines lastBytes: 10.
	self assert: (self linesOf: theLines) equals: #('third').
	^ theLines
]

{ #category : #examples }
GtLByteLinesExamples >> utf8SplitBetweenChunksIsKeptWhole [
	"Lines are bytes, decoded only by whoever needs the text: a character whose UTF-8 bytes fall into two chunks is whole in its line."

	<gtExample>
	<return: #GtLByteLines>
	| theLines |
	theLines := (GtLByteLines onBytes: ('é🦊' , String lf , 'ü') utf8Encoded)
			chunkSize: 1;
			yourself.
	self assert: (self linesOf: theLines) equals: #('é🦊' 'ü').
	^ theLines
]
