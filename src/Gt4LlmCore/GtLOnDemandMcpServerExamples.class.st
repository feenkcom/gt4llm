"
Examples for the lifecycle and unique-instance behavior of {{gtClass:GtLOnDemandMcpServer}}.
"
Class {
	#name : #GtLOnDemandMcpServerExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #examples }
GtLOnDemandMcpServerExamples >> runningServer [
	<gtExample>
	| onDemandServer |
	onDemandServer := GtLOnDemandMcpServer new start.
	[ self assert: onDemandServer isRunning.
	self assert: onDemandServer port > 0.
	self assert: onDemandServer server tools isEmpty not ]
		ensure: [ onDemandServer stop ].
	self assert: onDemandServer isRunning not.
	^ onDemandServer
]

{ #category : #examples }
GtLOnDemandMcpServerExamples >> serverBoundToLoopback [
	<gtExample>
	| onDemandServer address currentServer |
	address := #[127 0 0 1].
	currentServer := GtLMcpServer current.
	onDemandServer := GtLOnDemandMcpServer new bindingAddress: address.
	[ onDemandServer start.
	self assert: onDemandServer port > 0.
	self assert: onDemandServer server server isListening.
	self
		assert: onDemandServer server server serverSocket localPort
		equals: onDemandServer port.
	self
		assert: onDemandServer server server serverSocket localAddress
		equals: address ]
		ensure: [ onDemandServer stop.
			GtLMcpServer current == onDemandServer server
				ifTrue: [ GtLMcpServer current: currentServer ] ].
	^ onDemandServer
]

{ #category : #examples }
GtLOnDemandMcpServerExamples >> startupSignalWithDefaultAddress [
	<gtExample>
	| signal |
	signal := GtLOnDemandMcpServerStartupSignal new
			server: (GtLOnDemandMcpServer new port: 8081).
	self
		assert: (String streamContents: [ :stream | signal printOneLineContentsOn: stream ])
		equals: 'Started on-demand MCP server on 0.0.0.0:8081'.
	^ signal
]

{ #category : #examples }
GtLOnDemandMcpServerExamples >> startupSignalWithLoopbackAddress [
	<gtExample>
	| signal |
	signal := GtLOnDemandMcpServerStartupSignal new
			server: (GtLOnDemandMcpServer new
					port: 8081;
					bindingAddress: #[127 0 0 1];
					yourself).
	self
		assert: (String streamContents: [ :stream | signal printOneLineContentsOn: stream ])
		equals: 'Started on-demand MCP server on 127.0.0.1:8081'.
	^ signal
]

{ #category : #examples }
GtLOnDemandMcpServerExamples >> uniqueInstance [
	<gtExample>
	| firstInstance secondInstance |
	GtLOnDemandMcpServer cleanUniqueInstance.
	[ firstInstance := GtLOnDemandMcpServer instance.
	secondInstance := GtLOnDemandMcpServer instance.
	self assert: firstInstance == secondInstance.
	self assert: firstInstance isRunning ]
		ensure: [ GtLOnDemandMcpServer cleanUniqueInstance ].
	self assert: firstInstance isRunning not.
	^ firstInstance
]

{ #category : #examples }
GtLOnDemandMcpServerExamples >> uniqueInstanceOnAddress [
	<gtExample>
	| hadInstance address currentServer onDemandServer attempts |
	hadInstance := GtLOnDemandMcpServer hasUniqueInstance.
	address := hadInstance
			ifTrue: [ GtLOnDemandMcpServer instance bindingAddress ]
			ifFalse: [ #[127 0 0 1] ].
	currentServer := GtLMcpServer current.
	[ onDemandServer := GtLOnDemandMcpServer uniqueInstanceOnAddress: address.
	attempts := 0.
	[ onDemandServer isRunning not and: [ attempts < 50 ] ]
		whileTrue: [ (Delay forMilliseconds: 100) wait.
			attempts := attempts + 1 ].
	self
		assert: onDemandServer isRunning
		description: 'On-demand server did not start'.
	self
		assert: onDemandServer bindingAddress = address
		description: 'Binding address changed'.
	self
		assert: onDemandServer == GtLOnDemandMcpServer instance
		description: 'Unique instance changed'.
	self
		assert: onDemandServer server server serverSocket localAddress
				= (address ifNil: [ SocketAddress zero ])
		description: 'Server socket bound to a different address' ]
		ensure: [ hadInstance
				ifFalse: [ GtLOnDemandMcpServer cleanUniqueInstance.
					GtLMcpServer current: currentServer ] ].
	^ onDemandServer
]
