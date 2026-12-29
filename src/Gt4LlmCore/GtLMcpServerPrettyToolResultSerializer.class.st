"
I serialize the result of an MCP tool call as MCP content with indented JSON ({{gtMethod:GtLPrimitiveStandaloneJsonBlock>>#serializedJsonString}}), as {{gtClass:GtLMcpServer}} did before {{gtClass:GtLMcpServerCompactToolResultSerializer}} became its default. Set me with {{gtMethod:GtLMcpServer>>#toolResultSerializer:}}.
"
Class {
	#name : #GtLMcpServerPrettyToolResultSerializer,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #serialization }
GtLMcpServerPrettyToolResultSerializer >> contentOf: aToolResult [
	"The MCP content of aToolResult, a GtLWrappedModel"

	^ aToolResult serializeForMCPResponseOutput
]
