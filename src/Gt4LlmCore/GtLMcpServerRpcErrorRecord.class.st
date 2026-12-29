"
I am a {{gtClass:GtLMcpServerErrorRecord}} capturing an error that occurred in {{gtMethod:GtLMcpServer>>#handleRequest:}} before a {{gtClass:GtLMcpJsonRpc}} could be built - typically because the request body was not valid JSON-RPC. Since no {{gtClass:GtLMcpJsonRpc}} exists yet, I only carry the raw request/response and the frozen exception.
I also record a plugin of the server ({{gtClass:GtLMcpServerPlugin}}) that failed while asked about a request ({{gtMethod:GtLMcpServerPlugin>>#responseForRequest:server:}}), and an error while serving an event stream, after its response was written: then I have no response.
"
Class {
	#name : #GtLMcpServerRpcErrorRecord,
	#superclass : #GtLMcpServerErrorRecord,
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #'instance creation' }
GtLMcpServerRpcErrorRecord class >> forException: anException request: aRequest response: aResponse [
	^ self new
		exception: (GtSystemUtility freeze: anException);
		request: aRequest;
		response: aResponse;
		yourself
]
