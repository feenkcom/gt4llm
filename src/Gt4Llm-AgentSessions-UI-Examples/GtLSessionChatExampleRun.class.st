"
I am the run of a chat for examples: I say what a running agent's run says of the turns of its file, as told. A turn I am told the agent works on (working:) or waits for the user's permission in (waitingForPermission:) is so, five seconds after its last time; one I am told was interrupted (interrupted:) is, although its file does not say so; a prompt the agent was given that the file does not show yet (pendingPrompt:at:) is the turn after the file's turns ({{gtMethod:GtLSessionChat>>#turnOfPrompt:at:}}), kept as one object while the file does not show it; with extras (withExtras), a tool call's row has a button of mine and a click on it opens the call's tool use. My superclass {{gtClass:GtLSessionChatRun}} is the run of a stored file.
"
Class {
	#name : #GtLSessionChatExampleRun,
	#superclass : #GtLSessionChatRun,
	#instVars : [
		'workingIndexes',
		'waitingIndexes',
		'interruptedIndexes',
		'pendingPrompt',
		'pendingTime',
		'pendingTurn',
		'hasExtras',
		'version'
	],
	#category : #'Gt4Llm-AgentSessions-UI-Examples-Support'
}

{ #category : #accessing }
GtLSessionChatExampleRun >> extrasOfToolCall: aToolCall [
	"With extras (withExtras), a button and a flag for each call, as data (GtLSessionChatToolCallExtra), which the chat's element renders."

	hasExtras ifFalse: [ ^ super extrasOfToolCall: aToolCall ].
	^ {(GtLSessionChatToolCallExtra
			button: 'Example extra'
			icon: BrGlamorousVectorIcons inspect
			action: [ :aButton | aButton phlow spawnObject: aToolCall ])
			id: #'session-chat-example-extra';
			yourself.
		(GtLSessionChatToolCallExtra
			flag: 'a flag of the example run'
			color: BrGlamorousColors failureBackgroundColor)
			id: #'session-chat-example-flag';
			yourself}
]

{ #category : #initialization }
GtLSessionChatExampleRun >> initialize [
	super initialize.
	workingIndexes := Set new.
	waitingIndexes := Set new.
	interruptedIndexes := Set new.
	hasExtras := false
]

{ #category : #accessing }
GtLSessionChatExampleRun >> interrupted: anIndex [
	"The turn at anIndex was interrupted, as a run knows of a cancelled prompt that its file does not show."

	interruptedIndexes add: anIndex
]

{ #category : #accessing }
GtLSessionChatExampleRun >> pendingPrompt: aString at: aDateAndTime [
	pendingPrompt := aString.
	pendingTime := aDateAndTime.
	pendingTurn := nil
]

{ #category : #accessing }
GtLSessionChatExampleRun >> pendingTurnIn: aChat [
	"The turn of my pending prompt while the file does not show a turn with its text, the same object each time."

	pendingPrompt ifNil: [ ^ nil ].
	(aChat turns anySatisfy: [ :each | each promptText = pendingPrompt ])
		ifTrue: [ ^ nil ].
	^ pendingTurn
		ifNil: [ pendingTurn := aChat turnOfPrompt: pendingPrompt at: pendingTime ]
]

{ #category : #accessing }
GtLSessionChatExampleRun >> stateOf: aTurn in: aChat [
	| anUntil |
	anUntil := (aTurn lastTime ifNil: [ pendingTime ]) + 5 seconds.
	(workingIndexes includes: aTurn index)
		ifTrue: [ ^ GtLSessionChatTurnState
				working: 'the example run works on it'
				until: anUntil ].
	(waitingIndexes includes: aTurn index)
		ifTrue: [ ^ GtLSessionChatTurnState
				waitingForPermission: 'the example run waits for the user'
				until: anUntil ].
	(interruptedIndexes includes: aTurn index)
		ifTrue: [ ^ GtLSessionChatTurnState interrupted ].
	^ super stateOf: aTurn in: aChat
]

{ #category : #accessing }
GtLSessionChatExampleRun >> toolCallToOpen: aToolCall [
	hasExtras ifFalse: [ ^ super toolCallToOpen: aToolCall ].
	^ aToolCall use
]

{ #category : #accessing }
GtLSessionChatExampleRun >> version [
	^ version ifNil: [ 0 ]
]

{ #category : #accessing }
GtLSessionChatExampleRun >> waitingForPermission: anIndex [
	waitingIndexes add: anIndex
]

{ #category : #accessing }
GtLSessionChatExampleRun >> withExtras [
	"A tool call's row has a button of mine, and a click on the row opens the call's tool use; my version changes, so that the element shows it at its next update."

	hasExtras := true.
	version := self version + 1
]

{ #category : #accessing }
GtLSessionChatExampleRun >> working: anIndex [
	workingIndexes add: anIndex
]
