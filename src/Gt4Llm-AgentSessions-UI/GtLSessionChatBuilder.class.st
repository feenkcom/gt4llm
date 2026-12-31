"
I make the turns of a {{gtClass:GtLSessionChat}} from its entries ({{gtMethod:GtLSessionChat>>#shownEntries}}), visiting them in file order: all of them ({{gtMethod:GtLSessionChatBuilder>>#startOn:}}), or the entries of each next batch of a growing file, continuing the turns made so far ({{gtMethod:GtLSessionChatBuilder>>#continueWith:}}, which answers the turns those entries changed or started, in order). My rules are those of a viewer of the conversation:
- a prompt the user typed (#prompt), one typed while the agent worked (#queued), a slash command (#command) and a command run in bash mode (#bashCommand) start a turn; what comes before the first prompt is a turn without one;
- a command's output (#localCommandOutput, #bashOutput), an interruption, a compaction and the summary that continues a compacted conversation are events of their turn ({{gtMethod:GtLSessionChatTurn>>#events}});
- a tool use is a {{gtClass:GtLSessionChatToolCall}}, which gets its result, its sub-agent link and its task notification by the call's id, wherever they come; a notification is also an item of the turn it arrives in, and one that arrives on its own, not queued, after the agent ended its turn ({{gtMethod:GtLSessionChatTurn>>#isFinished}}) starts a turn of its own, without a prompt ({{gtMethod:GtLSessionChatTurn>>#trigger}});
- an answer Codex records again ({{gtMethod:GtLSessionAnswer>>#isRepeat}}) and a thought without text are left out;
- usages and the end of a turn are facts of their turn (its tokens and duration), and start no turn when they come before any; titles, the start of a turn and kinds I do not know show nothing, except an unknown kind as an item, so that nothing is hidden.
"
Class {
	#name : #GtLSessionChatBuilder,
	#superclass : #GtLSessionEntryVisitor,
	#instVars : [
		'chat',
		'turns',
		'callsById',
		'touchedTurns'
	],
	#category : #'Gt4Llm-AgentSessions-UI-Chat'
}

{ #category : #private }
GtLSessionChatBuilder >> callOf: anEntry [
	^ anEntry toolUseId
		ifNotNil: [ :anId | 
			(callsById at: anId ifAbsent: [ nil ])
				ifNotNil: [ :aCall | 
					touchedTurns ifNotNil: [ touchedTurns add: aCall turn ].
					aCall ] ]
]

{ #category : #building }
GtLSessionChatBuilder >> continueWith: theEntries [
	"Visits the next shown entries of my chat, in file order, after those I visited before: the turns are those one visit of all of them makes. Answers the turns this changed or started, in order: the last one before, which the next one may change, those the entries went to, and those of the calls they ended."

	theEntries ifEmpty: [ ^ #() ].
	touchedTurns := IdentitySet new.
	turns ifNotEmpty: [ touchedTurns add: turns last ].
	theEntries do: [ :each | each accept: self ].
	^ (touchedTurns asSortedCollection: [ :a :b | a index <= b index ]) asArray
]

{ #category : #private }
GtLSessionChatBuilder >> currentTurn [
	turns ifEmpty: [ self startTurnWith: nil ].
	touchedTurns ifNotNil: [ touchedTurns add: turns last ].
	^ turns last
]

{ #category : #building }
GtLSessionChatBuilder >> startOn: aChat [
	"Starts the turns of aChat, which continueWith: makes; answers them, empty."

	chat := aChat.
	turns := OrderedCollection new.
	callsById := Dictionary new.
	^ turns
]

{ #category : #private }
GtLSessionChatBuilder >> startTurnWith: aPrompt [
	| aTurn |
	aTurn := GtLSessionChatTurn new
			setChat: chat
			index: turns size + 1
			prompt: aPrompt.
	touchedTurns ifNotNil: [ touchedTurns add: aTurn ].
	^ turns add: aTurn
]

{ #category : #visiting }
GtLSessionChatBuilder >> visitAnswer: anAnswer [
	anAnswer isRepeat == true ifTrue: [ ^ self ].
	self currentTurn addAnswer: anAnswer
]

{ #category : #visiting }
GtLSessionChatBuilder >> visitCompaction: aCompaction [
	self currentTurn addEvent: aCompaction
]

{ #category : #visiting }
GtLSessionChatBuilder >> visitEntry: anEntry [
	self currentTurn addItem: anEntry
]

{ #category : #visiting }
GtLSessionChatBuilder >> visitPrompt: aPrompt [
	(#(#prompt #queued #command #bashCommand) includes: aPrompt kind)
		ifTrue: [ ^ self startTurnWith: aPrompt ].
	aPrompt kind = #interrupt ifTrue: [ self currentTurn beInterrupted ].
	self currentTurn addEvent: aPrompt
]

{ #category : #visiting }
GtLSessionChatBuilder >> visitSubagentLink: aLink [
	(self callOf: aLink)
		ifNil: [ self currentTurn addItem: aLink ]
		ifNotNil: [ :aCall | aCall subagentLink: aLink ]
]

{ #category : #visiting }
GtLSessionChatBuilder >> visitTaskNotification: aNotification [
	"A background task's notice ends its call. One that comes on its own (not queued while the agent worked) after the agent ended its turn starts a turn, in which the agent goes on."

	(self callOf: aNotification)
		ifNotNil: [ :aCall | aCall notification: aNotification ].
	(aNotification source = #user
		and: [ turns notEmpty and: [ turns last isFinished ] ])
		ifTrue: [ (self startTurnWith: nil) trigger: aNotification ].
	self currentTurn addTaskNotification: aNotification
]

{ #category : #visiting }
GtLSessionChatBuilder >> visitThought: aThought [
	aThought text isEmptyOrNil ifTrue: [ ^ self ].
	self currentTurn addThought: aThought
]

{ #category : #visiting }
GtLSessionChatBuilder >> visitTitle: aTitle [
	
]

{ #category : #visiting }
GtLSessionChatBuilder >> visitToolResult: aResult [
	(self callOf: aResult)
		ifNil: [ self currentTurn addItem: aResult ]
		ifNotNil: [ :aCall | aCall result: aResult ]
]

{ #category : #visiting }
GtLSessionChatBuilder >> visitToolUse: aToolUse [
	| aCall |
	aCall := GtLSessionChatToolCall new setTurn: self currentTurn use: aToolUse.
	aToolUse toolUseId ifNotNil: [ :anId | callsById at: anId put: aCall ].
	self currentTurn addToolCall: aCall
]

{ #category : #visiting }
GtLSessionChatBuilder >> visitTurnEnd: aTurnEnd [
	"The end of the turn it comes in; one before any turn starts none."

	turns ifEmpty: [ ^ self ].
	aTurnEnd reason = #interrupted ifTrue: [ self currentTurn beInterrupted ].
	self currentTurn turnEnd: aTurnEnd
]

{ #category : #visiting }
GtLSessionChatBuilder >> visitTurnStart: aTurnStart [
	
]

{ #category : #visiting }
GtLSessionChatBuilder >> visitUsage: aUsage [
	"A usage counts for the turn it comes in; one before any turn starts none."

	turns ifEmpty: [ ^ self ].
	self currentTurn addUsage: aUsage
]
