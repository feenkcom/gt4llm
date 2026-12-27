Class {
	#name : #GtLMcpServerExamples,
	#superclass : #Object,
	#instVars : [
		'recordedAnnouncement'
	],
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #utils }
GtLMcpServerExamples >> assertErrorResultOf: aServer forResponse: aResponse errorsCountBefore: aNumber exceptionClass: anExceptionClass toolName: aToolName [
	"The checks of a tools/call of the tool named aToolName that signalled anExceptionClass, answered by aServer with aResponse; the server had aNumber error records before the call. Answer the error record"

	| result json record toolMessage |
	result := self toolCallResultFrom: aResponse.
	self assert: (result at: 'isError').
	json := STONJSON fromString: ((result at: 'content') first at: 'text').
	self
		assert: (json at: 'errorReason')
		equals: 'Error while performing the tool ' , aToolName.
	self
		assert: ((json at: 'errorDetails') at: 'errorClass')
		equals: anExceptionClass name asString.
	toolMessage := aServer historySnapshot last.
	self assert: toolMessage output isGtLlmErrorResult.
	self assert: toolMessage toolCall result == toolMessage output.
	self assert: aServer errorsSnapshot size equals: aNumber + 1.
	record := aServer errorsSnapshot last.
	self assert: record class equals: GtLMcpServerToolCallErrorRecord.
	self assert: record exception class equals: anExceptionClass.
	self assert: record errorReason equals: record exception description.
	self assert: record toolMessage == toolMessage.
	self assert: record toolName equals: aToolName.
	self assert: record rpcMethodDescription equals: 'tools/call ' , aToolName.
	self assert: record request isNil.
	self assert: record response isNil.
	^ record
]

{ #category : #examples }
GtLMcpServerExamples >> claudeCodeToolCallIdIfPresent [
	<gtExample>
	| server rpc received result |
	server := GtLMcpServer new.
	rpc := GtLMcpJsonRpc new params:
		{'_meta' -> {'claudecode/toolUseId' -> 'toolu_example'} asDictionary} asDictionary.
	result := server claudeCodeToolCallIdFrom: rpc ifPresent: [ :identifier |
		received := identifier.
		'block result' ].
	self assert: received equals: 'toolu_example'.
	self assert: result equals: 'block result'.
	{nil. Dictionary new.
		{'_meta' -> {'claudecode/toolUseId' -> ''} asDictionary} asDictionary.
		{'_meta' -> {'claudecode/toolUseId' -> 17} asDictionary} asDictionary}
		do: [ :params |
			rpc params: params.
			result := server claudeCodeToolCallIdFrom: rpc
				ifPresent: [ :identifier | self error: 'Must not invoke block without a valid identifier' ].
			self assert: result isNil ].
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> codexToolCallIdIfPresent [
	<gtExample>
	| server rpc received result |
	server := GtLMcpServer new.
	rpc := GtLMcpJsonRpc new params:
		{'_meta' -> {'callId' -> 'call_example'} asDictionary} asDictionary.
	result := server codexToolCallIdFrom: rpc ifPresent: [ :identifier |
		received := identifier.
		'block result' ].
	self assert: received equals: 'call_example'.
	self assert: result equals: 'block result'.
	{nil. Dictionary new.
		{'_meta' -> {'callId' -> ''} asDictionary} asDictionary.
		{'_meta' -> {'callId' -> 17} asDictionary} asDictionary}
		do: [ :params |
			rpc params: params.
			result := server codexToolCallIdFrom: rpc
				ifPresent: [ :identifier | self error: 'Must not invoke block without a valid identifier' ].
			self assert: result isNil ].
	^ server
]

{ #category : #utils }
GtLMcpServerExamples >> createBadRequestWithMessage: aMessage for: aRequest [
	|message|
	message := String streamContents: [ :out |
		out << 'Bad Request '; << aRequest method; space.
		aRequest uri printPathQueryFragmentOn: out.
		out << ('; ', aMessage) ].
	^ZnResponse 
			badRequest: aRequest
			entity: (ZnEntity textCRLF: message).
]

{ #category : #examples }
GtLMcpServerExamples >> deleteServerRequest [
	"A bare DELETE on the MCP endpoint. Per MCP's Streamable HTTP transport, DELETE is a
	request to terminate a session, not a JSON-RPC message."
	<gtExample>
	^ ZnRequest delete: '/'
]

{ #category : #examples }
GtLMcpServerExamples >> futureExecutionConfigurationInDebugMode [
	"In debug mode each request gets a copy of the server's future execution configuration that passes errors on, so that a debugger opens where they were signalled; the server's configuration itself is not changed. Otherwise requests use the configuration that is set"

	<gtExample>
	| server configuration debugConfiguration |
	server := self simpleServer.
	self assert: server isAsynchronous.
	configuration := AsyncFutureExecutionConfiguration new
			customGroup: 'MCP server examples';
			maxAmountOfWorkers: 2;
			yourself.
	server futureExecutionConfiguration: configuration.
	self assert: server futureExecutionConfiguration == configuration.
	self assert: server requestFutureExecutionConfiguration == configuration.
	server setDebug.
	debugConfiguration := server requestFutureExecutionConfiguration.
	self assert: debugConfiguration ~~ configuration.
	self
		assert: debugConfiguration errorHandler class
		equals: AsyncPassExceptionHandler.
	self assert: debugConfiguration group equals: configuration group.
	self assert: configuration errorHandler class equals: AsyncNoneErrorHandler.
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> getServerRequest [
	"A bare GET on the MCP endpoint, as sent e.g. by 'claude mcp list' to check
	reachability. Per MCP's Streamable HTTP transport, GET is a request to open an SSE
	stream for server-initiated messages, not a JSON-RPC message."
	<gtExample>
	^ ZnRequest get: '/'
]

{ #category : #examples }
GtLMcpServerExamples >> haltingServerTool [
	"A tool whose code still has a halt"

	<gtExample>
	^ GtLFunctionTool new
		name: 'Halting';
		parameters: {};
		description: 'A tool that halts';
		block: [ :functionCall | 
			Halt now.
			42 ]
]

{ #category : #examples }
GtLMcpServerExamples >> handleInitializeEchoesSupportedProtocolVersion [
	<gtExample>
	| server jsonRpc result |
	server := GtLMcpServer new.
	jsonRpc := GtLMcpJsonRpc
		on: {'jsonrpc' -> '2.0'.
				'id' -> 1.
				'method' -> 'initialize'.
				'params' -> {'protocolVersion' -> '2025-06-18'} asDictionary} asDictionary.
	result := server handleInitialize: jsonRpc.
	self assert: (result at: 'protocolVersion') equals: '2025-06-18'.
	^ result
]

{ #category : #examples }
GtLMcpServerExamples >> handleInitializeNegotiatesUnsupportedProtocolVersion [
	<gtExample>
	| server jsonRpc result |
	server := GtLMcpServer new.
	jsonRpc := GtLMcpJsonRpc
		on: {'jsonrpc' -> '2.0'.
				'id' -> 1.
				'method' -> 'initialize'.
				'params' -> {'protocolVersion' -> '1999-01-01'} asDictionary} asDictionary.
	result := server handleInitialize: jsonRpc.
	self
		assert: (result at: 'protocolVersion')
		equals: server supportedProtocolVersions first.
	^ result
]

{ #category : #examples }
GtLMcpServerExamples >> handleRequestRecordsDispatchFailureAsynchronously [
	<gtExample>
	| server request response record |
	server := self serverWithTool.
	self assert: server isAsynchronous.
	request := self
			serverRequestWithEntity: {'jsonrpc' -> '2.0'.
					'id' -> 1.
					'method' -> 'tools/call'.
					'params' -> {'invalid' -> 1} asDictionary} asDictionary.
	response := server handleRequest: request.
	self
		assert: response
		equals: (self
				createBadRequestWithMessage: 'KeyNotFound: key ''name'' not found in Dictionary'
				for: request).
	record := server errorsSnapshot last.
	self assert: record class equals: GtLMcpServerRequestHandlerErrorRecord.
	self assert: record request equals: request.
	self assert: record response equals: response.
	self assert: record rpcMethodDescription equals: 'tools/call'.
	^ record
]

{ #category : #examples }
GtLMcpServerExamples >> handleRequestRecordsDispatchFailureSynchronously [
	<gtExample>
	| server request response record |
	server := self serverWithTool.
	server beSynchronous.
	request := self
			serverRequestWithEntity: {'jsonrpc' -> '2.0'.
					'id' -> 1.
					'method' -> 'tools/call'.
					'params' -> {'invalid' -> 1} asDictionary} asDictionary.
	response := server handleRequest: request.
	self
		assert: response
		equals: (self
				createBadRequestWithMessage: 'KeyNotFound: key ''name'' not found in Dictionary'
				for: request).
	record := server errorsSnapshot last.
	self assert: record class equals: GtLMcpServerRequestHandlerErrorRecord.
	self assert: record request equals: request.
	self assert: record response equals: response.
	self assert: record rpcMethodDescription equals: 'tools/call'.
	^ record
]

{ #category : #examples }
GtLMcpServerExamples >> handleRequestRecordsInvalidRequestFailure [
	<gtExample>
	| server request response record json |
	server := self simpleServer.
	request := self simpleServerRequest.
	response := server handleRequest: request.
	self assert: response statusLine code equals: 200.
	json := STONJSON fromString: response entity contents.
	self assert: ((json at: 'error') at: 'code') equals: -32600.
	self assert: ((json at: 'error') at: 'message') equals: 'Invalid Request'.
	record := server errorsSnapshot last.
	self assert: record class equals: GtLMcpServerRpcErrorRecord.
	self assert: record request equals: request.
	self assert: record response equals: response.
	self assert: record rpcMethodDescription isNil.
	^ record
]

{ #category : #examples }
GtLMcpServerExamples >> handleRequestRecordsParseError [
	<gtExample>
	| server request response record json |
	server := self simpleServer.
	request := self malformedJsonServerRequest.
	response := server handleRequest: request.
	self assert: response statusLine code equals: 200.
	json := STONJSON fromString: response entity contents.
	self assert: ((json at: 'error') at: 'code') equals: -32700.
	self assert: ((json at: 'error') at: 'message') equals: 'Parse error'.
	record := server errorsSnapshot last.
	self assert: record class equals: GtLMcpServerRpcErrorRecord.
	self assert: record request equals: request.
	self assert: record response equals: response.
	^ record
]

{ #category : #examples }
GtLMcpServerExamples >> handleRequestRecordsParseErrorForNilContents [
	<gtExample>
	| server request response record json |
	server := self simpleServer.
	request := self nilContentsServerRequest.
	response := server handleRequest: request.
	self assert: response statusLine code equals: 200.
	json := STONJSON fromString: response entity contents.
	self assert: ((json at: 'error') at: 'code') equals: -32700.
	self assert: ((json at: 'error') at: 'message') equals: 'Parse error'.
	record := server errorsSnapshot last.
	self assert: record class equals: GtLMcpServerEmptyRequestContentsErrorRecord.
	self assert: record request equals: request.
	self assert: record response equals: response.
	self assert: record errorReason equals: 'Request body is empty'.
	^ record
]

{ #category : #examples }
GtLMcpServerExamples >> handleRequestRecordsUnknownMethodFailureAsynchronously [
	<gtExample>
	| server request response record json |
	server := self simpleServer.
	self assert: server isAsynchronous.
	request := self
		serverRequestWithEntity: {'jsonrpc' -> '2.0'.
				'id' -> 1.
				'method' -> 'foo/bar'} asDictionary.
	response := server handleRequest: request.
	self assert: response statusLine code equals: 200.
	json := STONJSON fromString: response entity contents.
	self assert: ((json at: 'error') at: 'code') equals: -32601.
	self assert: ((json at: 'error') at: 'message') equals: 'Method not found: foo/bar'.
	record := server errorsSnapshot last.
	self assert: record class equals: GtLMcpServerRequestHandlerErrorRecord.
	self assert: record request equals: request.
	self assert: record response equals: response.
	self assert: record rpcMethodDescription equals: 'foo/bar'.
	^ record
]

{ #category : #examples }
GtLMcpServerExamples >> handleRequestRecordsUnknownMethodFailureSynchronously [
	<gtExample>
	| server request response record json |
	server := self simpleServer.
	server beSynchronous.
	request := self
		serverRequestWithEntity: {'jsonrpc' -> '2.0'.
				'id' -> 1.
				'method' -> 'foo/bar'} asDictionary.
	response := server handleRequest: request.
	self assert: response statusLine code equals: 200.
	json := STONJSON fromString: response entity contents.
	self assert: ((json at: 'error') at: 'code') equals: -32601.
	self assert: ((json at: 'error') at: 'message') equals: 'Method not found: foo/bar'.
	record := server errorsSnapshot last.
	self assert: record class equals: GtLMcpServerRequestHandlerErrorRecord.
	self assert: record request equals: request.
	self assert: record response equals: response.
	self assert: record rpcMethodDescription equals: 'foo/bar'.
	^ record
]

{ #category : #examples }
GtLMcpServerExamples >> handleRequestRejectsDeleteWithMethodNotAllowed [
	"Per MCP's Streamable HTTP transport, DELETE asks the server to terminate a
	session. This server does not support session termination, so per spec it must
	answer 405 Method Not Allowed. No error record is added: this is a plain
	HTTP-level rejection, not a malformed JSON-RPC request."
	<gtExample>
	| server request response errorsCountBefore |
	server := self simpleServer.
	errorsCountBefore := server errorsSnapshot size.
	request := self deleteServerRequest.
	response := server handleRequest: request.
	self assert: response statusLine code equals: 405.
	self assert: (response entity contents includesSubstring: 'Method Not Allowed').
	self assert: server errorsSnapshot size equals: errorsCountBefore.
	^ response
]

{ #category : #examples }
GtLMcpServerExamples >> handleRequestRejectsGetWithMethodNotAllowed [
	"Per MCP's Streamable HTTP transport, a GET on the endpoint asks to open an SSE
	stream for server-initiated messages - it carries no JSON-RPC message at all. Without
	GtLMcpServerToolsListChangedPlugin this server offers no such stream, so per spec it
	must answer 405 Method Not Allowed rather than manufacture a JSON-RPC error for a
	message that was never sent. No error record is added: this is a plain HTTP-level
	rejection, not a malformed JSON-RPC request."

	<gtExample>
	| server request response errorsCountBefore |
	server := self simpleServer.
	errorsCountBefore := server errorsSnapshot size.
	request := self getServerRequest.
	response := server handleRequest: request.
	self assert: response statusLine code equals: 405.
	self assert: (response entity contents includesSubstring: 'Method Not Allowed').
	self assert: server errorsSnapshot size equals: errorsCountBefore.
	^ response
]

{ #category : #examples }
GtLMcpServerExamples >> jsonRpcNotificationDetection [
	<gtExample>
	| notification request |
	notification := GtLMcpJsonRpc
			on: {'jsonrpc' -> '2.0'.
					'method' -> 'tools/list'} asDictionary.

	self assert: notification id isNil.
	self assert: notification isNotification.

	request := GtLMcpJsonRpc
			on: {'jsonrpc' -> '2.0'.
					'id' -> 1.
					'method' -> 'tools/list'} asDictionary.

	self assert: request id equals: 1.
	self assert: request isNotification not.

	^ notification
]

{ #category : #examples }
GtLMcpServerExamples >> malformedJsonServerRequest [
	<gtExample>
	^ (ZnRequest post: '/') entity: (ZnEntity json: 'not valid json {')
]

{ #category : #examples }
GtLMcpServerExamples >> nilContentsServerRequest [
	"A POST request with no entity at all, e.g. a client that sends no body - see
	GtLMcpServer>>#createParseErrorResponseForNilContents for why this is treated as a
	JSON-RPC Parse error. A bodyless GET is a different, legitimate use of the MCP
	Streamable HTTP endpoint - see #getServerRequest instead."
	<gtExample>
	^ ZnRequest post: '/'
]

{ #category : #examples }
GtLMcpServerExamples >> noArgumentsServerTool [
	"A tool without parameters"

	<gtExample>
	^ GtLFunctionTool new
		name: 'NoArguments';
		parameters: {};
		description: 'A tool without parameters';
		block: [ :functionCall | 42 ]
]

{ #category : #support }
GtLMcpServerExamples >> recordAnnouncement: anAnnouncement [
	recordedAnnouncement := anAnnouncement
]

{ #category : #utils }
GtLMcpServerExamples >> responseOfCalling: aTool on: aServer [
	"Add aTool to aServer and answer the response of a tools/call of aTool without arguments"

	aServer addTool: aTool.
	^ aServer
		handleRequest: (self
				toolCallRequestWithId: 1
				name: aTool name
				arguments: Dictionary new)
]

{ #category : #examples }
GtLMcpServerExamples >> serverAddsErrorRecordToErrors [
	<gtExample>
	| server errorRecord |
	server := self simpleServer.
	errorRecord := GtLMcpServerRpcErrorRecordExamples new recordForParseFailure.
	server privateAddErrorRecord: errorRecord.
	self assert: server errorsSnapshot last == errorRecord.
	^ errorRecord
]

{ #category : #examples }
GtLMcpServerExamples >> serverAddsToolMessageToHistory [
	<gtExample>
	| server toolMessage toolCall |
	server := self simpleServer.
	toolCall := GtLFunctionToolCall new
		name: 'Tool';
		rawArguments: Dictionary new.
	toolMessage := GtLToolMessage new toolCall: toolCall.
	server privateAddToolMessage: toolMessage.
	self assert: server historySnapshot last == toolMessage.
	^ toolMessage
]

{ #category : #examples }
GtLMcpServerExamples >> serverAnnouncesErrorRecordAdded [
	<gtExample>
	| server errorRecord |
	server := self simpleServer.
	errorRecord := GtLMcpServerRequestHandlerErrorRecordExamples new recordForDispatchError.
	recordedAnnouncement := nil.
	server
		when: GtLMcpServerErrorRecordAddedAnnouncement
		send: #recordAnnouncement:
		to: self.
	server privateAddErrorRecord: errorRecord.
	self assert: recordedAnnouncement notNil.
	self assert: recordedAnnouncement class equals: GtLMcpServerErrorRecordAddedAnnouncement.
	self assert: recordedAnnouncement mcpServer == server.
	self assert: recordedAnnouncement errorRecord == errorRecord.
	server unsubscribe: self.
	^ recordedAnnouncement
]

{ #category : #examples }
GtLMcpServerExamples >> serverAnnouncesHistoryItemAdded [
	<gtExample>
	| server toolMessage toolCall |
	server := self simpleServer.
	toolCall := GtLFunctionToolCall new
		name: 'Tool';
		rawArguments: Dictionary new.
	toolMessage := GtLToolMessage new toolCall: toolCall.
	recordedAnnouncement := nil.
	server
		when: GtLMcpServerHistoryItemAddedAnnouncement
		send: #recordAnnouncement:
		to: self.
	server privateAddToolMessage: toolMessage.
	self assert: recordedAnnouncement notNil.
	self assert: recordedAnnouncement class equals: GtLMcpServerHistoryItemAddedAnnouncement.
	self assert: recordedAnnouncement mcpServer == server.
	self assert: recordedAnnouncement message == toolMessage.
	server unsubscribe: self.
	^ recordedAnnouncement
]

{ #category : #examples }
GtLMcpServerExamples >> serverBoundToLoopback [
	<gtExample>
	| server address |
	address := #[127 0 0 1].
	server := GtLMcpServer new bindingAddress: address.
	[ server start.
	self assert: server server isListening.
	self assert: server server serverSocket localAddress equals: address ]
		ensure: [ server stop ].
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverClearAllRemovesHistoryAndErrors [
	"clearAll removes the history and the error records, and announces the removed items; the removal of the errors is an errors announcement, on which the Errors view updates"

	<gtExample>
	| server errorRecords historyItems announcements errorsAnnouncements |
	server := self serverWithToolSignallingError.
	errorRecords := server errorsSnapshot.
	historyItems := server historySnapshot.
	self assert: errorRecords notEmpty.
	self assert: historyItems notEmpty.
	announcements := OrderedCollection new.
	errorsAnnouncements := OrderedCollection new.
	server
		when: GtLMcpServerAnnouncement
		send: #add:
		to: announcements.
	server
		when: GtLMcpServerErrorsAnnouncement
		send: #add:
		to: errorsAnnouncements.
	server clearAll.
	server
		unsubscribe: announcements;
		unsubscribe: errorsAnnouncements.
	self assert: server errorsSnapshot isEmpty.
	self assert: server historySnapshot isEmpty.
	self assert: errorsAnnouncements size equals: 1.
	self assert: errorsAnnouncements first removedErrorRecords equals: errorRecords.
	self
		assert: (announcements
				detect: [ :each | each class = GtLMcpServerHistoryItemsRemovedAnnouncement ])
				removedItems
		equals: historyItems.
	self assert: (announcements allSatisfy: [ :each | each mcpServer == server ]).
	^ server
]

{ #category : #'examples - history' }
GtLMcpServerExamples >> serverCreatedBeforeTheHistoryKeepsItsToolMessages [
	"A server created before GtLMcpServerHistory existed holds its tool messages in an AsyncMutex. Its first use replaces them with a history that keeps that lock, so the messages added through the server go to the same collection"

	<gtExample>
	| server lock |
	server := self simpleServer.
	lock := AsyncMutex
			for: (OrderedCollection with: (self toolMessageWithId: 'call-1')).
	server instVarNamed: #history put: lock.
	server privateAddToolMessage: (self toolMessageWithId: 'call-2').
	self assert: (server instVarNamed: #history) class equals: GtLMcpServerHistory.
	self
		assert: (lock lock: [ :aCollection | aCollection asArray ])
		equals: server historySnapshot.
	self
		assert: (server historySnapshot collect: [ :each | each toolCall id ])
		equals: #('call-1' 'call-2').
	^ server
]

{ #category : #'examples - history' }
GtLMcpServerExamples >> serverFindsToolMessageByToolCallId [
	<gtExample>
	| server first repeated withoutId |
	server := self simpleServer.
	first := self toolMessageWithId: 'call-1'.
	repeated := self toolMessageWithId: 'call-1'.
	withoutId := self toolMessageWithId: nil.
	self assert: (server toolMessageWithToolCallId: 'call-1') isNil.
	server
		privateAddToolMessage: withoutId;
		privateAddToolMessage: first;
		privateAddToolMessage: repeated;
		privateAddToolMessage: (self toolMessageWithId: 'call-2').
	self assert: (server toolMessageWithToolCallId: 'call-1') == first.
	self
		assert: (server toolMessageWithToolCallId: 'call-2') toolCall id
		equals: 'call-2'.
	self assert: (server toolMessageWithToolCallId: 'call-3') isNil.
	self assert: (server toolMessageWithToolCallId: nil) isNil.
	self assert: server historySnapshot size equals: 4.
	^ server
]

{ #category : #'examples - history' }
GtLMcpServerExamples >> serverForgetsToolCallIdsWhenHistoryIsCleared [
	<gtExample>
	| server message |
	server := self serverFindsToolMessageByToolCallId.
	server clearHistory.
	self assert: (server toolMessageWithToolCallId: 'call-1') isNil.
	message := self toolMessageWithId: 'call-1'.
	server privateAddToolMessage: message.
	self assert: (server toolMessageWithToolCallId: 'call-1') == message.
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverRequestWithEntity: anObject [
	^ (ZnRequest post: '/')
		entity: (ZnEntity json: (STONJSON toString: anObject))
]

{ #category : #examples }
GtLMcpServerExamples >> serverRespondsToServerDiscoverRequest [
	<gtExample>
	| server request response json result capabilities meta |
	server := self simpleServer.
	request := self
			serverRequestWithEntity: {'jsonrpc' -> '2.0'.
					'id' -> 1.
					'method' -> 'server/discover'} asDictionary.
	response := server handleRequest: request.
	self assert: response statusLine code equals: 200.
	json := STONJSON fromString: response entity contents.
	result := json at: 'result'.
	self assert: (result at: 'resultType') equals: 'complete'.
	self assert: (result at: 'ttlMs') equals: 0.
	self assert: (result at: 'cacheScope') equals: 'private'.
	self
		assert: (result at: 'supportedVersions')
		equals: #('2025-11-25' '2025-06-18').
	capabilities := result at: 'capabilities'.
	self assert: (capabilities includesKey: 'completions').
	meta := (result at: '_meta') at: 'io.modelcontextprotocol/serverInfo'.
	self assert: (meta at: 'name') equals: 'Glamorous Toolkit'.
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverStoresClaudeCodeToolCallId [
	<gtExample>
	| server request response json |
	server := self serverWithTool.
	request := self
			serverRequestWithEntity: {'jsonrpc' -> '2.0'.
					'id' -> 42.
					'method' -> 'tools/call'.
					'params'
						-> {'name' -> 'Tool'.
								'arguments' -> {'param' -> 'hello'} asDictionary.
								'_meta'
									-> {'claudecode/toolUseId' -> 'toolu_example'.
											'progressToken' -> 'progress'} asDictionary} asDictionary}
					asDictionary.
	response := server handleRequest: request.
	json := STONJSON fromString: response entity contents.
	self assert: (json at: 'id') equals: 42.
	self assert: ((json at: 'result') at: 'isError') equals: false.
	self assert: server historySnapshot last toolCall id equals: 'toolu_example'.
	self
		assert: (server toolMessageWithToolCallId: 'toolu_example')
				== server historySnapshot last.
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverStoresCodexToolCallId [
	<gtExample>
	| server request response json |
	server := self serverWithTool.
	request := self
			serverRequestWithEntity: {'jsonrpc' -> '2.0'.
					'id' -> 42.
					'method' -> 'tools/call'.
					'params'
						-> {'name' -> 'Tool'.
								'arguments' -> {'param' -> 'hello'} asDictionary.
								'_meta'
									-> {'callId' -> 'call_example'.
											'progressToken' -> 'progress'} asDictionary} asDictionary}
					asDictionary.
	response := server handleRequest: request.
	json := STONJSON fromString: response entity contents.
	self assert: (json at: 'id') equals: 42.
	self assert: ((json at: 'result') at: 'isError') equals: false.
	self assert: server historySnapshot last toolCall id equals: 'call_example'.
	self
		assert: (server toolMessageWithToolCallId: 'call_example')
				== server historySnapshot last.
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithBatchToolAnsweringPartialAndTotalFailures [
	"A batch tool result is an error only when every item failed: with one method found it is a result, with none an error. Neither is an error of the server"

	<gtExample>
	| server partial total errorsCount |
	server := self simpleServer.
	server addTool: GtLMagritteToolForMethodsSource new.
	errorsCount := server errorsSnapshot size.
	partial := self
			toolCallResultFrom: (server
					handleRequest: (self
							toolCallRequestWithId: 1
							name: GtLMagritteToolForMethodsSource new name
							arguments: {'methodReferences'
										-> {'GtLMcpServer>>#handleToolsCall:'.
													'GtLMcpServer>>#gtLlmNoSuchMethodForMcpServerExamples'}} asDictionary)).
	self assert: (partial at: 'isError') not.
	total := self
			toolCallResultFrom: (server
					handleRequest: (self
							toolCallRequestWithId: 2
							name: GtLMagritteToolForMethodsSource new name
							arguments: {'methodReferences'
										-> {'GtLMcpServer>>#gtLlmNoSuchMethodForMcpServerExamples'}} asDictionary)).
	self assert: (total at: 'isError').
	self
		assert: (((total at: 'content') first at: 'text')
				includesSubstring: 'gtLlmNoSuchMethodForMcpServerExamples').
	self assert: server errorsSnapshot size equals: errorsCount.
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithExamplesRunTool [
	"An examples run is not a tool error: classes that were not found, failing examples and skipped examples are part of its result"

	<gtExample>
	| server toolName runOf skipped |
	server := self simpleServer.
	server addTool: GtLToolForExampleClassesRun new.
	toolName := GtLToolForExampleClassesRun new name.
	runOf := [ :classNames :anId | 
		self
			toolCallResultFrom: (server
					handleRequest: (self
							toolCallRequestWithId: anId
							name: toolName
							arguments: {'classNames' -> classNames} asDictionary)) ].
	self
		assert: ((runOf value: #('GtLNoSuchClassForMcpServerExamples') value: 1) at: 'isError')
				not.
	self
		assert: ((runOf
				value: #('GtLMcpServerErrorRecord' 'GtLNoSuchClassForMcpServerExamples')
				value: 2) at: 'isError') not.
	skipped := runOf value: #('GtLExampleRunDummyExamples') value: 3.
	self assert: (skipped at: 'isError') not.
	self
		assert: ((STONJSON fromString: ((skipped at: 'content') first at: 'text')) at: 'skipped')
				> 0.
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithInitializedNotification [
	<gtExample>
	| server request response |
	server := self simpleServer.

	request := self
			serverRequestWithEntity: {'jsonrpc' -> '2.0'.
					'method' -> 'notifications/initialized'.
					'params' -> {} asDictionary} asDictionary.
	response := server handleRequest: request.

	self assert: response statusLine code equals: 202.
	self assert: response headers contentLength equals: 0.
	self assert: response entity contentLength equals: 0.

	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithPrompt [
	<gtExample>
	| server request response messageData |
	server := self simpleServer.

	server addPrompt: self simpleServerPrompt.

	self assert: server prompts size equals: 1.

	request := self
			serverRequestWithEntity: {'jsonrpc' -> '2.0'.
					'id' -> 1.
					'method' -> 'prompts/list'} asDictionary.
	response := server handleRequest: request.

	self
		assert: ((STONJSON fromString: response entity contents) at: 'result' at: 'prompts')
				size
		equals: 1.

	request := self
			serverRequestWithEntity: {'jsonrpc' -> '2.0'.
					'id' -> 2.
					'method' -> 'prompts/get'.
					'params' -> {'invalid' -> 1} asDictionary} asDictionary.
	response := server handleRequest: request.

	self 
		assert: response 
		equals: (self
				createBadRequestWithMessage: 'KeyNotFound: key ''name'' not found in Dictionary'
				for: request).

	request := self
			serverRequestWithEntity: {'jsonrpc' -> '2.0'.
					'id' -> 3.
					'method' -> 'prompts/get'.
					'params' -> {'name' -> 'notFound'} asDictionary} asDictionary.
	response := server handleRequest: request.

	self 
		assert: response 
		equals: (self
				createBadRequestWithMessage: 'NotFound: [ :aResource | aResource name = (aJsonRpc params at: ''name'') ] not found in OrderedCollection'
				for: request).


	request := self
			serverRequestWithEntity: {'jsonrpc' -> '2.0'.
					'id' -> 4.
					'method' -> 'prompts/get'.
					'params'
						-> {'name' -> 'Prompt'.
								'arguments' -> {'argument' -> 'hello from prompt'} asDictionary}
								asDictionary} asDictionary.
	response := server handleRequest: request.

	messageData := (((STONJSON fromString: response entity contents) at: 'result' at: 'messages')
				first at: 'content') first.
	
	self
		assert: (messageData at: 'type')
		equals: 'text'.
		
		self
		assert: (((STONJSON fromString: (messageData at: 'text')) at: 'Markdown') at: 'content')		
		equals: 'hello from prompt'.

	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithResource [
	<gtExample>
	| server request response |
	server := self simpleServer.

	server addResource: self simpleServerResource.

	self assert: server resources size equals: 1.

	request := self
			serverRequestWithEntity: {'jsonrpc' -> '2.0'.
					'id' -> 1.
					'method' -> 'resources/list'} asDictionary.
	response := server handleRequest: request.

	self
		assert: ((STONJSON fromString: response entity contents) at: 'result' at: 'resources') size
		equals: 1.

	request := self
			serverRequestWithEntity: {'jsonrpc' -> '2.0'.
					'id' -> 2.
					'method' -> 'resources/read'.
					'params' -> {'invalid' -> 1} asDictionary} asDictionary.
	response := server handleRequest: request.

	self 
		assert: response 
		equals: (self
				createBadRequestWithMessage: 'KeyNotFound: key ''uri'' not found in Dictionary'
				for: request).

	request := self
			serverRequestWithEntity: {'jsonrpc' -> '2.0'.
					'id' -> 3.
					'method' -> 'resources/read'.
					'params' -> {'uri' -> 'notFound'} asDictionary} asDictionary.
	response := server handleRequest: request.

	self 
		assert: response 
		equals: (self
				createBadRequestWithMessage: 'NotFound: [ :aResource | aResource uri = (aJsonRpc params at: ''uri'') ] not found in OrderedCollection'
				for: request).


	request := self
			serverRequestWithEntity: {'jsonrpc' -> '2.0'.
					'id' -> 4.
					'method' -> 'resources/read'.
					'params'
						-> {'uri' -> 'resource'}
								asDictionary} asDictionary.
	response := server handleRequest: request.

	self
		assert: (((STONJSON fromString: response entity contents) at: 'result' at: 'contents')
				first at: 'text')
		equals: 'hello from resource'.

	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithTool [
	<gtExample>
	| server |
	server := self simpleServer.
	server addTool: self simpleServerTool.
	self assert: server tools size equals: 1.
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithToolAnsweringArgumentValidationError [
	"Arguments that do not match the tool's schema are a tool execution error (isError true), not a protocol error. The tool call records its end, so its duration is known"

	<gtExample>
	| server request response result errorsCount toolMessage |
	server := self simpleServer.
	server addTool: GtLMagritteToolForClassLookup new.
	request := self
			toolCallRequestWithId: 1
			name: GtLMagritteToolForClassLookup new name
			arguments: Dictionary new.
	errorsCount := server errorsSnapshot size.
	response := server handleRequest: request.
	result := self toolCallResultFrom: response.
	self assert: (result at: 'isError').
	self
		assert: (((result at: 'content') first at: 'text') includesSubstring: 'className').
	toolMessage := server historySnapshot last.
	self assert: toolMessage output isGtLlmErrorResult.
	self
		assert: toolMessage output model class
		equals: GtLMissingRequiredPropertiesDomainObject.
	self assert: toolMessage toolCall totalExecutionDuration notNil.
	self assert: server errorsSnapshot size equals: errorsCount.
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithToolAnsweringErrorDomainObject [
	"A tool that answers an error domain object for a bad request: the result has isError true, so that the model sees the failure; it is not an error of the server"

	<gtExample>
	| server request response result toolMessage errorsCount |
	server := self simpleServer.
	server addTool: GtLMagritteToolForClassLookup new.
	request := self
			toolCallRequestWithId: 1
			name: GtLMagritteToolForClassLookup new name
			arguments: {'className' -> 'GtLNoSuchClassForMcpServerExamples'} asDictionary.
	errorsCount := server errorsSnapshot size.
	response := server handleRequest: request.
	result := self toolCallResultFrom: response.
	self assert: (result at: 'isError').
	self
		assert: (((result at: 'content') first at: 'text')
				includesSubstring: 'GtLNoSuchClassForMcpServerExamples').
	toolMessage := server historySnapshot last.
	self assert: toolMessage output isGtLlmErrorResult.
	self assert: server errorsSnapshot size equals: errorsCount.
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithToolAnsweringErrorThatCannotBeSerialized [
	"A tool that answered an error domain object that cannot be serialized: the result has isError true and says that the tool failed, so that the model corrects the call instead of taking it as performed"

	<gtExample>
	| server errorsCount result text toolMessage record |
	server := self simpleServer.
	errorsCount := server errorsSnapshot size.
	result := self
			toolCallResultFrom: (self responseOfCalling: self unserializableErrorResultTool on: server).
	self assert: (result at: 'isError').
	text := (result at: 'content') first at: 'text'.
	self
		assert: (text
				includesSubstring: 'The tool AnswersError failed, and its error could not be serialized').
	toolMessage := server historySnapshot last.
	self assert: toolMessage output isGtLlmErrorResult.
	self assert: toolMessage toolCall result == toolMessage output.
	self assert: server errorsSnapshot size equals: errorsCount + 1.
	record := server errorsSnapshot last.
	self assert: record class equals: GtLMcpServerToolCallErrorRecord.
	self assert: record toolMessage == toolMessage.
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithToolCallHistoryAnnouncement [
	<gtExample>
	| server request response jsonResultContent |
	server := self serverWithTool.
	recordedAnnouncement := nil.
	server
		when: GtLMcpServerHistoryItemAddedAnnouncement
		send: #recordAnnouncement:
		to: self.
	request := self
			serverRequestWithEntity: {'jsonrpc' -> '2.0'.
					'id' -> 2.
					'method' -> 'tools/call'.
					'params'
						-> {'name' -> 'Tool'.
								'arguments' -> {'param' -> 'hello from tool'} asDictionary}
								asDictionary} asDictionary.
	response := server handleRequest: request.
	jsonResultContent := (STONJSON fromString: response entity contents)
		at: 'result'
		at: 'content'.
	self assert: recordedAnnouncement notNil.
	self assert: recordedAnnouncement mcpServer == server.
	self assert: recordedAnnouncement message isToolMessage.
	self assert: (jsonResultContent first at: 'type') equals: 'text'.
	server unsubscribe: self.
	^ recordedAnnouncement
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithToolHalting [
	"A halt left in the code of a tool is answered as a result with isError true, as an error is, instead of opening a debugger"

	<gtExample>
	| server errorsCount response |
	server := self simpleServer.
	self assert: server isAsynchronous.
	errorsCount := server errorsSnapshot size.
	response := self responseOfCalling: self haltingServerTool on: server.
	self
		assertErrorResultOf: server
		forResponse: response
		errorsCountBefore: errorsCount
		exceptionClass: Halt
		toolName: 'Halting'.
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithToolHaltingInDebugMode [
	"In debug mode a halt is not caught by the server: it opens a debugger where it was signalled, and proceeding continues the tool, whose result is answered as usual. The outer handler stands for the debugger"

	<gtExample>
	| server errorsCount halted response result |
	server := self simpleServer.
	server addTool: self haltingServerTool.
	server beSynchronous.
	server setDebug.
	errorsCount := server errorsSnapshot size.
	halted := false.
	response := [ server
			handleRequest: (self
					toolCallRequestWithId: 1
					name: 'Halting'
					arguments: Dictionary new) ]
			on: Halt
			do: [ :aHalt | 
				halted := true.
				aHalt resume: nil ].
	self assert: halted.
	result := self toolCallResultFrom: response.
	self assert: (result at: 'isError') not.
	self
		assert: (((result at: 'content') first at: 'text') includesSubstring: '42').
	self assert: server historySnapshot last output isGtLlmErrorResult not.
	self assert: server historySnapshot last output model object equals: 42.
	self assert: server errorsSnapshot size equals: errorsCount.
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithToolHaltingSynchronously [
	"The same as serverWithToolHalting, with a synchronous server: before, the halt escaped the server"

	<gtExample>
	| server errorsCount response |
	server := self simpleServer.
	server beSynchronous.
	errorsCount := server errorsSnapshot size.
	response := self responseOfCalling: self haltingServerTool on: server.
	self
		assertErrorResultOf: server
		forResponse: response
		errorsCountBefore: errorsCount
		exceptionClass: Halt
		toolName: 'Halting'.
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithToolSignallingError [
	"An error signalled by a tool is answered as a result with isError true, recorded in the server's errors and kept as the output of the tool message"

	<gtExample>
	| server errorsCount response |
	server := self simpleServer.
	self assert: server isAsynchronous.
	errorsCount := server errorsSnapshot size.
	response := self responseOfCalling: self signallingServerTool on: server.
	self
		assertErrorResultOf: server
		forResponse: response
		errorsCountBefore: errorsCount
		exceptionClass: ZeroDivide
		toolName: 'Failing'.
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithToolSignallingErrorInDebugMode [
	"In debug mode an error signalled by a tool is passed on: a synchronous server records it as a failed request and signals it again"

	<gtExample>
	| server errorsCount raised |
	server := self simpleServer.
	server addTool: self signallingServerTool.
	server beSynchronous.
	server setDebug.
	self assert: server isDebug.
	errorsCount := server errorsSnapshot size.
	raised := false.
	[ server
		handleRequest: (self
				toolCallRequestWithId: 1
				name: 'Failing'
				arguments: Dictionary new) ]
		on: ZeroDivide
		do: [ :anError | 
			raised := true.
			anError return: nil ].
	self assert: raised.
	self assert: server errorsSnapshot size equals: errorsCount + 1.
	self
		assert: server errorsSnapshot last class
		equals: GtLMcpServerRequestHandlerErrorRecord.
	self assert: server historySnapshot last output isNil.
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithToolSignallingErrorSynchronously [
	"The same as serverWithToolSignallingError, with a synchronous server"

	<gtExample>
	| server errorsCount response |
	server := self simpleServer.
	server beSynchronous.
	errorsCount := server errorsSnapshot size.
	response := self responseOfCalling: self signallingServerTool on: server.
	self
		assertErrorResultOf: server
		forResponse: response
		errorsCountBefore: errorsCount
		exceptionClass: ZeroDivide
		toolName: 'Failing'.
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithToolSignallingErrorWhoseErrorResultCannotBeSerialized [
	"A tool that signals an error, and whose error result cannot be serialized either: the result is a text with the error, and the server records both exceptions"

	<gtExample>
	| server errorsCount result records |
	server := self simpleServer.
	errorsCount := server errorsSnapshot size.
	result := self
			toolCallResultFrom: (self responseOfCalling: self signallingUnserializableResultTool on: server).
	self assert: (result at: 'isError').
	self assert: (result at: 'content') size equals: 1.
	self
		assert: ((result at: 'content') first at: 'text')
		equals: 'Error while performing the tool Failing: ' , self zeroDivideDescription.
	self assert: server historySnapshot last output isGtLlmErrorResult.
	records := server errorsSnapshot allButFirst: errorsCount.
	self
		assert: (records collect: [ :each | each exception class ]) asArray
		equals: {ZeroDivide.
				Error}.
	self
		assert: (records allSatisfy: [ :each | each toolMessage == server historySnapshot last ]).
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithToolWhoseResultCannotBeSerialized [
	"A tool that completed, but whose result cannot be serialized: the result has isError true and says that the tool completed; the tool call and the history keep the tool's result"

	<gtExample>
	| server errorsCount result text toolMessage record |
	server := self simpleServer.
	errorsCount := server errorsSnapshot size.
	result := self
			toolCallResultFrom: (self responseOfCalling: self unserializableResultTool on: server).
	self assert: (result at: 'isError').
	text := (result at: 'content') first at: 'text'.
	self
		assert: (text
				includesSubstring: 'The tool Unserializable completed, but its result could not be serialized').
	self
		assert: (text includesSubstring: 'An example result that cannot be serialized').
	toolMessage := server historySnapshot last.
	self
		assert: toolMessage output class
		equals: GtLMcpServerExampleUnserializableResult.
	self assert: toolMessage output model equals: 42.
	self assert: toolMessage output isGtLlmErrorResult not.
	self assert: toolMessage toolCall result == toolMessage output.
	self assert: server errorsSnapshot size equals: errorsCount + 1.
	record := server errorsSnapshot last.
	self assert: record class equals: GtLMcpServerToolCallErrorRecord.
	self assert: record toolMessage == toolMessage.
	self
		assert: (record errorReason
				includesSubstring: 'An example result that cannot be serialized').
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithToolWhoseResultCannotBeSerializedInDebugMode [
	"In debug mode an error while serializing a tool's result is passed on as well"

	<gtExample>
	| server errorsCount raised |
	server := self simpleServer.
	server addTool: self unserializableResultTool.
	server beSynchronous.
	server setDebug.
	errorsCount := server errorsSnapshot size.
	raised := false.
	[ server
		handleRequest: (self
				toolCallRequestWithId: 1
				name: 'Unserializable'
				arguments: Dictionary new) ]
		on: Error
		do: [ :anError | 
			self
				assert: anError messageText
				equals: 'An example result that cannot be serialized'.
			raised := true.
			anError return: nil ].
	self assert: raised.
	self assert: server errorsSnapshot size equals: errorsCount + 1.
	self
		assert: server errorsSnapshot last class
		equals: GtLMcpServerRequestHandlerErrorRecord.
	self
		assert: server historySnapshot last output class
		equals: GtLMcpServerExampleUnserializableResult.
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithToolWithBadRequestAndResponse [
	<gtExample>
	| server request response |
	server := self serverWithTool.

	request := self
			serverRequestWithEntity: {'jsonrpc' -> '2.0'.
					'id' -> 1.
					'method' -> 'tools/call'.
					'params' -> {'invalid' -> 1} asDictionary} asDictionary.
	response := server handleRequest: request.
	self 
		assert: response 
		equals: (self
				createBadRequestWithMessage: 'KeyNotFound: key ''name'' not found in Dictionary'
				for: request).

	request := self
			serverRequestWithEntity: {'jsonrpc' -> '2.0'.
					'id' -> 2.
					'method' -> 'tools/call'.
					'params' -> {'name' -> 'notFound'} asDictionary} asDictionary.
	response := server handleRequest: request.
	self 
		assert: response 
		equals: (self
				createBadRequestWithMessage: 'NotFound: Could not locate tool notFound'
				for: request).

	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithToolWithNullArgumentsInRequest [
	"Arguments given as JSON null are taken as no arguments"

	<gtExample>
	| server errorsCount request result |
	server := self simpleServer.
	server addTool: self noArgumentsServerTool.
	request := self
			serverRequestWithEntity: {'jsonrpc' -> '2.0'.
					'id' -> 1.
					'method' -> 'tools/call'.
					'params'
						-> {'name' -> 'NoArguments'.
								'arguments' -> nil} asDictionary} asDictionary.
	self assert: (request entity contents includesSubstring: '"arguments":null').
	errorsCount := server errorsSnapshot size.
	result := self toolCallResultFrom: (server handleRequest: request).
	self assert: (result at: 'isError') not.
	self
		assert: (((result at: 'content') first at: 'text') includesSubstring: '42').
	self assert: server errorsSnapshot size equals: errorsCount.
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithToolWithSuccessfulRequestAndResponse [
	<gtExample>
	| server request response jsonResultTools result |
	server := self serverWithTool.

	request := self
			serverRequestWithEntity: {'jsonrpc' -> '2.0'.
					'id' -> 1.
					'method' -> 'tools/list'} asDictionary.
	response := server handleRequest: request.
	jsonResultTools := (STONJSON fromString: response entity contents)
			at: 'result'
			at: 'tools'.
	self assert: jsonResultTools size equals: 1.

	request := self
			serverRequestWithEntity: {'jsonrpc' -> '2.0'.
					'id' -> 2.
					'method' -> 'tools/call'.
					'params'
						-> {'name' -> 'Tool'.
								'arguments' -> {'param' -> 'hello from tool'} asDictionary} asDictionary}
					asDictionary.
	result := self toolCallResultFrom: (server handleRequest: request).
	self assert: (result at: 'isError') not.
	self assert: ((result at: 'content') first at: 'type') equals: 'text'.
	self
		assert: (((result at: 'content') first at: 'text') includesSubstring: 'hello from tool').

	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> serverWithToolWithoutArgumentsInRequest [
	"The arguments of a tools/call request are optional; a tool without parameters is called without them"

	<gtExample>
	| server errorsCount result |
	server := self simpleServer.
	server addTool: self noArgumentsServerTool.
	errorsCount := server errorsSnapshot size.
	result := self
			toolCallResultFrom: (server
					handleRequest: (self
							toolCallRequestWithId: 1
							name: 'NoArguments'
							arguments: nil)).
	self assert: (result at: 'isError') not.
	self
		assert: (((result at: 'content') first at: 'text') includesSubstring: '42').
	self assert: server errorsSnapshot size equals: errorsCount.
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> signallingServerTool [
	"A tool whose block signals an error: the error escapes the tool's performToolCall:inContext:"

	<gtExample>
	^ GtLFunctionTool new
		name: 'Failing';
		parameters: {};
		description: 'A tool that always fails';
		block: [ :functionCall | 1 / 0 ]
]

{ #category : #examples }
GtLMcpServerExamples >> signallingUnserializableResultTool [
	"A tool that signals an error, and whose error result cannot be serialized either"

	<gtExample>
	^ GtLMcpServerExampleUnserializableResultTool new
		name: 'Failing';
		parameters: {};
		description: 'A failing tool whose results cannot be serialized';
		block: [ :functionCall | 1 / 0 ]
]

{ #category : #examples }
GtLMcpServerExamples >> simpleServer [
	<gtExample>
	| server simpleRequest response json |
	server := GtLMcpServer new.

	self assert: server port equals: 0.
	self assert: server isDebug not.

	simpleRequest := self simpleServerRequest.
	response := server handleRequest: simpleRequest.
	self assert: response statusLine code equals: 200.
	json := STONJSON fromString: response entity contents.
	self assert: ((json at: 'error') at: 'code') equals: -32600.
	self assert: ((json at: 'error') at: 'message') equals: 'Invalid Request'.
	self
		assert: (((json at: 'error') at: 'data') at: 'reason')
		equals: 'missing required field: jsonrpc'.

	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> simpleServerPrompt [
	<gtExample>
	^ GtLMcpPrompt new
		name: 'Prompt';
		arguments: {'argument'};
		description: 'A prompt';
		promptBlock: [ :arguments | {GtLAnthropicUserMessage new 
			markdown: (arguments at: 'argument')} ]
]

{ #category : #examples }
GtLMcpServerExamples >> simpleServerRequest [
	<gtExample>
	^ self serverRequestWithEntity: {} asDictionary
]

{ #category : #examples }
GtLMcpServerExamples >> simpleServerResource [
	<gtExample>
	^ GtLMcpResource new
		name: 'Resource';
		description: 'A Resource';
		mimeType: ZnMimeType textPlain;
		uri: 'resource';
		contentsBlock: [ 'hello from resource' ]
]

{ #category : #examples }
GtLMcpServerExamples >> simpleServerTool [
	<gtExample>
	^ GtLFunctionTool new
		name: 'Tool';
		parameters: {'param'};
		description: 'A Tool';
		block: [  :functionCall |
			functionCall anyArgument ]
]

{ #category : #examples }
GtLMcpServerExamples >> toolCallIdPrefersClaudeCodeOverCodex [
	<gtExample>
	| server rpc |
	server := GtLMcpServer new.
	rpc := GtLMcpJsonRpc new params:
		{'_meta' -> {'claudecode/toolUseId' -> 'toolu_example'.
			'callId' -> 'call_example'} asDictionary} asDictionary.
	self assert: (server toolCallIdFrom: rpc) equals: 'toolu_example'.
	rpc params: {'_meta' -> {'claudecode/toolUseId' -> ''.
			'callId' -> 'call_example'} asDictionary} asDictionary.
	self assert: (server toolCallIdFrom: rpc) equals: 'call_example'.
	^ server
]

{ #category : #examples }
GtLMcpServerExamples >> toolCallIdWithoutValidClaudeCodeMetadata [
	<gtExample>
	| server rpc |
	server := GtLMcpServer new.
	rpc := GtLMcpJsonRpc new id: 42.
	{nil. Dictionary new. {'_meta' -> nil} asDictionary.
		{'_meta' -> 'invalid'} asDictionary.
		{'_meta' -> {'progressToken' -> 42} asDictionary} asDictionary.
		{'_meta' -> {'claudecode/toolUseId' -> ''} asDictionary} asDictionary.
		{'_meta' -> {'claudecode/toolUseId' -> 17} asDictionary} asDictionary}
		do: [ :params |
			rpc params: params.
			self assert: (server toolCallIdFrom: rpc) isNil ].
	^ server
]

{ #category : #utils }
GtLMcpServerExamples >> toolCallRequestWithId: anId name: aToolName arguments: aDictionaryOrNil [
	"A tools/call request; without arguments when aDictionaryOrNil is nil"

	| params |
	params := Dictionary new.
	params at: 'name' put: aToolName.
	aDictionaryOrNil ifNotNil: [ params at: 'arguments' put: aDictionaryOrNil ].
	^ self
		serverRequestWithEntity: {'jsonrpc' -> '2.0'.
				'id' -> anId.
				'method' -> 'tools/call'.
				'params' -> params} asDictionary
]

{ #category : #utils }
GtLMcpServerExamples >> toolCallResultFrom: aResponse [
	"The result of a tools/call response, checking that it is a JSON-RPC result, not an error"

	| json |
	self assert: aResponse statusLine code equals: 200.
	json := STONJSON fromString: aResponse entity contents.
	self assert: (json includesKey: 'error') not.
	^ json at: 'result'
]

{ #category : #utils }
GtLMcpServerExamples >> toolCallResultOfCalling: aTool on: aServer [
	"Add aTool to aServer and answer the result of a tools/call of aTool without arguments"

	^ self toolCallResultFrom: (self responseOfCalling: aTool on: aServer)
]

{ #category : #'examples - history' }
GtLMcpServerExamples >> toolMessageWithId: aToolCallId [
	^ GtLToolMessage new
		toolCall: (GtLFunctionToolCall new
				id: aToolCallId;
				name: 'Tool';
				rawArguments: Dictionary new;
				yourself);
		yourself
]

{ #category : #examples }
GtLMcpServerExamples >> unserializableErrorResultTool [
	"A tool that answers an error domain object that cannot be serialized"

	<gtExample>
	^ GtLMcpServerExampleUnserializableResultTool new
		name: 'AnswersError';
		parameters: {};
		description: 'A tool whose error result cannot be serialized';
		block: [ :functionCall | GtLMissingDomainObject new objectName: 'GtLNoSuchObjectForMcpServerExamples' ]
]

{ #category : #examples }
GtLMcpServerExamples >> unserializableResultTool [
	"A tool that completes, but whose result cannot be serialized"

	<gtExample>
	^ GtLMcpServerExampleUnserializableResultTool new
		name: 'Unserializable';
		parameters: {};
		description: 'A tool whose result cannot be serialized';
		block: [ :functionCall | 42 ]
]

{ #category : #utils }
GtLMcpServerExamples >> zeroDivideDescription [
	"The description of a ZeroDivide, as signalled by signallingServerTool"

	^ [ 1 / 0 ] on: ZeroDivide do: [ :anError | anError description ]
]
