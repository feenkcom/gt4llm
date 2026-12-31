"
'I am one turn of a {{gtClass:GtLSessionChat}}: a prompt (nil for what came before the first one) and what the agent did until the next prompt, as {{gtClass:GtLSessionChatBuilder}} found it. A turn without a prompt can have a {{gtMethod:GtLSessionChatTurn>>#trigger}} instead: the notification of a background task that finished after the turn before had ended.
- {{gtMethod:GtLSessionChatTurn>>#items}} are all of it in file order: tool calls ({{gtClass:GtLSessionChatToolCall}}), thoughts, answers, notes, task notifications and events.
- {{gtMethod:GtLSessionChatTurn>>#answers}} are what the agent ended the turn with: the answers after its last tool call or task notification. The answers before it are interim, part of the work. The chat shows {{gtMethod:GtLSessionChatTurn>>#shownAnswers}}, those on the latest branch, and below them, grey, {{gtMethod:GtLSessionChatTurn>>#leftAnswers}}; a collapsed answer shows {{gtMethod:GtLSessionChatTurn>>#answerPreview}}: the beginning of the answer, line breaks as spaces, as the ACP chat''s preview ({{gtMethod:GtLSessionChatPreviewElement class>>#previewOf:}}), or, without an answer, what the chat says in its place: the text of the turn''s state in its chat, else a default ({{gtMethod:GtLSessionChatTurnState>>#noAnswerText}}). The Chat view''s collapsed answer shows these characters with the styling of its open text.
- {{gtMethod:GtLSessionChatTurn>>#work}} is what the Chat view shows collapsed: the items but the answers and the events, with {{gtMethod:GtLSessionChatTurn>>#workParts}} as its line of badges, which {{gtMethod:GtLSessionChatTurn>>#workSummary}} writes as text, and {{gtMethod:GtLSessionChatTurn>>#latestStepKindAndText}} after them, the latest step as its row says it ({{gtClass:GtLSessionChatStepLine}}).
- {{gtMethod:GtLSessionChatTurn>>#events}} are what happened besides the work: a command''s local output, an interruption, a compaction and the summary that continues it.
- {{gtMethod:GtLSessionChatTurn>>#outputTokens}} sums the usages of the turn, each message once, as the decoder gives them; {{gtMethod:GtLSessionChatTurn>>#duration}} is what the file records at the end of the turn, else the time from the prompt to the last step ({{gtMethod:GtLSessionChatTurn>>#lastTime}}).
- {{gtMethod:GtLSessionChatTurn>>#startingEntry}}, the prompt, else the trigger, else the first item, says whether the turn is on the latest branch ({{gtMethod:GtLSessionChatTurn>>#isOnLatestBranch}}) and is its {{gtMethod:GtLSessionChatTurn>>#key}}, the same for the turn of a prompt in every chat of the file, grown or read again, so that the chat''s element keeps which sections the user opened.

{{gtExample:GtLSessionChatExamples>>#realShapeChatHasATurnPerPrompt|codeExpanded=false|previewExpanded=true|previewShow=#gtTurnsFor:|previewHeight=150}}'
"
Class {
	#name : #GtLSessionChatTurn,
	#superclass : #Object,
	#instVars : [
		'chat',
		'index',
		'prompt',
		'trigger',
		'items',
		'toolCalls',
		'answers',
		'events',
		'usages',
		'turnEnd',
		'thoughtCount',
		'isInterrupted'
	],
	#category : #'Gt4Llm-AgentSessions-UI-Chat'
}

{ #category : #printing }
GtLSessionChatTurn class >> textOfDuration: aDuration [
	"A duration as a caption shows it: in seconds under a minute, else in minutes; empty for nil and under a second, as a step's status leaves it out."

	aDuration ifNil: [ ^ '' ].
	aDuration < 1 second ifTrue: [ ^ '' ].
	^ aDuration totalSeconds < 60
		ifTrue: [ aDuration totalSeconds rounded printString , ' s' ]
		ifFalse: [ (aDuration totalSeconds / 60) rounded printString , ' min' ]
]

{ #category : #adding }
GtLSessionChatTurn >> addAnswer: anAnswer [
	items add: anAnswer.
	answers add: anAnswer
]

{ #category : #adding }
GtLSessionChatTurn >> addEvent: anEntry [
	items add: anEntry.
	events add: anEntry
]

{ #category : #adding }
GtLSessionChatTurn >> addItem: anEntry [
	items add: anEntry
]

{ #category : #adding }
GtLSessionChatTurn >> addTaskNotification: aNotification [
	"A background task's notice, like a call, makes the answers before it interim."

	items add: aNotification.
	answers := OrderedCollection new
]

{ #category : #adding }
GtLSessionChatTurn >> addThought: aThought [
	items add: aThought.
	thoughtCount := thoughtCount + 1
]

{ #category : #adding }
GtLSessionChatTurn >> addToolCall: aToolCall [
	"A call makes the answers before it interim: the turn's answers are those after its last call."

	items add: aToolCall.
	toolCalls add: aToolCall.
	answers := OrderedCollection new
]

{ #category : #adding }
GtLSessionChatTurn >> addUsage: aUsage [
	usages add: aUsage
]

{ #category : #accessing }
GtLSessionChatTurn >> agentCaptionPartsWith: aState [
	"What the agent's caption says after the agent's name, for me in aState (the state my chat gives me: GtLSessionChat>>#stateOf:): that a rewind or a retry left me, when, how long (until now while the agent works), the output tokens when the file has them, an interruption (the file's, or one the run knows: GtLSessionChatTurnState>>#isInterrupted), that I did not end when I have a text all the same (GtLSessionChatTurnState>>#isNotEnded), and what the agent does when a run says it works. The one rule of the Chat's caption (GtLSessionChatTurnElement>>#agentCaptionParts) and of any other view that says the same."

	| theParts |
	theParts := OrderedCollection new.
	self isOnLatestBranch ifFalse: [ theParts add: GtLSessionChat leftText ].
	(items ifEmpty: [ self time ] ifNotEmpty: [ :theItems | theItems first time ])
		ifNotNil: [ :aTime | theParts add: (GtLStoredSession timeTextOf: aTime) ].
	(aState durationTextOf: self) ifNotEmpty: [ :aText | theParts add: aText ].
	self outputTokens
		ifNotNil: [ :aCount | theParts add: aCount printString , ' output tokens' ].
	(self isInterrupted or: [ aState isInterrupted ])
		ifTrue: [ theParts add: 'interrupted' ].
	(aState isNotEnded and: [ self shownAnswers notEmpty ])
		ifTrue: [ theParts add: GtLSessionChatTurnState notEndedText ].
	aState isWorking ifTrue: [ theParts add: aState text ].
	^ theParts asArray
]

{ #category : #accessing }
GtLSessionChatTurn >> answerLine [
	"My answer as one line: the answers the chat shows; empty when I have none."

	^ GtLSessionChat lineOf: self shownAnswerText
]

{ #category : #accessing }
GtLSessionChatTurn >> answerPreview [
	"The characters of the line my answer's section shows while it is collapsed: the beginning of my answer, as the ACP chat's preview (GtLSessionChatPreviewElement class>>#previewOf:), else what my chat says in the place of an answer (GtLSessionChatTurnState>>#noAnswerText of GtLSessionChat>>#stateOf:)."

	^ self shownAnswers
		ifEmpty: [ (chat stateOf: self) noAnswerText ]
		ifNotEmpty: [ GtLSessionChatPreviewElement previewStringOf: self shownAnswerText ]
]

{ #category : #accessing }
GtLSessionChatTurn >> answerText [
	^ self textOfAnswers: answers
]

{ #category : #accessing }
GtLSessionChatTurn >> answers [
	^ answers
]

{ #category : #adding }
GtLSessionChatTurn >> beInterrupted [
	isInterrupted := true
]

{ #category : #accessing }
GtLSessionChatTurn >> chat [
	^ chat
]

{ #category : #private }
GtLSessionChatTurn >> count: anInteger of: aNoun [
	^ anInteger printString , ' ' , aNoun
		, (anInteger = 1 ifTrue: [ '' ] ifFalse: [ 's' ])
]

{ #category : #accessing }
GtLSessionChatTurn >> duration [
	"How long I took: as the file records it at my end, else from my time to my last time; nil without them."

	turnEnd
		ifNotNil: [ :anEnd | anEnd durationMs ifNotNil: [ :aCount | ^ Duration milliSeconds: aCount ] ].
	^ self durationUntil: self lastTime
]

{ #category : #accessing }
GtLSessionChatTurn >> durationUntil: aDateAndTime [
	"How long I lasted from my time until aDateAndTime, never less than nothing; nil without either."

	| aTime |
	aTime := self time.
	(aTime isNil or: [ aDateAndTime isNil ]) ifTrue: [ ^ nil ].
	^ aDateAndTime - aTime max: Duration zero
]

{ #category : #private }
GtLSessionChatTurn >> endingParts [
	"How many calls failed, were rejected or were interrupted, each when there is one."

	^ ({#isError -> #failed.
		#isRejected -> #rejected.
		#isInterrupted -> #interrupted}
		collect: [ :aTest | (toolCalls count: [ :each | aTest key value: each ]) -> aTest value ])
		select: [ :each | each key > 0 ]
		thenCollect: [ :each | (each key printString , ' ' , each value) -> each value ]
]

{ #category : #accessing }
GtLSessionChatTurn >> events [
	^ events
]

{ #category : #views }
GtLSessionChatTurn >> gtAnswerFor: aView [
	<gtView>
	answers ifEmpty: [ ^ aView empty ].
	^ aView textEditor
		title: 'Answer';
		priority: 2;
		question: 'What did the agent answer at the end of this turn?';
		text: [ GtLSessionChatElement styledTextOf: self answerText ]
]

{ #category : #views }
GtLSessionChatTurn >> gtPromptFor: aView [
	<gtView>
	prompt ifNil: [ ^ aView empty ].
	^ aView textEditor
		title: 'Prompt';
		priority: 3;
		question: 'What did the user write to start this turn?';
		text: [ self shownPromptText ]
]

{ #category : #views }
GtLSessionChatTurn >> gtWorkFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Work';
		priority: 1;
		question: 'What did the agent do in this turn, step by step, besides its answer?';
		items: [ self work asArray ];
		column: 'Line'
			text: [ :anItem | anItem line ifNil: [ '' ] ]
			width: 60;
		column: 'Step'
			text: [ :anItem | anItem kindName ]
			width: 110;
		column: 'What' text: [ :anItem | anItem viewSummary ]
]

{ #category : #accessing }
GtLSessionChatTurn >> index [
	^ index
]

{ #category : #testing }
GtLSessionChatTurn >> isBeforeFirstPrompt [
	"Whether I hold what came before the first prompt: I have neither a prompt nor a trigger."

	^ prompt isNil and: [ trigger isNil ]
]

{ #category : #testing }
GtLSessionChatTurn >> isFinished [
	"Whether the agent ended me: the file records my end, or the agent answered after its last call and every call has its result."

	turnEnd ifNotNil: [ ^ true ].
	^ answers notEmpty
		and: [ toolCalls allSatisfy: [ :each | each result notNil ] ]
]

{ #category : #testing }
GtLSessionChatTurn >> isFollowedByQueuedPrompt [
	"Whether the next turn starts with a prompt typed while the agent worked: the agent went on after it, so this turn may end without an answer."

	^ (chat turns at: index + 1 ifAbsent: [ ^ false ]) prompt
		ifNil: [ false ]
		ifNotNil: [ :aPrompt | aPrompt kind = #queued ]
]

{ #category : #testing }
GtLSessionChatTurn >> isInterrupted [
	"Whether the user interrupted the agent in this turn, or the file says the turn was aborted."

	^ isInterrupted
]

{ #category : #testing }
GtLSessionChatTurn >> isLocalCommand [
	"Whether I am a command Claude Code ran itself (such as /model) or the user ran in bash mode (! git status): no agent worked, only its output and other events came."

	^ prompt notNil
		and: [ (#(#command #bashCommand) includes: prompt kind)
				and: [ items allSatisfy: [ :each | events identityIncludes: each ] ] ]
]

{ #category : #testing }
GtLSessionChatTurn >> isOnLatestBranch [
	"Whether my starting entry is on the latest branch of the file; a turn without one is."

	^ self startingEntry
		ifNil: [ true ]
		ifNotNil: [ :anEntry | chat isOnLatestBranch: anEntry ]
]

{ #category : #accessing }
GtLSessionChatTurn >> items [
	^ items
]

{ #category : #accessing }
GtLSessionChatTurn >> key [
	"My starting entry, else I am my own key. A chat built again from the same entries (a retry in a later batch) and my chat's companion with or without the left branches start my turn with the same entry; a new read of the file has other entries, so other keys."

	^ self startingEntry ifNil: [ self ]
]

{ #category : #accessing }
GtLSessionChatTurn >> lastTime [
	"The time of the last thing I hold: an item, the end of a call, a usage or my end; my time when none has one."

	| theTimes |
	theTimes := OrderedCollection new.
	items do: [ :each | theTimes add: each time ].
	toolCalls do: [ :each | theTimes add: each endTime ].
	usages do: [ :each | theTimes add: each time ].
	turnEnd ifNotNil: [ :anEnd | theTimes add: anEnd time ].
	^ (theTimes select: [ :each | each notNil ])
		ifEmpty: [ self time ]
		ifNotEmpty: [ :theKnown | theKnown max ]
]

{ #category : #accessing }
GtLSessionChatTurn >> latestStepKindAndText [
	"The last step of the work as its row says it (GtLSessionChatStepLine): its kind, as the badge of its row, with its text in one line of at most 140 characters."

	| aKindAndText |
	aKindAndText := GtLSessionChatStepLine kindAndTextOf: self work last.
	^ aKindAndText key -> (GtLSessionChat cut: aKindAndText value to: 140)
]

{ #category : #accessing }
GtLSessionChatTurn >> leftAnswers [
	"The answers that a retry left in a turn on the latest branch, which the chat shows below my answer when it shows the left branches."

	| theShown |
	theShown := self shownAnswers.
	^ answers reject: [ :each | theShown identityIncludes: each ]
]

{ #category : #private }
GtLSessionChatTurn >> otherStepsParts [
	"The steps of the work that are neither tool calls nor thoughts, counted by kind, the most frequent first: 2 task notifications, 1 interim answer."

	| theNouns |
	theNouns := Bag new.
	self work
		do: [ :each | 
			((each isKindOf: GtLSessionChatToolCall)
				or: [ each isKindOf: GtLSessionThought ])
				ifFalse: [ theNouns add: (self stepNounOf: each) ] ].
	^ (theNouns sortedCounts
		sorted: [ :a :b | a key > b key or: [ a key = b key and: [ a value <= b value ] ] ])
		collect: [ :each | self count: each key of: each value ]
]

{ #category : #accessing }
GtLSessionChatTurn >> outputTokens [
	"The output tokens of the turn's model requests, or nil when the file records none."

	usages ifEmpty: [ ^ nil ].
	^ usages
		inject: 0
		into: [ :aSum :aUsage | aSum + ((aUsage counts ifNil: [ Dictionary new ]) at: 'output' ifAbsent: [ 0 ]) ]
]

{ #category : #printing }
GtLSessionChatTurn >> printOn: aStream [
	aStream
		nextPutAll: 'Turn ';
		print: index;
		nextPutAll: ': ';
		nextPutAll: (GtLSessionChat cut: self promptLine to: 60)
]

{ #category : #accessing }
GtLSessionChatTurn >> prompt [
	^ prompt
]

{ #category : #accessing }
GtLSessionChatTurn >> promptCaptionParts [
	"What the caption of my prompt says after its role (promptRole): that a rewind or a retry left me, and when the prompt came."

	| theParts |
	theParts := OrderedCollection new.
	self isOnLatestBranch ifFalse: [ theParts add: GtLSessionChat leftText ].
	self promptTime
		ifNotNil: [ :aTime | theParts add: (GtLStoredSession timeTextOf: aTime) ].
	^ theParts asArray
]

{ #category : #accessing }
GtLSessionChatTurn >> promptLine [
	^ GtLSessionChat lineOf: self shownPromptText
]

{ #category : #accessing }
GtLSessionChatTurn >> promptRole [
	"Who my prompt's caption names: You; You ran for a bash-mode command; Command for a local command; You (while the agent worked) for a prompt typed while the agent worked."

	^ {#command -> 'Command'.
		#bashCommand -> 'You ran'.
		#queued -> 'You (while the agent worked)'} asDictionary
		at: (prompt ifNil: [ nil ] ifNotNil: [ :aPrompt | aPrompt kind ])
		ifAbsent: [ 'You' ]
]

{ #category : #accessing }
GtLSessionChatTurn >> promptText [
	^ prompt ifNil: [ '' ] ifNotNil: [ :aPrompt | aPrompt text ifNil: [ '' ] ]
]

{ #category : #accessing }
GtLSessionChatTurn >> promptTime [
	^ prompt ifNotNil: [ :aPrompt | aPrompt time ]
]

{ #category : #initialization }
GtLSessionChatTurn >> setChat: aChat index: anInteger prompt: aPrompt [
	chat := aChat.
	index := anInteger.
	prompt := aPrompt.
	items := OrderedCollection new.
	toolCalls := OrderedCollection new.
	answers := OrderedCollection new.
	events := OrderedCollection new.
	usages := OrderedCollection new.
	thoughtCount := 0.
	isInterrupted := false
]

{ #category : #accessing }
GtLSessionChatTurn >> shownAnswerText [
	^ self textOfAnswers: self shownAnswers
]

{ #category : #accessing }
GtLSessionChatTurn >> shownAnswers [
	"The answers the chat shows as mine: those on the latest branch of the file; all of them when a rewind or a retry left me."

	self isOnLatestBranch ifFalse: [ ^ answers ].
	^ answers select: [ :each | chat isOnLatestBranch: each ]
]

{ #category : #accessing }
GtLSessionChatTurn >> shownPromptText [
	"My prompt's text, a bash-mode command as the user typed it (! git status), or what the prompt holds when it has no text: an image or other attachments."

	| theAttachments |
	(prompt notNil and: [ prompt kind = #bashCommand ])
		ifTrue: [ ^ '! ' , prompt untaggedText ].
	self promptText ifNotEmpty: [ :aText | ^ aText ].
	theAttachments := prompt
			ifNil: [ #() ]
			ifNotNil: [ :aPrompt | aPrompt attachments ifNil: [ #() ] ].
	theAttachments ifEmpty: [ ^ '' ].
	theAttachments size = 1
		ifTrue: [ ^ ((theAttachments first at: 'type' ifAbsent: [ nil ]) ifNil: [ 'attachment' ])
				asString capitalized ].
	^ theAttachments size printString , ' attachments'
]

{ #category : #accessing }
GtLSessionChatTurn >> startingEntry [
	"The entry that starts me: my prompt, else my trigger, else my first item; nil when I have none of them."

	^ prompt
		ifNil: [ trigger
				ifNil: [ items ifEmpty: [ nil ] ifNotEmpty: [ :theItems | theItems first ] ] ]
]

{ #category : #private }
GtLSessionChatTurn >> stepNounOf: anItem [
	"A step's kind in words: an answer before the end of the turn is interim; TaskNotification is task notification."

	(anItem isKindOf: GtLSessionAnswer) ifTrue: [ ^ 'interim answer' ].
	^ ' '
		join: ((anItem kindName piecesCutWhere: [ :a :b | b isUppercase ])
				collect: [ :each | each asLowercase ])
]

{ #category : #private }
GtLSessionChatTurn >> stepParts [
	"The thoughts and the other steps by kind."

	^ (thoughtCount > 0
		ifTrue: [ {(self count: thoughtCount of: 'thought') -> #steps} ]
		ifFalse: [ #() ])
		, (self otherStepsParts collect: [ :each | each -> #steps ]) asArray
]

{ #category : #accessing }
GtLSessionChatTurn >> storedState [
	"What I say of my answer as my file shows me, where nothing runs (GtLSessionChatRun>>#stateOf:in:): a turn the user interrupted or the file aborted is interrupted, also when the agent wrote a text before the interruption, which is no answer."

	self isLocalCommand ifTrue: [ ^ GtLSessionChatTurnState localCommand ].
	isInterrupted ifTrue: [ ^ GtLSessionChatTurnState interrupted ].
	self shownAnswers ifNotEmpty: [ ^ GtLSessionChatTurnState answered ].
	self isFollowedByQueuedPrompt
		ifTrue: [ ^ GtLSessionChatTurnState wentOnAfterNextPrompt ].
	^ GtLSessionChatTurnState noAnswer
]

{ #category : #private }
GtLSessionChatTurn >> textOfAnswers: theAnswers [
	^ String lf , String lf
		join: (theAnswers collect: [ :each | each text ifNil: [ '' ] ])
]

{ #category : #accessing }
GtLSessionChatTurn >> time [
	prompt ifNotNil: [ ^ prompt time ].
	^ items ifEmpty: [ nil ] ifNotEmpty: [ :theItems | theItems first time ]
]

{ #category : #accessing }
GtLSessionChatTurn >> toolCalls [
	^ toolCalls
]

{ #category : #private }
GtLSessionChatTurn >> toolParts [
	"The tools called most, by count and then by name: all of them when they are five or fewer, else the four called most and how many other tools were called, so that a badge of other tools stands for at least two."

	| theNames theSorted theShown |
	theNames := Bag new.
	toolCalls do: [ :each | theNames add: each displayName ].
	theSorted := theNames sortedCounts
			sorted: [ :a :b | a key > b key or: [ a key = b key and: [ a value <= b value ] ] ].
	theShown := theSorted size <= 5
			ifTrue: [ theSorted ]
			ifFalse: [ theSorted first: 4 ].
	^ (theShown
		collect: [ :each | (each value , ' ' , each key printString) -> #tool ])
		, (theSorted size > 5
				ifTrue: [ {(self count: theSorted size - 4 of: 'other tool') -> #otherTools} ]
				ifFalse: [ #() ])
]

{ #category : #accessing }
GtLSessionChatTurn >> trigger [
	"The notification of a background task that started me when no prompt did, or nil."

	^ trigger
]

{ #category : #accessing }
GtLSessionChatTurn >> trigger: aTaskNotification [
	trigger := aTaskNotification
]

{ #category : #accessing }
GtLSessionChatTurn >> turnEnd [
	^ turnEnd
]

{ #category : #adding }
GtLSessionChatTurn >> turnEnd: aTurnEnd [
	turnEnd := aTurnEnd
]

{ #category : #accessing }
GtLSessionChatTurn >> usages [
	^ usages
]

{ #category : #accessing }
GtLSessionChatTurn >> work [
	"What the agent did in the turn besides its answers, in file order: tool calls, thoughts, interim answers, notes, task notifications."

	^ items
		reject: [ :each | (answers identityIncludes: each) or: [ events identityIncludes: each ] ]
]

{ #category : #accessing }
GtLSessionChatTurn >> workParts [
	"The parts of the work's line, each its text with its kind: the tool calls (#calls), the tools called most, with their display names and counts (#tool), how many other tools were called (#otherTools), the calls that failed (#failed), that the user rejected (#rejected) or interrupted (#interrupted), then the thoughts and the other steps by kind (#steps): 122 tool calls, Bash 102, gt-image: smalltalkCodeEvaluation 10, 1 other tool, 7 failed."

	^ (toolCalls
		ifEmpty: [ #() ]
		ifNotEmpty: [ {(self count: toolCalls size of: 'tool call') -> #calls} , self toolParts
				, self endingParts ]) , self stepParts
]

{ #category : #accessing }
GtLSessionChatTurn >> workSummary [
	"One line for the work: the parts of workParts."

	| theParts |
	theParts := self workParts.
	theParts ifEmpty: [ ^ 'no work' ].
	^ ' · ' join: (theParts collect: [ :each | each key ])
]
