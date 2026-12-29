"
I am the response that opens an event stream (text/event-stream) of a {{gtClass:GtLMcpServer}}, like {{gtClass:ZnWebSocketResponse}} for web sockets. I have no entity, so Zinc writes my headers without a Content-Length. Then, in the same worker process, Zinc passes the stream of the connection to {{gtMethod:GtLMcpServerEventStreamResponse>>#useConnection:}}, which evaluates my continuation with it for as long as the event stream is open; the connection is closed afterwards ({{gtMethod:GtLMcpServerEventStreamResponse>>#wantsConnectionClose}}).
"
Class {
	#name : #GtLMcpServerEventStreamResponse,
	#superclass : #ZnResponse,
	#instVars : [
		'continuation'
	],
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #accessing }
GtLMcpServerEventStreamResponse >> continuation [
	^ continuation
]

{ #category : #accessing }
GtLMcpServerEventStreamResponse >> continuation: aBlock [
	"aBlock is evaluated with the stream of the connection, in its Zinc worker process, after my headers are written"

	continuation := aBlock
]

{ #category : #accessing }
GtLMcpServerEventStreamResponse >> useConnection: aStream [
	continuation value: aStream
]

{ #category : #testing }
GtLMcpServerEventStreamResponse >> wantsConnectionClose [
	"The connection is closed when the event stream ends"

	^ true
]
