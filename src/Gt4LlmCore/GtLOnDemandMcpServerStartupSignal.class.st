"
A Beacon signal emitted when the on-demand MCP server starts.
"
Class {
	#name : #GtLOnDemandMcpServerStartupSignal,
	#superclass : #BeaconSignal,
	#instVars : [
		'server'
	],
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #printing }
GtLOnDemandMcpServerStartupSignal >> printOneLineContentsOn: aStream [
	| address |
	aStream << 'Started on-demand MCP server'.
	server ifNil: [ ^ self ].
	address := server bindingAddress ifNil: [ SocketAddress zero ].
	aStream
		<< ' on ';
		<< (NetNameResolver stringFromAddress: address);
		nextPut: $:;
		print: server port
]

{ #category : #accessing }
GtLOnDemandMcpServerStartupSignal >> server [
	^ server
]

{ #category : #accessing }
GtLOnDemandMcpServerStartupSignal >> server: aServer [
	server := aServer
]
