"
I am an entry reader that stops once in the middle of a read, so that an example can act while a read is under way.

After {{gtMethod:GtLPausingSessionEntryReader>>#pauseOnce}}, my next {{gtMethod:GtLPausingSessionEntryReader>>#nextBatchMaxBytes:}} reads its bytes and decodes them, then signals the semaphore {{gtMethod:GtLPausingSessionEntryReader>>#paused}} and waits, before it answers the batch, as a reading process preempted at that point would. The example runs the read in another process, waits on paused, checks what holds while the read is half done (whether anything is applied yet, whether a lock is free) or starts a second read, and lets me go on with {{gtMethod:GtLPausingSessionEntryReader>>#resume}}. Make me with {{gtMethod:GtLPausingSessionEntryReader class>>#claudeCodeOn:}}; otherwise I read as a {{gtClass:GtLSessionEntryReader}}.

No example of this package uses me: I am here for the examples of a consumer, outside gt4llm, that reads a session while the agent writes it.
"
Class {
	#name : #GtLPausingSessionEntryReader,
	#superclass : #GtLSessionEntryReader,
	#instVars : [
		'paused',
		'resumed',
		'pausesLeft'
	],
	#category : #'Gt4Llm-AgentSessions-Examples-Support'
}

{ #category : #'instance creation' }
GtLPausingSessionEntryReader class >> claudeCodeOn: aFile [
	^ self new setLines: (GtLJsonLinesReader new setFile: aFile) decoder: GtLClaudeCodeDecoder new
]

{ #category : #reading }
GtLPausingSessionEntryReader >> nextBatchMaxBytes: aSize [
	| aBatch |
	aBatch := super nextBatchMaxBytes: aSize.
	(pausesLeft notNil and: [ pausesLeft > 0 ])
		ifTrue: [ pausesLeft := pausesLeft - 1.
			paused signal.
			resumed wait ].
	^ aBatch
]

{ #category : #pausing }
GtLPausingSessionEntryReader >> pauseOnce [
	paused := Semaphore new.
	resumed := Semaphore new.
	pausesLeft := 1
]

{ #category : #pausing }
GtLPausingSessionEntryReader >> paused [
	^ paused
]

{ #category : #pausing }
GtLPausingSessionEntryReader >> resume [
	resumed signal
]
