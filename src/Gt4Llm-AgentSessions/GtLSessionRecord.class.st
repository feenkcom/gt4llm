"
I am the record (one line) of a session file that entries were decoded from.

All entries of one record share me. I hold what places and links them, not their content: the line number and the byte offset of the line, the record's type, and its time (its own timestamp, else that of the record before it). I am made with the entries; the records a stored session is listed from and shown with in its detail views are other objects ({{gtClass:GtLStoredSessionSource}}, {{gtClass:GtLClaudeCodeMetadataRecord}}, {{gtClass:GtLCodexRolloutLine}}).

The links are set for Claude Code's records only (a Codex record has none): uuid, parentUuid (the record it follows, from which branches are found), logicalParentUuid (the link over a compaction) and the sub-agent it belongs to (agentId; {{gtMethod:GtLSessionRecord>>#isSubagentRecord}} for a side-chain record). {{gtMethod:GtLSessionRecord>>#isAgentRecord}} says the agent wrote it (an assistant record).

Since I hold no content, a consumer that follows a growing file can keep me rather than the entries, as the key to ask whether they are on the latest branch ({{gtMethod:GtLClaudeCodeBranches>>#isRecordOnLatestBranch:}}); the branches keep the entries they need.

{{gtMethod:GtLSessionRecord class>>#typesView:items:}} is the Record types list that a read's batches and a file's entries share.
"
Class {
	#name : #GtLSessionRecord,
	#superclass : #Object,
	#instVars : [
		'line',
		'offset',
		'time',
		'type',
		'uuid',
		'parentUuid',
		'logicalParentUuid',
		'agentId',
		'isSidechain',
		'isAgentRecord'
	],
	#category : #'Gt4Llm-AgentSessions-Entries'
}

{ #category : #views }
GtLSessionRecord class >> typesView: aView items: aBlock [
	"The record types of the Bag aBlock answers (the types of the records read), the most frequent first, as the batches of a read and the entries of a file show them; each caller gives it its priority and question."

	^ aView columnedList
		title: 'Record types';
		items: [ aBlock value sortedCounts ];
		column: 'Type' text: [ :aCount | aCount value ];
		column: 'Records' text: [ :aCount | aCount key ] width: 80;
		send: [ :aCount | aCount value ]
]

{ #category : #accessing }
GtLSessionRecord >> agentId [
	^ agentId
]

{ #category : #accessing }
GtLSessionRecord >> agentId: anObject [
	agentId := anObject
]

{ #category : #views }
GtLSessionRecord >> gtRecordFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Record';
		priority: 5;
		question: 'Which record of the file is this (type, line, byte offset, time), which record does it follow, and is it of a sub-agent''s side chain or written by the agent?';
		items: [ {'Type' -> type.
				'Line' -> line.
				'Byte offset' -> offset.
				'Time' -> time.
				'Uuid' -> uuid.
				'Parent uuid' -> parentUuid.
				'Logical parent uuid' -> logicalParentUuid.
				'Sub-agent' -> agentId.
				'Side chain' -> isSidechain.
				'Written by the agent' -> isAgentRecord} ];
		column: 'Property' text: [ :aRow | aRow key ] width: 160;
		column: 'Value' text: [ :aRow | aRow value ifNil: [ '' ] ifNotNil: [ :aValue | aValue gtDisplayString ] ];
		send: [ :aRow | aRow value ]
]

{ #category : #accessing }
GtLSessionRecord >> isAgentRecord [
	^ isAgentRecord
]

{ #category : #accessing }
GtLSessionRecord >> isAgentRecord: anObject [
	isAgentRecord := anObject
]

{ #category : #accessing }
GtLSessionRecord >> isSidechain [
	^ isSidechain
]

{ #category : #accessing }
GtLSessionRecord >> isSidechain: anObject [
	isSidechain := anObject
]

{ #category : #testing }
GtLSessionRecord >> isSubagentRecord [
	"A side-chain record of a main file, as Claude Code marks it (isSidechain): a top-level agentId alone does not make one."

	^ isSidechain == true
]

{ #category : #accessing }
GtLSessionRecord >> line [
	^ line
]

{ #category : #accessing }
GtLSessionRecord >> line: anObject [
	line := anObject
]

{ #category : #accessing }
GtLSessionRecord >> linkUuid [
	"The record this one follows in its chain: its parent, or over a compaction its logical parent."
	^ parentUuid ifNil: [ logicalParentUuid ]
]

{ #category : #accessing }
GtLSessionRecord >> logicalParentUuid [
	^ logicalParentUuid
]

{ #category : #accessing }
GtLSessionRecord >> logicalParentUuid: anObject [
	logicalParentUuid := anObject
]

{ #category : #accessing }
GtLSessionRecord >> offset [
	^ offset
]

{ #category : #accessing }
GtLSessionRecord >> offset: anObject [
	offset := anObject
]

{ #category : #accessing }
GtLSessionRecord >> parentUuid [
	^ parentUuid
]

{ #category : #accessing }
GtLSessionRecord >> parentUuid: anObject [
	parentUuid := anObject
]

{ #category : #printing }
GtLSessionRecord >> printOn: aStream [
	aStream nextPutAll: 'line '; print: line; nextPutAll: ' '; nextPutAll: (type ifNil: [ '?' ])
]

{ #category : #accessing }
GtLSessionRecord >> time [
	^ time
]

{ #category : #accessing }
GtLSessionRecord >> time: anObject [
	time := anObject
]

{ #category : #accessing }
GtLSessionRecord >> type [
	^ type
]

{ #category : #accessing }
GtLSessionRecord >> type: anObject [
	type := anObject
]

{ #category : #accessing }
GtLSessionRecord >> uuid [
	^ uuid
]

{ #category : #accessing }
GtLSessionRecord >> uuid: anObject [
	uuid := anObject
]
