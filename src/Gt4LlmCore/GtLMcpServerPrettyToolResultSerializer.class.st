"
I serialize the result of an MCP tool call as MCP content with indented JSON (GtLPrimitiveStandaloneJsonBlock>>#serializedJsonString), as GtLMcpServer did before GtLMcpServerCompactToolResultSerializer became its default. Set me with GtLMcpServer>>#toolResultSerializer:.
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
