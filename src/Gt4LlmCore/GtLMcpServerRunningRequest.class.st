"
I am a request that a {{gtClass:GtLMcpServer}} dispatches in a future of its worker group ({{gtMethod:GtLMcpServer>>#runningRequestsSnapshot}}, the Running requests view), from the moment it is scheduled until its response is built. My {{gtMethod:GtLMcpServerRunningRequest>>#state}} says whether I wait for a worker, run, or lost my process.
{{gtMethod:GtLMcpServerRunningRequest>>#cancelSoft}} cancels me while I wait for a worker. {{gtMethod:GtLMcpServerRunningRequest>>#cancelHard}} also interrupts me while I run, by signalling {{gtClass:AsyncFutureCancelled}} in my process; a tool that catches errors at each step may go on with its next step. The client gets a cancellation: for a tool call, a result with isError true.
"
Class {
	#name : #GtLMcpServerRunningRequest,
	#superclass : #Object,
	#instVars : [
		'jsonRpc',
		'request',
		'promise',
		'startedAt',
		'process'
	],
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #actions }
GtLMcpServerRunningRequest >> cancelHard [
	"Cancel me, also while I run: AsyncFutureCancelled is signalled in the process that runs me, which interrupts the operation it performs; for a tool call, the tool fails and the client gets a result with isError true. A tool that catches errors at each step may go on with its next step. When my process was terminated meanwhile, e.g. by abandoning a debugger, I am only rejected, so that the client gets its answer: resuming a terminated process fails"

	(process notNil and: [ process isTerminated ])
		ifTrue: [ ^ promise rejectWithCancellation ].
	promise cancelHard
]

{ #category : #actions }
GtLMcpServerRunningRequest >> cancelSoft [
	"Cancel me while I wait for a worker: the client gets an error response. Once a worker runs me, I go on"

	promise cancelSoft
]

{ #category : #accessing }
GtLMcpServerRunningRequest >> description [
	"The JSON-RPC method, with the name of the tool for a tools/call"

	| aMethod aToolName |
	aMethod := jsonRpc method asString.
	aMethod = 'tools/call' ifFalse: [ ^ aMethod ].
	aToolName := jsonRpc params isDictionary
			ifTrue: [ jsonRpc params at: 'name' ifAbsent: [ nil ] ]
			ifFalse: [ nil ].
	^ aToolName ifNil: [ aMethod ] ifNotNil: [ aMethod , ' ' , aToolName asString ]
]

{ #category : #views }
GtLMcpServerRunningRequest >> gtJsonRpcFor: aView [
	<gtView>
	jsonRpc ifNil: [ ^ aView empty ].
	^ aView forward
		title: 'JSON-RPC';
		priority: 3;
		object: [ jsonRpc ];
		view: #gtRawFor:
]

{ #category : #views }
GtLMcpServerRunningRequest >> gtRequestFor: aView [
	<gtView>
	request ifNil: [ ^ aView empty ].
	^ aView forward
		title: 'Request';
		priority: 2;
		object: [ request ];
		view: #gtJsonFor:
]

{ #category : #initialization }
GtLMcpServerRunningRequest >> initialize [
	super initialize.
	startedAt := DateAndTime now
]

{ #category : #testing }
GtLMcpServerRunningRequest >> isCancelled [
	^ promise isCancelled
]

{ #category : #accessing }
GtLMcpServerRunningRequest >> jsonRpc [
	^ jsonRpc
]

{ #category : #accessing }
GtLMcpServerRunningRequest >> jsonRpc: anObject [
	jsonRpc := anObject
]

{ #category : #printing }
GtLMcpServerRunningRequest >> printOn: aStream [
	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		nextPutAll: self description;
		nextPutAll: ')'
]

{ #category : #accessing }
GtLMcpServerRunningRequest >> process [
	"The process that runs me, once a worker started me"

	^ process
]

{ #category : #accessing }
GtLMcpServerRunningRequest >> process: aProcess [
	process := aProcess
]

{ #category : #accessing }
GtLMcpServerRunningRequest >> promise [
	^ promise
]

{ #category : #accessing }
GtLMcpServerRunningRequest >> promise: anObject [
	promise := anObject
]

{ #category : #accessing }
GtLMcpServerRunningRequest >> request [
	^ request
]

{ #category : #accessing }
GtLMcpServerRunningRequest >> request: anObject [
	request := anObject
]

{ #category : #accessing }
GtLMcpServerRunningRequest >> runningDuration [
	^ DateAndTime now - startedAt
]

{ #category : #accessing }
GtLMcpServerRunningRequest >> startedAt [
	^ startedAt
]

{ #category : #accessing }
GtLMcpServerRunningRequest >> state [
	^ process
		ifNil: [ 'waiting for a worker' ]
		ifNotNil: [ :aProcess | aProcess isTerminated ifTrue: [ 'terminated' ] ifFalse: [ 'running' ] ]
]
