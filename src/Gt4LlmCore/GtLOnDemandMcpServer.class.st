"
GtLOnDemandMcpServer provides a process-wide MCP server that is created and started when its unique instance is first requested. It exposes the Glamorous Toolkit LLM tools over a dynamically allocated network port, allowing a remote MCP client to inspect and debug the running image. Cleaning the unique instance stops the underlying server.
"
Class {
	#name : #GtLOnDemandMcpServer,
	#superclass : #Object,
	#traits : 'TGtUniqueInstance',
	#classTraits : 'TGtUniqueInstance classTrait',
	#instVars : [
		'server',
		'port',
		'bindingAddress'
	],
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #'instance creation' }
GtLOnDemandMcpServer class >> onRemoveUniqueInstance: anInstance [
	anInstance onRemovedAsUniqueInstance
]

{ #category : #accessing }
GtLOnDemandMcpServer class >> uniqueInstance [
	^ uniqueInstance ifNil: [ uniqueInstance := self new start ]
]

{ #category : #'instance creation' }
GtLOnDemandMcpServer class >> uniqueInstanceOnAddress: anAddress [
	uniqueInstance
		ifNotNil: [ :instance | 
			instance bindingAddress = anAddress
				ifFalse: [ self
						error: 'The on-demand MCP server is already configured for a different binding address' ].
			^ instance start ].
	^ uniqueInstance := self new
			bindingAddress: anAddress;
			start
]

{ #category : #accessing }
GtLOnDemandMcpServer class >> uniqueInstanceOnPort: anInteger [

	(self hasUniqueInstance and: [ self uniqueInstance port ~= anInteger ]) ifTrue:
		[ self error: 'An instance on port ', self uniqueInstance port asString, ' already started' ].
	^ uniqueInstance ifNil: 
		[ uniqueInstance := self new
				port: anInteger;
				start ]
]

{ #category : #accessing }
GtLOnDemandMcpServer >> addNewObject: anObject reasonString: aString [
	"Add an object without checking if it already exists. Return the id of the object"

	^ self server objectStorage addNewObject: anObject reasonString: aString
]

{ #category : #accessing }
GtLOnDemandMcpServer >> bindingAddress [
	^ bindingAddress
]

{ #category : #accessing }
GtLOnDemandMcpServer >> bindingAddress: anAddress [
	bindingAddress := anAddress
]

{ #category : #private }
GtLOnDemandMcpServer >> findAvailablePort [
	| socket |
	socket := Socket newTCP.
	^ [ socket bindTo: (self bindingAddress ifNil: [ SocketAddress zero ]) port: 0.
	socket localPort ] ensure: [ socket closeAndDestroy ]
]

{ #category : #testing }
GtLOnDemandMcpServer >> isRunning [
	^ server notNil and: [ server isRunning ]
]

{ #category : #accessing }
GtLOnDemandMcpServer >> objectStorage [
	^ server objectStorage
]

{ #category : #lifecycle }
GtLOnDemandMcpServer >> onRemovedAsUniqueInstance [
	self stop
]

{ #category : #accessing }
GtLOnDemandMcpServer >> port [
	^ port ifNil: [ port := self findAvailablePort ]
]

{ #category : #accessing }
GtLOnDemandMcpServer >> port: anInteger [
	port := anInteger
]

{ #category : #accessing }
GtLOnDemandMcpServer >> server [
	^ server
]

{ #category : #starting }
GtLOnDemandMcpServer >> start [
	| startupSignal |
	self isRunning ifTrue: [ ^ self ].
	server := GtLMcpServer new
			port: self port;
			bindingAddress: self bindingAddress;
			addTools: GtLTools gt;
			start.
	GtLMcpServer current ifNil: [ GtLMcpServer current: server ].
	startupSignal := GtLOnDemandMcpServerStartupSignal new server: self.
	startupSignal emit.
	Stdio stdout 
		<< (String streamContents: [ :stream |
			startupSignal printOneLineContentsOn: stream ]);
		lf;
		flush.
	^ self
]

{ #category : #lifecycle }
GtLOnDemandMcpServer >> stop [
	server ifNotNil: [ server stop ].
	^ self
]
