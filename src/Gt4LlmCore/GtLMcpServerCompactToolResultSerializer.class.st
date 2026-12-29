"
I serialize the result of an MCP tool call as MCP content with compact JSON, without the indentation and line breaks of {{gtClass:GtLMcpServerPrettyToolResultSerializer}}, which cost tokens and help no model. I visit the primitive data of the result: a message block answers the content of its blocks, a composite block the content of its condensed block, a standalone JSON block one text item with compact JSON, and any other block, e.g. an image or a document, its usual MCP content.
I am the default tool result serializer of {{gtClass:GtLMcpServer}} ({{gtMethod:GtLMcpServer>>#toolResultSerializer}}); another one is set with {{gtMethod:GtLMcpServer>>#toolResultSerializer:}}.
"
Class {
	#name : #GtLMcpServerCompactToolResultSerializer,
	#superclass : #GtLPrimitiveDataBlockVisitor,
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #serialization }
GtLMcpServerCompactToolResultSerializer >> contentOf: aToolResult [
	"The MCP content of aToolResult, a GtLWrappedModel"

	^ aToolResult serializeForMCPResponseOutputUsing: self
]

{ #category : #visiting }
GtLMcpServerCompactToolResultSerializer >> visitGtLPrimitiveCompositeJsonDataBlock: aDataBlock [
	^ aDataBlock condensedJsonBlock acceptVisitor: self
]

{ #category : #visiting }
GtLMcpServerCompactToolResultSerializer >> visitGtLPrimitiveDataBlock: aDataBlock [
	"An image, a document or another block that is not JSON: its usual MCP content"

	^ aDataBlock serializeForMCP
]

{ #category : #visiting }
GtLMcpServerCompactToolResultSerializer >> visitGtLPrimitiveMessageDataBlock: aDataBlock [
	^ aDataBlock dataBlocks
		flatCollect: [ :eachDataBlock | eachDataBlock acceptVisitor: self ]
		as: Array
]

{ #category : #visiting }
GtLMcpServerCompactToolResultSerializer >> visitGtLPrimitiveStandaloneJsonBlock: aDataBlock [
	^ {NeoJSONObject new
			at: 'type' put: 'text';
			at: 'text' put: (NeoJSONWriter toString: aDataBlock llmJsonData);
			yourself}
]
