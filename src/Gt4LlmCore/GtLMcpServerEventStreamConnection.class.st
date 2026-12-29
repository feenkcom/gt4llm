"
I write the events of one event stream (text/event-stream) to the stream of its connection. {{gtMethod:GtLMcpServerEventStreamConnection>>#run}} writes, in the process that serves the connection and until I am closed:
- the frames enqueued from other processes with {{gtMethod:GtLMcpServerEventStreamConnection>>#enqueueFrame:}}, each as one event of data lines;
- a comment line (': ping') when no frame came for {{gtMethod:GtLMcpServerEventStreamConnection>>#heartbeatMilliseconds}}.
Before a heartbeat I check that the client did not close the connection ({{gtMethod:GtLMcpServerEventStreamConnection>>#isStreamConnected}}); a network error, e.g. writing to a client that is gone, closes me too. {{gtMethod:GtLMcpServerEventStreamConnection>>#close}} can be sent from any process: {{gtMethod:GtLMcpServerEventStreamConnection>>#run}} then ends at once, or, when it is blocked writing to a client that does not read, when that write times out.
"
Class {
	#name : #GtLMcpServerEventStreamConnection,
	#superclass : #Object,
	#instVars : [
		'stream',
		'closed',
		'closeReason',
		'frames',
		'framesAvailable',
		'heartbeatMilliseconds',
		'openedAt'
	],
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #accessing }
GtLMcpServerEventStreamConnection class >> checkHeartbeatMilliseconds: anInteger [
	"A heartbeat interval must be an integer of at least 10 milliseconds: the process that writes it runs above the UI, and 0 would write heartbeats without pause"

	(anInteger isInteger and: [ anInteger >= 10 ])
		ifFalse: [ self
				error: 'The heartbeat interval must be an integer of at least 10 milliseconds' ]
]

{ #category : #accessing }
GtLMcpServerEventStreamConnection class >> defaultHeartbeatMilliseconds [
	^ 30000
]

{ #category : #'instance creation' }
GtLMcpServerEventStreamConnection class >> onStream: aStream [
	^ self new initializeOnStream: aStream
]

{ #category : #actions }
GtLMcpServerEventStreamConnection >> close [
	"Close me; can be sent from any process. #run then ends at once, or, when it is blocked writing to a client that does not read, when the write times out"

	self closeBecause: 'closed'
]

{ #category : #private }
GtLMcpServerEventStreamConnection >> closeBecause: aString [
	closed ifTrue: [ ^ self ].
	closeReason := aString.
	closed := true.
	framesAvailable signal
]

{ #category : #accessing }
GtLMcpServerEventStreamConnection >> closeReason [
	"Why I was closed: 'closed', or the description of the error that closed me; nil while I am open"

	^ closeReason
]

{ #category : #actions }
GtLMcpServerEventStreamConnection >> destroySocket [
	"Abort the connection of my socket stream, if it has one: closing it normally would first write again what a blocked write left in its buffer, for up to a minute"

	(stream respondsTo: #socket) ifFalse: [ ^ self ].
	stream socket ifNotNil: [ :aSocket | aSocket destroy ]
]

{ #category : #actions }
GtLMcpServerEventStreamConnection >> enqueueFrame: aString [
	"Enqueue aString, the data of one event, to be written by #run in its process; does nothing once I am closed"

	self isClosed ifTrue: [ ^ self ].
	frames nextPut: aString.
	framesAvailable signal
]

{ #category : #private }
GtLMcpServerEventStreamConnection >> eventTextFor: aString [
	"An event whose data is aString: one data line for each line of aString, then an empty line"

	^ String
		streamContents: [ :aStream | 
			aString lines
				do: [ :aLine | 
					aStream
						nextPutAll: 'data: ';
						nextPutAll: aLine;
						nextPutAll: String crlf ].
			aStream nextPutAll: String crlf ]
]

{ #category : #accessing }
GtLMcpServerEventStreamConnection >> heartbeatMilliseconds [
	^ heartbeatMilliseconds
]

{ #category : #accessing }
GtLMcpServerEventStreamConnection >> heartbeatMilliseconds: anInteger [
	self class checkHeartbeatMilliseconds: anInteger.
	heartbeatMilliseconds := anInteger
]

{ #category : #initialization }
GtLMcpServerEventStreamConnection >> initializeOnStream: aStream [
	stream := aStream.
	closed := false.
	frames := SharedQueue new.
	framesAvailable := Semaphore new.
	heartbeatMilliseconds := self class defaultHeartbeatMilliseconds.
	openedAt := DateAndTime now
]

{ #category : #testing }
GtLMcpServerEventStreamConnection >> isClosed [
	^ closed
]

{ #category : #testing }
GtLMcpServerEventStreamConnection >> isStreamConnected [
	"Whether the client is still connected. A socket notices that the client closed the connection only when it is read, and the next write would still succeed: peeking with #isDataAvailable updates it. A client that only closed its sending side counts as gone too. Streams that are not connections, as in the examples, count as connected"

	(stream respondsTo: #isConnected) ifFalse: [ ^ true ].
	stream isDataAvailable.
	^ stream isConnected
]

{ #category : #accessing }
GtLMcpServerEventStreamConnection >> openedAt [
	^ openedAt
]

{ #category : #accessing }
GtLMcpServerEventStreamConnection >> pendingFramesCount [
	^ frames size
]

{ #category : #printing }
GtLMcpServerEventStreamConnection >> printOn: aStream [
	super printOn: aStream.
	aStream
		nextPutAll: (self isClosed
				ifTrue: [ ' (closed: ' , closeReason asString , ')' ]
				ifFalse: [ ' (open)' ])
]

{ #category : #running }
GtLMcpServerEventStreamConnection >> run [
	"Write my frames and heartbeats until I am closed. A network error, such as writing to a client that is gone, closes me; other errors are signalled, for the process that serves me to handle them"

	[ [ self isClosed ] whileFalse: [ self writeNextFrameOrHeartbeat ] ]
		on: NetworkError
		do: [ :anError | self closeBecause: anError description ]
]

{ #category : #private }
GtLMcpServerEventStreamConnection >> writeFrame: aString [
	self writeText: (self eventTextFor: aString)
]

{ #category : #private }
GtLMcpServerEventStreamConnection >> writeHeartbeat [
	"A comment line: clients ignore it, and writing it fails when the client is gone"

	self writeText: ': ping' , String crlf , String crlf
]

{ #category : #running }
GtLMcpServerEventStreamConnection >> writeNextFrameOrHeartbeat [
	"Wait up to heartbeatMilliseconds for a frame, then write it. When none came, write a heartbeat; but first check the connection: a client that closed it is noticed before the next write, which would still succeed"

	| timedOut |
	timedOut := framesAvailable waitTimeoutMilliseconds: heartbeatMilliseconds.
	self isClosed ifTrue: [ ^ self ].
	timedOut
		ifFalse: [ ^ frames nextOrNil ifNotNil: [ :aFrame | self writeFrame: aFrame ] ].
	self isStreamConnected
		ifFalse: [ ^ self closeBecause: 'The client closed the connection' ].
	self writeHeartbeat
]

{ #category : #private }
GtLMcpServerEventStreamConnection >> writeText: aString [
	"Write aString as UTF-8 and flush it: the stream is the binary socket stream of the connection"

	self isClosed ifTrue: [ ^ self ].
	stream
		nextPutAll: aString utf8Encoded;
		flush
]
