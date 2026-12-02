"
I show the visit methods of TGtLPrimitiveDataBlockVisitor: each block class reaches the visit method of its superclass unless a visitor overrides it, up to #visitGtLPrimitiveDataBlock:, which signals an error naming the block in GtLPrimitiveDataBlockVisitor. I also show the provider message visitors on blocks they reach through these defaults.
"
Class {
	#name : #GtLPrimitiveDataBlockVisitorExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples-Data Views'
}

{ #category : #utils }
GtLPrimitiveDataBlockVisitorExamples >> compactSerializer [
	^ GtLMcpServerCompactToolResultSerializer new
]

{ #category : #examples }
GtLPrimitiveDataBlockVisitorExamples >> jsonArrayBlock [
	"A JSON array block"

	<gtExample>
	^ GtLPrimitiveJsonArrayDataBlock new
		jsonData: #(1 2);
		yourself
]

{ #category : #examples }
GtLPrimitiveDataBlockVisitorExamples >> jsonArrayBlockReachesStandaloneJson [
	"A JSON array block reaches the visit method for standalone JSON blocks too"

	<gtExample>
	| content |
	content := self compactSerializer visitNode: self jsonArrayBlock.
	self assert: (content first at: 'text') equals: '[1,2]'.
	^ content
]

{ #category : #examples }
GtLPrimitiveDataBlockVisitorExamples >> jsonDictionaryBlock [
	"A JSON dictionary block, one that the provider visitors did not handle before"

	<gtExample>
	^ GtLPrimitiveJsonDictionaryDataBlock new
		jsonData: (Dictionary new
				at: 'content' put: 'hello';
				yourself);
		yourself
]

{ #category : #examples }
GtLPrimitiveDataBlockVisitorExamples >> jsonDictionaryBlockReachesStandaloneJson [
	"A JSON dictionary block, which the compact serializer does not handle itself, reaches its visit method for standalone JSON blocks through the visit methods of its superclasses"

	<gtExample>
	| content |
	content := self compactSerializer visitNode: self jsonDictionaryBlock.
	self assert: (content first at: 'text') equals: '{"content":"hello"}'.
	^ content
]

{ #category : #examples }
GtLPrimitiveDataBlockVisitorExamples >> ollamaVisitorsSerializeJsonDictionaryBlock [
	"The Ollama message visitors handle JSON blocks; a JSON dictionary block reaches the same methods"

	<gtExample>
	self
		assert: (GtLOllamaCompletionsMessageVisitor new visitNode: self jsonDictionaryBlock)
		equals: 'hello'.
	self
		assert: ((GtLOllamaGenerateUserMessageVisitor new visitNode: self jsonDictionaryBlock)
				at: 'prompt')
		equals: 'hello'.
	^ self jsonDictionaryBlock
]

{ #category : #examples }
GtLPrimitiveDataBlockVisitorExamples >> openAiVisitorSerializesJsonBlocks [
	"The OpenAI message visitor serializes every standalone JSON block as input text: a JSON dictionary block and a JSON array block, which it did not handle before, as a JSON data block"

	<gtExample>
	| dictionaryContent arrayContent |
	dictionaryContent := GtLOpenAiResponsesMessageVisitor new
			visitNode: self jsonDictionaryBlock.
	self assert: (dictionaryContent first at: 'type') equals: 'input_text'.
	self
		assert: (STONJSON fromString: (dictionaryContent first at: 'text'))
		equals: self jsonDictionaryBlock jsonData.
	arrayContent := GtLOpenAiResponsesMessageVisitor new
			visitNode: self jsonArrayBlock.
	self
		assert: (STONJSON fromString: (arrayContent first at: 'text'))
		equals: #(1 2).
	^ dictionaryContent
]

{ #category : #examples }
GtLPrimitiveDataBlockVisitorExamples >> unsupportedBlockSignalsAnErrorNamingIt [
	"A block that a visitor does not handle reaches #visitGtLPrimitiveDataBlock:, which signals an error naming the visitor and the block"

	<gtExample>
	| message |
	message := [ GtLOllamaCompletionsMessageVisitor new
			visitNode: GtLPrimitiveImageDataBlock new.
		nil ] on: Error do: [ :anError | anError return: anError messageText ].
	self
		assert: message
		equals: 'GtLOllamaCompletionsMessageVisitor cannot serialize a GtLPrimitiveImageDataBlock'.
	^ message
]
