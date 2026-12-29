"
I exchange newline-delimited JSON with an agent process over its stdin and stdout, the stdio transport of ACP. The agent process is a {{gtClass:GtLACPProcess}}, or an object with its protocol such as the in-image {{gtClass:GtLACPFixtureServer}}.

After {{gtMethod:GtLACPStdioTransport>>#start}}, a reader process at user background priority polls stdout every 10 ms and gives each complete line to the connection, in that reader process. When the agent process exits or reading fails, I tell the connection that it failed. Writes are serialised by a lock; {{gtMethod:GtLACPStdioTransport>>#close}} stops the reader and the agent process.
"
Class {
	#name : #GtLACPStdioTransport,
	#superclass : #GtLACPTransport,
	#instVars : [
		'agentProcess',
		'reader',
		'buffer',
		'writeLock'
	],
	#category : #'Gt4Llm-ACP-Core'
}

{ #category : #io }
GtLACPStdioTransport >> acceptChunk: aString [
	| start delimiter line |
	buffer := buffer , aString.
	start := 1.
	[ [ (delimiter := buffer indexOf: Character lf startingAt: start) > 0 ]
		whileTrue: [ line := (buffer copyFrom: start to: delimiter - 1) trimBoth.
			start := delimiter + 1.
			line isEmpty ifFalse: [ connection receive: (STONJSON fromString: line) ] ] ]
		ensure: [ start > 1 ifTrue: [ buffer := buffer copyFrom: start to: buffer size ] ]
]

{ #category : #accessing }
GtLACPStdioTransport >> agentProcess [
 ^ agentProcess
]

{ #category : #accessing }
GtLACPStdioTransport >> agentProcess: anObject [
 agentProcess := anObject
]

{ #category : #accessing }
GtLACPStdioTransport >> buffer [
 ^ buffer
]

{ #category : #accessing }
GtLACPStdioTransport >> buffer: anObject [
 buffer := anObject
]

{ #category : #lifecycle }
GtLACPStdioTransport >> close [
	state := #stopped.
	reader
		ifNotNil: [ reader == Processor activeProcess ifFalse: [ reader terminate ] ].
	agentProcess ifNotNil: [ :aProcess | aProcess stop ]
]

{ #category : #views }
GtLACPStdioTransport >> gtProcessFor: aView [
 <gtView>
 agentProcess ifNil: [ ^ aView empty ].
 ^ aView forward title: 'Agent process'; priority: 0;
  object: [ agentProcess ]; view: #gtProcessFor:
]

{ #category : #accessing }
GtLACPStdioTransport >> initialize [
 super initialize.
 buffer := ''.
 writeLock := Mutex new
]

{ #category : #io }
GtLACPStdioTransport >> poll [
 agentProcess pollStderr.
 self acceptChunk: agentProcess pollStdout
]

{ #category : #accessing }
GtLACPStdioTransport >> reader [
 ^ reader
]

{ #category : #accessing }
GtLACPStdioTransport >> reader: anObject [
 reader := anObject
]

{ #category : #io }
GtLACPStdioTransport >> send: aDictionary [
 state = #running ifFalse: [ self error: 'Transport is not running' ].
 writeLock critical: [ agentProcess write: (STONJSON toString: aDictionary), String lf ]
]

{ #category : #lifecycle }
GtLACPStdioTransport >> start [
 agentProcess start.
 state := #running.
 reader := [
  [ [ state = #running ] whileTrue: [
    self poll.
    agentProcess isRunning ifFalse: [
     self poll.
     state := #closed.
     connection failed: 'Agent process exited' ].
    state = #running ifTrue: [ (Delay forMilliseconds: 10) wait ] ] ]
  on: Error do: [ :ex |
   state := #failed.
   connection failed: ex messageText.
   agentProcess stop ] ] forkAt: Processor userBackgroundPriority
]

{ #category : #accessing }
GtLACPStdioTransport >> writeLock [
 ^ writeLock
]

{ #category : #accessing }
GtLACPStdioTransport >> writeLock: anObject [
 writeLock := anObject
]
