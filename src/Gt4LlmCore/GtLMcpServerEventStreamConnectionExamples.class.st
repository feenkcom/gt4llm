"
I show {{gtClass:GtLMcpServerEventStreamConnection}} on in-memory and failing streams: the event format, the heartbeat, and how a connection is closed.
"
Class {
	#name : #GtLMcpServerEventStreamConnectionExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #examples }
GtLMcpServerEventStreamConnectionExamples >> closedConnection [
	"A closed connection enqueues and writes nothing"

	<gtExample>
	| stream connection |
	stream := ByteArray new writeStream.
	connection := (self connectionOn: stream)
			heartbeatMilliseconds: 10;
			yourself.
	self assert: connection isClosed not.
	connection close.
	self assert: connection isClosed.
	self assert: connection closeReason equals: 'closed'.
	connection enqueueFrame: 'event'.
	self assert: connection pendingFramesCount equals: 0.
	connection writeNextFrameOrHeartbeat.
	self assert: stream contents isEmpty.
	^ connection
]

{ #category : #examples }
GtLMcpServerEventStreamConnectionExamples >> connectionClosedWhileRunning [
	"Closing a connection from another process ends #run at once, long before the next heartbeat"

	<gtExample>
	| stream connection ended |
	stream := ByteArray new writeStream.
	connection := self connectionOn: stream.
	ended := Semaphore new.
	[ [ connection run.
	ended signal ] fork.
	connection enqueueFrame: 'event'.
	GtLMcpServerToolsListChangedPluginExamples new
		waitUntil: [ stream contents notEmpty ].
	connection close.
	self assert: (ended waitTimeoutMilliseconds: 1000) not ]
		ensure: [ connection close ].
	self assert: connection isClosed.
	^ connection
]

{ #category : #examples }
GtLMcpServerEventStreamConnectionExamples >> connectionOfClientThatClosed [
	"A client that closed the connection is noticed when the heartbeat is due, before writing it: the write would still succeed. This stream answers like a socket stream once it is peeked"

	<gtExample>
	| stream connection |
	stream := GtLMcpServerExampleFailingStream new
			beDisconnected;
			yourself.
	connection := (self connectionOn: stream)
			heartbeatMilliseconds: 10;
			yourself.
	connection run.
	self assert: connection isClosed.
	self assert: connection closeReason equals: 'The client closed the connection'.
	self assert: stream writeAttempts equals: 0.
	^ connection
]

{ #category : #examples }
GtLMcpServerEventStreamConnectionExamples >> connectionOfClientThatIsGone [
	"Writing to a client that is gone fails and closes the connection; with nothing to send, the heartbeat is the write that fails"

	<gtExample>
	| stream connection |
	stream := GtLMcpServerExampleFailingStream new.
	connection := (self connectionOn: stream)
			heartbeatMilliseconds: 10;
			yourself.
	connection run.
	self assert: connection isClosed.
	self assert: (connection closeReason includesSubstring: 'The client is gone').
	self assert: stream writeAttempts equals: 1.
	^ connection
]

{ #category : #utils }
GtLMcpServerEventStreamConnectionExamples >> connectionOn: aStream [
	^ GtLMcpServerEventStreamConnection onStream: aStream
]

{ #category : #examples }
GtLMcpServerEventStreamConnectionExamples >> connectionWithUnexpectedError [
	"An error that is not a network error is not taken for a client that is gone: #run signals it, and the plugin has the server record it"

	<gtExample>
	| stream connection failure |
	stream := GtLMcpServerExampleFailingStream new
			failWith: Error;
			yourself.
	connection := (self connectionOn: stream)
			heartbeatMilliseconds: 10;
			yourself.
	failure := [ connection run.
		nil ] on: Error do: [ :anError | anError return: anError messageText ].
	self assert: failure equals: 'The client is gone'.
	^ connection
]

{ #category : #examples }
GtLMcpServerEventStreamConnectionExamples >> connectionWritingFrame [
	"An enqueued frame is written as one event, encoded as UTF-8"

	<gtExample>
	| stream connection data |
	stream := ByteArray new writeStream.
	connection := self connectionOn: stream.
	data := 'caf' , (String with: (Character value: 233)).
	connection enqueueFrame: data.
	self assert: connection pendingFramesCount equals: 1.
	connection writeNextFrameOrHeartbeat.
	self assert: connection pendingFramesCount equals: 0.
	self
		assert: stream contents
		equals: ('data: ' , data , String crlf , String crlf) utf8Encoded.
	^ connection
]

{ #category : #examples }
GtLMcpServerEventStreamConnectionExamples >> connectionWritingHeartbeat [
	"Without a frame for heartbeatMilliseconds, a comment line is written"

	<gtExample>
	| stream connection |
	stream := ByteArray new writeStream.
	connection := (self connectionOn: stream)
			heartbeatMilliseconds: 10;
			yourself.
	connection writeNextFrameOrHeartbeat.
	self
		assert: stream contents utf8Decoded
		equals: ': ping' , String crlf , String crlf.
	self
		assert: ([ connection heartbeatMilliseconds: 1.
			false ] on: Error do: [ :anError | true ]).
	^ connection
]

{ #category : #examples }
GtLMcpServerEventStreamConnectionExamples >> eventTexts [
	"Each line of the data becomes a data line, whatever its line ending; an empty line ends the event"

	<gtExample>
	| connection crlf |
	connection := self connectionOn: ByteArray new writeStream.
	crlf := String crlf.
	self
		assert: (connection eventTextFor: '{"a":1}')
		equals: 'data: {"a":1}' , crlf , crlf.
	self
		assert: (connection eventTextFor: 'a' , String lf , 'b' , crlf , 'c')
		equals: 'data: a' , crlf , 'data: b' , crlf , 'data: c' , crlf , crlf.
	^ connection
]
