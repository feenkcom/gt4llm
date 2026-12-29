"
I am a stream of a client that is gone, for the examples of {{gtClass:GtLMcpServerEventStreamConnection}}: every write signals {{gtClass:ConnectionClosed}}, as a socket stream does.
"
Class {
	#name : #GtLMcpServerExampleFailingStream,
	#superclass : #Object,
	#instVars : [
		'writeAttempts',
		'disconnected',
		'errorClass'
	],
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #accessing }
GtLMcpServerExampleFailingStream >> beDisconnected [
	"Answer false to #isConnected, as a socket stream whose client closed the connection"

	disconnected := true
]

{ #category : #accessing }
GtLMcpServerExampleFailingStream >> failWith: anErrorClass [
	"Signal anErrorClass on writes instead of ConnectionClosed"

	errorClass := anErrorClass
]

{ #category : #writing }
GtLMcpServerExampleFailingStream >> flush [
	
]

{ #category : #testing }
GtLMcpServerExampleFailingStream >> isConnected [
	^ disconnected ~= true
]

{ #category : #testing }
GtLMcpServerExampleFailingStream >> isDataAvailable [
	^ false
]

{ #category : #writing }
GtLMcpServerExampleFailingStream >> nextPutAll: aCollection [
	writeAttempts := self writeAttempts + 1.
	(errorClass ifNil: [ ConnectionClosed ]) signal: 'The client is gone'
]

{ #category : #accessing }
GtLMcpServerExampleFailingStream >> writeAttempts [
	^ writeAttempts ifNil: [ 0 ]
]
