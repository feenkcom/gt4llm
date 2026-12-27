"
I am a thought of the agent: a thinking block of Claude Code, the reasoning of Codex.

{{gtMethod:GtLSessionThought>>#messageId}} is the Claude Code message I belong to.
"
Class {
	#name : #GtLSessionThought,
	#superclass : #GtLSessionEntry,
	#instVars : [
		'text',
		'messageId'
	],
	#category : #'Gt4Llm-AgentSessions-Entries'
}

{ #category : #visiting }
GtLSessionThought >> accept: aVisitor [
	^ self dispatchTo: aVisitor selector: #visitThought:
]

{ #category : #views }
GtLSessionThought >> gtTextFor: aView [
	<gtView>
	text isEmptyOrNil ifTrue: [ ^ aView empty ].
	^ aView textEditor
		title: 'Text';
		priority: 1;
		question: 'What did the agent think here, as its file recorded it?';
		text: [ text ]
]

{ #category : #testing }
GtLSessionThought >> holdsConversation [
	^ true
]

{ #category : #accessing }
GtLSessionThought >> messageId [
	^ messageId
]

{ #category : #accessing }
GtLSessionThought >> messageId: anObject [
	messageId := anObject
]

{ #category : #accessing }
GtLSessionThought >> summary [
	^ text ifNil: [ '' ]
]

{ #category : #accessing }
GtLSessionThought >> text [
	^ text
]

{ #category : #accessing }
GtLSessionThought >> text: anObject [
	text := anObject
]
