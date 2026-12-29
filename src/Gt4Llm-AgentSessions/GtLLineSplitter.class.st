"
I am the line splitter of the layer: I split bytes into lines by the rule of JSON Lines, which every reader of session files follows.

An LF ends a line, and a CR before it is not part of the line, nor is a CR that ends the bytes; a CR elsewhere stays in its line. I take the bytes chunk by chunk, as they are read ({{gtMethod:GtLLineSplitter>>#addBytes:do:}}). A line torn between two chunks waits as parts and is joined once its newline comes, so a UTF-8 character split between chunks is never cut, and a line of many chunks costs its size, not its size squared ({{gtMethod:GtLLineSplitter>>#joinedByteCount}}). At the end of a whole file, {{gtMethod:GtLLineSplitter>>#flushDo:}} gives a last line that has no newline. I decode nothing: a line is bytes, a ByteArray or a ByteString of bytes, as the chunks are.

{{gtClass:GtLJsonLinesReader}} uses me for the files it follows while an agent writes them, {{gtClass:GtLByteLines}} for the lines that listing a session reads.

My Splitting view says how many bytes I took and whether a torn line waits for its newline; my Torn line view shows its parts.
"
Class {
	#name : #GtLLineSplitter,
	#superclass : #Object,
	#instVars : [
		'parts',
		'partsOffset',
		'offset',
		'joinedByteCount'
	],
	#category : #'Gt4Llm-AgentSessions-Reading'
}

{ #category : #splitting }
GtLLineSplitter >> addBytes: aChunk do: aBlock [
	"aBlock gets each line this chunk completes, with the offset of its first byte; only the new bytes are scanned for a newline. aChunk is a ByteArray or a ByteString of bytes; the lines are of its kind."

	| aNewline aReturn aStart anEnd |
	aChunk isString
		ifTrue: [ aNewline := Character lf.
			aReturn := Character cr ]
		ifFalse: [ aNewline := 10.
			aReturn := 13 ].
	aStart := 1.
	[ (anEnd := aChunk indexOf: aNewline startingAt: aStart) > 0 ]
		whileTrue: [ parts isEmpty
				ifTrue: [ | aLast |
					aLast := (anEnd > aStart and: [ (aChunk at: anEnd - 1) = aReturn ])
							ifTrue: [ anEnd - 2 ]
							ifFalse: [ anEnd - 1 ].
					aBlock value: (aChunk copyFrom: aStart to: aLast) value: offset + aStart - 1 ]
				ifFalse: [ parts add: (aChunk copyFrom: aStart to: anEnd - 1).
					aBlock value: (self withoutReturn: aReturn in: self takeTornLine) value: partsOffset ].
			aStart := anEnd + 1 ].
	aStart <= aChunk size
		ifTrue: [ parts ifEmpty: [ partsOffset := offset + aStart - 1 ].
			parts add: (aChunk copyFrom: aStart to: aChunk size) ].
	offset := offset + aChunk size
]

{ #category : #splitting }
GtLLineSplitter >> flushDo: aBlock [
	"The end of the bytes: a torn last line, which has no newline, goes to aBlock as a line, with its offset; a CR that ends it is not part of it, as before a newline."

	| aLine |
	parts ifEmpty: [ ^ self ].
	aLine := self takeTornLine.
	aBlock
		value: (self withoutReturn: (aLine isString ifTrue: [ Character cr ] ifFalse: [ 13 ]) in: aLine)
		value: partsOffset
]

{ #category : #views }
GtLLineSplitter >> gtSplittingFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Splitting';
		priority: 5;
		question: 'How many bytes has this splitter taken, is a torn line waiting for its newline (how many bytes, in how many parts, from which byte offset), and how many bytes has joining torn lines cost?';
		items: [ {'Bytes taken' -> offset.
				'Torn line waiting (bytes)' -> self pendingBytes.
				'Its parts (one per chunk)' -> self pendingPartCount.
				'It starts at byte offset' -> (parts isEmpty ifTrue: [ 'no torn line' ] ifFalse: [ partsOffset ]).
				'Bytes joined from torn lines' -> joinedByteCount} ];
		column: 'Property' text: [ :aRow | aRow key ] width: 220;
		column: 'Value' text: [ :aRow | aRow value gtDisplayString ];
		send: [ :aRow | aRow value ]
]

{ #category : #views }
GtLLineSplitter >> gtTornLineFor: aView [
	<gtView>
	parts ifEmpty: [ ^ aView empty ].
	^ aView columnedList
		title: 'Torn line';
		priority: 10;
		question: 'Which bytes of the torn last line wait for its newline, part by part as the chunks gave them, and what do they say?';
		items: [ parts asArray withIndexCollect: [ :aPart :anIndex | {anIndex. aPart} ] ];
		column: 'Part' text: [ :aRow | aRow first ] width: 50;
		column: 'Bytes' text: [ :aRow | aRow second size ] width: 70;
		column: 'Text' text: [ :aRow | [ aRow second asByteArray utf8Decoded ] on: Error do: [ :anError | aRow second asString ] ];
		send: [ :aRow | aRow second ]
]

{ #category : #initialization }
GtLLineSplitter >> initialize [
	super initialize.
	joinedByteCount := 0.
	self reset
]

{ #category : #accessing }
GtLLineSplitter >> joinedByteCount [
	^ joinedByteCount
]

{ #category : #accessing }
GtLLineSplitter >> pendingBytes [
	"The bytes of a torn last line, waiting for its newline."

	^ parts inject: 0 into: [ :aSum :aPart | aSum + aPart size ]
]

{ #category : #accessing }
GtLLineSplitter >> pendingPartCount [
	"The parts of a torn line kept until its newline: one per chunk it spans."

	^ parts size
]

{ #category : #printing }
GtLLineSplitter >> printOn: aStream [
	aStream
		nextPutAll: 'line splitter, ';
		print: offset;
		nextPutAll: (' byte' asPluralBasedOn: offset);
		nextPutAll: ' taken'.
	parts isEmpty
		ifTrue: [ aStream nextPutAll: ', no torn line' ]
		ifFalse: [ aStream
				nextPutAll: ', a torn line of ';
				print: self pendingBytes;
				nextPutAll: (' byte' asPluralBasedOn: self pendingBytes);
				nextPutAll: ' waiting' ]
]

{ #category : #initialization }
GtLLineSplitter >> reset [
	"Forget a torn line and count offsets from 0 again; joinedByteCount keeps counting."

	parts := OrderedCollection new.
	partsOffset := 0.
	offset := 0
]

{ #category : #private }
GtLLineSplitter >> takeTornLine [
	"The torn line's parts as one line, taken out of me; joinedByteCount counts the bytes joined, the work a long line costs."

	| aStream aLine |
	aStream := WriteStream on: (parts first species new: self pendingBytes).
	parts do: [ :aPart | aStream nextPutAll: aPart ].
	aLine := aStream contents.
	parts := OrderedCollection new.
	joinedByteCount := joinedByteCount + aLine size.
	^ aLine
]

{ #category : #private }
GtLLineSplitter >> withoutReturn: aReturn in: aLine [
	"A CR before the newline is not part of the line."

	^ (aLine notEmpty and: [ aLine last = aReturn ])
		ifTrue: [ aLine allButLast ]
		ifFalse: [ aLine ]
]
