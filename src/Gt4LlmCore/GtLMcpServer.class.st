"
I am an MCP server (Streamable HTTP transport, JSON-RPC over POST) that serves the tools, resources and prompts of the image. A typical setup:
	server := GtLMcpServer new.
	server port: 8081.
	server addTools: GtLTools gt.
	server addPlugin: GtLMcpServerToolCallTimingPlugin new.
	server addPlugin: GtLMcpServerToolsListChangedPlugin new.
	server start.
Settings, before #start: 8 workers instead of 4, and indented JSON in tool results:
	server futureExecutionConfiguration: (server futureExecutionConfiguration maxAmountOfWorkers: 8; yourself).
	server toolResultSerializer: GtLMcpServerPrettyToolResultSerializer new.
Plugins (GtLMcpServerPlugin) add optional features: GtLMcpServerToolCallTimingPlugin adds the duration of each tool call to its result, GtLMcpServerToolsListChangedPlugin notifies clients when the tools change. A server uses no plugin unless it is added with #addPlugin:, preferably before #start.
Requests run in parallel in my own worker group (#futureExecutionConfiguration: 4 workers, named after my port); the Running requests view shows them (#runningRequestsSnapshot) and can cancel them. Notifications and the requests that only describe me, such as tools/list, are answered in the calling process (#dispatchesInWorkerGroup:). Tool results are serialized as compact JSON (#toolResultSerializer, see GtLMcpServerCompactToolResultSerializer).
Change my tools with #addTool:, #addTools:, #addToolsUnlessServed:, #removeTool:, #removeToolNamed:, #resetTools and #replaceToolsWith:; they announce GtLMcpServerToolsChangedAnnouncement and replace the collection, so that requests running meanwhile see the old or the new tools. To refresh all tools, use #replaceToolsWith: (e.g. replaceToolsWith: GtLTools gt): it announces once and clients never see an empty list. After changing a tool in place, e.g. its description, send #announceToolsChanged. Changing the collection answered by #tools directly does not announce, so clients are not told, and is not safe while requests run.
"
Class {
	#name : #GtLMcpServer,
	#superclass : #Object,
	#instVars : [
		'port',
		'tools',
		'resources',
		'prompts',
		'server',
		'history',
		'toolMessagesByToolCallId',
		'errors',
		'debug',
		'asynchronous',
		'objectStorage',
		'summarizersRegistry',
		'announcer',
		'plugins',
		'runningRequests',
		'futureExecutionConfiguration',
		'toolResultSerializer',
		'toolsLock',
		'bindingAddress'
	],
	#classVars : [
		'Current'
	],
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #accessing }
GtLMcpServer class >> current [
	<gsCode: '	^ SessionTemps current at: #GtLMcpServer_current ifAbsent: [ nil ]'>
	^ Current
]

{ #category : #accessing }
GtLMcpServer class >> current: anMcpServer [
	<gsCode: '	SessionTemps current at: #GtLMcpServer_current put: anMcpServer'>
	Current := anMcpServer.
	^ Current
]

{ #category : #accessing }
GtLMcpServer class >> methodsDispatchedInCallingProcess [
	"The JSON-RPC methods whose handlers only describe the server, and answer at once"

	^ #('initialize' 'ping' 'server/discover' 'tools/list' 'prompts/list' 'resources/list' 'resources/templates/list' 'completion/complete')
]

{ #category : #accessing }
GtLMcpServer class >> resetCurrent [
	<gsCode: '	SessionTemps current removeKey: #GtLMcpServer_current ifAbsent: [ ]'>
	Current := nil
]

{ #category : #accessing }
GtLMcpServer >> addDefaultSummarizerSpecifications [
	^ summarizersRegistry addDefaultSpecifications
]

{ #category : #adding }
GtLMcpServer >> addPlugin: aPlugin [
	"Add aPlugin and answer it; adding it again does nothing. It is attached before requests reach it; when attaching fails, the error is signalled and aPlugin is not added"

	(self plugins includes: aPlugin) ifTrue: [ ^ aPlugin ].
	aPlugin attachTo: self.
	plugins := self plugins copyWith: aPlugin.
	^ aPlugin
]

{ #category : #adding }
GtLMcpServer >> addPrompt: aPrompt [
	prompts add: aPrompt
]

{ #category : #'api - resources' }
GtLMcpServer >> addResource: aResource [
	resources add: aResource
]

{ #category : #private }
GtLMcpServer >> addRunningRequest: aRunningRequest [
	self runningRequests lock: [ :aCollection | aCollection add: aRunningRequest ]
]

{ #category : #adding }
GtLMcpServer >> addSummarizerClass: aClass [
	self addSummarizerSpecifications: {aClass asSpecification}
]

{ #category : #adding }
GtLMcpServer >> addSummarizerClasses: aCollection [
	self
		addSummarizerSpecifications: (aCollection collect: [ :each | each asSpecification ])
]

{ #category : #adding }
GtLMcpServer >> addSummarizerSpecification: aSpecification [
	summarizersRegistry addSpecification: aSpecification
]

{ #category : #adding }
GtLMcpServer >> addSummarizerSpecifications: aSpecification [
	summarizersRegistry addSpecifications: aSpecification
]

{ #category : #adding }
GtLMcpServer >> addTool: aTool [
	self addTools: {aTool}
]

{ #category : #private }
GtLMcpServer >> addToolMessageForCall: aToolCall [
	"Add the tool message of aToolCall to my history and answer it"

	| aToolMessage |
	aToolMessage := GtLToolMessage new
			chat: (GtLMcpChatAdapter new server: self);
			toolCall: aToolCall.
	self privateAddToolMessage: aToolMessage.
	^ aToolMessage
]

{ #category : #adding }
GtLMcpServer >> addTools: aToolList [
	"Add the tools of aToolList. A tool replaces the tools I already serve with the same name, and of the tools of aToolList with the same name the last one wins, so that no name is served twice. The tools changed announcement is sent once, and not when aToolList is empty"

	| newestTools names |
	aToolList ifEmpty: [ ^ self ].
	names := Set new.
	newestTools := aToolList asArray reversed
			select: [ :aTool | 
				(names includes: aTool name)
					ifTrue: [ false ]
					ifFalse: [ names add: aTool name.
						true ] ].
	self
		changeToolsBy: [ :newTools | 
			newTools
				removeAll: (newTools select: [ :aTool | names includes: aTool name ]) asArray.
			newTools addAll: newestTools reversed ].
	self announceToolsChanged
]

{ #category : #adding }
GtLMcpServer >> addToolsUnlessServed: aToolList [
	"Add the tools of aToolList whose name I do not serve yet, the first of each name, and answer them, so that running a registration again adds no duplicates. Announces once, and not when no tool was added"

	| addedTools |
	addedTools := OrderedCollection new.
	self
		changeToolsBy: [ :newTools | 
			| servedNames |
			servedNames := (newTools collect: [ :aTool | aTool name ]) asSet.
			aToolList
				do: [ :aTool | 
					(servedNames includes: aTool name)
						ifFalse: [ servedNames add: aTool name.
							addedTools add: aTool ] ].
			newTools addAll: addedTools ].
	addedTools ifNotEmpty: [ self announceToolsChanged ].
	^ addedTools asArray
]

{ #category : #announcing }
GtLMcpServer >> announce: anAnnouncement [
	^ announcer
		ifNil: [ anAnnouncement ]
		ifNotNil: [ announcer announce: anAnnouncement ]
]

{ #category : #announcing }
GtLMcpServer >> announceToolsChanged [
	"Tell the clients that my tools changed; the tools API sends it. Send it also after changing one of my tools in place, e.g. its description or parameters"

	self
		announce: (GtLMcpServerToolsChangedAnnouncement new
				mcpServer: self;
				yourself)
]

{ #category : #private }
GtLMcpServer >> applyPluginsToToolCallResult: aResultDictionary ofToolMessage: aToolMessage jsonRpc: aJsonRpc [
	"Let each of my plugins in turn change the content of aResultDictionary, the tools/call result of aToolMessage, and answer it.
	A plugin that fails gives instead a result with isError true that says that the tool completed, so that the model does not repeat a call that was performed; the failure is recorded in my errors. In debug mode it is passed on"

	^ self
		valueOf: [ self plugins
				do: [ :aPlugin | 
					aResultDictionary
						at: 'content'
						put: (aPlugin
								toolCallContent: (aResultDictionary at: 'content')
								ofToolMessage: aToolMessage) ].
			aResultDictionary ]
		ifFailed: [ :aFrozenException | 
			self
				recordException: aFrozenException
				ofToolMessage: aToolMessage
				jsonRpc: aJsonRpc.
			self
				toolCallErrorResultWithText: 'The tool ' , aToolMessage toolCall name asString
						, ' completed, but a plugin of the server failed: '
						, aFrozenException description ]
]

{ #category : #configuring }
GtLMcpServer >> beAsynchronous [
	asynchronous := true
]

{ #category : #configuring }
GtLMcpServer >> beSynchronous [
	asynchronous := false
]

{ #category : #accessing }
GtLMcpServer >> bindingAddress [
	^ bindingAddress
]

{ #category : #accessing }
GtLMcpServer >> bindingAddress: anAddress [
	bindingAddress := anAddress
]

{ #category : #private }
GtLMcpServer >> changeToolsBy: aBlock [
	"Replace my tools by a copy changed by aBlock. Requests that read my tools meanwhile see the old or the new tools, never a collection being changed; the lock keeps changes made at the same time from losing each other"

	self toolsLock
		critical: [ | newTools |
			newTools := tools copy.
			aBlock value: newTools.
			tools := newTools ]
]

{ #category : #private }
GtLMcpServer >> claudeCodeToolCallIdFrom: aJsonRpc ifPresent: aBlock [
	"Evaluate aBlock with a valid Claude Code identifier; otherwise answer nil."
	| params metadata identifier |
	params := aJsonRpc params.
	(params isKindOf: Dictionary) ifFalse: [ ^ nil ].
	metadata := params at: '_meta' ifAbsent: [ ^ nil ].
	(metadata isKindOf: Dictionary) ifFalse: [ ^ nil ].
	identifier := metadata at: 'claudecode/toolUseId' ifAbsent: [ ^ nil ].
	(identifier isString and: [ identifier notEmpty ]) ifFalse: [ ^ nil ].
	^ aBlock value: identifier
]

{ #category : #actions }
GtLMcpServer >> clearAll [
	self clearObjects.
	self clearHistory.
	self clearErrors
]

{ #category : #actions }
GtLMcpServer >> clearErrors [
	| anAnnouncement |
	errors
		lock: [ :aCollection | 
			anAnnouncement := GtLMcpServerErrorRecordsRemovedAnnouncement new
					mcpServer: self;
					removedErrorRecords: aCollection asArray;
					yourself.
			aCollection removeAll ].

	self announce: anAnnouncement
]

{ #category : #actions }
GtLMcpServer >> clearHistory [
	| anAnnouncement |
	history
		lock: [ :aHistory | 
			anAnnouncement := GtLMcpServerHistoryItemsRemovedAnnouncement new
					mcpServer: self;
					removedItems: aHistory asArray;
					yourself.
			aHistory removeAll.
			toolMessagesByToolCallId := nil ].

	self announce: anAnnouncement
]

{ #category : #actions }
GtLMcpServer >> clearObjects [
	objectStorage clearCache
]

{ #category : #private }
GtLMcpServer >> codexToolCallIdFrom: aJsonRpc ifPresent: aBlock [
	"Evaluate aBlock with a valid Codex identifier; otherwise answer nil."
	| params metadata identifier |
	params := aJsonRpc params.
	(params isKindOf: Dictionary) ifFalse: [ ^ nil ].
	metadata := params at: '_meta' ifAbsent: [ ^ nil ].
	(metadata isKindOf: Dictionary) ifFalse: [ ^ nil ].
	identifier := metadata at: 'callId' ifAbsent: [ ^ nil ].
	(identifier isString and: [ identifier notEmpty ]) ifFalse: [ ^ nil ].
	^ aBlock value: identifier
]

{ #category : #public }
GtLMcpServer >> createAcceptedResponse [
	^ ZnResponse new
		statusLine: (ZnStatusLine new
				code: 202;
				reason: 'Accepted';
				version: 'HTTP/1.1');
		headers: (ZnHeaders new contentLength: 0);
		entity: (ZnByteArrayEntity bytes: ByteArray new);
		yourself
]

{ #category : #public }
GtLMcpServer >> createBadRequestResponseForError: anError fromRequest: request [
	| errorMessage |
	errorMessage := String streamContents: 
					[:out |
					out
						<< 'Bad Request ';
						<< request method;
						space.
					request uri printPathQueryFragmentOn: out.
					anError description
						ifNotNil: 
							[:anExceptionMessage |
							out
								<< '; ';
								<< anExceptionMessage]].
	^ZnResponse 
		badRequest: request 
		entity: (ZnEntity textCRLF: errorMessage)
]

{ #category : #private }
GtLMcpServer >> createCancelledResponseForJsonRpc: aJsonRpc [
	"The response to aJsonRpc, cancelled in my running requests before it answered: for a tools/call a result with isError true, so that the model sees it, otherwise a JSON-RPC error"

	aJsonRpc method = 'tools/call'
		ifTrue: [ ^ self
				createResponseForResult: (self
						toolCallErrorResultWithText: 'The request was cancelled in the MCP server before it answered')
				forRpc: aJsonRpc ].
	aJsonRpc isNotification ifTrue: [ ^ self createAcceptedResponse ].
	^ ZnResponse
		ok: (ZnStringEntity
				json: (NeoJSONWriter
						toString: {'jsonrpc' -> '2.0'.
								'id' -> aJsonRpc id.
								'error'
									-> {'code' -> -32603.
											'message' -> 'Request cancelled in the MCP server'} asDictionary}
								asDictionary))
]

{ #category : #private }
GtLMcpServer >> createInvalidRequestResponseForError: anError [
	"Answers a JSON-RPC 2.0 'Invalid Request' response (-32600): the request body parsed
	as JSON but is not a valid Request object (e.g. missing the required 'jsonrpc' or
	'method' field). id is null since no valid request id could be determined. Per
	JSON-RPC 2.0 (https://www.jsonrpc.org/specification#error_object) and MCP's Base
	Protocol error codes
	(https://modelcontextprotocol.io/specification/2026-07-28/basic/index#error-codes)."
	| reason errorClassName |

	errorClassName := self
		gtDo: [ #KeyNotFound ]
		gemstoneDo: [ #LookupError ].
	reason := (anError class name = errorClassName)
		ifTrue: [ 'missing required field: ', anError key ]
		ifFalse: [ anError messageText ].
	reason ifNil: [ reason := anError printString ].
	reason ifEmpty: [ reason := anError printString ].
	^ ZnResponse
		ok: (ZnStringEntity
			json: (NeoJSONWriter toString:
				{'jsonrpc' -> '2.0'.
					'id' -> nil.
					'error'
						-> {'code' -> -32600.
							'message' -> 'Invalid Request'.
							'data' -> {'reason' -> reason} asDictionary}
							asDictionary}
					asDictionary))
]

{ #category : #private }
GtLMcpServer >> createMethodNotFoundResponseForJsonRpc: aJsonRpc [
	"Answers a JSON-RPC 2.0 error response using the standard 'Method not found' error
	code (-32601) for aJsonRpc, whose method name had no matching handler in
	#dispatchAllowingUnknownMethod:.

	MCP's Base Protocol requires every message to follow JSON-RPC 2.0
	(https://modelcontextprotocol.io/specification/2025-06-18/basic/index#messages),
	which states a response MUST set either 'result' or 'error', never both. -32601 is
	one of JSON-RPC 2.0's own pre-defined error codes
	(https://www.jsonrpc.org/specification#error_object); MCP re-exports it verbatim as
	METHOD_NOT_FOUND in its schema
	(https://github.com/modelcontextprotocol/specification/blob/main/schema/2025-06-18/schema.ts).

	This response shape also matters for the server/discover backward-compatibility probe
	(https://modelcontextprotocol.io/specification/2026-07-28/server/discover): a client
	probing an older/legacy server is expected to recognize this as 'method not supported'
	and fall back to the legacy initialize handshake, rather than choke on an opaque
	HTTP-level Bad Request."
	aJsonRpc isNotification ifTrue: [ ^ self createAcceptedResponse ].
	^ ZnResponse
		ok: (ZnStringEntity
			json: (NeoJSONWriter toString:
				{'jsonrpc' -> '2.0'.
					'id' -> aJsonRpc id.
					'error'
						-> {'code' -> -32601.
							'message' -> ('Method not found: ', aJsonRpc method asString)} asDictionary}
					asDictionary))
]

{ #category : #private }
GtLMcpServer >> createParseErrorResponseForError: anError [
	"Answers a JSON-RPC 2.0 'Parse error' response (-32700): the request body was not
	valid JSON at all. id is null since no request could be parsed. Per JSON-RPC 2.0
	(https://www.jsonrpc.org/specification#error_object) and MCP's Base Protocol, which
	uses the standard JSON-RPC 2.0 codes -32700/-32600..-32603 for general protocol
	failures (https://modelcontextprotocol.io/specification/2026-07-28/basic/index#error-codes)."
	^ ZnResponse
		ok: (ZnStringEntity
			json: (NeoJSONWriter toString:
				{'jsonrpc' -> '2.0'.
					'id' -> nil.
					'error'
						-> {'code' -> -32700.
							'message' -> 'Parse error'.
							'data' -> {'reason' -> anError messageText} asDictionary}
							asDictionary}
					asDictionary))
]

{ #category : #private }
GtLMcpServer >> createParseErrorResponseForNilContents [
	"Answers a JSON-RPC 2.0 'Parse error' response (-32700) for the case where the
	request has no body at all (aRequest contents is nil) - e.g. a bare GET/HEAD probe
	sent to the MCP endpoint with no JSON-RPC payload, as happens for connectivity
	checks such as 'claude mcp list'. There is nothing to parse, so this is treated the
	same as a Parse error rather than an Invalid Request (which assumes a JSON document
	was actually received). id is null since no request could be parsed. Per JSON-RPC
	2.0 (https://www.jsonrpc.org/specification#error_object) and MCP's Base Protocol,
	which uses the standard JSON-RPC 2.0 codes -32700/-32600..-32603 for general
	protocol failures
	(https://modelcontextprotocol.io/specification/2026-07-28/basic/index#error-codes)."
	^ ZnResponse
		ok: (ZnStringEntity
			json: (NeoJSONWriter toString:
				{'jsonrpc' -> '2.0'.
					'id' -> nil.
					'error'
						-> {'code' -> -32700.
							'message' -> 'Parse error'.
							'data' -> {'reason' -> 'Request body is empty'} asDictionary}
							asDictionary}
					asDictionary))
]

{ #category : #private }
GtLMcpServer >> createResponseForError: anError forRpc: aJsonRpc fromRequest: request [
	"The response to aJsonRpc, whose future failed with anError: method not found for an unknown method, a cancellation for a cancelled request, otherwise a bad request"

	(anError isKindOf: GtLMcpUnknownMethodError)
		ifTrue: [ ^ self createMethodNotFoundResponseForJsonRpc: aJsonRpc ].
	(anError isKindOf: AsyncFutureCancelled)
		ifTrue: [ ^ self createCancelledResponseForJsonRpc: aJsonRpc ].
	^ self createBadRequestResponseForError: anError fromRequest: request
]

{ #category : #public }
GtLMcpServer >> createResponseForResult: aJsonRpcResult forRpc: aJsonRpc [
	aJsonRpc isNotification ifTrue: [ ^ self createAcceptedResponse ].

	^ ((GtLMcpJsonRpc new)
		id: aJsonRpc id;
		result: aJsonRpcResult) asZnResponse
]

{ #category : #utils }
GtLMcpServer >> createToolExecutionContext [
	^ GtLToolExecutionContext new 
			objectStorage: self objectStorage
]

{ #category : #private }
GtLMcpServer >> defaultFutureExecutionConfiguration [
	^ AsyncFutureExecutionConfiguration new
		customGroup: 'MCP server ' , port printString;
		maxAmountOfWorkers: 4;
		lowPriority;
		yourself
]

{ #category : #accessing }
GtLMcpServer >> detectToolNamed: aToolName [ 
	^tools 
		detect: [ :aTool | aTool name = aToolName]
		ifNone: [
				NotFound new 
					object: aToolName;
					messageText: 'Could not locate tool ', aToolName;
					signal ]
]

{ #category : #dispatching }
GtLMcpServer >> dispatch: jsonRpc [
	<gsCode: '	| selector handlerName capitalize |
	capitalize := true.
	handlerName := String streamContents: [ :stream |
		stream nextPutAll: ''handle''.
		(jsonRpc method ifNil: [ '''' ]) do: [ :character |
			((character between: $a and: $z) or: [ character between: $A and: $Z ])
				ifTrue: [
					stream nextPut: (capitalize ifTrue: [ character asUppercase ] ifFalse: [ character ]).
					capitalize := false ]
				ifFalse: [ capitalize := true ] ].
		stream nextPut: $: ].
	selector := handlerName asSymbol.
	(self respondsTo: selector) ifFalse: [
		^ GtLMcpUnknownMethodError new
			rpcMethod: jsonRpc method;
			handleSelector: selector;
			signal ].
	^ self perform: selector withArguments: { jsonRpc }'>
	| camelCasedMethod selector |
	camelCasedMethod := (jsonRpc method
			ifNotNil: [ :aString | aString replaceAllRegex: '[^a-zA-Z]' with: ' ' ]
			ifNil: [ '' ]) asCamelCase asSymbol asMutator.
	selector := ('handle' , camelCasedMethod asString) asSymbol.
	(self respondsTo: selector)
		ifFalse: [ ^ GtLMcpUnknownMethodError new
				rpcMethod: jsonRpc method;
				handleSelector: selector;
				signal ].
	^ self perform: selector withArguments: {jsonRpc}
]

{ #category : #private }
GtLMcpServer >> dispatchesInWorkerGroup: aJsonRpc [
	"Whether aJsonRpc is dispatched in my worker group. Notifications and the requests that only describe me (#methodsDispatchedInCallingProcess) are dispatched in the calling process: their handlers answer at once, and they must not wait behind long tool calls, as a busy worker keeps the requests queued for it"

	(aJsonRpc method asString beginsWith: 'notifications/') ifTrue: [ ^ false ].
	^ (self class methodsDispatchedInCallingProcess includes: aJsonRpc method) not
]

{ #category : #accessing }
GtLMcpServer >> errorsSnapshot [
	^ errors lock: [ :aCollection | aCollection asArray ]
]

{ #category : #private }
GtLMcpServer >> executeAsyncRpc: aJsonRpc fromRequest: request [
	"Dispatch aJsonRpc in a future of my worker group (#futureExecutionConfiguration) and answer its response. From the moment it is scheduled until its response is built, it is one of my running requests (#runningRequestsSnapshot)"

	| runningRequest computationPromise errorHandlerPromise |
	runningRequest := GtLMcpServerRunningRequest new
			jsonRpc: aJsonRpc;
			request: request;
			yourself.
	computationPromise := [ runningRequest process: Processor activeProcess.
		self dispatch: aJsonRpc ] asAsyncFuture
			await: self requestFutureExecutionConfiguration.
	runningRequest promise: computationPromise.
	self addRunningRequest: runningRequest.

	errorHandlerPromise := computationPromise
			then: [ :aJsonRpcResult | self createResponseForResult: aJsonRpcResult forRpc: aJsonRpc ]
			otherwise: [ :anError | 
				| errorResponse |
				errorResponse := self
						createResponseForError: anError
						forRpc: aJsonRpc
						fromRequest: request.
				self
					privateAddErrorRecord: (GtLMcpServerRequestHandlerErrorRecord
							forException: anError
							jsonRpc: aJsonRpc
							request: request
							response: errorResponse).
				errorResponse ].

	^ [ errorHandlerPromise wait ]
		ensure: [ self removeRunningRequest: runningRequest ]
]

{ #category : #private }
GtLMcpServer >> executeSyncronouslyRpc: aJsonRpc fromRequest: request [
	"Dispatch aJsonRpc in the calling process. A failure (one of my #failureExceptions, as the future of #executeAsyncRpc:fromRequest: catches it) is recorded and answered as an error response; in debug mode it is signalled again"

	<return: #TAsyncPromise>
	| jsonRpcResult response |
	[ jsonRpcResult := self dispatch: aJsonRpc ]
		on: self failureExceptions
		do: [ :anException | 
			| errorResponse |
			errorResponse := (anException isKindOf: GtLMcpUnknownMethodError)
					ifTrue: [ self createMethodNotFoundResponseForJsonRpc: aJsonRpc ]
					ifFalse: [ self createBadRequestResponseForError: anException fromRequest: request ].
			self
				privateAddErrorRecord: (GtLMcpServerRequestHandlerErrorRecord
						forException: anException
						jsonRpc: aJsonRpc
						request: request
						response: errorResponse).
			(anException isKindOf: GtLMcpUnknownMethodError)
				ifFalse: [ self isDebug ifTrue: [ anException signal ] ].
			^ errorResponse ].

	response := self createResponseForResult: jsonRpcResult forRpc: aJsonRpc.
	^ response
]

{ #category : #private }
GtLMcpServer >> failureExceptions [
	"The exceptions that I answer as a failure instead of letting them open a debugger: errors, and halts left in the code, also breakpoints (Break is a Halt).
	In debug mode a halt is not caught: it opens a debugger where it was signalled, and proceeding continues the tool"

	^ self isDebug ifTrue: [ Error ] ifFalse: [ Error , Halt ]
]

{ #category : #finalization }
GtLMcpServer >> finalize [
	server ifNotNil: [ self stop ].

	super finalize
]

{ #category : #accessing }
GtLMcpServer >> futureExecutionConfiguration [
	"The configuration of the futures that dispatch my requests (#executeAsyncRpc:fromRequest:). Unless set with #futureExecutionConfiguration:, a new default for my current port (#defaultFutureExecutionConfiguration): my own group of 4 workers, so that requests run in parallel and share no worker with other servers or with the chat"

	^ futureExecutionConfiguration
		ifNil: [ self defaultFutureExecutionConfiguration ]
]

{ #category : #accessing }
GtLMcpServer >> futureExecutionConfiguration: anAsyncFutureExecutionConfiguration [
	futureExecutionConfiguration := anAsyncFutureExecutionConfiguration
]

{ #category : #private }
GtLMcpServer >> getCapabilities [
	| capabilities |
	capabilities := {} asDictionary.

	tools ifNotEmpty: [ capabilities at: 'tools' put: {} asDictionary ].
	resources ifNotEmpty: [ capabilities at: 'resources' put: {} asDictionary ].
	prompts ifNotEmpty: [ capabilities at: 'prompts' put: {} asDictionary ].
	capabilities at: 'completions' put: {} asDictionary.
	self plugins do: [ :aPlugin | aPlugin addCapabilitiesTo: capabilities ].

	^ capabilities
]

{ #category : #'as yet unclassified' }
GtLMcpServer >> gtDisplayOn: stream [
	stream 
		nextPutAll: self tools size asString;
		space;
		nextPutAll: 'tools :';
		nextPutAll: self port asString
]

{ #category : #view }
GtLMcpServer >> gtErrorsFor: aView [
	<gtView>
	errors ifNil: [ ^ aView empty ].
	^ aView columnedList
		title: 'Errors';
		priority: 20;
		items: [ self errorsSnapshot reverse ];
		column: 'Created'
			text: [ :each | each createdAt asStringYMDHMS ]
			width: 130;
		column: 'Method' text: [ :each | each rpcMethodDescription ifNil: [ '' ] ];
		column: 'Error' text: [ :each | each errorReason ];
		updateWhen: GtLMcpServerErrorsAnnouncement in: [ announcer ];
		actionButtonIcon: (GtPhlowGlamorousVectorIconNameStencil new iconName: #bin)
			tooltip: 'Remove all errors'
			action: [ :aButton :aTab | self clearErrors ];
		actionUpdateButton
]

{ #category : #'gt-views' }
GtLMcpServer >> gtHistoryFor: aView [
	<gtView>
	history ifNil: [ ^ aView empty ].

	^ aView columnedList
		title: 'Executed tools';
		items: [ self historySnapshot reverse ];
		priority: 1;
		column: 'Role'
			text: [ :item | item roleLabel ]
			width: 70;
		column: 'Summary' text: [ :each | each contentOneLineSummary ];
		column: 'Created'
			text: [ :item | item createdAt printString ]
			width: 130;
		column: 'Running'
			text: [ :item | item output ifNil: [ 'Yes' ] ifNotNil: [ '' ] ]
			width: 55;
		updateWhen: GtLMcpServerHistoryAnnouncement in: [ announcer ];
		actionButtonIcon: (GtPhlowGlamorousVectorIconNameStencil new
				iconName: #bin)
			tooltip: 'Remove all executed tools'
			action: [ :aButton :aTab | self clearHistory ];
		actionUpdateButton
]

{ #category : #views }
GtLMcpServer >> gtPluginsFor: aView [
	<gtView>
	^ aView list
		title: 'Plugins';
		priority: 55;
		items: [ self plugins ];
		itemText: [ :aPlugin | aPlugin class name ];
		actionUpdateButton
]

{ #category : #views }
GtLMcpServer >> gtPromptsFor: aView [
	<gtView>
	prompts ifEmpty: [ ^ aView empty ].
	^ aView forward
		title: 'Prompts';
		priority: 1;
		object: [ prompts ];
		view: #gtPromptsFor:
]

{ #category : #'gt - extensions' }
GtLMcpServer >> gtResourcesFor: aView [
	<gtView>
	resources ifEmpty: [ ^ aView empty ].
	^ aView forward
		title: 'Resources';
		priority: 1;
		object: [ resources ];
		view: #gtResourcesFor:
]

{ #category : #views }
GtLMcpServer >> gtRunningRequestsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Running requests';
		priority: 16;
		items: [ self runningRequestsSnapshot ];
		column: 'Started'
			text: [ :aRunningRequest | aRunningRequest startedAt asStringYMDHMS ]
			width: 130;
		column: 'Request' text: [ :aRunningRequest | aRunningRequest description ];
		column: 'State' text: [ :aRunningRequest | aRunningRequest state ];
		column: 'Since start'
			text: [ :aRunningRequest | aRunningRequest runningDuration gtHumanReadableString ];
		contextItemLabel: 'Cancel if it waits for a worker (soft)'
			action: [ :anElement :aRunningRequest | aRunningRequest cancelSoft ];
		contextItemLabel: 'Interrupt it (hard): signals AsyncFutureCancelled in its process'
			action: [ :anElement :aRunningRequest | aRunningRequest cancelHard ];
		actionUpdateButton
]

{ #category : #views }
GtLMcpServer >> gtSummarizersRegistryFor: aView [
	<gtView>
	^ aView forward
		title: 'Summarizers';
		object: [ summarizersRegistry ];
		view: #gtCurrentSummarizersFor:
]

{ #category : #views }
GtLMcpServer >> gtToolsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Defined tools';
		priority: 50;
		items: [ tools items ];
		column: 'Name' text: [ :aTool | aTool name ];
		column: 'Description' text: [ :aTool | aTool description ];
		updateWhen: GtLMcpServerToolsChangedAnnouncement in: [ announcer ];
		actionUpdateButton
]

{ #category : #'gt - extensions' }
GtLMcpServer >> gtViewObjectStorageFor: aView [
	<gtView>
	^ aView forward
		title: 'Objects';
		priority: 15;
		object: [ objectStorage ];
		view: #gtObjectsByUUIDFor:;
		actionUpdateButton;
		actionButtonIcon: (GtPhlowGlamorousVectorIconNameStencil new
				iconName: #bin)
			tooltip: 'Wipe object storage clean'
			action: [ :aButton | 
				self clearObjects.
				aButton phlow fireViewUpdateWish ]
]

{ #category : #handling }
GtLMcpServer >> handleCompletionComplete: aJsonRpc [
	^ {'completion'
			-> {'values' -> {}.
					'total' -> 0.
					'hasMore' -> false} asDictionary} asDictionary
]

{ #category : #handling }
GtLMcpServer >> handleInitialize: aJsonRpc [
	"Negotiates the protocol version per MCP's Version Negotiation
	(https://modelcontextprotocol.io/specification/2025-06-18/basic/lifecycle#version-negotiation):
	if the client's requested 'protocolVersion' is one #supportedProtocolVersions lists,
	the response MUST echo that same version back; otherwise the response MUST offer
	another version this server supports, which SHOULD be (and here is) the server's
	latest. This is not an error — the client decides whether to accept the offered
	version or disconnect."
	| requestedVersion negotiatedVersion |
	requestedVersion := aJsonRpc params at: 'protocolVersion'.
	negotiatedVersion := (self supportedProtocolVersions includes: requestedVersion)
		ifTrue: [ requestedVersion ]
		ifFalse: [ self supportedProtocolVersions first ].
	^ {'protocolVersion' -> negotiatedVersion.
		'capabilities' -> self getCapabilities.
		'serverInfo'
			-> {'name' -> 'Glamorous Toolkit'.
					'title' -> 'Glamorous Toolkit MCP Server'.
					'version' -> '1.0.0'} asDictionary.
		'instructions' -> ''} asDictionary
]

{ #category : #handling }
GtLMcpServer >> handleNotificationsCancelled: aJsonRpc [
	^ {} asDictionary
]

{ #category : #handling }
GtLMcpServer >> handleNotificationsInitialized: aJsonRpc [
	^ {} asDictionary
]

{ #category : #notifications }
GtLMcpServer >> handleNotificationsRootsListChanged: aJsonRpc [
	^ {} asDictionary
]

{ #category : #handling }
GtLMcpServer >> handlePromptsGet: aJsonRpc [
	| prompt |
	prompt := prompts
			detect: [ :aResource | aResource name = (aJsonRpc params at: 'name') ].
	^ {'description' -> prompt description.
		'messages'
			-> ((prompt callWith: (aJsonRpc params at: 'arguments')) collect: [:each | each serializeForAnthropicMessagesAPI])}
		asDictionary
]

{ #category : #handling }
GtLMcpServer >> handlePromptsList: aJsonRpc [
	^ {'prompts'
			-> (prompts
					collect: [ :aPrompt | 
						{'name' -> aPrompt name.
							'title' -> aPrompt name.
							'description' -> aPrompt description.
							'arguments'
								-> (aPrompt arguments
										collect: [ :anArgument | 
											{'name' -> anArgument.
												'description' -> anArgument.
												'required' -> true} asDictionary ])} asDictionary ]) asArray}
		asDictionary
]

{ #category : #handling }
GtLMcpServer >> handleRequest: aRequest [
	"First, a plugin can answer aRequest (#pluginResponseForRequest:), e.g. a GET that opens
	an event stream. Otherwise parses aRequest's body and dispatches it, distinguishing two
	ways a request can be malformed from a genuine handler error. Per MCP's Base Protocol,
	which uses the standard JSON-RPC 2.0 error codes for general protocol failures
	(https://modelcontextprotocol.io/specification/2026-07-28/basic/index#error-codes;
	see also https://www.jsonrpc.org/specification#error_object):
	- the body isn't valid JSON at all -> -32700 Parse error
		(#createParseErrorResponseForError:);
	- the body is valid JSON but not a valid Request object, e.g. missing the required
		'jsonrpc' or 'method' field -> -32600 Invalid Request
		(#createInvalidRequestResponseForError:).
	Once a GtLMcpJsonRpc is successfully built, dispatch continues via
	#executeAsyncRpc:fromRequest: / #executeSyncronouslyRpc:fromRequest:, which may in
	turn answer -32601 Method not found for a well-formed request naming an unknown
	method (#createMethodNotFoundResponseForJsonRpc:), or the existing generic Bad
	Request for any other in-handler error.
	Notifications and the requests that only describe me are dispatched in the calling
	process also when I am asynchronous (#dispatchesInWorkerGroup:)."

	| parsedBody jsonRpc response |
	(self pluginResponseForRequest: aRequest)
		ifNotNil: [ :aResponse | ^ aResponse ].
	[ | aContents |
	aRequest method = #GET ifTrue: [ ^ ZnResponse methodNotAllowed: aRequest ].
	aRequest method = #DELETE ifTrue: [ ^ ZnResponse methodNotAllowed: aRequest ].
	aRequest method = #POST ifFalse: [ ^ ZnResponse methodNotAllowed: aRequest ].

	aContents := aRequest contents.
	aContents
		ifNil: [ response := self createParseErrorResponseForNilContents.
			self
				privateAddErrorRecord: (GtLMcpServerEmptyRequestContentsErrorRecord
						forRequest: aRequest
						response: response).
			^ response ].
	parsedBody := STONJSON fromString: aContents ]
		on: Error
		do: [ :anError | 
			response := self createParseErrorResponseForError: anError.
			self
				privateAddErrorRecord: (GtLMcpServerRpcErrorRecord
						forException: anError
						request: aRequest
						response: response).
			^ response ].

	[ jsonRpc := GtLMcpJsonRpc on: parsedBody ]
		on: Error
		do: [ :anError | 
			response := self createInvalidRequestResponseForError: anError.
			self
				privateAddErrorRecord: (GtLMcpServerRpcErrorRecord
						forException: anError
						request: aRequest
						response: response).
			^ response ].

	^ (self isAsynchronous and: [ self dispatchesInWorkerGroup: jsonRpc ])
		ifTrue: [ self executeAsyncRpc: jsonRpc fromRequest: aRequest ]
		ifFalse: [ self executeSyncronouslyRpc: jsonRpc fromRequest: aRequest ]
]

{ #category : #handling }
GtLMcpServer >> handleResourcesList: aJsonRpc [
	^ {'resources'
			-> (resources
					collect: [ :aResource | 
						{'name' -> aResource name.
							'title' -> aResource name.
							'description' -> aResource description.
							'uri' -> aResource uri.
							'mimeType' -> aResource mimeType asString} asDictionary ]) asArray} asDictionary
]

{ #category : #handling }
GtLMcpServer >> handleResourcesRead: aJsonRpc [
	| resource |
	resource := resources
			detect: [ :aResource | aResource uri = (aJsonRpc params at: 'uri') ].
	^ {'contents'
			-> {{'name' -> resource name.
						'title' -> resource name.
						'uri' -> resource uri.
						'mimeType' -> resource mimeType asString.
						'text' -> resource contents} asDictionary}} asDictionary
]

{ #category : #handling }
GtLMcpServer >> handleResourcesTemplatesList: aJsonRpc [
	^ {'resourceTemplates' -> {}} asDictionary
]

{ #category : #handling }
GtLMcpServer >> handleServerDiscover: aJsonRpc [
	^ {'resultType' -> 'complete'.
		'supportedVersions' -> self supportedProtocolVersions.
		'capabilities' -> self getCapabilities.
		'ttlMs' -> 0.
		'cacheScope' -> 'private'.
		'_meta'
			-> {'io.modelcontextprotocol/serverInfo' -> self serverInfoForDiscovery}
					asDictionary.
		'instructions' -> ''} asDictionary
]

{ #category : #handlers }
GtLMcpServer >> handleToolsCall: aJsonRpc [
	"Answer the result of a tools/call request.
	A failure of the tool is a result with isError true, so that the model sees it and can correct the call: an error domain object answered by the tool, an error or a halt signalled while the tool performs the call, or a result that cannot be serialized.
	An unknown tool or a request without a name stays a protocol error. In debug mode errors are passed on (see #valueOf:ifFailed:). An error while building the error result itself reaches the request handler (HTTP 400).
	My plugins can then change the content of the result, also of an error result; a plugin that fails gives a result with isError true that says the tool completed (#applyPluginsToToolCallResult:ofToolMessage:jsonRpc:).
	See https://modelcontextprotocol.io/specification/2025-11-25/server/tools#error-handling"

	| tool toolMessage result |
	tool := self detectToolNamed: (aJsonRpc params at: 'name').
	toolMessage := self addToolMessageForCall: (self toolCallFrom: aJsonRpc).
	result := self
			toolCallResultOfPerforming: toolMessage
			with: tool
			jsonRpc: aJsonRpc.
	^ self
		applyPluginsToToolCallResult: result
		ofToolMessage: toolMessage
		jsonRpc: aJsonRpc
]

{ #category : #handling }
GtLMcpServer >> handleToolsList: aJsonRpc [
	^{'tools' -> (tools collect: [:aTool | aTool functionMCP]) asArray}
		asDictionary
]

{ #category : #accessing }
GtLMcpServer >> historySnapshot [
	^ history lock: [ :aHistory | aHistory asArray ]
]

{ #category : #initialization }
GtLMcpServer >> initialize [
	super initialize.
	port := 0.
	debug := false.
	asynchronous := self gtDo: [ true ] gemstoneDo: [ false ].
	tools := GtLTools new.
	toolsLock := Mutex new.
	resources := GtLMcpResources new.
	prompts := GtLMessagesGroup new.
	history := AsyncMutex for: OrderedCollection new.
	errors := AsyncMutex for: OrderedCollection new.
	runningRequests := AsyncMutex for: OrderedCollection new.
	objectStorage := GtLObjectStorage new.
	summarizersRegistry := GtLToolCallSummarizersRegistry new.
	announcer := Announcer new
]

{ #category : #testing }
GtLMcpServer >> isAsynchronous [
	^asynchronous ifNil: [ true ]
]

{ #category : #testing }
GtLMcpServer >> isDebug [
	^ debug
]

{ #category : #private }
GtLMcpServer >> isFailedToolResult: aToolResult [
	"Whether aToolResult wraps an error domain object. Guarded: it is asked after the serialization of aToolResult failed, and the rule of its model may fail too; then the answer is false"

	^ [ aToolResult isGtLlmErrorResult ]
		on: Error
		do: [ :anError | anError return: false ]
]

{ #category : #testing }
GtLMcpServer >> isRunning [ 
	^ server notNil and: [
			server isRunning ]
]

{ #category : #accessing }
GtLMcpServer >> objectStorage [
	^objectStorage
]

{ #category : #'api - resources' }
GtLMcpServer >> pageObjectResource: aLepiterPage [
	| aPageUri aResource |
	aPageUri := 'lepage://' , aLepiterPage database properties databaseName , ':'
			, aLepiterPage title.

	aResource := GtLMcpResource new
			name: aLepiterPage title;
			uri: aPageUri;
			mimeType: ZnMimeType textPlain;
			contentsBlock: [ GtLLepiterContentExporter new
					page: aLepiterPage;
					export ].

	self addResource: aResource
]

{ #category : #'api - resources' }
GtLMcpServer >> pageResource: aPageName [
	self
		pageObjectResource: (LeDatabasesRegistry defaultLogicalDatabase pageNamed: aPageName)
]

{ #category : #private }
GtLMcpServer >> performCallOf: aToolMessage with: aTool [
	"Perform the tool call of aToolMessage with aTool; answer the result, which is also the output of aToolMessage"

	| aResult |
	aResult := aTool
			performToolCall: aToolMessage toolCall
			inContext: self createToolExecutionContext.
	aToolMessage output: aResult.
	^ aResult
]

{ #category : #private }
GtLMcpServer >> pluginFailureResponseFor: aFrozenException request: aRequest [
	"An internal server error for aRequest, whose plugin signalled aFrozenException; recorded in my errors"

	| aResponse |
	aResponse := ZnResponse
			serverError: 'An MCP server plugin failed: ' , aFrozenException description.
	self
		privateAddErrorRecord: (GtLMcpServerRpcErrorRecord new
				exception: aFrozenException;
				request: aRequest;
				response: aResponse;
				yourself).
	^ aResponse
]

{ #category : #private }
GtLMcpServer >> pluginResponseForRequest: aRequest [
	"The response of the first of my plugins that handles aRequest, or nil. A plugin that fails gives an internal server error (HTTP 500), recorded in my errors; in debug mode the error is passed on"

	^ self
		valueOf: [ self plugins
				do: [ :aPlugin | 
					(aPlugin responseForRequest: aRequest server: self)
						ifNotNil: [ :aResponse | ^ aResponse ] ].
			nil ]
		ifFailed: [ :aFrozenException | self pluginFailureResponseFor: aFrozenException request: aRequest ]
]

{ #category : #accessing }
GtLMcpServer >> plugins [
	"My plugins (GtLMcpServerPlugin), in the order they were added. The array is replaced, never changed, so that the processes serving requests can iterate it while plugins are added or removed"

	^ plugins ifNil: [ #() ]
]

{ #category : #accessing }
GtLMcpServer >> port [
	^ port
]

{ #category : #accessing }
GtLMcpServer >> port: anObject [
	port := anObject
]

{ #category : #private }
GtLMcpServer >> privateAddErrorRecord: anErrorRecord [
	| anAnnouncement |
	errors lock: [ :aCollection |
		aCollection add: anErrorRecord.
		anAnnouncement := GtLMcpServerErrorRecordAddedAnnouncement new
			mcpServer: self;
			errorRecord: anErrorRecord;
			yourself ].
	self announce: anAnnouncement
]

{ #category : #private }
GtLMcpServer >> privateAddToolMessage: aToolMessage [
	| anAnnouncement |
	history
		lock: [ :aHistory | 
			aHistory add: aToolMessage.
			self
				privateIndexToolMessage: aToolMessage
				in: (self privateToolMessagesByToolCallIdIn: aHistory).
			anAnnouncement := GtLMcpServerHistoryItemAddedAnnouncement new
					mcpServer: self;
					message: aToolMessage;
					yourself ].
	self announce: anAnnouncement
]

{ #category : #private }
GtLMcpServer >> privateIndexToolMessage: aToolMessage in: anIndex [
	"The first message of a tool call id stays, as in a search of the history from its start"

	aToolMessage toolCall id
		ifNotNil: [ :aToolCallId | anIndex at: aToolCallId ifAbsentPut: [ aToolMessage ] ]
]

{ #category : #private }
GtLMcpServer >> privateToolMessagesByToolCallIdIn: aHistory [
	"Sent with the history lock held. Built from the history when first needed, so that a server created before this index existed indexes its history too"

	^ toolMessagesByToolCallId
		ifNil: [ | anIndex |
			anIndex := Dictionary new.
			aHistory do: [ :each | self privateIndexToolMessage: each in: anIndex ].
			toolMessagesByToolCallId := anIndex ]
]

{ #category : #accessing }
GtLMcpServer >> prompts [
	^ prompts
]

{ #category : #private }
GtLMcpServer >> recordException: aFrozenException ofToolMessage: aToolMessage jsonRpc: aJsonRpc [
	"Add to my errors a record of aFrozenException, signalled during the tool call of aToolMessage"

	self
		privateAddErrorRecord: (GtLMcpServerToolCallErrorRecord
				forFrozenException: aFrozenException
				jsonRpc: aJsonRpc
				toolMessage: aToolMessage)
]

{ #category : #finalization }
GtLMcpServer >> registerForFinalization [
	self class finalizationRegistry add: self
]

{ #category : #removing }
GtLMcpServer >> removePlugin: aPlugin [
	"Remove aPlugin and answer it, signalling NotFound when it is not one of my plugins. Requests no longer reach it before it is detached"

	(self plugins includes: aPlugin)
		ifFalse: [ ^ NotFound signalFor: aPlugin in: self plugins ].
	plugins := self plugins copyWithout: aPlugin.
	aPlugin detachFrom: self.
	^ aPlugin
]

{ #category : #private }
GtLMcpServer >> removeRunningRequest: aRunningRequest [
	self runningRequests
		lock: [ :aCollection | aCollection remove: aRunningRequest ifAbsent: [  ] ]
]

{ #category : #removing }
GtLMcpServer >> removeTool: aTool [
	"Remove aTool and answer it, signalling NotFound when I do not serve it"

	self changeToolsBy: [ :newTools | newTools remove: aTool ].
	self announceToolsChanged.
	^ aTool
]

{ #category : #removing }
GtLMcpServer >> removeToolNamed: aToolName [
	"Remove the tool named aToolName and answer it, signalling NotFound when I do not serve it"

	| aTool |
	aTool := self detectToolNamed: aToolName.
	self removeTool: aTool.
	^ aTool
]

{ #category : #adding }
GtLMcpServer >> replaceToolsWith: aToolList [
	"Serve the tools of aToolList instead of my tools, with one tools changed announcement. The tools are replaced at once, so that a client listing them in between sees the old or the new tools, never none. They are copied into a new GtLTools: GtLTools class>>#withAll: would keep aToolList itself"

	self toolsLock
		critical: [ tools := GtLTools new
					addAll: aToolList;
					yourself ].
	self announceToolsChanged
]

{ #category : #private }
GtLMcpServer >> requestFutureExecutionConfiguration [
	"The configuration of the future of one request. In debug mode, a copy of my #futureExecutionConfiguration that passes errors on, so that a debugger opens where they were signalled; the request waits until it is resumed or abandoned. The configuration itself is never changed"

	self isDebug ifFalse: [ ^ self futureExecutionConfiguration ].
	^ self futureExecutionConfiguration copy
		errorHandler: AsyncPassExceptionHandler new;
		yourself
]

{ #category : #initialization }
GtLMcpServer >> resetTools [
	"Remove all my tools; announces only when I had tools"

	tools ifEmpty: [ ^ self ].
	self toolsLock critical: [ tools := GtLTools new ].
	self announceToolsChanged
]

{ #category : #accessing }
GtLMcpServer >> resources [
	^ resources
]

{ #category : #private }
GtLMcpServer >> runningRequests [
	"Created lazily, for servers created before running requests were kept"

	^ runningRequests
		ifNil: [ runningRequests := AsyncMutex for: OrderedCollection new ]
]

{ #category : #accessing }
GtLMcpServer >> runningRequestsSnapshot [
	"The requests dispatched in my worker group that have not answered yet (GtLMcpServerRunningRequest)"

	^ self runningRequests lock: [ :aCollection | aCollection asArray ]
]

{ #category : #accessing }
GtLMcpServer >> server [
	^server
]

{ #category : #private }
GtLMcpServer >> serverInfoForDiscovery [
	^ {'name' -> 'Glamorous Toolkit'.
		'title' -> 'Glamorous Toolkit MCP Server'.
		'version' -> '1.0.0'} asDictionary
]

{ #category : #initialization }
GtLMcpServer >> setDebug [
	debug := true.
	server ifNotNil: [ :aServer | aServer debugMode: true ]
]

{ #category : #actions }
GtLMcpServer >> start [
	self gtDo: [  ] gemstoneDo: [ self beSynchronous ].
	server := ZnMultiThreadedServer new
			port: port;
			bindingAddress: self bindingAddress;
			delegate: (ZnDispatcherDelegate new
					map: '/'
					to: [ :request :response | self handleRequest: request ]).
	debug ifTrue: [ server debugMode: true ].
	server start.
	self gtDo: [ self registerForFinalization ] gemstoneDo: [  ]
]

{ #category : #actions }
GtLMcpServer >> stop [
	"Stop serving and tell my plugins; they are told also when I was not running. Every plugin is told, also when one fails: the failure is signalled to my sender after the others were told"

	server
		ifNotNil: [ server stop.
			server := nil ].
	self tellStopped: self plugins
]

{ #category : #private }
GtLMcpServer >> supportedProtocolVersions [
	"Answers the MCP protocol versions this server implements, newest first. Single
	source of truth shared by #handleInitialize: (version negotiation) and
	#handleServerDiscover: (supportedVersions). See
	https://modelcontextprotocol.io/specification/2025-06-18/basic/lifecycle#version-negotiation."
	^ #('2025-11-25' '2025-06-18')
]

{ #category : #private }
GtLMcpServer >> tellStopped: aCollectionOfPlugins [
	"Send #serverStopped: to each plugin of aCollectionOfPlugins; the plugins after one that fails are told while its failure unwinds"

	aCollectionOfPlugins ifEmpty: [ ^ self ].
	[ aCollectionOfPlugins first serverStopped: self ]
		ensure: [ self tellStopped: aCollectionOfPlugins allButFirst ]
]

{ #category : #private }
GtLMcpServer >> toolCallErrorResultWithText: aString [
	"A tools/call result with isError true whose content is aString"

	^ self
		toolCallResultWithContent: {{'type' -> 'text'.
					'text' -> aString} asDictionary}
		isError: true
]

{ #category : #private }
GtLMcpServer >> toolCallFrom: aJsonRpc [
	"The tool call of a tools/call request. Its arguments are optional: when absent or null, they are empty"

	^ GtLFunctionToolCall new
		id: (self toolCallIdFrom: aJsonRpc);
		name: (aJsonRpc params at: 'name');
		rawArguments: ((aJsonRpc params at: 'arguments' ifAbsent: [ nil ]) ifNil: [ Dictionary new ])
]

{ #category : #private }
GtLMcpServer >> toolCallIdFrom: aJsonRpc [
	"Try harness-specific conventions in order. Never substitute the JSON-RPC id."
	self claudeCodeToolCallIdFrom: aJsonRpc ifPresent: [ :identifier | ^ identifier ].
	self codexToolCallIdFrom: aJsonRpc ifPresent: [ :identifier | ^ identifier ].
	^ nil
]

{ #category : #private }
GtLMcpServer >> toolCallResultFor: aToolResult [
	"The tools/call result of aToolResult, a GtLWrappedModel: its content serialized by my #toolResultSerializer, with isError true when it wraps an error domain object"

	^ self
		toolCallResultWithContent: (self toolResultSerializer contentOf: aToolResult)
		isError: aToolResult isGtLlmErrorResult
]

{ #category : #private }
GtLMcpServer >> toolCallResultForException: aFrozenException ofTool: aTool toolMessage: aToolMessage jsonRpc: aJsonRpc [
	"Answer a tools/call result with isError true for aFrozenException, signalled while aTool performed the call of aToolMessage.
	The tool call and the history keep the error result as output, and my errors record the exception. When the error result cannot be serialized either, the content is a text with the error, and my errors record the serialization exception too."

	| errorObject errorResult |
	errorObject := (GtLExceptionDomainObject forFrozenException: aFrozenException)
			errorReason: 'Error while performing the tool ' , aTool name.
	errorResult := aTool resultObjectFromDomainObject: errorObject.
	aToolMessage toolCall updateResult: errorResult.
	aToolMessage output: errorResult.
	self
		recordException: aFrozenException
		ofToolMessage: aToolMessage
		jsonRpc: aJsonRpc.
	^ self
		valueOf: [ self toolCallResultFor: errorResult ]
		ifFailed: [ :aSerializationException | 
			self
				recordException: aSerializationException
				ofToolMessage: aToolMessage
				jsonRpc: aJsonRpc.
			self
				toolCallErrorResultWithText: errorObject errorReason , ': ' , aFrozenException description ]
]

{ #category : #private }
GtLMcpServer >> toolCallResultForSerializationException: aFrozenException ofTool: aTool toolMessage: aToolMessage jsonRpc: aJsonRpc [
	"Answer a tools/call result with isError true for aFrozenException, signalled while the result of aTool, the output of aToolMessage, was serialized.
	The tool call and the history keep the tool's result, and my errors record the exception. The text says whether the tool completed, so that the model does not repeat a call that was performed, or failed."

	| outcome |
	self
		recordException: aFrozenException
		ofToolMessage: aToolMessage
		jsonRpc: aJsonRpc.
	outcome := (self isFailedToolResult: aToolMessage output)
			ifTrue: [ ' failed, and its error could not be serialized: ' ]
			ifFalse: [ ' completed, but its result could not be serialized: ' ].
	^ self
		toolCallErrorResultWithText: 'The tool ' , aTool name , outcome , aFrozenException description
]

{ #category : #private }
GtLMcpServer >> toolCallResultOfPerforming: aToolMessage with: aTool jsonRpc: aJsonRpc [
	"The tools/call result of performing the tool call of aToolMessage with aTool: the serialized result of the tool, or an error result when the tool fails or its result cannot be serialized (see #handleToolsCall:)"

	| toolResult |
	toolResult := self
			valueOf: [ self performCallOf: aToolMessage with: aTool ]
			ifFailed: [ :aFrozenException | 
				^ self
					toolCallResultForException: aFrozenException
					ofTool: aTool
					toolMessage: aToolMessage
					jsonRpc: aJsonRpc ].
	^ self
		valueOf: [ self toolCallResultFor: toolResult ]
		ifFailed: [ :aFrozenException | 
			self
				toolCallResultForSerializationException: aFrozenException
				ofTool: aTool
				toolMessage: aToolMessage
				jsonRpc: aJsonRpc ]
]

{ #category : #private }
GtLMcpServer >> toolCallResultWithContent: aContentCollection isError: aBoolean [
	"A tools/call result (CallToolResult) with aContentCollection, a collection of content blocks"

	^ {'isError' -> aBoolean.
		'content' -> aContentCollection} asDictionary
]

{ #category : #accessing }
GtLMcpServer >> toolMessageWithToolCallId: aToolCallId [
	"The first tool message in my history whose tool call has aToolCallId, or nil"

	^ history
		lock: [ :aHistory | 
			(self privateToolMessagesByToolCallIdIn: aHistory)
				at: aToolCallId
				ifAbsent: [ nil ] ]
]

{ #category : #accessing }
GtLMcpServer >> toolResultSerializer [
	"How tool results become MCP content: compact JSON by default (GtLMcpServerCompactToolResultSerializer), or GtLMcpServerPrettyToolResultSerializer"

	^ toolResultSerializer
		ifNil: [ toolResultSerializer := GtLMcpServerCompactToolResultSerializer new ]
]

{ #category : #accessing }
GtLMcpServer >> toolResultSerializer: aToolResultSerializer [
	toolResultSerializer := aToolResultSerializer
]

{ #category : #accessing }
GtLMcpServer >> tools [
	^ tools
]

{ #category : #private }
GtLMcpServer >> toolsLock [
	"Created lazily, for servers created before the lock existed"

	^ toolsLock ifNil: [ toolsLock := Mutex new ]
]

{ #category : #announcing }
GtLMcpServer >> unsubscribe: anObject [
	^ announcer
		ifNil: [ anObject ]
		ifNotNil: [ announcer unsubscribe: anObject ]
]

{ #category : #private }
GtLMcpServer >> valueOf: aBlock ifFailed: aFailureBlock [
	"Answer the value of aBlock. When aBlock signals one of my #failureExceptions, answer instead the value of aFailureBlock with a frozen copy of the exception.
	aFailureBlock is evaluated after the stack of the exception has unwound, so the ensure blocks of the failed code have run. In debug mode the exception is passed on, so that it can be debugged."

	| frozenException value |
	value := aBlock
			on: self failureExceptions
			do: [ :anException | 
				self isDebug ifTrue: [ anException pass ].
				frozenException := GtSystemUtility freeze: anException.
				anException return: nil ].
	^ frozenException
		ifNil: [ value ]
		ifNotNil: [ aFailureBlock value: frozenException ]
]

{ #category : #announcing }
GtLMcpServer >> when: anAnnouncementClass send: aSelector to: anObject [
	"Declare that when anAnnouncementClass is raised, anObject should receive the message aSelector.
    When the message expects one argument (eg #fooAnnouncement:) the announcement is passed as argument.
    When the message expects two arguments (eg #fooAnnouncement:announcer:) both the announcement and the announcer 
    are passed as argument"
	^ (announcer ifNil: [ announcer := Announcer new ])
		when: anAnnouncementClass
		send: aSelector
		to: anObject
]
