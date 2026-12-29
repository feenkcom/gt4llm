"
I carry the JSON-RPC messages of one {{gtClass:GtLACPConnection}} to and from the agent: {{gtMethod:GtLACPTransport>>#send:}} delivers one message (a {{gtClass:Dictionary}}), and every message that arrives goes to my connection's {{gtMethod:GtLACPConnection>>#receive:}}. My subclasses implement {{gtMethod:GtLACPTransport>>#start}} and {{gtMethod:GtLACPTransport>>#send:}}; {{gtMethod:GtLACPTransport>>#close}} sets my state to #stopped. {{gtClass:GtLACPStdioTransport}} talks to an agent process, {{gtClass:GtLACPMemoryTransport}} stays in the image for examples.
"
Class {
	#name : #GtLACPTransport,
	#superclass : #GtLACPObject,
	#instVars : [
		'connection',
		'state'
	],
	#category : #'Gt4Llm-ACP-Core'
}

{ #category : #lifecycle }
GtLACPTransport >> close [
 state := #stopped
]

{ #category : #accessing }
GtLACPTransport >> connection [
 ^ connection
]

{ #category : #accessing }
GtLACPTransport >> connection: anObject [
 connection := anObject
]

{ #category : #accessing }
GtLACPTransport >> initialize [
 super initialize.
 state := #stopped
]

{ #category : #io }
GtLACPTransport >> send: aDictionary [
 self subclassResponsibility
]

{ #category : #lifecycle }
GtLACPTransport >> start [
 self subclassResponsibility
]

{ #category : #accessing }
GtLACPTransport >> state [
 ^ state
]

{ #category : #accessing }
GtLACPTransport >> state: anObject [
 state := anObject
]
