"
I show {{gtClass:GtLMcpServerToolsListChangedPlugin}}: the capability, the event stream response, the notifications on open streams, and when the streams are closed, also over HTTP with a running server.
"
Class {
	#name : #GtLMcpServerToolsListChangedPluginExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #examples }
GtLMcpServerToolsListChangedPluginExamples >> eventStreamOfClientThatIsGone [
	"When the client closes its connection, the stream notices it when the next heartbeat is due, before writing it, and is closed and unregistered"

	<gtExample>
	| server plugin opened connection |
	server := self startedServerWithPlugin.
	[ plugin := server plugins first.
	plugin heartbeatMilliseconds: 100.
	opened := self openEventStreamOn: server.
	self waitUntil: [ plugin connectionsSnapshot size = 1 ].
	connection := plugin connectionsSnapshot first.
	opened key close.
	self waitUntil: [ plugin connectionsSnapshot isEmpty ].
	self assert: connection closeReason equals: 'The client closed the connection' ]
		ensure: [ opened ifNotNil: [ opened key close ].
			server stop ].
	^ plugin
]

{ #category : #examples }
GtLMcpServerToolsListChangedPluginExamples >> eventStreamOverHttp [
	"A client opens an event stream on a running server: the headers come without a Content-Length, a tool change arrives as an event, and stopping the server closes the connection"

	<gtExample>
	| server plugin opened socketStream event |
	server := self startedServerWithPlugin.
	[ plugin := server plugins first.
	opened := self openEventStreamOn: server.
	socketStream := opened key.
	self assert: (opened value beginsWith: 'HTTP/1.1 200').
	self assert: (opened value includesSubstring: 'text/event-stream').
	self assert: (opened value asLowercase includesSubstring: 'content-length') not.
	self waitUntil: [ plugin connectionsSnapshot size = 1 ].
	server addTool: self serverExamples noArgumentsServerTool.
	event := self readUntilEmptyLineFrom: socketStream.
	self
		assert: ((self jsonOfEvent: event) at: 'method')
		equals: 'notifications/tools/list_changed'.
	server stop.
	self waitUntil: [ plugin connectionsSnapshot isEmpty ].
	self assert: (self isClosedByServer: socketStream) ]
		ensure: [ socketStream ifNotNil: [ socketStream close ].
			server stop ].
	^ plugin
]

{ #category : #examples }
GtLMcpServerToolsListChangedPluginExamples >> eventStreamRequest [
	"A GET that opens an event stream, as an MCP client sends it"

	<gtExample>
	^ (ZnRequest get: '/')
		setAccept: 'text/event-stream';
		yourself
]

{ #category : #examples }
GtLMcpServerToolsListChangedPluginExamples >> eventStreamResponse [
	"A GET that accepts text/event-stream is answered by the plugin with an event stream response, without an entity: Zinc then keeps the connection for the stream"

	<gtExample>
	| response |
	response := self serverWithToolsListChangedPlugin
			handleRequest: self eventStreamRequest.
	self assert: response class equals: GtLMcpServerEventStreamResponse.
	self assert: response statusLine code equals: 200.
	self assert: (response headers at: 'Content-Type') equals: 'text/event-stream'.
	self assert: (response headers at: 'Cache-Control') equals: 'no-cache'.
	self assert: (response headers at: 'Connection') equals: 'keep-alive'.
	self assert: response hasEntity not.
	self assert: response wantsConnectionClose.
	^ response
]

{ #category : #examples }
GtLMcpServerToolsListChangedPluginExamples >> eventStreamWithUnexpectedError [
	"An error while serving a stream, other than a network error, cannot be answered to the client any more: it is recorded in the server's errors with the request that opened the stream, and the stream is closed and unregistered"

	<gtExample>
	| server plugin request errorsCount record |
	server := self startedServerWithPlugin.
	[ plugin := server plugins first.
	plugin heartbeatMilliseconds: 10.
	request := self eventStreamRequest.
	errorsCount := server errorsSnapshot size.
	plugin
		serveEventStreamOn: (GtLMcpServerExampleFailingStream new
				failWith: Error;
				yourself)
		request: request
		server: server.
	self assert: plugin connectionsSnapshot isEmpty.
	self assert: server errorsSnapshot size equals: errorsCount + 1.
	record := server errorsSnapshot last.
	self assert: record class equals: GtLMcpServerRpcErrorRecord.
	self assert: record request == request.
	self assert: (record errorReason includesSubstring: 'The client is gone') ]
		ensure: [ server stop ].
	^ plugin
]

{ #category : #examples }
GtLMcpServerToolsListChangedPluginExamples >> getRequestsWithoutEventStream [
	"A GET that does not accept text/event-stream, and any GET to a server without the plugin, are answered with 405"

	<gtExample>
	| server |
	server := self serverWithToolsListChangedPlugin.
	self
		assert: (server handleRequest: self serverExamples getServerRequest) statusLine code
		equals: 405.
	self
		assert: (GtLMcpServer new handleRequest: self eventStreamRequest) statusLine code
		equals: 405.
	^ server
]

{ #category : #utils }
GtLMcpServerToolsListChangedPluginExamples >> isClosedByServer: aSocketStream [
	^ [ aSocketStream next isNil ]
		on: ConnectionClosed , ConnectionTimedOut
		do: [ :anException | anException class = ConnectionClosed ]
]

{ #category : #utils }
GtLMcpServerToolsListChangedPluginExamples >> jsonOfEvent: aString [
	"The JSON of the data of the event aString, which has one data line"

	self assert: (aString beginsWith: 'data: ').
	self assert: (aString endsWith: String crlf , String crlf).
	^ STONJSON fromString: (aString allButFirst: 6) trimBoth
]

{ #category : #utils }
GtLMcpServerToolsListChangedPluginExamples >> openEventStreamOn: aServer [
	"Open an event stream on the running aServer like an HTTP client, and answer the socket stream after the response headers, with the headers; the socket is closed when reading the headers fails"

	| socketStream headers |
	socketStream := ZdcSocketStream
			openConnectionToHostNamed: 'localhost'
			port: aServer port.
	[ socketStream timeout: 5.
	socketStream
		nextPutAll: ('GET / HTTP/1.1' , String crlf , 'Host: localhost' , String crlf
				, 'Accept: text/event-stream' , String crlf , String crlf) asByteArray;
		flush.
	headers := self readUntilEmptyLineFrom: socketStream ]
		ifCurtailed: [ socketStream close ].
	^ socketStream -> headers
]

{ #category : #utils }
GtLMcpServerToolsListChangedPluginExamples >> readUntilEmptyLineFrom: aSocketStream [
	"The text read from aSocketStream up to and with the next empty line"

	| bytes terminator |
	bytes := ByteArray new writeStream.
	terminator := (String crlf , String crlf) asByteArray.
	[ bytes contents endsWith: terminator ]
		whileFalse: [ bytes
				nextPut: (aSocketStream next ifNil: [ ^ self error: 'The stream was closed' ]) ].
	^ bytes contents utf8Decoded
]

{ #category : #utils }
GtLMcpServerToolsListChangedPluginExamples >> serverExamples [
	^ GtLMcpServerExamples new
]

{ #category : #examples }
GtLMcpServerToolsListChangedPluginExamples >> serverWithToolsListChangedPlugin [
	"The plugin says in the tools capability that it notifies changes, also when the server has no tools yet. It belongs to one server"

	<gtExample>
	| server plugin |
	server := GtLMcpServer new.
	self assert: (server getCapabilities includesKey: 'tools') not.
	plugin := server addPlugin: GtLMcpServerToolsListChangedPlugin new.
	self assert: ((server getCapabilities at: 'tools') at: 'listChanged').
	server addTool: self serverExamples noArgumentsServerTool.
	self assert: ((server getCapabilities at: 'tools') at: 'listChanged').
	self
		assert: ([ GtLMcpServer new addPlugin: plugin.
			false ] on: Error do: [ :anError | true ]).
	self
		assert: ([ plugin heartbeatMilliseconds: 0.
			false ] on: Error do: [ :anError | true ]).
	^ server
]

{ #category : #utils }
GtLMcpServerToolsListChangedPluginExamples >> startedServerWithPlugin [
	"A running server with the plugin, on a free port; stop it after use"

	| server |
	server := GtLMcpServer new.
	server port: GtLOnDemandMcpServer new findAvailablePort.
	server addPlugin: GtLMcpServerToolsListChangedPlugin new.
	server start.
	^ server
]

{ #category : #examples }
GtLMcpServerToolsListChangedPluginExamples >> streamsBeyondTheMaximum [
	"Beyond the maximum number of open streams, the streams of clients that are gone are closed first, then the oldest; lowering the maximum closes the streams beyond it"

	<gtExample>
	| server plugin live gone newer |
	server := self startedServerWithPlugin.
	[ plugin := server plugins first.
	plugin maximumConnections: 2.
	live := GtLMcpServerEventStreamConnection onStream: ByteArray new writeStream.
	gone := GtLMcpServerEventStreamConnection
			onStream: (GtLMcpServerExampleFailingStream new
					beDisconnected;
					yourself).
	newer := GtLMcpServerEventStreamConnection onStream: ByteArray new writeStream.
	{live.
		gone.
		newer} do: [ :aConnection | plugin registerConnection: aConnection ].
	self
		assert: plugin connectionsSnapshot
		equals: {live.
				newer}.
	self assert: gone closeReason equals: 'The client closed the connection'.
	plugin maximumConnections: 1.
	self assert: plugin connectionsSnapshot equals: {newer}.
	self
		assert: live closeReason
		equals: 'closed: more than the maximum number of streams' ]
		ensure: [ server stop.
			{live.
				gone.
				newer} do: [ :aConnection | plugin unregisterConnection: aConnection ] ].
	self
		assert: ([ plugin maximumConnections: 0.
			false ] on: Error do: [ :anError | true ]).
	^ plugin
]

{ #category : #examples }
GtLMcpServerToolsListChangedPluginExamples >> streamsClosedOnStop [
	"Stopping the server closes its open streams; a stream that registers after the stop, from a request handled just before it, is closed at once"

	<gtExample>
	| server plugin connection late |
	server := self startedServerWithPlugin.
	[ plugin := server plugins first.
	connection := GtLMcpServerEventStreamConnection
			onStream: ByteArray new writeStream.
	plugin registerConnection: connection.
	self assert: connection isClosed not ] ensure: [ server stop ].
	self assert: connection isClosed.
	late := GtLMcpServerEventStreamConnection onStream: ByteArray new writeStream.
	plugin registerConnection: late.
	self assert: late isClosed.
	plugin
		unregisterConnection: connection;
		unregisterConnection: late.
	self assert: plugin connectionsSnapshot isEmpty.
	^ plugin
]

{ #category : #examples }
GtLMcpServerToolsListChangedPluginExamples >> streamsClosedWhenPluginRemoved [
	"Removing the plugin closes its streams; the server answers a later event stream request with 405"

	<gtExample>
	| server plugin connection |
	server := self startedServerWithPlugin.
	[ plugin := server plugins first.
	connection := GtLMcpServerEventStreamConnection
			onStream: ByteArray new writeStream.
	plugin registerConnection: connection.
	server removePlugin: plugin.
	self assert: connection isClosed.
	self
		assert: (server handleRequest: self eventStreamRequest) statusLine code
		equals: 405 ] ensure: [ server stop ].
	plugin unregisterConnection: connection.
	^ plugin
]

{ #category : #examples }
GtLMcpServerToolsListChangedPluginExamples >> streamsNotifiedOfToolsChange [
	"A tool change enqueues notifications/tools/list_changed on every open stream, which writes it as one event. While a notification is pending on a stream, further changes add none: the client lists the tools after it"

	<gtExample>
	| server plugin streams connections |
	server := self startedServerWithPlugin.
	[ plugin := server plugins first.
	streams := (1 to: 2) collect: [ :each | ByteArray new writeStream ].
	connections := streams
			collect: [ :aStream | GtLMcpServerEventStreamConnection onStream: aStream ].
	connections do: [ :aConnection | plugin registerConnection: aConnection ].
	self assert: plugin connectionsSnapshot size equals: 2.
	server addTool: self serverExamples noArgumentsServerTool.
	server removeToolNamed: self serverExamples noArgumentsServerTool name.
	self
		assert: (connections collect: [ :aConnection | aConnection pendingFramesCount ])
		equals: #(1 1).
	connections first writeNextFrameOrHeartbeat.
	self
		assert: (self jsonOfEvent: streams first contents utf8Decoded)
		equals: {'jsonrpc' -> '2.0'.
				'method' -> 'notifications/tools/list_changed'} asDictionary ]
		ensure: [ server stop.
			connections do: [ :aConnection | plugin unregisterConnection: aConnection ] ].
	self assert: plugin connectionsSnapshot isEmpty.
	^ plugin
]

{ #category : #utils }
GtLMcpServerToolsListChangedPluginExamples >> waitUntil: aBlock [
	"Wait up to 5 seconds until aBlock answers true"

	| deadline |
	deadline := Time millisecondClockValue + 5000.
	[ aBlock value ]
		whileFalse: [ self assert: Time millisecondClockValue < deadline description: 'Timed out'.
			(Delay forMilliseconds: 10) wait ]
]
