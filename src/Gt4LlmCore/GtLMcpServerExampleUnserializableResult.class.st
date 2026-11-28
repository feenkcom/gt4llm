"
I am a tool result for GtLMcpServerExamples that cannot be serialized: my serializeForMCPResponseOutput signals an error.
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
