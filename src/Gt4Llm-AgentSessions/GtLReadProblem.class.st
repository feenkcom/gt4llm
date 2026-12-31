"
I am one line of a session file that could not be read, one record that could not be decoded, or the file itself when it could not be opened or read.

I say where (the line number, the byte offset where the line starts, its size) and why ({{gtMethod:GtLReadProblem>>#kind}}):
- #utf8: the line is not UTF-8;
- #json: it is not JSON;
- #notObject: it is a JSON value that is not an object;
- #torn: the last line of a one-shot read has no newline and is no JSON object;
- #decode: the record has a field of an unexpected type, so it gave no entries;
- #unreadable: the file could not be opened or read, as a file the user may not read; I have no line then ({{gtMethod:GtLReadProblem>>#isUnreadableFile}}).

A bad line or record is one problem of its own, and the rest of the file is read. Only #utf8 and #json count as malformed lines ({{gtMethod:GtLSessionEntryBatch>>#malformedLineCount}}). What a store or a stored session meets while finding and listing sessions, or parsing a session's lines for its detail views, is an issue, a {{gtClass:GtLStoredSessionProblem}}, instead.

{{gtMethod:GtLReadProblem class>>#problemsView:items:}} is the Problems list that a read's batches and a file's entries share.
"
Class {
	#name : #GtLReadProblem,
	#superclass : #Object,
	#instVars : [
		'line',
		'offset',
		'size',
		'kind',
		'description'
	],
	#category : #'Gt4Llm-AgentSessions-Reading'
}

{ #category : #'instance creation' }
GtLReadProblem class >> kind: aSymbol description: aString line: aLine offset: anOffset size: aSize [
	^ self new
		setKind: aSymbol
		description: aString
		line: aLine
		offset: anOffset
		size: aSize
]

{ #category : #views }
GtLReadProblem class >> problemsView: aView items: aBlock [
	"The list of line problems that the batches of a read and the entries of a file share; each caller gives it its priority and question."

	^ aView columnedList
		title: 'Problems';
		items: aBlock;
		column: 'Line' text: [ :aProblem | aProblem line ] width: 50;
		column: 'Kind' text: [ :aProblem | aProblem kind ] width: 90;
		column: 'Reason' text: [ :aProblem | aProblem description ]
]

{ #category : #accessing }
GtLReadProblem >> description [
	^ description
]

{ #category : #testing }
GtLReadProblem >> isMalformed [
	^ kind = #utf8 or: [ kind = #json ]
]

{ #category : #testing }
GtLReadProblem >> isUnreadableFile [
	^ kind = #unreadable
]

{ #category : #accessing }
GtLReadProblem >> kind [
	^ kind
]

{ #category : #accessing }
GtLReadProblem >> line [
	^ line
]

{ #category : #accessing }
GtLReadProblem >> offset [
	^ offset
]

{ #category : #printing }
GtLReadProblem >> printOn: aStream [
	line
		ifNil: [ aStream nextPutAll: 'file' ]
		ifNotNil: [ aStream
				nextPutAll: 'line ';
				print: line ].
	size ifNotNil: [ aStream nextPutAll: ' ('; print: size; nextPutAll: ' bytes)' ].
	aStream
		nextPutAll: ': ';
		nextPutAll: description
]

{ #category : #initialization }
GtLReadProblem >> setKind: aSymbol description: aString line: aLine offset: anOffset size: aSize [
	kind := aSymbol.
	description := aString.
	line := aLine.
	offset := anOffset.
	size := aSize
]

{ #category : #accessing }
GtLReadProblem >> size [
	^ size
]
