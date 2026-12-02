"
I am the superclass of the plugins of a GtLMcpServer: optional features that are added to a server when needed, with GtLMcpServer>>#addPlugin:. A server has no plugins unless they are added.
Every hook does nothing by default, so a plugin overrides only what it needs:
- #attachTo: and #detachFrom:, when I am added to or removed from a server, e.g. to subscribe to its announcements;
- #serverStopped:, sent by every GtLMcpServer>>#stop;
- #addCapabilitiesTo:, to add to the capabilities that the server answers to initialize;
- #responseForRequest:server:, to answer an HTTP request before the server handles it;
- #toolCallContent:ofToolMessage:, to change the content of a tools/call result.
The server calls its plugins in the order they were added; the first plugin that answers a request handles it, and the plugins after it do not see it.
A plugin is part of the requests it takes part in, so a hook that fails fails its request: the client gets an error response and the error is recorded in the server's errors. A failure in #responseForRequest:server: answers an internal server error (HTTP 500); a failure in #addCapabilitiesTo: or #toolCallContent:ofToolMessage: is answered as any error of a request handler. In debug mode the error is passed on. Failures in #attachTo:, #detachFrom: and #serverStopped: are signalled to the sender of #addPlugin:, #removePlugin: and #stop.
#responseForRequest:server:, #addCapabilitiesTo: and #toolCallContent:ofToolMessage: run in the processes that serve requests, so they must stay cheap.
"
Class {
	#name : #GtLMcpServerPlugin,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #hooks }
GtLMcpServerPlugin >> addCapabilitiesTo: aCapabilitiesDictionary [
	"Add my capabilities to aCapabilitiesDictionary, the capabilities that the server answers to initialize"

	
]

{ #category : #hooks }
GtLMcpServerPlugin >> attachTo: anMcpServer [
	"I was added to anMcpServer"

	
]

{ #category : #hooks }
GtLMcpServerPlugin >> detachFrom: anMcpServer [
	"I was removed from anMcpServer"

	
]

{ #category : #hooks }
GtLMcpServerPlugin >> responseForRequest: aZnRequest server: anMcpServer [
	"Answer the response of anMcpServer to aZnRequest when I handle it, or nil. The server asks its plugins before it handles a request itself"

	^ nil
]

{ #category : #hooks }
GtLMcpServerPlugin >> serverStopped: anMcpServer [
	"anMcpServer, to which I am added, was sent #stop; also when it was not running"

	
]

{ #category : #hooks }
GtLMcpServerPlugin >> toolCallContent: aContentCollection ofToolMessage: aToolMessage [
	"Answer the content of the tools/call result of aToolMessage. aContentCollection is the content built by the server and changed by the plugins before me; answer a new collection instead of changing it"

	^ aContentCollection
]
