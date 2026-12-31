"
I show a {{gtClass:GtLSessionChat}}: a line with the number of turns and tool calls, a toggle that shows what a rewind or a retry left (when the file has such branches): my own choice, the turns of my chat's companion ({{gtMethod:GtLSessionChatElement>>#shownChat}}, {{gtMethod:GtLSessionChat>>#withLeftBranches:}}), so that the chat and the other elements on it keep theirs, a button to the last turn, and the turns in a list that builds only the turns in view, one {{gtClass:GtLSessionChatTurnElement}} each, so that a session of thousands of turns opens as fast as a short one. A chat without turns says why ({{gtMethod:GtLSessionChat>>#noticeText}}).

A consumer that grows my chat sends me {{gtMethod:GtLSessionChatElement>>#update}}: I add the turns that came and bind again only the turns in view whose shown parts changed ({{gtMethod:GtLSessionChatElement>>#signatureOf:}}). Following is decided when content arrives, as in the ACP chat: when the end was in view just before the update ({{gtMethod:GtLSessionChatElement>>#wasAtTheEndBeforeTheChange}}), I show the end again ({{gtMethod:GtLSessionChatElement>>#showTheEnd}}), also when only the last turn grew, through the layouts that the new content needs until the end is reached, and then I stop. No follow state is kept between updates, so whatever moved the view before (an expand, a scrollbar seek, the wheel) counts only by where it left the view: a user who is not at the end stays where they are, and the Last turn button, a resize that keeps the end in view and a prompt sent from a composer show the end again. A bound turn keeps its prompt's card and the rows of its open work that did not change. I read the chat under its lock ({{gtMethod:GtLSessionChatElement>>#critical:}}).

Answers and prompts are styled as Markdown, as the other chats of gt4llm style them, by {{gtMethod:GtLSessionChatElement class>>#styledTextOf:}}. The list binds a turn again each time it scrolls into view: I keep the styled text of each section of a turn, by the turn's key and the section, only its last one ({{gtMethod:GtLSessionChatElement>>#styledTextOf:key:}}), so that a growing answer does not leave each of its versions behind, and which sections of a turn the user expanded or collapsed, by the turn's key ({{gtMethod:GtLSessionChatElement>>#isSection:expandedIn:}}), so that a text is styled once while it does not change and a turn stays as the user left it, also after an update.

{{gtExample:GtLSessionChatElementExamples>>#chatShowsATurnPerPrompt|codeExpanded=false|previewExpanded=true|previewHeight=450}}
"
Class {
	#name : #GtLSessionChatElement,
	#superclass : #BrVerticalPane,
	#instVars : [
		'chat',
		'includesLeftBranches',
		'summaryLabel',
		'emptyLabel',
		'leftBranchesToggle',
		'list',
		'styledTexts',
		'sectionExpansions',
		'isReachingTheEnd',
		'isEndScrollQueued',
		'wasAtTheEndAfterLayout',
		'endScrollsInARow'
	],
	#category : #'Gt4Llm-AgentSessions-UI-Chat'
}

{ #category : #building }
GtLSessionChatElement class >> captionColor [
	"The grey of captions, steps and events: secondary, still readable, and not the grey of what is disabled, since the work summary can be clicked."

	^ BrGlamorousColors fadedTextColor
]

{ #category : #accessing }
GtLSessionChatElement class >> endScrollsInARowLimit [
	"The most scrolls to the end in a row whose layout still leaves something below the end; past it I stop reaching it, so that rows that never settle cannot keep the list scrolling."

	^ 50
]

{ #category : #accessing }
GtLSessionChatElement class >> endTolerance [
	"The height below the last turn, in pixels, that still counts as the end being in view: a remainder of the sub-pixel layout."

	^ 1
]

{ #category : #building }
GtLSessionChatElement class >> newCaption: aString [
	"A small grey label, for the captions and the statuses of a chat."

	^ self newLabel: aString color: self captionColor
]

{ #category : #styling }
GtLSessionChatElement class >> newLabel: aString color: aColor [
	"A one-line label in aColor, small, as a caption: cut with an ellipsis when it is wider than its place."

	^ BrLabel new
		aptitude: (GtLSessionChatEllipsisLabelAptitude new foreground: aColor);
		beSmallSize;
		text: aString;
		yourself
]

{ #category : #styling }
GtLSessionChatElement class >> newLineLabel: aText [
	"A one-line label in the chat's text, cut with an ellipsis when it is wider than its place."

	^ BrLabel new
		aptitude: GtLSessionChatEllipsisLabelAptitude new;
		text: aText;
		yourself
]

{ #category : #styling }
GtLSessionChatElement class >> styledTextOf: aString [
	"aString styled as Markdown, as the chats of gt4llm style their messages (GtLMessageStyler); as plain text when styling fails, so that one answer cannot break the chat."

	^ [ GtLMessageStyler new privateStyle: aString asRopedText ]
		on: Error
		do: [ :anError | aString asRopedText ]
]

{ #category : #private }
GtLSessionChatElement >> boundTurnElements [
	"The rows the list has bound now, which are those in view."

	^ (list childNamed: #scrollable) children
		select: [ :each | (each isKindOf: GtLSessionChatTurnElement) and: [ each turn notNil ] ]
]

{ #category : #accessing }
GtLSessionChatElement >> chat [
	^ chat
]

{ #category : #accessing }
GtLSessionChatElement >> chat: aChat [
	"Shows aChat from its first turn, with or without what a rewind or a retry left as aChat does; what the user expanded or collapsed in another chat is forgotten, and so is a pending scroll to the end. A consumer that shows a growing chat at its end sends showTheEnd."

	chat := aChat.
	isReachingTheEnd := false.
	wasAtTheEndAfterLayout := nil.
	includesLeftBranches := aChat includesLeftBranches.
	styledTexts removeAll.
	sectionExpansions removeAll.
	self updateHeader.
	list items: (self critical: [ self shownChat shownTurns ]) asOrderedCollection
]

{ #category : #accessing }
GtLSessionChatElement >> critical: aBlock [
	"Reads my chat under its lock (GtLSessionChat>>#critical:): what grows it may run in another process."

	^ chat critical: aBlock
]

{ #category : #scrolling }
GtLSessionChatElement >> heightBelowTheEnd [
	"How far the bottom of the last turn is below the bottom of my list, when the last turn is bound; else nil."

	| aLast aBottom |
	aLast := self boundTurnElements
			detect: [ :each | each turn == list items last ]
			ifNone: [ ^ nil ].
	aBottom := self scrollable bounds inSpace bottom
			- self scrollable padding bottom.
	^ aLast bounds inSpace bottom - aBottom
]

{ #category : #accessing }
GtLSessionChatElement >> includesLeftBranches [
	"Whether I show what a rewind or a retry left (my Left branches toggle)."

	^ includesLeftBranches
]

{ #category : #initialization }
GtLSessionChatElement >> initialize [
	super initialize.
	self
		matchParent;
		cellSpacing: 4.
	styledTexts := Dictionary new.
	sectionExpansions := Dictionary new.
	isEndScrollQueued := false.
	summaryLabel := (self class newCaption: '') id: #'session-chat-summary'.
	emptyLabel := (BrLabel new
			aptitude: BrGlamorousLabelAptitude new;
			text: '')
			id: #'session-chat-empty-reason';
			margin: (BlInsets all: 10);
			visibility: BlVisibility gone.
	leftBranchesToggle := self newLeftBranchesToggle.
	list := self newList.
	self addChild: self newHeader as: #'session-chat-header'.
	self addChild: emptyLabel.
	self addChild: list.
	self initializeFollowing
]

{ #category : #initialization }
GtLSessionChatElement >> initializeFollowing [
	"I keep the end in view only when content comes while the user sees the end, as the ACP chat does (GtLACPChatElement>>#updateMessages): an update that comes then shows the end (showTheEnd), and I keep it in view on the rows as the next layouts measure them, also when a row grows a frame later, until the user scrolls up or presses the mouse in the list, its scrollbar too, which the filter sees before a row or the scrollbar takes the press (onListLayoutDone). A new size of the list keeps the end in view when it was (onListResized). A layout the user caused (an expand, a click, a scroll) does not move the list."

	self scrollable
		when: BlElementLayoutComputedEvent do: [ :anEvent | self onListLayoutDone ];
		when: BlElementExtentChangedEvent do: [ :anEvent | self onListResized ];
		when: BlElementScrolledEvent
			do: [ :anEvent | self onScrolledBy: anEvent delta ].
	list
		addEventFilterOn: BlMouseDownEvent
		do: [ :anEvent | self stopReachingTheEnd ]
]

{ #category : #scrolling }
GtLSessionChatElement >> isAtTheEnd [
	"Whether the user sees the end of my list: it cannot scroll down, or what is left below the last turn is less than a pixel (endTolerance), as the ACP chat decides to follow its messages. Before the list showed anything, it is."

	list items ifEmpty: [ ^ true ].
	self scrollable canScrollDown ifFalse: [ ^ true ].
	^ (self heightBelowTheEnd ifNil: [ ^ false ]) <= self class endTolerance
]

{ #category : #private }
GtLSessionChatElement >> isPrefix: theShown of: theTurns [
	theShown size <= theTurns size ifFalse: [ ^ false ].
	theShown
		withIndexDo: [ :each :anIndex | each == (theTurns at: anIndex) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : #scrolling }
GtLSessionChatElement >> isReachingTheEnd [
	"Whether I keep the end of my list in view after each layout: since showTheEnd, until the user scrolls up or clicks in the list."

	^ isReachingTheEnd == true
]

{ #category : #testing }
GtLSessionChatElement >> isSection: aName expandedIn: aTurn [
	"Whether the section aName (#prompt, #work, #answer) of aTurn is expanded: as the user left it, else as a turn shows it at first. Kept by the turn's key, so that a turn the chat built again from the same entries stays as the user left it."

	^ (sectionExpansions at: aTurn key ifAbsent: [ Dictionary new ])
		at: aName
		ifAbsent: [ GtLSessionChatTurnElement isSectionExpandedByDefault: aName ]
]

{ #category : #accessing }
GtLSessionChatElement >> list [
	^ list
]

{ #category : #building }
GtLSessionChatElement >> newHeader [
	^ BrHorizontalPane new
		hMatchParent;
		vFitContent;
		alignCenterLeft;
		cellSpacing: 6;
		padding: (BlInsets left: 10 right: 10);
		addChild: summaryLabel;
		addChild: (BrFrame new
				hMatchParent;
				vExact: 0);
		addChild: leftBranchesToggle;
		addChild: (BrButton new
				aptitude: BrGlamorousButtonWithLabelAptitude new;
				beSmallSize;
				id: #'session-chat-last-turn';
				label: 'Last turn';
				action: [ self showTheEnd ]);
		yourself
]

{ #category : #building }
GtLSessionChatElement >> newLeftBranchesToggle [
	^ BrToggle new
		aptitude: BrGlamorousButtonWithLabelAptitude + BrGlamorousToggleBackgroundAptitude;
		beSmallSize;
		id: #'session-chat-left-branches';
		label: 'Left branches';
		visibility: BlVisibility gone;
		when: BrToggleActivatedEvent do: [ :anEvent | self showLeftBranches: true ];
		when: BrToggleDeactivatedEvent
			do: [ :anEvent | self showLeftBranches: false ]
]

{ #category : #building }
GtLSessionChatElement >> newList [
	^ BrSimpleList new
		matchParent;
		id: #'session-chat-turns';
		itemStencil: [ GtLSessionChatTurnElement new chatElement: self ];
		itemDataBinder: [ :anElement :aTurn | anElement turn: aTurn ];
		yourself
]

{ #category : #scrolling }
GtLSessionChatElement >> onListLayoutDone [
	"After a layout, the rows have their real heights. While I keep the end in view (showTheEnd), I scroll on in the next frame when the list can still scroll down, also when a row grew after a layout that showed the end; a layout at the end ends a series of such scrolls, and a series longer than endScrollsInARowLimit stops reaching the end. I note whether the end is in view, for a new size of the list (onListResized)."

	wasAtTheEndAfterLayout := self isAtTheEnd.
	self isReachingTheEnd ifFalse: [ ^ self ].
	self scrollable canScrollDown ifFalse: [ ^ endScrollsInARow := 0 ].
	(endScrollsInARow ifNil: [ 0 ]) >= self class endScrollsInARowLimit
		ifTrue: [ ^ self stopReachingTheEnd ].
	isEndScrollQueued == true ifTrue: [ ^ self ].
	isEndScrollQueued := true.
	self
		enqueueTask: (BlTaskAction new
				action: [ isEndScrollQueued := false.
					self scrollFurtherToTheEnd ])
]

{ #category : #scrolling }
GtLSessionChatElement >> onListResized [
	"A pane made wider, narrower, taller or shorter keeps the end in view when the last layout showed it."

	(wasAtTheEndAfterLayout == true and: [ list items notEmpty ])
		ifTrue: [ self showTheEnd ]
]

{ #category : #scrolling }
GtLSessionChatElement >> onScrolledBy: aPoint [
	"A scroll up stops reaching the end; after any scroll I note whether the end is in view."

	aPoint y < 0 ifTrue: [ self stopReachingTheEnd ].
	wasAtTheEndAfterLayout := self isAtTheEnd
]

{ #category : #scrolling }
GtLSessionChatElement >> scrollFurtherToTheEnd [
	"Scrolls down by up to twice my list's height, on the rows as they are laid out; the list stops at its end."

	(self isReachingTheEnd and: [ self scrollable canScrollDown ])
		ifFalse: [ ^ self ].
	endScrollsInARow := (endScrollsInARow ifNil: [ 0 ]) + 1.
	self scrollable scrollBy: 0 @ (self scrollable height * 2 max: 100)
]

{ #category : #scrolling }
GtLSessionChatElement >> scrollToLastTurn [
	"Shows the start of the last turn."

	list items ifNotEmpty: [ :theTurns | list scrollToIndex: theTurns size ]
]

{ #category : #actions }
GtLSessionChatElement >> scrollToTheEnd [
	"Shows the end of the list: the end of the last turn at the bottom, however high it grew."

	list items
		ifNotEmpty: [ :theTurns | 
			list
				scrollToIndex: theTurns size
				snap: BlInfiniteSnapToEndStrategy new
				smooth: false ]
]

{ #category : #private }
GtLSessionChatElement >> scrollable [
	^ list childNamed: #scrollable
]

{ #category : #actions }
GtLSessionChatElement >> section: aName of: aTurn expanded: aBoolean [
	"Keeps whether the user expanded or collapsed a section of aTurn, so that its row shows it so when it is bound again."

	(sectionExpansions at: aTurn key ifAbsentPut: [ Dictionary new ])
		at: aName
		put: aBoolean
]

{ #category : #actions }
GtLSessionChatElement >> showAllWorkOf: aTurn [
	(sectionExpansions at: aTurn key ifAbsentPut: [ Dictionary new ])
		at: #allWork
		put: true
]

{ #category : #actions }
GtLSessionChatElement >> showLeftBranches: aBoolean [
	"Shows the turns with the branches a rewind or a retry left, or without them: those of my chat's companion (shownChat), without changing my chat, so that its other views keep theirs; the sections stay as the user left them."

	includesLeftBranches = aBoolean ifTrue: [ ^ self ].
	includesLeftBranches := aBoolean.
	self updateHeader.
	list items: (self critical: [ self shownChat shownTurns ]) asOrderedCollection
]

{ #category : #scrolling }
GtLSessionChatElement >> showTheEnd [
	"Shows the end of my list and keeps it in view while the rows get their real heights in the next layouts, until the user scrolls up or clicks in the list (onListLayoutDone)."

	isReachingTheEnd := true.
	endScrollsInARow := 0.
	self scrollToTheEnd
]

{ #category : #accessing }
GtLSessionChatElement >> shownChat [
	"The chat whose turns I show: my chat, or its companion with or without the left branches, as my Left branches toggle says (GtLSessionChat>>#withLeftBranches:). I change neither."

	^ chat withLeftBranches: includesLeftBranches
]

{ #category : #testing }
GtLSessionChatElement >> showsAllWorkOf: aTurn [
	"Whether the user asked to see all the steps of aTurn's work (GtLSessionChatWorkElement>>#showAll)."

	^ (sectionExpansions at: aTurn key ifAbsent: [ ^ false ])
		at: #allWork
		ifAbsent: [ false ]
]

{ #category : #accessing }
GtLSessionChatElement >> signatureOf: aTurn [
	"What the row of aTurn shows, so that update binds it again only when that changed: how many entries, usages and ended calls it has, its end, whether it is on the latest branch, its state with its duration, which goes on while the agent works, and the version of what the chat's run adds to it (GtLSessionChatRun>>#version)."

	^ self
		critical: [ | aState aChat |
			aChat := aTurn chat.
			aState := aChat stateOf: aTurn.
			{aTurn items size.
				aTurn usages size.
				aTurn toolCalls count: [ :each | each result notNil ].
				aTurn toolCalls
					count: [ :each | each notification notNil or: [ each subagentLink notNil ] ].
				aTurn turnEnd notNil.
				aTurn isInterrupted.
				aTurn isOnLatestBranch.
				aState.
				aState durationTextOf: aTurn.
				aChat run version} ]
]

{ #category : #scrolling }
GtLSessionChatElement >> stopReachingTheEnd [
	"The user moved the list (a scroll up, a click in it): I no longer keep its end in view, until the next showTheEnd."

	isReachingTheEnd := false
]

{ #category : #styling }
GtLSessionChatElement >> styledTextOf: aString key: aKey [
	"aString styled as Markdown, styled the first time a row shows it: kept by aKey (a turn's key and its section) with the last text styled for it, so that a row bound again shows it without styling it again, and a growing answer is styled again and keeps only its last version."

	| aPair |
	aPair := styledTexts at: aKey ifAbsent: [ nil ].
	(aPair notNil and: [ aPair key = aString ]) ifTrue: [ ^ aPair value ].
	aPair := aString -> (self class styledTextOf: aString).
	styledTexts at: aKey put: aPair.
	^ aPair value
]

{ #category : #updating }
GtLSessionChatElement >> update [
	"Shows what my chat holds after it grew (GtLSessionChat>>#addBatch:) or what its run says changed. The turns shown before stay where they are, a turn in view is bound again only when what it shows changed (signatureOf:), new turns come after them, and the sections stay as the user left them. When the user saw the end before the change (wasAtTheEndBeforeTheChange), I show the end again and reach it however high the new rows are (showTheEnd); a user who scrolled up stays where they are. When the chat built its turns again (a rewind, a replaced file) I show them all again, with the sections kept by their turns' keys. The stored-session viewer never sends it: what grows the chat does."

	| theTurns theShown isAtTheEndBefore |
	theTurns := self critical: [ self shownChat shownTurns ].
	theShown := list items.
	isAtTheEndBefore := self wasAtTheEndBeforeTheChange.
	self updateHeader.
	(self isPrefix: theShown of: theTurns)
		ifTrue: [ self updateTurnsShown: theShown to: theTurns ]
		ifFalse: [ list items: theTurns asOrderedCollection ].
	isAtTheEndBefore ifTrue: [ self showTheEnd ]
]

{ #category : #updating }
GtLSessionChatElement >> updateHeader [
	| aNotice aCount |
	self
		critical: [ summaryLabel text: self shownChat shownSummary.
			aNotice := self shownChat noticeText.
			aCount := chat leftBranchCount ].
	emptyLabel
		text: (aNotice ifNil: [ '' ]);
		visibility: (aNotice ifNil: [ BlVisibility gone ] ifNotNil: [ BlVisibility visible ]).
	leftBranchesToggle
		visibility: (aCount > 0 ifTrue: [ BlVisibility visible ] ifFalse: [ BlVisibility gone ]);
		label: 'Left branches (' , aCount printString , ')';
		activated: includesLeftBranches
]

{ #category : #updating }
GtLSessionChatElement >> updateTurnsShown: theShown to: theTurns [
	"Binds again the turns in view whose shown parts changed and adds the turns that came after theShown."

	| aSource aFirst |
	aSource := self scrollable dataSource.
	self boundTurnElements
		do: [ :each | 
			each isShowingWhatItsTurnHas
				ifFalse: [ | anIndex |
					anIndex := theShown identityIndexOf: each turn.
					anIndex > 0 ifTrue: [ aSource notifyItemsChanged: (anIndex to: anIndex) ] ] ].
	theTurns size > theShown size ifFalse: [ ^ self ].
	aFirst := theShown size + 1.
	theShown addAll: (theTurns allButFirst: theShown size).
	aSource notifyItemsInserted: (aFirst to: theTurns size)
]

{ #category : #scrolling }
GtLSessionChatElement >> wasAtTheEndBeforeTheChange [
	"Whether the user saw the end before content came: the end is in view, or I keep it in view since showTheEnd."

	^ self isReachingTheEnd or: [ self isAtTheEnd ]
]
