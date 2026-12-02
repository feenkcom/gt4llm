"
I record an error signalled while a tool of an MCP server performed a tools/call request or while its result was serialized.
The server answered the error to the client as a tool result with isError true, not as a failed request: I have no HTTP request and no response.
The tool message is the one of the server's history; its output is the error result, or the tool's own result when only its serialization failed.
"
Class {
	#name : #GtLMcpServerToolCallErrorRecord,
	#superclass : #GtLMcpServerRequestHandlerErrorRecord,
	#instVars : [
		'toolMessage'
	],
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #'instance creation' }
GtLMcpServerToolCallErrorRecord class >> forFrozenException: aFrozenException jsonRpc: aJsonRpc toolMessage: aToolMessage [
	"aFrozenException is already frozen (GtSystemUtility freeze:), for example the exception of a GtLExceptionDomainObject: it is not copied again"

	^ self new
		exception: aFrozenException;
		jsonRpc: aJsonRpc;
		toolMessage: aToolMessage;
		yourself
]

{ #category : #accessing }
GtLMcpServerToolCallErrorRecord >> errorReason [
	"The description of the exception: its message text, or its class name when it has none, as for ZeroDivide"

	^ self exception
		ifNotNil: [ :anException | anException description ]
		ifNil: [ '' ]
]

{ #category : #view }
GtLMcpServerToolCallErrorRecord >> gtToolArgumentsFor: aView [
	<gtView>
	self toolMessage ifNil: [ ^ aView empty ].
	^ aView forward
		title: 'Tool arguments';
		priority: 5;
		object: [ self toolMessage ];
		view: #gtArgumentsFor:;
		actionButtonIcon: BrGlamorousVectorIcons inspect
			tooltip: 'Inspect tool message'
			action: [ :anElement | anElement phlow spawnObject: self toolMessage ]
]

{ #category : #view }
GtLMcpServerToolCallErrorRecord >> gtToolOutputFor: aView [
	<gtView>
	(self toolMessage isNil or: [ self toolMessage output isNil ])
		ifTrue: [ ^ aView empty ].
	^ aView forward
		title: 'Tool output';
		priority: 6;
		object: [ self toolMessage output ];
		view: #gtLiveFor:;
		actionButtonIcon: BrGlamorousVectorIcons inspect
			tooltip: 'Inspect tool output'
			action: [ :anElement | anElement phlow spawnObject: self toolMessage output ]
]

{ #category : #accessing }
GtLMcpServerToolCallErrorRecord >> rpcMethodDescription [
	^ String
		streamContents: [ :aStream | 
			aStream nextPutAll: (super rpcMethodDescription ifNil: [ 'tools/call' ]).
			self toolName
				ifNotNil: [ :aName | 
					aStream
						space;
						nextPutAll: aName ] ]
]

{ #category : #accessing }
GtLMcpServerToolCallErrorRecord >> toolMessage [
	^ toolMessage
]

{ #category : #accessing }
GtLMcpServerToolCallErrorRecord >> toolMessage: aToolMessage [
	toolMessage := aToolMessage
]

{ #category : #accessing }
GtLMcpServerToolCallErrorRecord >> toolName [
	^ self toolMessage ifNotNil: [ :aToolMessage | aToolMessage toolCall name ]
]
