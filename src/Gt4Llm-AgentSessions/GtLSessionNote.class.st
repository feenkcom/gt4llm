"
I am something Codex's own interface shows that is neither a message nor a tool call.

My {{gtMethod:GtLSessionNote>>#kind}}: #plan (a plan item, its text), #webSearch (data: the query and the action), #reviewEntered (entering review mode, text: the hint) or #reviewExited (leaving it, text: the review as Codex shows it, data: the review's output). A plain view of the conversation ({{gtMethod:GtLSessionEntries>>#conversationEntries}}) lists me; a consumer that replays the session shows me as the agent's interface would.
"
Class {
	#name : #GtLSessionNote,
	#superclass : #GtLSessionEntry,
	#instVars : [
		'kind',
		'text',
		'itemId',
		'data'
	],
	#category : #'Gt4Llm-AgentSessions-Entries'
}

{ #category : #visiting }
GtLSessionNote >> accept: aVisitor [
	^ self dispatchTo: aVisitor selector: #visitNote:
]

{ #category : #accessing }
GtLSessionNote >> data [
	^ data
]

{ #category : #accessing }
GtLSessionNote >> data: anObject [
	data := anObject
]

{ #category : #views }
GtLSessionNote >> gtTextFor: aView [
	<gtView>
	(text isEmptyOrNil and: [ data isNil ]) ifTrue: [ ^ aView empty ].
	^ aView textEditor
		title: 'Text';
		priority: 1;
		question: 'What does this note say (a plan, a review), or what does it hold (the query of a web search)?';
		text: [ text isEmptyOrNil ifTrue: [ self viewTextOf: data ] ifFalse: [ text ] ]
]

{ #category : #accessing }
GtLSessionNote >> itemId [
	^ itemId
]

{ #category : #accessing }
GtLSessionNote >> itemId: anObject [
	itemId := anObject
]

{ #category : #accessing }
GtLSessionNote >> kind [
	^ kind
]

{ #category : #accessing }
GtLSessionNote >> kind: anObject [
	kind := anObject
]

{ #category : #accessing }
GtLSessionNote >> summary [
	^ kind , ': ' , (text ifNil: [ data printString ])
]

{ #category : #accessing }
GtLSessionNote >> text [
	^ text
]

{ #category : #accessing }
GtLSessionNote >> text: anObject [
	text := anObject
]
