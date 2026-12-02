"
I am the superclass of visitors of primitive data blocks (GtLPrimitiveDataBlock), with the visit methods of TGtLPrimitiveDataBlockVisitor: each block class has its visit method, which defaults to the one of its superclass, so a subclass overrides only the blocks it treats differently. A block that reaches #visitGtLPrimitiveDataBlock: signals an error that names it, unless a subclass overrides that method too.
My subclasses serialize the primitive data of LLM messages and tool results: GtLMcpServerCompactToolResultSerializer for MCP, and the message visitors of the providers (GtLOpenAiResponsesMessageVisitor, GtLOllamaCompletionsMessageVisitor, GtLOllamaGenerateUserMessageVisitor).
"
Class {
	#name : #GtLPrimitiveDataBlockVisitor,
	#superclass : #Object,
	#traits : 'TGtLPrimitiveDataBlockVisitor',
	#classTraits : 'TGtLPrimitiveDataBlockVisitor classTrait',
	#category : #'Gt4LlmCore-Data Views'
}

{ #category : #visiting }
GtLPrimitiveDataBlockVisitor >> visitGtLPrimitiveDataBlock: aDataBlock [
	"A block that no visit method of mine handles: I cannot serialize it"

	^ self error: self class name asString , ' cannot serialize a ' , aDataBlock class name
]
