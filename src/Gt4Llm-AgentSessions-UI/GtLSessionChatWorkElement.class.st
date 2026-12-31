"
I show the work of one {{gtClass:GtLSessionChatTurn}} ({{gtMethod:GtLSessionChatTurn>>#work}}), a row per step in file order: a tool call with its tool's name as a badge on the colour of how it ended ({{gtMethod:GtLSessionChatWorkElement>>#badgeKindOf:}}, {{gtMethod:GtLSessionChatBadgeElement class>>#colorOf:}}), as the ACP chat shows a call, its input and its status with its duration, a thought, an interim answer, a note, a task's notification, each with its kind and its text as {{gtClass:GtLSessionChatStepLine}} says them. A text wider than its row ends with an ellipsis, and the status keeps its place. I am made only when the work of a turn is expanded, and kept while the turn element shows the same turn: as the work grows, I keep the rows whose steps show what they had and build only the others ({{gtMethod:GtLSessionChatWorkElement>>#signatureOfStep:}}). My rows are as high as the work's line ({{gtMethod:GtLSessionChatWorkElement class>>#rowHeight}}) and start where it does, so that the triangle stays on the first line.

I show the first {{gtMethod:GtLSessionChatWorkElement>>#rowLimit}} steps; a Show all button puts all of them in their place, in a list that builds only the rows in view, twenty rows high, so that a wheel over the rest of the chat scrolls the chat ({{gtMethod:GtLSessionChatWorkElement>>#showAll}}), which the turn keeps when it is bound again. A click on a tool call opens what the chat's run says ({{gtMethod:GtLSessionChatRun>>#toolCallToOpen:}}), the call with its full input and result; the row shows after its status what the run adds ({{gtMethod:GtLSessionChatRun>>#extrasOfToolCall:}}). A call that runs says so. A call's Sub-agent button, on the line below it, opens what it started as its own chat, or the call when it started several (a Workflow call), whose Sub-agents view lists them: one button whatever their number, which its label says (Sub-agents: 2), so that the row keeps its room ({{gtMethod:GtLSessionChatWorkElement>>#newSubagentButtonOf:}}). When the chat shows the left branches, a step on one has its text in the grey of a left part and a left mark after it, so that its input and its status stay where the other rows have theirs, also when a later batch moves it off the branch: whether a step is left is part of its signature. I build each row under the chat's lock, also those the list of all steps builds as they scroll into view, and what a click opens.

{{gtExample:GtLSessionChatElementExamples>>#longWorkShowsTheFirstHundredStepsThenAllInPlace|codeExpanded=false|previewExpanded=true|previewHeight=400}}
"
Class {
	#name : #GtLSessionChatWorkElement,
	#superclass : #BrVerticalPane,
	#instVars : [
		'turn',
		'chatElement',
		'state',
		'shownSteps',
		'stepSignatures',
		'allSteps',
		'isSliceQueued'
	],
	#category : #'Gt4Llm-AgentSessions-UI-Chat'
}

{ #category : #layout }
GtLSessionChatWorkElement class >> inputMinWidthOf: anInputText [
	"The width the input of a tool call's line keeps before the badge and the flags give way: its own width up to six characters, as the chat's text is about seven points wide a character."

	^ (anInputText size min: 6) * 7
]

{ #category : #layout }
GtLSessionChatWorkElement class >> partMinWidth [
	"The narrowest a badge or a flag of a tool call's line gets: a few characters and the ellipsis."

	^ 40
]

{ #category : #accessing }
GtLSessionChatWorkElement class >> rowHeight [
	"The least height of a row of the work, which holds a tool's badge, its input in the chat's text and a Sub-agent button; the work's line is at least as high. A row grows with a larger font."

	^ 20
]

{ #category : #accessing }
GtLSessionChatWorkElement class >> sliceSize [
	"How many rows Show all adds in its first frame (showNextSlice)."

	^ 50
]

{ #category : #layout }
GtLSessionChatWorkElement class >> widthsOf: theNaturalWidths within: aRoom [
	"The widths of parts whose whole widths are theNaturalWidths in aRoom: their whole widths when they fit; else the widest give way first, each down to partMinWidth at least: the parts narrower than a common cap keep their width, the others get the cap."

	| aCount theSorted aLeft aCap |
	(theNaturalWidths inject: 0 into: [ :aSum :each | aSum + each ]) <= aRoom
		ifTrue: [ ^ theNaturalWidths asArray ].
	theSorted := theNaturalWidths asSortedCollection asArray.
	aLeft := aRoom.
	aCount := theSorted size.
	aCap := self partMinWidth.
	theSorted
		do: [ :each | 
			each * aCount <= aLeft
				ifTrue: [ aLeft := aLeft - each.
					aCount := aCount - 1 ]
				ifFalse: [ aCap := (aLeft / aCount) floor max: self partMinWidth.
					^ theNaturalWidths asArray collect: [ :aWidth | aWidth min: aCap ] ] ].
	^ theNaturalWidths asArray collect: [ :aWidth | aWidth min: aCap ]
]

{ #category : #private }
GtLSessionChatWorkElement >> badgeKindOf: aToolCall [
	"How the call ended for its badge: #failed, #running, #done when it completed, else #neutral (no result yet, rejected or interrupted)."

	aToolCall isError ifTrue: [ ^ #failed ].
	(self isRunning: aToolCall) ifTrue: [ ^ #running ].
	^ (#('done' 'completed') includes: aToolCall status)
		ifTrue: [ #done ]
		ifFalse: [ #neutral ]
]

{ #category : #accessing }
GtLSessionChatWorkElement >> chatElement: aChatElement [
	chatElement := aChatElement
]

{ #category : #building }
GtLSessionChatWorkElement >> fitPartsOf: aLine [
	"Gives the badge and the flags of a tool call's line their whole width when the line has room for them and a few characters of the input (inputMinWidthOf:), the room between the status and the flags left out; else they share what is left (widthsOf:within:) and end with an ellipsis. Nothing changes while the widths stay the same, so that the line asks for no layout of its own."

	| theParts theNaturals aFixed aRoom theWidths |
	theParts := aLine userData at: #chatShrinkableParts ifAbsent: [ ^ self ].
	theNaturals := theParts
			collect: [ :each | each userData at: #chatNaturalWidth ifAbsent: [ ^ self ] ].
	aFixed := aLine children
			inject: 0
			into: [ :aSum :each | 
				aSum + each margin width
					+ (((theParts includes: each)
							or: [ each == (aLine userData at: #chatInput)
									or: [ each == (aLine userData at: #chatFiller ifAbsent: [ nil ]) ] ])
							ifTrue: [ 0 ]
							ifFalse: [ each width ]) ].
	aRoom := aLine width - aFixed - (aLine userData at: #chatInputMinWidth).
	theWidths := self class widthsOf: theNaturals within: aRoom.
	theParts
		with: theWidths
		do: [ :aPart :aWidth | 
			self
				give: aPart
				theWidth: aWidth
				of: (aPart userData at: #chatNaturalWidth) ]
]

{ #category : #layout }
GtLSessionChatWorkElement >> give: aPart theWidth: aWidth of: aNaturalWidth [
	aWidth >= (aNaturalWidth - 0.5)
		ifTrue: [ aPart constraints horizontal resizer isFitContent
				ifFalse: [ aPart hFitContent ].
			^ self ].
	(aPart constraints horizontal resizer isExact
		and: [ (aPart width - aWidth) abs < 0.5 ]) ifTrue: [ ^ self ].
	aPart hExact: aWidth
]

{ #category : #testing }
GtLSessionChatWorkElement >> hasStepsToShow [
	"Whether rows of the steps Show all asked for are still to be added (showNextSlice)."

	^ allSteps notNil and: [ shownSteps size < allSteps size ]
]

{ #category : #initialization }
GtLSessionChatWorkElement >> initialize [
	"The rows are as high as the work's summary line and have no cell spacing, which a linear layout puts before the first row too: the triangle stays on the first line when the work expands."

	super initialize.
	self
		hMatchParent;
		vFitContent;
		padding: (BlInsets left: 4)
]

{ #category : #testing }
GtLSessionChatWorkElement >> isRunning: aToolCall [
	"Whether aToolCall runs: the agent works on its turn, and neither its result nor its task's notification came."

	^ state notNil
		and: [ state isWorking
				and: [ aToolCall result isNil and: [ aToolCall notification isNil ] ] ]
]

{ #category : #private }
GtLSessionChatWorkElement >> markedRow: anElement of: anItem [
	"A step on a branch that a rewind or a retry left, when the chat shows the left branches: its text in the grey of a left part and a left mark after it, so that its input and its status stay in line with the other rows."

	| anInput |
	turn chat includesLeftBranches ifFalse: [ ^ anElement ].
	(turn chat isOnLatestBranch: anItem) ifTrue: [ ^ anElement ].
	anInput := (anElement query // #'session-chat-step-input') anyOne.
	anInput aptitude foreground: GtLSessionChatElement captionColor.
	anInput parent
		addChild: ((GtLSessionChatElement newCaption: GtLSessionChat leftMark)
				id: #'session-chat-left-mark';
				margin: (BlInsets left: 6);
				yourself)
		at: (anInput parent childIndexOf: anInput) + 1.
	^ anElement
]

{ #category : #private }
GtLSessionChatWorkElement >> newBadgeOf: aToolCall [
	"The tool's name in a badge, on the colour of how the call ended, as the other chats of gt4llm show a call."

	^ (GtLSessionChatBadgeElement new text: aToolCall displayName)
		id: #'session-chat-tool-name';
		kind: (self badgeKindOf: aToolCall);
		yourself
]

{ #category : #building }
GtLSessionChatWorkElement >> newExtraElementOf: anExtra [
	"The element of what a chat's run adds to a tool call's row (a GtLSessionChatToolCallExtra): a flag as a small coloured label that ends with an ellipsis when the line has no room for it (fitPartsOf:), its whole label as the tooltip; a button as a tiny icon button with the label as its tooltip. An element given as it is stays as it is."

	| anElement |
	(anExtra isKindOf: BlElement) ifTrue: [ ^ anExtra ].
	anElement := anExtra isButton
			ifTrue: [ BrButton new
					aptitude: BrGlamorousButtonWithIconAptitude - BrGlamorousButtonExteriorAptitude;
					icon: anExtra icon;
					label: anExtra label;
					beTinySize;
					when: BlClickEvent do: [ :anEvent | anEvent consumed: true ];
					action: anExtra action;
					yourself ]
			ifFalse: [ (GtLSessionChatElement
					newLabel: anExtra label
					color: anExtra color)
					hFitContentLimited;
					addAptitude: (BrGlamorousWithLabelTooltipAptitude new text: anExtra label);
					yourself ].
	anExtra id ifNotNil: [ :anId | anElement id: anId ].
	^ anElement
]

{ #category : #building }
GtLSessionChatWorkElement >> newRowOf: aStep [
	^ self markedRow: (aStep accept: self) of: aStep
]

{ #category : #private }
GtLSessionChatWorkElement >> newRowWith: theElements [
	"A row of the work, its elements six points apart, at least rowHeight high. A margin and not cell spacing, which a linear layout puts before the first element too: the row starts where the work's summary line does, just after the triangle."

	theElements allButFirst do: [ :each | each margin: (BlInsets left: 6) ].
	^ BrHorizontalPane new
		hMatchParent;
		vFitContent;
		constraintsDo: [ :c | c minHeight: self class rowHeight ];
		alignCenterLeft;
		addChildren: theElements;
		yourself
]

{ #category : #building }
GtLSessionChatWorkElement >> newShowAllButtonOf: theWork [
	^ BrButton new
		aptitude: BrGlamorousButtonWithLabelAptitude new;
		beSmallSize;
		id: #'session-chat-show-all-steps';
		margin: (BlInsets top: 2 bottom: 2);
		label: 'Show all (' , theWork size printString , ' steps)';
		action: [ self showAll ]
]

{ #category : #building }
GtLSessionChatWorkElement >> newStatusOf: aToolCall [
	^ (GtLSessionChatElement
		newLabel: (self statusOf: aToolCall)
		color: (aToolCall isError
				ifTrue: [ BrGlamorousColors errorBorderColor ]
				ifFalse: [ GtLSessionChatElement captionColor ]))
		id: #'session-chat-tool-status';
		yourself
]

{ #category : #private }
GtLSessionChatWorkElement >> newStepRowOf: aStep [
	| aKindAndText aRow |
	aKindAndText := GtLSessionChatStepLine kindAndTextOf: aStep.
	aRow := self
			newRowWith: {(GtLSessionChatBadgeElement new text: aKindAndText key)
						id: #'session-chat-step-kind'.
					(GtLSessionChatElement newLineLabel: aKindAndText value)
						hMatchParent;
						id: #'session-chat-step-input';
						yourself}.
	aRow
		when: BlClickEvent
		do: [ :anEvent | 
			anEvent consumed: true.
			aRow phlow spawnObject: aStep ].
	^ aRow
]

{ #category : #building }
GtLSessionChatWorkElement >> newSubagentButtonOf: aToolCall [
	"One button to what the call started, however many: an Agent or Task call's sub-agent opens as its own chat; a Workflow call's several open in the call, whose Sub-agents view lists them with what each used, so that a row has room for its call with many sub-agents as with one. The label says how many, and while the call runs, that they are those found so far; when the file is gone after the call ended (Claude Code removes old sub-agents' files), it says so and opens the call, which shows what the sub-agent was asked."

	^ BrButton new
		aptitude: BrGlamorousButtonWithLabelAptitude new;
		beSmallSize;
		id: #'session-chat-subagent';
		label: (self subagentButtonLabelOf: aToolCall);
		action: [ :aButton | self openSubagentsOf: aToolCall from: aButton ]
]

{ #category : #building }
GtLSessionChatWorkElement >> newToolCallLineOf: aToolCall [
	"The badge with the tool's name, the input in the chat's text, the status small and grey just after it, red when the call failed, then, at the right end, what the chat's run adds to the call (newExtraElementOf:), so that the status is in the same place after its input with or without a flag. Each part has its whole width while the line has room; when it does not, the input gives way first, down to a few characters, then the badge and the flags, each ending with an ellipsis (fitPartsOf:)."

	| aBadge anInput aFiller theFlags theElements aLine |
	aBadge := (self newBadgeOf: aToolCall) hFitContent.
	anInput := (GtLSessionChatElement newLineLabel: aToolCall inputSummary)
			hFitContentLimited;
			id: #'session-chat-step-input';
			yourself.
	theFlags := OrderedCollection new.
	theElements := OrderedCollection
			with: aBadge
			with: anInput
			with: (self newStatusOf: aToolCall)
			with: (aFiller := BlElement new
						constraintsDo: [ :c | 
							c horizontal matchParent.
							c vertical exact: 0 ];
						yourself).
	(turn chat run extrasOfToolCall: aToolCall)
		do: [ :each | 
			| anElement |
			anElement := self newExtraElementOf: each.
			((each isKindOf: BlElement) or: [ each isButton ])
				ifFalse: [ theFlags add: anElement hFitContent ].
			theElements add: anElement ].
	aLine := self newRowWith: theElements.
	aLine userData
		at: #chatShrinkableParts
			put: (OrderedCollection with: aBadge withAll: theFlags);
		at: #chatInput put: anInput;
		at: #chatFiller put: aFiller;
		at: #chatInputMinWidth
			put: (self class inputMinWidthOf: aToolCall inputSummary).
	aLine
		when: BlElementExtentChangedEvent
		do: [ :anEvent | self fitPartsOf: aLine ].
	(aLine userData at: #chatShrinkableParts)
		do: [ :each | 
			each
				when: BlElementExtentChangedEvent
				do: [ :anEvent | self noteNaturalWidthOf: each in: aLine ] ].
	^ aLine
]

{ #category : #layout }
GtLSessionChatWorkElement >> noteNaturalWidthOf: aPart in: aLine [
	"A part that fits its content has its whole width: I keep it, to give it back when the line has room again."

	aPart constraints horizontal resizer isFitContent ifFalse: [ ^ self ].
	aPart userData at: #chatNaturalWidth put: aPart width.
	self fitPartsOf: aLine
]

{ #category : #actions }
GtLSessionChatWorkElement >> openSubagentsOf: aToolCall from: aButton [
	| theSubagents |
	theSubagents := turn chat critical: [ aToolCall subagents ].
	aButton phlow
		spawnObject: (theSubagents size = 1
				ifTrue: [ turn chat prepared: theSubagents first ]
				ifFalse: [ aToolCall ])
]

{ #category : #private }
GtLSessionChatWorkElement >> removeRows [
	self removeChildren.
	shownSteps := OrderedCollection new.
	stepSignatures := OrderedCollection new
]

{ #category : #private }
GtLSessionChatWorkElement >> removeShowAllButton [
	self
		childNamed: #'session-chat-show-all-steps'
		ifFound: [ :aButton | aButton removeFromParent ]
		ifNone: [  ]
]

{ #category : #accessing }
GtLSessionChatWorkElement >> rowLimit [
	^ 100
]

{ #category : #building }
GtLSessionChatWorkElement >> show: aStep at: anIndex [
	"The row of aStep at anIndex: added after the rows, kept when it shows the same step with the same signature, else built again."

	| aSignature |
	aSignature := self signatureOfStep: aStep.
	anIndex > shownSteps size
		ifTrue: [ self addChild: (self newRowOf: aStep).
			shownSteps add: aStep.
			stepSignatures add: aSignature.
			^ self ].
	((shownSteps at: anIndex) == aStep
		and: [ (stepSignatures at: anIndex) = aSignature ]) ifTrue: [ ^ self ].
	self
		removeChildAt: anIndex;
		addChild: (self newRowOf: aStep) at: anIndex.
	shownSteps at: anIndex put: aStep.
	stepSignatures at: anIndex put: aSignature
]

{ #category : #actions }
GtLSessionChatWorkElement >> showAll [
	"Adds the rows of the other steps after the first rowLimit, in the same rows (showAllOf:), and keeps that the user asked so, for when the turn is shown again."

	chatElement ifNotNil: [ :anElement | anElement showAllWorkOf: turn ].
	self showAllOf: (turn chat critical: [ turn work ])
]

{ #category : #building }
GtLSessionChatWorkElement >> showAllOf: theWork [
	"All the steps, in the same rows as the first rowLimit: the rows shown stay, and the others are added after them, a slice each frame (showNextSlice), so that the reader stays where they are, every step is a row in its file's order, and no frame waits for the rows of a long work. Shown again as the work grows, the rows shown stay and those of the steps that came are added."

	self removeShowAllButton.
	shownSteps ifNil: [ self removeRows ].
	allSteps := theWork.
	self showSteps: (theWork first: (shownSteps size min: theWork size)).
	self showNextSlice
]

{ #category : #building }
GtLSessionChatWorkElement >> showNextSlice [
	"Adds the rows of the next slice of all the steps (showAllOf:), under the chat's lock, as a row reads its call (GtLSessionChat>>#critical:), and asks for the next slice in the next frame while steps are left. A slice is sliceSize rows, or as many rows as Show all added already when they are more, so that a long work takes few frames, each laying out the rows once."

	| aFirst aLast |
	allSteps ifNil: [ ^ self ].
	aFirst := shownSteps size + 1.
	aLast := aFirst + (self class sliceSize max: shownSteps size - self rowLimit)
			- 1 min: allSteps size.
	turn chat
		critical: [ aFirst
				to: aLast
				do: [ :anIndex | self show: (allSteps at: anIndex) at: anIndex ] ].
	(shownSteps size < allSteps size and: [ isSliceQueued ~~ true ])
		ifFalse: [ ^ self ].
	isSliceQueued := true.
	self
		enqueueTask: (BlTaskAction new
				action: [ isSliceQueued := false.
					self showNextSlice ])
]

{ #category : #building }
GtLSessionChatWorkElement >> showRowsOf: theWork [
	"The first rowLimit steps, each row kept while its step and its signature stay, then the button that shows them all."

	shownSteps ifNil: [ self removeRows ].
	allSteps := nil.
	self removeShowAllButton.
	self showSteps: (theWork first: (theWork size min: self rowLimit)).
	theWork size > self rowLimit
		ifTrue: [ self
				addChild: (self newShowAllButtonOf: theWork)
				as: #'session-chat-show-all-steps' ]
]

{ #category : #building }
GtLSessionChatWorkElement >> showSteps: theSteps [
	"Shows theSteps, one row each in their order, and removes the rows after them."

	theSteps withIndexDo: [ :aStep :anIndex | self show: aStep at: anIndex ].
	[ shownSteps size > theSteps size ]
		whileTrue: [ self removeChildAt: shownSteps size.
			shownSteps removeLast.
			stepSignatures removeLast ]
]

{ #category : #private }
GtLSessionChatWorkElement >> signatureOfStep: aStep [
	"What the row of aStep shows that can change: whether a rewind or a retry left it, when the chat shows the left branches, and of a tool call, how it ended or that it runs, what it started and the version of what the run adds."

	| isLeft |
	isLeft := turn chat includesLeftBranches
			and: [ (turn chat isOnLatestBranch: aStep) not ].
	(aStep isKindOf: GtLSessionChatToolCall) ifFalse: [ ^ isLeft ].
	^ {isLeft.
		aStep status.
		self isRunning: aStep.
		aStep notification notNil.
		aStep subagentLink notNil.
		turn chat run version}
]

{ #category : #accessing }
GtLSessionChatWorkElement >> state: aTurnState [
	"What my turn's chat said of it: while the agent works on the turn, its calls without a result run."

	state := aTurnState
]

{ #category : #private }
GtLSessionChatWorkElement >> statusOf: aToolCall [
	"How the call ended, or that it runs, with how long it took when that was a second or more."

	| aStatus |
	aStatus := (self isRunning: aToolCall)
			ifTrue: [ 'running' ]
			ifFalse: [ aToolCall status ].
	^ (GtLSessionChatTurn textOfDuration: aToolCall duration)
		ifEmpty: [ aStatus ]
		ifNotEmpty: [ :aText | aStatus , ' · ' , aText ]
]

{ #category : #building }
GtLSessionChatWorkElement >> subagentButtonLabelOf: aToolCall [
	"How many sub-agents the call started, as their files show them (GtLSessionChatToolCall>>#subagents). While the call runs (GtLSessionChatToolCall>>#isRunning), a Workflow call's are those found so far, and a call with none found yet says that it runs; a call that ended with none says that its file is gone."

	| aCount |
	aCount := aToolCall subagents size.
	aCount = 0
		ifTrue: [ aToolCall isRunning ifFalse: [ ^ 'Sub-agent: file gone' ].
			^ aToolCall name = 'Workflow'
				ifTrue: [ 'Sub-agents: running' ]
				ifFalse: [ 'Sub-agent: running' ] ].
	aToolCall isRunningWorkflow
		ifTrue: [ ^ 'Sub-agents: ' , aCount printString , ' so far' ].
	^ aCount = 1
		ifTrue: [ 'Sub-agent' ]
		ifFalse: [ 'Sub-agents: ' , aCount printString ]
]

{ #category : #accessing }
GtLSessionChatWorkElement >> turn: aTurn [
	"Shows the first rowLimit steps of aTurn's work, then a button that adds the others after them; all of them when the user asked so before. Shown again for the same turn, as its work grows, I keep the rows whose steps show what they have (signatureOfStep:), and build only the others and the rows of the steps that came."

	| theWork |
	aTurn == turn
		ifFalse: [ self removeChildren.
			shownSteps := nil.
			allSteps := nil ].
	turn := aTurn.
	theWork := aTurn work.
	(chatElement notNil and: [ chatElement showsAllWorkOf: aTurn ])
		ifTrue: [ ^ self showAllOf: theWork ].
	self showRowsOf: theWork
]

{ #category : #visiting }
GtLSessionChatWorkElement >> visitEntry: anEntry [
	"A step that is no tool call: its kind in a badge, then its text (GtLSessionChatStepLine)."

	^ self newStepRowOf: anEntry
]

{ #category : #visiting }
GtLSessionChatWorkElement >> visitToolCall: aToolCall [
	"As the ACP chat's tool line (newToolCallLineOf:), with the button of the sub-agent a call started on the line below, so that in a narrow pane the input keeps its width and the button is not cut. A click opens the call as the chat's run gives it."

	| aRow |
	aRow := self newToolCallLineOf: aToolCall.
	aToolCall startsSubagent
		ifTrue: [ aRow := BrVerticalPane new
					hMatchParent;
					vFitContent;
					addChild: aRow;
					addChild: ((self newSubagentButtonOf: aToolCall)
							margin: (BlInsets bottom: 2);
							yourself);
					yourself ].
	aRow id: #'session-chat-tool-call'.
	aRow
		when: BlClickEvent
		do: [ :anEvent | 
			anEvent consumed: true.
			aRow phlow
				spawnObject: (turn chat critical: [ turn chat run toolCallToOpen: aToolCall ]) ].
	^ aRow
]
