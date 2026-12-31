"
I am a Claude Code stored session for examples that counts what reads its file: how often its conversation is read ({{gtMethod:GtLCountingClaudeCodeStoredSession>>#readCount}}) how many lines were read for anything else, such as its title ({{gtMethod:GtLCountingClaudeCodeStoredSession>>#linesRead}}), and how many records were decoded ({{gtMethod:GtLCountingClaudeCodeStoredSession>>#recordsDecoded}}). An example shows with them what reads a session and what does not, such as a search for sessions and its preview. An example can also hold my next read until it lets it go on ({{gtMethod:GtLCountingClaudeCodeStoredSession>>#readGate:}}). My Reads action is an action of my own, which the toolbar of a stored session's viewer shows.

{{gtClass:GtLCountingClaudeCodeSessionStore}} lists its sessions as instances of me.
"
Class {
	#name : #GtLCountingClaudeCodeStoredSession,
	#superclass : #GtLClaudeCodeStoredSession,
	#instVars : [
		'readCount',
		'linesRead',
		'readGate',
		'recordsDecoded'
	],
	#category : #'Gt4Llm-AgentSessions-Examples-Support'
}

{ #category : #actions }
GtLCountingClaudeCodeStoredSession >> gtReadCountFor: anAction [
	<gtAction>
	^ anAction button
		id: #'counting-session-reads';
		label: 'Reads';
		tooltip: 'How often the conversation was read';
		action: [ :aButton | aButton phlow spawnObject: self readCount ]
]

{ #category : #accessing }
GtLCountingClaudeCodeStoredSession >> linesRead [
	^ linesRead ifNil: [ 0 ]
]

{ #category : #private }
GtLCountingClaudeCodeStoredSession >> newDecoder [
	^ GtLCountingClaudeCodeDecoder new
		session: self;
		yourself
]

{ #category : #private }
GtLCountingClaudeCodeStoredSession >> noteRecordDecoded [
	recordsDecoded := self recordsDecoded + 1
]

{ #category : #accessing }
GtLCountingClaudeCodeStoredSession >> readCount [
	^ readCount ifNil: [ 0 ]
]

{ #category : #'reading entries' }
GtLCountingClaudeCodeStoredSession >> readEntries [
	readCount := self readCount + 1.
	readGate
		ifNotNil: [ :aGate | 
			aGate wait.
			readGate := nil ].
	^ super readEntries
]

{ #category : #accessing }
GtLCountingClaudeCodeStoredSession >> readGate [
	^ readGate
]

{ #category : #accessing }
GtLCountingClaudeCodeStoredSession >> readGate: aSemaphore [
	"A semaphore that my next read of the conversation waits for, so that an example can act while a read runs."

	readGate := aSemaphore
]

{ #category : #reading }
GtLCountingClaudeCodeStoredSession >> readLines: theLines do: aBlock [
	super
		readLines: theLines
		do: [ :aLine | 
			linesRead := self linesRead + 1.
			aBlock value: aLine ]
]

{ #category : #accessing }
GtLCountingClaudeCodeStoredSession >> recordsDecoded [
	"How many records of my file my decoders decoded, for my title, a search or my conversation."

	^ recordsDecoded ifNil: [ 0 ]
]
