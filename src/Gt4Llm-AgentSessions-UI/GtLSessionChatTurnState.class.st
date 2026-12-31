"
I am what one turn of a {{gtClass:GtLSessionChat}} says of its answer: the chat answers me for a turn ({{gtMethod:GtLSessionChat>>#stateOf:}}), and its element shows me in the turn's caption and in the place of an answer the turn does not have.

A stored file says of a turn ({{gtMethod:GtLSessionChatTurn>>#storedState}}) that the agent answered it, gave no answer, went on after the next prompt (typed while it worked), that the user interrupted it, or that it is a local command. A chat's run knows more of a turn the agent works on ({{gtClass:GtLSessionChatRun}}): it is working, waiting for the user's permission, not ended, or the turn of a prompt the file does not show yet. Those states are live ({{gtMethod:GtLSessionChatTurnState>>#isLive}}).

- My text is what the chat says in the place of the turn's answer; it is empty once the turn is answered or is a local command.
- My reason says why the turn is in this state, for a developer who inspects the chat.
- A working state lasts until a time, the current one while the agent works ({{gtMethod:GtLSessionChatTurnState>>#durationTextOf:}}); equality leaves that time out, so that an element that compares states does not show the turn again each second for that alone.

{{gtExample:GtLSessionChatExamples>>#storedTurnsSayWhatTheirAnswerIs|codeExpanded=false|previewExpanded=true|previewShow=#gtTurnsFor:|previewHeight=150}}
"
Class {
	#name : #GtLSessionChatTurnState,
	#superclass : #Object,
	#instVars : [
		'kind',
		'text',
		'reason',
		'until'
	],
	#category : #'Gt4Llm-AgentSessions-UI-Chat'
}

{ #category : #'instance creation' }
GtLSessionChatTurnState class >> answered [
	^ self
		kind: #answered
		text: ''
		reason: 'the agent answered after its last call'
]

{ #category : #'instance creation' }
GtLSessionChatTurnState class >> interrupted [
	"The user interrupted the turn, as its file says or as a run knows (the cancel of a prompt that an ACP session's file does not show): its texts are no answer, and every view that says what the turn is says why (the Chat, a condensed chat, a work session's now text)."

	^ self
		kind: #interrupted
		text: self interruptedText
		reason: 'the user interrupted the turn'
]

{ #category : #'instance creation' }
GtLSessionChatTurnState class >> interruptedText [
	"What the state of an interrupted turn says, in a line of its own (a work session's now text); the chat says it in two places: no answer in the place of the answer (noAnswerText) and interrupted in the caption."

	^ self noAnswerText , ': the turn was interrupted'
]

{ #category : #'instance creation' }
GtLSessionChatTurnState class >> kind: aSymbol text: aString reason: aReasonString [
	^ self new
		setKind: aSymbol
		text: aString
		reason: aReasonString
]

{ #category : #'instance creation' }
GtLSessionChatTurnState class >> localCommand [
	^ self
		kind: #localCommand
		text: ''
		reason: 'a command no agent worked on: only its output came'
]

{ #category : #'instance creation' }
GtLSessionChatTurnState class >> noAnswer [
	^ self
		kind: #noAnswer
		text: self noAnswerText
		reason: 'the file shows no answer after the last call of the turn'
]

{ #category : #'instance creation' }
GtLSessionChatTurnState class >> noAnswerText [
	"What a turn says when the agent ended it without a text, or when nothing tells why it has none."

	^ 'no answer'
]

{ #category : #'instance creation' }
GtLSessionChatTurnState class >> notEnded: aText reason: aReason [
	"A turn the agent stopped working on without ending it; aText says why it has no answer, as the run knows it."

	^ self
		kind: #notEnded
		text: aText
		reason: aReason
]

{ #category : #accessing }
GtLSessionChatTurnState class >> notEndedText [
	"What the caption of a turn with a text says when nothing ended the turn: the text may not be the answer."

	^ 'did not end'
]

{ #category : #'instance creation' }
GtLSessionChatTurnState class >> notInTheFileYet: aText [
	"The turn of a prompt the agent was given that its file does not show yet, once the agent stopped working on it; aText says why it has no answer."

	^ self
		kind: #notInTheFileYet
		text: aText
		reason: 'the agent was given the prompt after the last turn of its file, and stopped working'
]

{ #category : #'instance creation' }
GtLSessionChatTurnState class >> waitingForPermission: aReason until: aDateAndTime [
	^ (self
		kind: #waitingForPermission
		text: 'waiting for your permission'
		reason: aReason)
		setUntil: aDateAndTime;
		yourself
]

{ #category : #'instance creation' }
GtLSessionChatTurnState class >> wentOnAfterNextPrompt [
	^ self
		kind: #wentOnAfterNextPrompt
		text: 'the agent went on after your next prompt'
		reason: 'the next turn starts with a prompt typed while the agent worked'
]

{ #category : #'instance creation' }
GtLSessionChatTurnState class >> working: aReason until: aDateAndTime [
	"The turn the agent works on, which lasts until aDateAndTime, the current time."

	^ (self
		kind: #working
		text: 'working…'
		reason: aReason)
		setUntil: aDateAndTime;
		yourself
]

{ #category : #comparing }
GtLSessionChatTurnState >> = anObject [
	"until is left out: a working state lasts until the current time, and an element compares the duration text on its own."

	self == anObject ifTrue: [ ^ true ].
	^ self class = anObject class
		and: [ kind = anObject kind
				and: [ text = anObject text and: [ reason = anObject reason ] ] ]
]

{ #category : #accessing }
GtLSessionChatTurnState >> durationTextOf: aTurn [
	"How long aTurn lasted: until my time while the agent works on it, never less than until its last time; else its duration."

	^ GtLSessionChatTurn
		textOfDuration: (until
				ifNil: [ aTurn duration ]
				ifNotNil: [ :aTime | 
					aTurn
						durationUntil: (aTurn lastTime ifNil: [ aTime ] ifNotNil: [ :aLast | aLast max: aTime ]) ])
]

{ #category : #views }
GtLSessionChatTurnState >> gtStateFor: aView [
	<gtView>
	^ aView columnedList
		title: 'State';
		priority: 1;
		question: 'What does the turn say of its answer, why, and until when does a working state last?';
		items: [ {'Kind' -> kind.
				'Text' -> text.
				'Reason' -> reason.
				'Until' -> until.
				'Is the answer' -> self isAnswer.
				'Works' -> self isWorking.
				'Said by a run' -> self isLive} ];
		column: 'Property'
			text: [ :each | each key ]
			width: 120;
		column: 'Value' text: [ :each | each value ifNil: [ '' ] ];
		send: [ :each | each value ]
]

{ #category : #comparing }
GtLSessionChatTurnState >> hash [
	^ (kind hash bitXor: text hash) bitXor: reason hash
]

{ #category : #testing }
GtLSessionChatTurnState >> isAnswer [
	^ kind = #answered
]

{ #category : #testing }
GtLSessionChatTurnState >> isInterrupted [
	"Whether the user interrupted the turn, as its file says or as a run knows (the cancel of a prompt that the file does not show)."

	^ kind = #interrupted
]

{ #category : #testing }
GtLSessionChatTurnState >> isLive [
	"Whether a run said it, not the file: the agent works or worked on the turn."

	^ #(#working #waitingForPermission #notEnded #notInTheFileYet) includes: kind
]

{ #category : #testing }
GtLSessionChatTurnState >> isNotEnded [
	^ kind = #notEnded
]

{ #category : #testing }
GtLSessionChatTurnState >> isWorking [
	"Whether the agent works on the turn: its calls without a result run."

	^ kind = #working or: [ kind = #waitingForPermission ]
]

{ #category : #accessing }
GtLSessionChatTurnState >> kind [
	"#answered, #noAnswer, #interrupted, #wentOnAfterNextPrompt or #localCommand, as a stored file says; #working, #waitingForPermission, #notEnded or #notInTheFileYet, as a run says."

	^ kind
]

{ #category : #accessing }
GtLSessionChatTurnState >> noAnswerText [
	"What the chat says in the place of the answer of a turn in my state: nothing for an answered turn; no answer for an interrupted one, whose caption says that it was interrupted (GtLSessionChatTurn>>#agentCaptionPartsWith:), so that the chat says it once; else my text, else that there is no answer. My text says why in a line of its own (a work session's now text)."

	self isAnswer ifTrue: [ ^ '' ].
	self isInterrupted ifTrue: [ ^ self class noAnswerText ].
	^ text ifEmpty: [ self class noAnswerText ]
]

{ #category : #printing }
GtLSessionChatTurnState >> printOn: aStream [
	aStream
		nextPutAll: kind;
		nextPutAll: ' — ';
		nextPutAll: reason
]

{ #category : #accessing }
GtLSessionChatTurnState >> reason [
	"Why the turn is in this state, for a developer who inspects it."

	^ reason
]

{ #category : #initialization }
GtLSessionChatTurnState >> setKind: aSymbol text: aString reason: aReasonString [
	kind := aSymbol.
	text := aString.
	reason := aReasonString
]

{ #category : #initialization }
GtLSessionChatTurnState >> setUntil: aDateAndTime [
	until := aDateAndTime
]

{ #category : #accessing }
GtLSessionChatTurnState >> text [
	"What the chat says in the place of the turn's answer: empty once answered, and for a local command."

	^ text
]

{ #category : #accessing }
GtLSessionChatTurnState >> until [
	"The time a working state lasts until, or nil."

	^ until
]
