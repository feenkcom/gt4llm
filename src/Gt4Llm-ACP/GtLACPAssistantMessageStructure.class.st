Class {
	#name : #GtLACPAssistantMessageStructure,
	#superclass : #GtLACPObject,
	#instVars : [
		'activityItems',
		'replyMessages',
		'delegatedMessages',
		'standaloneQuestions',
		'finalReplyTools',
		'error'
	],
	#category : #'Gt4Llm-ACP-UI'
}

{ #category : #'instance creation' }
GtLACPAssistantMessageStructure class >> forViewModel: aViewModel [
	^ self new initializeFrom: aViewModel
]

{ #category : #comparing }
GtLACPAssistantMessageStructure >> = anotherStructure [
	self == anotherStructure ifTrue: [ ^ true ].
	self class == anotherStructure class ifFalse: [ ^ false ].
	^ activityItems = anotherStructure activityItems
		and: [ replyMessages = anotherStructure replyMessages
				and: [ delegatedMessages = anotherStructure delegatedMessages
						and: [ standaloneQuestions = anotherStructure standaloneQuestions
								and: [ finalReplyTools = anotherStructure finalReplyTools
										and: [ error = anotherStructure error ] ] ] ] ]
]

{ #category : #accessing }
GtLACPAssistantMessageStructure >> activityItems [
	^ activityItems
]

{ #category : #accessing }
GtLACPAssistantMessageStructure >> delegatedMessages [
	^ delegatedMessages
]

{ #category : #accessing }
GtLACPAssistantMessageStructure >> error [
	^ error
]

{ #category : #accessing }
GtLACPAssistantMessageStructure >> finalReplyTools [
	^ finalReplyTools
]

{ #category : #comparing }
GtLACPAssistantMessageStructure >> hash [
	| structureHash |
	structureHash := activityItems hash bitXor: replyMessages hash.
	structureHash := structureHash bitXor: delegatedMessages hash.
	structureHash := structureHash bitXor: standaloneQuestions hash.
	structureHash := structureHash bitXor: finalReplyTools hash.
	^ structureHash bitXor: error hash
]

{ #category : #initialization }
GtLACPAssistantMessageStructure >> initializeFrom: aViewModel [
	| turn message questions |
	turn := aViewModel turn.
	message := aViewModel message.
	activityItems := message localActivityItems asArray.
	replyMessages := aViewModel replyMessages asArray.
	delegatedMessages := message delegatedMessages asArray.
	questions := turn elicitationRequests
			select: [ :request | request toolCall isNil ].
	standaloneQuestions := self requestStatesFor: questions.
	finalReplyTools := replyMessages
			ifEmpty: [ #() ]
			ifNotEmpty: [ self toolStructureFor: aViewModel toolCalls ].
	error := turn error
]

{ #category : #accessing }
GtLACPAssistantMessageStructure >> replyMessages [
	^ replyMessages
]

{ #category : #private }
GtLACPAssistantMessageStructure >> requestStatesFor: requests [
	^ (requests
		collect: [ :request | 
			{request.
				request state} ]) asArray
]

{ #category : #accessing }
GtLACPAssistantMessageStructure >> standaloneQuestions [
	^ standaloneQuestions
]

{ #category : #private }
GtLACPAssistantMessageStructure >> toolStructureFor: tools [
	^ (tools
		collect: [ :tool | 
			{tool summary.
				self requestStatesFor: tool permissionRequests.
				self requestStatesFor: tool elicitationRequests} ]) asArray
]
