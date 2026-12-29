"
I show the tool result serializers of {{gtClass:GtLMcpServer}}: compact JSON by default ({{gtClass:GtLMcpServerCompactToolResultSerializer}}), indented JSON on request ({{gtClass:GtLMcpServerPrettyToolResultSerializer}}).
"
Class {
	#name : #GtLMcpServerToolResultSerializerExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #utils }
GtLMcpServerToolResultSerializerExamples >> assertIsCompactJson: aString [
	self assert: (aString includes: Character tab) not.
	self assert: (aString includes: Character lf) not.
	self assert: (aString includes: Character cr) not.
	^ STONJSON fromString: aString
]

{ #category : #examples }
GtLMcpServerToolResultSerializerExamples >> compactErrorResult [
	"An error result is compact too"

	<gtExample>
	| server result |
	server := GtLMcpServer new.
	result := self
			lookupClassResultOn: server
			className: 'GtLNoSuchClassForSerializerExamples'.
	self assert: (result at: 'isError').
	self assertIsCompactJson: ((result at: 'content') first at: 'text').
	^ server
]

{ #category : #examples }
GtLMcpServerToolResultSerializerExamples >> compactImageContent [
	"An image block is serialized as an image item, as before"

	<gtExample>
	| block content |
	block := GtLPrimitiveImageDataBlockExamples new imageDataBlockWithBytesAndType.
	content := GtLMcpServerCompactToolResultSerializer new visitNode: block.
	self assert: content equals: block serializeForMCP.
	self assert: (content first at: 'type') equals: 'image'.
	^ content
]

{ #category : #examples }
GtLMcpServerToolResultSerializerExamples >> compactMessageContent [
	"A message block answers the content of its blocks, in the same order and with the same types as before: compact text for its JSON, an image item for its image"

	<gtExample>
	| message content |
	message := GtLPrimitiveMessageDataBlockExamples new
			messageDataBlockWithJsonAndImageBlocks.
	content := GtLMcpServerCompactToolResultSerializer new visitNode: message.
	self
		assert: (content collect: [ :each | each at: 'type' ]) asArray
		equals: (message serializeForMCP collect: [ :each | each at: 'type' ]) asArray.
	content
		do: [ :each | 
			(each at: 'type') = 'text'
				ifTrue: [ self assertIsCompactJson: (each at: 'text') ] ].
	^ content
]

{ #category : #examples }
GtLMcpServerToolResultSerializerExamples >> compactToolResult [
	"By default the JSON of a tool result is compact: no tab and no line break; it has the same data as the indented JSON"

	<gtExample>
	| server result compact pretty |
	server := GtLMcpServer new.
	self
		assert: server toolResultSerializer class
		equals: GtLMcpServerCompactToolResultSerializer.
	result := self lookupClassResultOn: server className: 'Object'.
	self assert: (result at: 'isError') not.
	compact := self assertIsCompactJson: ((result at: 'content') first at: 'text').
	pretty := STONJSON
			fromString: ((GtLMcpServerPrettyToolResultSerializer new
					contentOf: server historySnapshot last output) first at: 'text').
	self assert: compact equals: pretty.
	^ server
]

{ #category : #utils }
GtLMcpServerToolResultSerializerExamples >> lookupClassResultOn: aServer className: aString [
	aServer addTool: GtLMagritteToolForClassLookup new.
	^ self serverExamples
		toolCallResultFrom: (aServer
				handleRequest: (self serverExamples
						toolCallRequestWithId: 1
						name: GtLMagritteToolForClassLookup new name
						arguments: {'className' -> aString} asDictionary))
]

{ #category : #examples }
GtLMcpServerToolResultSerializerExamples >> prettyToolResult [
	"With the pretty serializer, a tool result is serialized as before, with indented JSON"

	<gtExample>
	| server result text |
	server := GtLMcpServer new.
	server toolResultSerializer: GtLMcpServerPrettyToolResultSerializer new.
	result := self lookupClassResultOn: server className: 'Object'.
	text := (result at: 'content') first at: 'text'.
	self assert: (text includes: Character tab).
	self
		assert: text
		equals: (server historySnapshot last output serializeForMCPResponseOutput first
				at: 'text').
	^ server
]

{ #category : #utils }
GtLMcpServerToolResultSerializerExamples >> serverExamples [
	^ GtLMcpServerExamples new
]
