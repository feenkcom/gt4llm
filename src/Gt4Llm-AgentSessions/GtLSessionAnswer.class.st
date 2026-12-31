"
I am a text the agent wrote to the user: one text block of its answer.

{{gtMethod:GtLSessionAnswer>>#messageId}} is the Claude Code message I am a block of. {{gtMethod:GtLSessionAnswer>>#isRepeat}} is for Codex, which records one answer in several records: a text equal to the last answer of its turn is that answer again ({{gtClass:GtLCodexDecoder}}). The plain view of the conversation ({{gtMethod:GtLSessionEntries>>#conversationEntries}}) lists each copy; a consumer that replays the session can show it once. {{gtMethod:GtLSessionAnswer>>#isError}} marks an error that Claude Code wrote in the place of an answer (a failed API request), which a viewer shows as an error.
"
Class {
	#name : #GtLSessionAnswer,
	#superclass : #GtLSessionEntry,
	#instVars : [
		'text',
		'messageId',
		'isRepeat',
		'isError'
	],
	#category : #'Gt4Llm-AgentSessions-Entries'
}

{ #category : #visiting }
GtLSessionAnswer >> accept: aVisitor [
	^ self dispatchTo: aVisitor selector: #visitAnswer:
]

{ #category : #views }
GtLSessionAnswer >> gtTextFor: aView [
	<gtView>
	text isEmptyOrNil ifTrue: [ ^ aView empty ].
	^ aView textEditor
		title: 'Text';
		priority: 1;
		question: 'What did the agent answer here?';
		text: [ text ]
]

{ #category : #testing }
GtLSessionAnswer >> holdsConversation [
	^ true
]

{ #category : #accessing }
GtLSessionAnswer >> isError [
	"Whether I am an error the agent's interface wrote in the place of an answer (Claude Code's isApiErrorMessage), not a text of the agent."

	^ isError == true
]

{ #category : #accessing }
GtLSessionAnswer >> isError: aBoolean [
	isError := aBoolean
]

{ #category : #accessing }
GtLSessionAnswer >> isRepeat [
	^ isRepeat
]

{ #category : #accessing }
GtLSessionAnswer >> isRepeat: anObject [
	isRepeat := anObject
]

{ #category : #accessing }
GtLSessionAnswer >> messageId [
	^ messageId
]

{ #category : #accessing }
GtLSessionAnswer >> messageId: anObject [
	messageId := anObject
]

{ #category : #accessing }
GtLSessionAnswer >> summary [
	^ text ifNil: [ '' ]
]

{ #category : #accessing }
GtLSessionAnswer >> text [
	^ text
]

{ #category : #accessing }
GtLSessionAnswer >> text: anObject [
	text := anObject
]
