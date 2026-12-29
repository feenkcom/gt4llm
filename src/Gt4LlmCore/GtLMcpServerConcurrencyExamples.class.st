"
I show how {{gtClass:GtLMcpServer}} runs requests in parallel in its own worker group: its future execution configuration, tool calls that run at the same time, the running requests and their cancellation, notifications that do not wait, and the tools and object storage changed from several processes.
"
Class {
	#name : #GtLMcpServerConcurrencyExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #utils }
GtLMcpServerConcurrencyExamples >> blockingToolNamed: aString entered: anEnteredSemaphore release: aReleaseSemaphore [
	"A tool that signals anEnteredSemaphore when a call starts, then waits for aReleaseSemaphore, at most 10 seconds, so that a failing example leaves no worker blocked"

	^ GtLFunctionTool new
		name: aString;
		parameters: {};
		description: 'A tool that waits until it is released';
		block: [ :aFunctionCall | 
			anEnteredSemaphore signal.
			aReleaseSemaphore waitTimeoutMilliseconds: 10000.
			'released' ]
]

{ #category : #examples }
GtLMcpServerConcurrencyExamples >> cancelledResponses [
	"A cancelled tools/call answers a result with isError true, so that the model sees it; another cancelled request answers a JSON-RPC error"

	<gtExample>
	| server toolCall other result error |
	server := GtLMcpServer new.
	toolCall := GtLMcpJsonRpc
			on: {'jsonrpc' -> '2.0'.
					'id' -> 1.
					'method' -> 'tools/call'} asDictionary.
	other := GtLMcpJsonRpc
			on: {'jsonrpc' -> '2.0'.
					'id' -> 2.
					'method' -> 'resources/read'} asDictionary.
	result := (STONJSON
			fromString: (server createCancelledResponseForJsonRpc: toolCall) entity contents)
			at: 'result'.
	self assert: (result at: 'isError').
	error := (STONJSON
			fromString: (server createCancelledResponseForJsonRpc: other) entity contents)
			at: 'error'.
	self assert: (error at: 'code') equals: -32603.
	^ server
]

{ #category : #examples }
GtLMcpServerConcurrencyExamples >> defaultFutureExecutionConfiguration [
	"By default a server dispatches its requests in its own group of 4 low priority workers, named after its port: servers on other ports do not share these workers"

	<gtExample>
	| server configuration |
	server := GtLMcpServer new
			port: 8099;
			yourself.
	configuration := server futureExecutionConfiguration.
	self assert: configuration group label equals: 'MCP server 8099'.
	self assert: configuration maxAmountOfWorkers equals: 4.
	self
		assert: configuration priority
		equals: AsyncFutureExecutionLowPriority uniqueInstance.
	self
		assert: (GtLMcpServer new
				port: 8098;
				yourself) futureExecutionConfiguration group ~= configuration group.
	self
		assert: (GtLMcpServer new
				port: 8099;
				yourself) futureExecutionConfiguration group = configuration group.
	^ server
]

{ #category : #utils }
GtLMcpServerConcurrencyExamples >> nextFrom: aSharedQueue [
	"The next item of aSharedQueue, waiting up to 5 seconds for it"

	| anItem |
	self waitUntil: [ (anItem := aSharedQueue nextOrNil) notNil ].
	^ anItem
]

{ #category : #examples }
GtLMcpServerConcurrencyExamples >> notificationDoesNotWaitForWorkers [
	"A notification and a tools/list are answered at once, also while every worker of the server is busy: they are dispatched in the calling process"

	<gtExample>
	| server entered release responses answered |
	server := self serverWithOneWorker.
	entered := Semaphore new.
	release := Semaphore new.
	responses := SharedQueue new.
	answered := SharedQueue new.
	server
		addTool: (self
				blockingToolNamed: 'Blocking'
				entered: entered
				release: release).
	[ self
		requestTo: server
		callingTool: 'Blocking'
		id: 1
		answeringIn: responses.
	self assert: (entered waitTimeoutMilliseconds: 5000) not.
	[ answered
		nextPut: (server
				handleRequest: (self serverExamples
						serverRequestWithEntity: {'jsonrpc' -> '2.0'.
								'method' -> 'notifications/initialized'} asDictionary)).
	answered
		nextPut: (server
				handleRequest: (self serverExamples
						serverRequestWithEntity: {'jsonrpc' -> '2.0'.
								'id' -> 2.
								'method' -> 'tools/list'} asDictionary)) ] fork.
	self assert: (self nextFrom: answered) statusLine code equals: 202.
	self assert: (self nextFrom: answered) statusLine code equals: 200 ]
		ensure: [ release signal ].
	self assert: (self nextFrom: responses) statusLine code equals: 200.
	^ server
]

{ #category : #utils }
GtLMcpServerConcurrencyExamples >> requestTo: aServer callingTool: aToolName id: anId answeringIn: aSharedQueue [
	"Send a tools/call of aToolName to aServer in another process; its response is put in aSharedQueue"

	[ aSharedQueue
		nextPut: (aServer
				handleRequest: (self serverExamples
						toolCallRequestWithId: anId
						name: aToolName
						arguments: Dictionary new)) ] fork
]

{ #category : #examples }
GtLMcpServerConcurrencyExamples >> requestsDispatchedInCallingProcess [
	"Notifications and the requests that only describe the server are dispatched in the calling process; tool calls and the other requests in the worker group"

	<gtExample>
	| server rpc |
	server := GtLMcpServer new.
	rpc := [ :aMethod :anId | 
		GtLMcpJsonRpc
			on: {'jsonrpc' -> '2.0'.
					'id' -> anId.
					'method' -> aMethod} asDictionary ].
	self
		assert: (server dispatchesInWorkerGroup: (rpc value: 'tools/call' value: 1)).
	self
		assert: (server dispatchesInWorkerGroup: (rpc value: 'resources/read' value: 1)).
	self
		assert: (server dispatchesInWorkerGroup: (rpc value: 'tools/call' value: nil)).
	self
		assert: (server dispatchesInWorkerGroup: (rpc value: 'tools/list' value: 1)) not.
	self
		assert: (server dispatchesInWorkerGroup: (rpc value: 'initialize' value: 1)) not.
	self
		assert: (server
				dispatchesInWorkerGroup: (rpc value: 'notifications/initialized' value: nil))
				not.
	^ server
]

{ #category : #examples }
GtLMcpServerConcurrencyExamples >> runningRequestCancelledHard [
	"Cancelling a running tool call hard signals AsyncFutureCancelled in the process that runs it: the tool call fails, so the client gets a result with isError true that names the cancellation, and the failure is recorded"

	<gtExample>
	| server entered release responses result |
	server := GtLMcpServer new.
	entered := Semaphore new.
	release := Semaphore new.
	responses := SharedQueue new.
	server
		addTool: (self
				blockingToolNamed: 'Blocking'
				entered: entered
				release: release).
	[ self
		requestTo: server
		callingTool: 'Blocking'
		id: 1
		answeringIn: responses.
	self assert: (entered waitTimeoutMilliseconds: 5000) not.
	self waitUntil: [ server runningRequestsSnapshot size = 1 ].
	server runningRequestsSnapshot first cancelHard.
	result := self serverExamples toolCallResultFrom: (self nextFrom: responses) ]
		ensure: [ release signal ].
	self assert: (result at: 'isError').
	self
		assert: (((result at: 'content') first at: 'text')
				includesSubstring: 'AsyncFutureCancelled').
	self assert: server errorsSnapshot size equals: 1.
	self
		assert: server errorsSnapshot last class
		equals: GtLMcpServerToolCallErrorRecord.
	self
		assert: server errorsSnapshot last exception class
		equals: AsyncFutureCancelled.
	self assert: server runningRequestsSnapshot isEmpty.
	^ server
]

{ #category : #examples }
GtLMcpServerConcurrencyExamples >> runningRequestDescriptions [
	"A running request is described by its method, with the tool name for a tools/call"

	<gtExample>
	| describe |
	describe := [ :aDictionary | 
		(GtLMcpServerRunningRequest new
			jsonRpc: (GtLMcpJsonRpc on: aDictionary);
			yourself) description ].
	self
		assert: (describe
				value: {'jsonrpc' -> '2.0'.
						'id' -> 1.
						'method' -> 'tools/call'.
						'params' -> {'name' -> 'lookupClass'} asDictionary} asDictionary)
		equals: 'tools/call lookupClass'.
	self
		assert: (describe
				value: {'jsonrpc' -> '2.0'.
						'id' -> 1.
						'method' -> 'tools/call'.
						'params' -> #()} asDictionary)
		equals: 'tools/call'.
	self
		assert: (describe
				value: {'jsonrpc' -> '2.0'.
						'id' -> 1.
						'method' -> 'resources/read'} asDictionary)
		equals: 'resources/read'.
	self
		assert: GtLMcpServerRunningRequest new state
		equals: 'waiting for a worker'.
	^ describe
]

{ #category : #utils }
GtLMcpServerConcurrencyExamples >> serverExamples [
	^ GtLMcpServerExamples new
]

{ #category : #utils }
GtLMcpServerConcurrencyExamples >> serverWithOneWorker [
	"A server whose worker group has one worker, so that a second request waits for it"

	^ GtLMcpServer new
		futureExecutionConfiguration: (AsyncFutureExecutionConfiguration new
				customGroup: 'MCP server examples with one worker';
				maxAmountOfWorkers: 1;
				yourself);
		yourself
]

{ #category : #examples }
GtLMcpServerConcurrencyExamples >> terminatedRequestCancelledHard [
	"A request whose process was terminated, e.g. by abandoning a debugger, never answers by itself. Cancelling it hard only rejects it, without resuming the terminated process: the client gets a cancellation"

	<gtExample>
	| server entered release responses runningRequest result |
	server := GtLMcpServer new.
	entered := Semaphore new.
	release := Semaphore new.
	responses := SharedQueue new.
	server
		addTool: (self
				blockingToolNamed: 'Blocking'
				entered: entered
				release: release).
	[ self
		requestTo: server
		callingTool: 'Blocking'
		id: 1
		answeringIn: responses.
	self assert: (entered waitTimeoutMilliseconds: 5000) not.
	self waitUntil: [ server runningRequestsSnapshot size = 1 ].
	runningRequest := server runningRequestsSnapshot first.
	runningRequest process terminate.
	self assert: runningRequest state equals: 'terminated'.
	runningRequest cancelHard.
	result := self serverExamples toolCallResultFrom: (self nextFrom: responses) ]
		ensure: [ release signal ].
	self assert: (result at: 'isError').
	self
		assert: (((result at: 'content') first at: 'text') includesSubstring: 'cancelled').
	self assert: server runningRequestsSnapshot isEmpty.
	^ server
]

{ #category : #examples }
GtLMcpServerConcurrencyExamples >> toolCallsRunInParallel [
	"Two tool calls run at the same time: both enter the tool before either is released. While they run, they are the server's running requests"

	<gtExample>
	| server entered release responses |
	server := GtLMcpServer new.
	entered := Semaphore new.
	release := Semaphore new.
	responses := SharedQueue new.
	server
		addTool: (self
				blockingToolNamed: 'Blocking'
				entered: entered
				release: release).
	[ self
		requestTo: server
		callingTool: 'Blocking'
		id: 1
		answeringIn: responses.
	self
		requestTo: server
		callingTool: 'Blocking'
		id: 2
		answeringIn: responses.
	self assert: (entered waitTimeoutMilliseconds: 5000) not.
	self assert: (entered waitTimeoutMilliseconds: 5000) not.
	self waitUntil: [ server runningRequestsSnapshot size = 2 ].
	self
		assert: (server runningRequestsSnapshot
				allSatisfy: [ :aRequest | aRequest description = 'tools/call Blocking' and: [ aRequest state = 'running' ] ]) ]
		ensure: [ 2 timesRepeat: [ release signal ] ].
	2
		timesRepeat: [ self
				assert: ((self serverExamples toolCallResultFrom: (self nextFrom: responses))
						at: 'isError') not ].
	self assert: server runningRequestsSnapshot isEmpty.
	^ server
]

{ #category : #examples }
GtLMcpServerConcurrencyExamples >> toolsChangesWaitForEachOther [
	"A change of the tools replaces the collection, so that requests reading it meanwhile see the old or the new tools; while one process holds the tools lock, a change from another process waits for it"

	<gtExample>
	| server before entered release added |
	server := GtLMcpServer new.
	before := server tools.
	server addTool: self serverExamples noArgumentsServerTool.
	self assert: server tools ~~ before.
	self assert: before isEmpty.
	entered := Semaphore new.
	release := Semaphore new.
	added := Semaphore new.
	[ server toolsLock
		critical: [ entered signal.
			release waitTimeoutMilliseconds: 10000 ] ] fork.
	[ self assert: (entered waitTimeoutMilliseconds: 5000) not.
	[ server
		addTool: (self
				blockingToolNamed: 'Second'
				entered: Semaphore new
				release: Semaphore new).
	added signal ] fork.
	self assert: (added waitTimeoutMilliseconds: 100).
	self assert: server tools size equals: 1 ] ensure: [ release signal ].
	self assert: (added waitTimeoutMilliseconds: 5000) not.
	self assert: server tools size equals: 2.
	^ server
]

{ #category : #utils }
GtLMcpServerConcurrencyExamples >> waitUntil: aBlock [
	"Wait up to 5 seconds until aBlock answers true"

	| deadline |
	deadline := Time millisecondClockValue + 5000.
	[ aBlock value ]
		whileFalse: [ self assert: Time millisecondClockValue < deadline description: 'Timed out'.
			(Delay forMilliseconds: 10) wait ]
]

{ #category : #examples }
GtLMcpServerConcurrencyExamples >> waitingRequestCancelledSoft [
	"With one worker, a second request waits for it. Cancelling the waiting request soft answers it at once with a cancellation, for a tool call a result with isError true; cancelling the running one soft does nothing, it goes on"

	<gtExample>
	| server entered release responses running waiting cancelled |
	server := self serverWithOneWorker.
	entered := Semaphore new.
	release := Semaphore new.
	responses := SharedQueue new.
	server
		addTool: (self
				blockingToolNamed: 'Blocking'
				entered: entered
				release: release).
	[ self
		requestTo: server
		callingTool: 'Blocking'
		id: 1
		answeringIn: responses.
	self assert: (entered waitTimeoutMilliseconds: 5000) not.
	self
		requestTo: server
		callingTool: 'Blocking'
		id: 2
		answeringIn: responses.
	self waitUntil: [ server runningRequestsSnapshot size = 2 ].
	running := server runningRequestsSnapshot
			detect: [ :aRequest | aRequest jsonRpc id = 1 ].
	waiting := server runningRequestsSnapshot
			detect: [ :aRequest | aRequest jsonRpc id = 2 ].
	self assert: waiting state equals: 'waiting for a worker'.
	running cancelSoft.
	self assert: running isCancelled not.
	waiting cancelSoft.
	cancelled := self serverExamples toolCallResultFrom: (self nextFrom: responses).
	self assert: (cancelled at: 'isError').
	self assert: waiting isCancelled ] ensure: [ release signal ].
	self
		assert: ((self serverExamples toolCallResultFrom: (self nextFrom: responses))
				at: 'isError') not.
	self assert: server runningRequestsSnapshot isEmpty.
	^ server
]
