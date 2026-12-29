"
I tell the clients of a {{gtClass:GtLMcpServer}} when its tools change (MCP Streamable HTTP transport): a client opens an event stream with a GET request that accepts text/event-stream, and when the server announces {{gtClass:GtLMcpServerToolsChangedAnnouncement}} I send notifications/tools/list_changed on every open stream, unless one is still pending there. I add listChanged true to the tools capability.
Each stream is a {{gtClass:GtLMcpServerEventStreamConnection}}, served in the Zinc worker process of its HTTP connection for as long as it is open; it holds that process and a socket. A stream is closed:
- when its client closed the connection: noticed when the next heartbeat is due ({{gtMethod:GtLMcpServerToolsListChangedPlugin>>#heartbeatMilliseconds}}, 30 s by default), or by a write that fails;
- when the server stops ({{gtMethod:GtLMcpServer>>#stop}} sends {{gtMethod:GtLMcpServerToolsListChangedPlugin>>#serverStopped:}}) or I am removed from it ({{gtMethod:GtLMcpServerToolsListChangedPlugin>>#detachFrom:}});
- when more than {{gtMethod:GtLMcpServerToolsListChangedPlugin>>#maximumConnections}} streams are open (16 by default): first the streams whose client is gone, then the oldest. This bounds the sockets I hold: all sockets of the image share a VM table of external semaphores (about 80 sockets), and when it is full, the process that opens or accepts the next socket fails, e.g. the listener of a server.
When a stream ends, its socket is destroyed. A client whose machine disappeared, without closing the connection, is noticed only when the network gives up, after minutes. A client that does not read keeps its stream until the socket's write buffers are full; a write blocked on it keeps the stream's process and socket until the write times out, also after the stream was closed. Errors while serving a stream, other than network errors, are recorded in the server's errors. Stopping the Zinc server directly, not through {{gtMethod:GtLMcpServer>>#stop}}, does not tell me: its open streams stay until their clients are gone.
Clients open the stream when they connect and read the capabilities when they initialize: add me with {{gtMethod:GtLMcpServer>>#addPlugin:}} before clients connect. Clients retry a closed stream only for a few seconds: after the server was stopped and started again, or after adding me to a running server, reconnect the clients (e.g. /mcp in Claude Code) to get notifications again.
I belong to one server.
"
Class {
	#name : #GtLMcpServerToolsListChangedPlugin,
	#superclass : #GtLMcpServerPlugin,
	#instVars : [
		'server',
		'connections',
		'connectionsMutex',
		'heartbeatMilliseconds',
		'maximumConnections'
	],
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #accessing }
GtLMcpServerToolsListChangedPlugin class >> defaultMaximumConnections [
	"Each open stream holds a socket and a Zinc worker process. All sockets of the image share the VM's table of external semaphores (256 entries, three per socket, so about 80 sockets): when it is full, the process that opens or accepts the next socket fails, e.g. the listener of a server"

	^ 16
]

{ #category : #hooks }
GtLMcpServerToolsListChangedPlugin >> addCapabilitiesTo: aCapabilitiesDictionary [
	"Say that I notify changes of the tools; also when the server has no tools yet, as they can be added later"

	(aCapabilitiesDictionary at: 'tools' ifAbsentPut: [ Dictionary new ])
		at: 'listChanged'
		put: true
]

{ #category : #hooks }
GtLMcpServerToolsListChangedPlugin >> attachTo: anMcpServer [
	server ifNotNil: [ ^ self error: 'The plugin is already added to a server' ].
	server := anMcpServer.
	anMcpServer
		when: GtLMcpServerToolsChangedAnnouncement
		send: #onToolsChanged:
		to: self
]

{ #category : #actions }
GtLMcpServerToolsListChangedPlugin >> closeConnections [
	"Close my open connections: each one ends its stream, and the Zinc worker process of its HTTP connection closes the socket"

	self connectionsSnapshot do: [ :aConnection | aConnection close ]
]

{ #category : #private }
GtLMcpServerToolsListChangedPlugin >> closeConnectionsBeyondMaximum [
	"Close connections until at most #maximumConnections are open: first those whose client is gone, then the oldest, as a client that opens a new stream has usually lost its old one"

	| gone oldest |
	oldest := OrderedCollection new.
	connectionsMutex
		critical: [ connections size > maximumConnections
				ifTrue: [ gone := connections
							reject: [ :aConnection | aConnection isClosed not and: [ aConnection isStreamConnected ] ].
					connections removeAll: gone.
					[ connections size > maximumConnections ]
						whileTrue: [ oldest add: connections removeFirst ] ] ].
	gone
		ifNotNil: [ gone
				do: [ :aConnection | aConnection closeBecause: 'The client closed the connection' ] ].
	oldest
		do: [ :aConnection | aConnection closeBecause: 'closed: more than the maximum number of streams' ]
]

{ #category : #accessing }
GtLMcpServerToolsListChangedPlugin >> connectionsSnapshot [
	"My open connections"

	^ connectionsMutex critical: [ connections asArray ]
]

{ #category : #hooks }
GtLMcpServerToolsListChangedPlugin >> detachFrom: anMcpServer [
	anMcpServer unsubscribe: self.
	server := nil.
	self closeConnections
]

{ #category : #private }
GtLMcpServerToolsListChangedPlugin >> eventStreamHeaders [
	"Connection: keep-alive keeps the stream open; the connection is closed when the stream ends (GtLMcpServerEventStreamResponse>>#wantsConnectionClose)"

	^ ZnHeaders defaultResponseHeaders
		at: 'Content-Type' put: 'text/event-stream';
		at: 'Cache-Control' put: 'no-cache';
		at: 'Connection' put: 'keep-alive';
		yourself
]

{ #category : #views }
GtLMcpServerToolsListChangedPlugin >> gtConnectionsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Event streams';
		priority: 10;
		items: [ self connectionsSnapshot ];
		column: 'Opened' text: [ :aConnection | aConnection openedAt asStringYMDHMS ];
		column: 'State'
			text: [ :aConnection | 
				aConnection isClosed
					ifTrue: [ 'closed: ' , aConnection closeReason ]
					ifFalse: [ 'open' ] ];
		column: 'Pending frames'
			text: [ :aConnection | aConnection pendingFramesCount ];
		actionButtonIcon: BrGlamorousVectorIcons cancel
			tooltip: 'Close all streams'
			action: [ :aButton | self closeConnections ];
		actionUpdateButton
]

{ #category : #accessing }
GtLMcpServerToolsListChangedPlugin >> heartbeatMilliseconds [
	^ heartbeatMilliseconds
]

{ #category : #accessing }
GtLMcpServerToolsListChangedPlugin >> heartbeatMilliseconds: anInteger [
	"The heartbeat interval of the streams opened from now on, a positive number of milliseconds"

	GtLMcpServerEventStreamConnection checkHeartbeatMilliseconds: anInteger.
	heartbeatMilliseconds := anInteger
]

{ #category : #initialization }
GtLMcpServerToolsListChangedPlugin >> initialize [
	super initialize.
	connections := OrderedCollection new.
	connectionsMutex := Mutex new.
	heartbeatMilliseconds := GtLMcpServerEventStreamConnection
			defaultHeartbeatMilliseconds.
	maximumConnections := self class defaultMaximumConnections
]

{ #category : #private }
GtLMcpServerToolsListChangedPlugin >> isEventStreamRequest: aZnRequest [
	^ aZnRequest method = #GET
		and: [ aZnRequest accept includesSubstring: 'text/event-stream' ]
]

{ #category : #testing }
GtLMcpServerToolsListChangedPlugin >> isServing [
	"Whether I am added to a server that is running. The server is read once: #detachFrom: can set it to nil from another process"

	| aServer |
	aServer := server.
	^ aServer notNil and: [ aServer isRunning ]
]

{ #category : #accessing }
GtLMcpServerToolsListChangedPlugin >> maximumConnections [
	^ maximumConnections
]

{ #category : #accessing }
GtLMcpServerToolsListChangedPlugin >> maximumConnections: anInteger [
	"The number of streams kept open at most; when there are more, the streams of clients that are gone are closed first, then the oldest"

	(anInteger isInteger and: [ anInteger > 0 ])
		ifFalse: [ ^ self error: 'The maximum number of streams must be a positive integer' ].
	maximumConnections := anInteger.
	self closeConnectionsBeyondMaximum
]

{ #category : #private }
GtLMcpServerToolsListChangedPlugin >> notifyToolsListChanged [
	"Enqueue notifications/tools/list_changed on my open connections, except where one is still pending: the client lists the tools after it, so one is enough. This also bounds the queue of a client that does not read"

	| aFrame |
	aFrame := self toolsListChangedFrame.
	self connectionsSnapshot
		do: [ :aConnection | aConnection pendingFramesCount = 0 ifTrue: [ aConnection enqueueFrame: aFrame ] ]
]

{ #category : #'announcement handling' }
GtLMcpServerToolsListChangedPlugin >> onToolsChanged: anAnnouncement [
	"Runs in the process that changed the tools, after the change: an error here would be signalled there"

	self notifyToolsListChanged
]

{ #category : #private }
GtLMcpServerToolsListChangedPlugin >> registerConnection: aConnection [
	"Add aConnection to my open connections. When I am not serving, because the server stopped or I was removed since the stream was requested, aConnection is closed at once, so that it does not outlive them. Beyond #maximumConnections, connections are closed (#closeConnectionsBeyondMaximum)"

	connectionsMutex critical: [ connections add: aConnection ].
	self closeConnectionsBeyondMaximum.
	self isServing ifFalse: [ aConnection close ]
]

{ #category : #hooks }
GtLMcpServerToolsListChangedPlugin >> responseForRequest: aZnRequest server: anMcpServer [
	"A GET that accepts text/event-stream opens an event stream. It is answered here and not through the server's dispatch: the stream keeps the Zinc worker process of its connection for as long as it is open"

	(self isEventStreamRequest: aZnRequest) ifFalse: [ ^ nil ].
	^ GtLMcpServerEventStreamResponse new
		statusLine: ZnStatusLine ok;
		headers: self eventStreamHeaders;
		continuation: [ :aStream | 
			self
				serveEventStreamOn: aStream
				request: aZnRequest
				server: anMcpServer ];
		yourself
]

{ #category : #private }
GtLMcpServerToolsListChangedPlugin >> serveEventStreamOn: aStream request: aZnRequest server: anMcpServer [
	"Serve the event stream that aZnRequest opened on aStream, the socket stream of its HTTP connection, until it is closed. Runs in the Zinc worker process of the connection, after the response headers were written: an error can no longer be answered to the client, and Zinc does not handle errors there (an unhandled error stops a headless image). So an error other than a network error is recorded in anMcpServer's errors, with aZnRequest, and closes the stream; in debug mode it is passed on.
	A stream whose client is already gone, e.g. because writing the headers failed, is not registered. When the stream ends, its socket is destroyed"

	| aConnection |
	aConnection := (GtLMcpServerEventStreamConnection onStream: aStream)
			heartbeatMilliseconds: heartbeatMilliseconds;
			yourself.
	[ aConnection isStreamConnected
		ifTrue: [ self registerConnection: aConnection.
			[ aConnection run ] ensure: [ self unregisterConnection: aConnection ] ] ]
		on: anMcpServer failureExceptions
		do: [ :anException | 
			anMcpServer isDebug ifTrue: [ anException pass ].
			anMcpServer
				privateAddErrorRecord: (GtLMcpServerRpcErrorRecord
						forException: anException
						request: aZnRequest
						response: nil) ].
	aConnection
		close;
		destroySocket
]

{ #category : #hooks }
GtLMcpServerToolsListChangedPlugin >> serverStopped: anMcpServer [
	self closeConnections
]

{ #category : #private }
GtLMcpServerToolsListChangedPlugin >> toolsListChangedFrame [
	^ (GtLMcpJsonRpc new
		method: 'notifications/tools/list_changed';
		yourself) asJson
]

{ #category : #private }
GtLMcpServerToolsListChangedPlugin >> unregisterConnection: aConnection [
	connectionsMutex critical: [ connections remove: aConnection ifAbsent: [  ] ].
	aConnection close
]
