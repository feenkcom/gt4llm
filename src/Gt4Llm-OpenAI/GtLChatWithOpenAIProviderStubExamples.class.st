Class {
	#name : #GtLChatWithOpenAIProviderStubExamples,
	#superclass : #Object,
	#category : #'Gt4Llm-OpenAI-Examples'
}

{ #category : #'as yet unclassified' }
GtLChatWithOpenAIProviderStubExamples >> addNewObject [
	<gtExample>
	| chat |
	chat := self chatWithOpenAIProviderStub.
	chat addNewObject: Object reasonString: 'Object'.
	self assert: chat objectStorage size equals: 1.
	^ chat
]

{ #category : #'as yet unclassified' }
GtLChatWithOpenAIProviderStubExamples >> chatWithInstructions [
	<gtExample>
	| chat message instructions |
	chat := self chatWithOpenAIProviderStub.
	chat pageExplanation: 'Examples by example'.
	message := chat createUserMessage.
	message chat: chat.
	instructions := message completeInstructionString.
	self assert: (instructions includesSubstring: '# Explanations').
	self assert: (instructions includesSubstring: '## Examples by example').
	^ message
]

{ #category : #'as yet unclassified' }
GtLChatWithOpenAIProviderStubExamples >> chatWithOpenAIProviderStub [
	<gtExample>
	| chat |
	chat := GtLChat new.
	chat provider: GtLOpenAIProviderStub new.
	^ chat
]

{ #category : #'as yet unclassified' }
GtLChatWithOpenAIProviderStubExamples >> chatWithResponseFormat [
	<gtExample>
	| chat message |
	chat := self chatWithOpenAIProviderStub.
	chat markdownResponse.
	message := chat createUserMessage.
	message chat: chat.
	self assert: message formatDescriptions size = 1.
	^ message
]

{ #category : #'as yet unclassified' }
GtLChatWithOpenAIProviderStubExamples >> chatWithTools [
	<gtExample>
	| chat message tool |
	chat := self chatWithOpenAIProviderStub.
	tool := GtLMagritteToolForClassLookup new.
	chat tools: {tool}.
	message := chat createUserMessage.
	message chat: chat.
	self assert: message tools size = 1.
	self assert: message tools anyOne = tool.
	^ message
]

{ #category : #'as yet unclassified' }
GtLChatWithOpenAIProviderStubExamples >> messageWithInstructions [
	<gtExample>
	| chat message instructions |
	chat := self chatWithOpenAIProviderStub.
	message := chat createUserMessage.
	instructions := message completeInstructionString.
	self assert: instructions isEmpty.
	message pageExplanation: 'Examples by example'.
	instructions := message completeInstructionString.
	self assert: (instructions includesSubstring: '# Explanations').
	self assert: (instructions includesSubstring: '## Examples by example').
	self assert: instructions notEmpty.
	^ message
]

{ #category : #'examples - summaries' }
GtLChatWithOpenAIProviderStubExamples >> turnOfReplyHasPromptAsWritten [
	"A turn shows the prompt of an OpenAI user message as the user wrote it, not as the JSON sent to the model"

	<gtExample>
	| chat message reply turn |
	chat := self chatWithOpenAIProviderStub.
	message := chat createUserMessage.
	message
		addInputMagritteObject: (GtLMarkdown new
				content: String cr , '  Add method one' , String cr , 'and its example')
		named: 'Markdown'.
	chat addMessage: message.
	reply := GtLReplyMessage new
			userMessage: message;
			yourself.
	chat addMessage: reply.
	turn := reply asSummarizedTurn.
	self assert: turn label equals: 'Add method one'.
	self
		assert: turn promptText
		equals: String cr , '  Add method one' , String cr , 'and its example'.
	^ turn
]

{ #category : #'as yet unclassified' }
GtLChatWithOpenAIProviderStubExamples >> userMessage [
	<gtExample>
	| chat message |
	chat := self chatWithOpenAIProviderStub.
	message := chat createUserMessage.
	self assert: message isUserRole.
	self assert: message formatDescriptions size = 0.
	self assert: message tools size = 0.
	self assert: message instructions isEmpty.
	self assert: message inputModels size = 0.
	^ message
]
