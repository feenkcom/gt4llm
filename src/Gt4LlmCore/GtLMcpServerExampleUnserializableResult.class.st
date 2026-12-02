"
I am a tool result for the examples of GtLMcpServer that cannot be serialized: #serializeForMCPResponseOutput signals an error, and so does #serializeForMCPResponseOutputUsing:, used by the compact tool result serializer.
"
Class {
	#name : #GtLMcpServerExampleUnserializableResult,
	#superclass : #GtLWrappedObjectModel,
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #serialization }
GtLMcpServerExampleUnserializableResult >> serializeForMCPResponseOutput [
	^ self error: 'An example result that cannot be serialized'
]

{ #category : #serialization }
GtLMcpServerExampleUnserializableResult >> serializeForMCPResponseOutputUsing: aDataBlockVisitor [
	^ self serializeForMCPResponseOutput
]
