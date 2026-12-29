"
I am a tool result for the examples of {{gtClass:GtLMcpServer}} that cannot be serialized: {{gtMethod:GtLMcpServerExampleUnserializableResult>>#serializeForMCPResponseOutput}} signals an error, and so does {{gtMethod:GtLMcpServerExampleUnserializableResult>>#serializeForMCPResponseOutputUsing:}}, used by the compact tool result serializer.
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
