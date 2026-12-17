Class {
	#name : #GtLSmaCCParserActivity,
	#superclass : #GtLFunctionToolCallGroup,
	#instVars : [
		'parserClass'
	],
	#category : #'Gt4Llm-SmaCC-Summaries'
}

{ #category : #printing }
GtLSmaCCParserActivity >> gtDisplayOn: aStream [
	aStream nextPutAll: parserClass
]

{ #category : #views }
GtLSmaCCParserActivity >> gtItemsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Activity';
		question: 'What happened to this parser during the conversation?';
		priority: 1;
		items: [ self items ];
		column: 'Operation'
			text: [ :each | (GtLSmaCCToolCallsSummarizer operationFor: each name) third ];
		column: 'Outcome' text: [ :each | self outcomeFor: each ];
		send: [ :each | each ]
]

{ #category : #private }
GtLSmaCCParserActivity >> outcomeFor: aToolCall [
	| result |
	result := aToolCall result.
	result ifNil: [ ^ 'Result unavailable' ].
	(result respondsTo: #isGtLlmErrorResult) ifFalse: [ ^ 'Recorded' ].
	^ result isGtLlmErrorResult ifTrue: [ 'Failed' ] ifFalse: [ 'Succeeded' ]
]

{ #category : #accessing }
GtLSmaCCParserActivity >> parserClass [
	^ parserClass
]

{ #category : #accessing }
GtLSmaCCParserActivity >> parserClass: aString [
	parserClass := aString
]
