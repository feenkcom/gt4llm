Extension { #name : #GtPhlowAbstractTool }

{ #category : #'*Gt4LlmCore' }
GtPhlowAbstractTool >> conversationTool [
	^ self conversationToolMatching: [ :aTool | true ]
]

{ #category : #'*Gt4LlmCore' }
GtPhlowAbstractTool >> conversationToolMatching: aBlock [
	self isCompositeTool ifFalse: [ ^ nil ].
	self tools
		do: [ :aTool | (aTool conversationToolMatching: aBlock) ifNotNil: [ :aMatch | ^ aMatch ] ].
	^ nil
]
