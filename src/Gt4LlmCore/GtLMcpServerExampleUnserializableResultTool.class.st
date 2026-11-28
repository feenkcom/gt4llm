"
I am a function tool for GtLMcpServerExamples: my block's value is my domain object, not wrapped in a GtLObjectValueResult, so a block can answer an error domain object; my results, also my error results, cannot be serialized (GtLMcpServerExampleUnserializableResult).
"
Class {
	#name : #GtLMcpServerExampleUnserializableResultTool,
	#superclass : #GtLFunctionTool,
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #private }
GtLMcpServerExampleUnserializableResultTool >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	"Answer the value of my block as my domain object, without wrapping it: a block can answer an error domain object"

	^ block value: aToolCall
]

{ #category : #private }
GtLMcpServerExampleUnserializableResultTool >> resultObjectFromDomainObject: aDomainObject [
	^ GtLMcpServerExampleUnserializableResult new model: aDomainObject
]
