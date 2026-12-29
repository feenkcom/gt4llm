"
I show the plugin hooks of {{gtClass:GtLMcpServer}} ({{gtClass:GtLMcpServerPlugin}}) with a recording plugin: when the server calls them, and what happens when a plugin fails.
"
Class {
	#name : #GtLMcpServerPluginExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #examples }
GtLMcpServerPluginExamples >> capabilitiesWithPlugin [
	"The plugins add to the capabilities that the server answers to initialize"

	<gtExample>
	| capabilities |
	capabilities := self serverWithRecordingPlugin getCapabilities.
	self assert: ((capabilities at: 'experimental') includesKey: 'examplePlugin').
	self assert: (GtLMcpServer new getCapabilities includesKey: 'experimental') not.
	^ capabilities
]

{ #category : #utils }
GtLMcpServerPluginExamples >> countingToolIn: aValueHolder [
	"A tool that counts its calls in aValueHolder"

	^ GtLFunctionTool new
		name: 'Counting';
		parameters: {};
		description: 'A tool with a side effect';
		block: [ :aFunctionCall | aValueHolder value: aValueHolder value + 1 ]
]

{ #category : #examples }
GtLMcpServerPluginExamples >> initializeRequest [
	"An initialize request, which the server answers with its capabilities"

	<gtExample>
	^ self serverExamples
		serverRequestWithEntity: {'jsonrpc' -> '2.0'.
				'id' -> 1.
				'method' -> 'initialize'.
				'params'
					-> {'protocolVersion' -> '2025-11-25'.
							'capabilities' -> Dictionary new.
							'clientInfo'
								-> {'name' -> 'examples'.
										'version' -> '1'} asDictionary} asDictionary} asDictionary
]

{ #category : #utils }
GtLMcpServerPluginExamples >> serverExamples [
	^ GtLMcpServerExamples new
]

{ #category : #examples }
GtLMcpServerPluginExamples >> serverStoppedWithPlugin [
	"Stopping the server tells its plugins"

	<gtExample>
	| server plugin |
	server := self serverWithRecordingPlugin.
	plugin := server plugins first.
	server stop.
	self assert: plugin events last equals: #serverStopped:.
	^ server
]

{ #category : #examples }
GtLMcpServerPluginExamples >> serverWithPluginAnsweringRequest [
	"A plugin can answer a request before the server handles it: here a GET, which the server alone answers with 405. When several plugins answer, the first one added wins"

	<gtExample>
	| server first second response |
	server := self serverWithRecordingPlugin.
	first := server plugins first.
	first
		response: (ZnResponse ok: (ZnEntity text: 'answered by the first plugin')).
	second := server
			addPlugin: (GtLMcpServerExampleRecordingPlugin new
					response: (ZnResponse ok: (ZnEntity text: 'answered by the second plugin'));
					yourself).
	response := server handleRequest: self serverExamples getServerRequest.
	self assert: response entity contents equals: 'answered by the first plugin'.
	self assert: (second events includes: #responseForRequest:server:) not.
	first response: nil.
	response := server handleRequest: self serverExamples getServerRequest.
	self assert: response entity contents equals: 'answered by the second plugin'.
	^ server
]

{ #category : #examples }
GtLMcpServerPluginExamples >> serverWithPluginChangingToolCallContent [
	"The plugins change the content of a tools/call result; the tool's own content stays first"

	<gtExample>
	| server content |
	server := self serverWithRecordingPlugin.
	content := (self serverExamples
			toolCallResultOfCalling: self serverExamples noArgumentsServerTool
			on: server) at: 'content'.
	self assert: content size equals: 2.
	self assert: ((content first at: 'text') includesSubstring: '42').
	self assert: (content last at: 'text') equals: 'example plugin'.
	^ server
]

{ #category : #examples }
GtLMcpServerPluginExamples >> serverWithPluginFailingInDebugMode [
	"In debug mode the error of a failing plugin is passed on, so that it can be debugged"

	<gtExample>
	| server errorsCount failure |
	server := self serverWithPluginFailingOn: #(#responseForRequest:server:).
	server setDebug.
	errorsCount := server errorsSnapshot size.
	failure := [ server handleRequest: self serverExamples getServerRequest.
		nil ] on: Error do: [ :anError | anError return: anError messageText ].
	self
		assert: failure
		equals: 'The example plugin fails in responseForRequest:server:'.
	self assert: server errorsSnapshot size equals: errorsCount.
	^ server
]

{ #category : #utils }
GtLMcpServerPluginExamples >> serverWithPluginFailingOn: aCollectionOfSelectors [
	"A server with a recording plugin that fails in the hooks named in aCollectionOfSelectors"

	| server |
	server := GtLMcpServer new.
	server
		addPlugin: (GtLMcpServerExampleRecordingPlugin new
				failOn: aCollectionOfSelectors;
				yourself).
	^ server
]

{ #category : #examples }
GtLMcpServerPluginExamples >> serverWithPluginFailingOnCapabilities [
	"A plugin that fails while adding its capabilities fails the initialize request: an error response (HTTP 400), recorded in the errors"

	<gtExample>
	| server errorsCount response |
	server := self serverWithPluginFailingOn: #(#addCapabilitiesTo:).
	errorsCount := server errorsSnapshot size.
	response := server handleRequest: self initializeRequest.
	self assert: response statusLine code equals: 400.
	self assert: server errorsSnapshot size equals: errorsCount + 1.
	self assert: server errorsSnapshot last jsonRpc method equals: 'initialize'.
	^ server
]

{ #category : #examples }
GtLMcpServerPluginExamples >> serverWithPluginFailingOnRemoval [
	"A plugin that fails when it is detached signals its error to the sender of #removePlugin:; it is removed anyway"

	<gtExample>
	| server plugin failure |
	server := self serverWithPluginFailingOn: #(#detachFrom:).
	plugin := server plugins first.
	failure := [ server removePlugin: plugin.
		nil ] on: Error do: [ :anError | anError return: anError messageText ].
	self assert: failure equals: 'The example plugin fails in detachFrom:'.
	self assert: server plugins isEmpty.
	^ server
]

{ #category : #examples }
GtLMcpServerPluginExamples >> serverWithPluginFailingOnRequest [
	"A plugin that fails while asked about a request fails the request before it is handled: an internal server error (HTTP 500), recorded in the errors with the request; the tool is not called"

	<gtExample>
	| server errorsCount calls response |
	server := self serverWithPluginFailingOn: #(#responseForRequest:server:).
	errorsCount := server errorsSnapshot size.
	calls := 0 asValueHolder.
	response := self serverExamples
			responseOfCalling: (self countingToolIn: calls)
			on: server.
	self assert: response statusLine code equals: 500.
	self
		assert: (response entity contents includesSubstring: 'The example plugin fails in').
	self assert: calls value equals: 0.
	self assert: server errorsSnapshot size equals: errorsCount + 1.
	self
		assert: server errorsSnapshot last class
		equals: GtLMcpServerRpcErrorRecord.
	self assert: server errorsSnapshot last request method equals: #POST.
	^ server
]

{ #category : #examples }
GtLMcpServerPluginExamples >> serverWithPluginFailingOnStop [
	"A plugin that fails when the server stops signals its error to the sender of #stop, after the plugins after it were told"

	<gtExample>
	| server later failure |
	server := self serverWithPluginFailingOn: #(#serverStopped:).
	later := server addPlugin: GtLMcpServerExampleRecordingPlugin new.
	failure := [ server stop.
		nil ] on: Error do: [ :anError | anError return: anError messageText ].
	self assert: failure equals: 'The example plugin fails in serverStopped:'.
	self assert: later events last equals: #serverStopped:.
	^ server
]

{ #category : #examples }
GtLMcpServerPluginExamples >> serverWithPluginFailingOnToolCallContent [
	"A plugin that fails while changing the content of a tools/call result gives a result with isError true that says that the tool completed, so that the model does not call it again; the failure is recorded"

	<gtExample>
	| server errorsCount calls result text |
	server := self serverWithPluginFailingOn: #(#toolCallContent:ofToolMessage:).
	errorsCount := server errorsSnapshot size.
	calls := 0 asValueHolder.
	result := self serverExamples
			toolCallResultOfCalling: (self countingToolIn: calls)
			on: server.
	self assert: calls value equals: 1.
	self assert: (result at: 'isError').
	text := (result at: 'content') first at: 'text'.
	self
		assert: (text
				includesSubstring: 'The tool Counting completed, but a plugin of the server failed').
	self assert: (text includesSubstring: 'The example plugin fails in').
	self assert: server errorsSnapshot size equals: errorsCount + 1.
	self
		assert: server errorsSnapshot last class
		equals: GtLMcpServerToolCallErrorRecord.
	^ server
]

{ #category : #examples }
GtLMcpServerPluginExamples >> serverWithRecordingPlugin [
	"A plugin is attached when it is added; adding it again does nothing. A new server has no plugins"

	<gtExample>
	| server plugin |
	server := GtLMcpServer new.
	self assert: server plugins isEmpty.
	plugin := server addPlugin: GtLMcpServerExampleRecordingPlugin new.
	self assert: server plugins equals: {plugin}.
	self assert: plugin events asArray equals: #(#attachTo:).
	server addPlugin: plugin.
	self assert: server plugins equals: {plugin}.
	self assert: plugin events asArray equals: #(#attachTo:).
	^ server
]

{ #category : #examples }
GtLMcpServerPluginExamples >> serverWithRemovedPlugin [
	"A removed plugin is detached and no longer used; removing it again signals NotFound"

	<gtExample>
	| server plugin |
	server := self serverWithRecordingPlugin.
	plugin := server plugins first.
	server removePlugin: plugin.
	self assert: server plugins isEmpty.
	self assert: plugin events last equals: #detachFrom:.
	server getCapabilities.
	self assert: plugin events last equals: #detachFrom:.
	self
		assert: ([ server removePlugin: plugin.
			false ] on: NotFound do: [ :anException | true ]).
	^ server
]
