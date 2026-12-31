"
I show one {{gtClass:GtLSessionChatTurn}} in the look of the ACP chat of gt4llm: the prompt in a card on the right, and the agent's card on the left, each under a caption with its role on a light grey label and small grey details (for the agent: time, duration, output tokens and what the turn says of its answer while it works, {{gtClass:GtLSessionChatTurnState}}). The events of the turn (a command's output, a compaction) start where the text of the sections does.

The prompt, the work and the answer are each a section that collapses to one line ({{gtMethod:GtLSessionChatTurnElement>>#newSection:header:content:lineCentre:}}), its triangle and line in the light grey of the expander: the prompt and the answer are open at first and collapse to the beginning of their open text, as the ACP chat's preview: the same styled text in a read-only editor like the open one, one line high, ending with an ellipsis where it is cut ({{gtClass:GtLSessionChatPreviewElement}}); the work is collapsed to its line of badges ({{gtClass:GtLSessionChatBadgeElement}}, {{gtMethod:GtLSessionChatTurn>>#workParts}}) and the latest step, a line it keeps when it expands to its steps, rows that {{gtClass:GtLSessionChatWorkElement}} builds only then. What a section does not show is not built. A section's triangle is centred on the first line it shows, collapsed or expanded, just before it: the line of a collapsed section is at the height and the place of the first line of its content, and a prompt or an answer of one line is as high collapsed as open, so that nothing moves when a section collapses ({{gtMethod:GtLSessionChatTurnElement class>>#textLineCentre}}, {{gtMethod:GtLSessionChatWorkElement class>>#rowHeight}}). These measures are those of the regular 14 point font: the lines and rows grow with a larger font, but the triangles stay where that font puts the first line. In a narrow pane a card leaves less space on its side ({{gtMethod:GtLSessionChatTurnElement>>#cardMargin}}), the parts of a caption and the work's badges go on the next lines, and a one-line text wider than its place ends with an ellipsis ({{gtClass:GtLSessionChatEllipsisLabelAptitude}}), while a step's status and the failed calls keep their place: no text is cut without saying so.
- A turn the agent works on has its agent card while it has no answer yet, and says so in its caption; it has no answer section until an answer comes.
- A turn that a background task started has, in place of a prompt, a caption that says which task finished.
- A command Claude Code ran itself shows only its output ({{gtMethod:GtLSessionChatTurn>>#isLocalCommand}}).
- An error written in the place of an answer ({{gtMethod:GtLSessionAnswer>>#isError}}) shows as an error.
- A prompt or an answer longer than {{gtMethod:GtLSessionChatTurnElement>>#textLimit}} characters is cut there, with a Show all button that opens its entry.
- A turn that a rewind or a retry left is light grey, its sections too, a grey on which its triangles and its role show ({{gtMethod:GtLSessionChatTurnElement class>>#leftCardColor}}), its caption says so, and it shows its own answer; in a turn on the latest branch, an answer left by a retry is a grey caption below the answer ({{gtMethod:GtLSessionChatTurn>>#shownAnswers}}, {{gtMethod:GtLSessionChatTurn>>#leftAnswers}}).

{{gtExample:GtLSessionChatElementExamples>>#promptAndAnswerAreSectionsOpenAtFirst|codeExpanded=false|previewExpanded=true|previewHeight=300}}
"
Class {
	#name : #GtLSessionChatTurnElement,
	#superclass : #BrVerticalPane,
	#instVars : [
		'turn',
		'chatElement',
		'state',
		'signature',
		'workElement',
		'promptCard',
		'promptCardSignature'
	],
	#category : #'Gt4Llm-AgentSessions-UI-Chat'
}

{ #category : #accessing }
GtLSessionChatTurnElement class >> cardMarginLimit [
	"The widest space a card leaves on its side, so that the user's cards and the agent's are told apart in a wide pane."

	^ 80
]

{ #category : #accessing }
GtLSessionChatTurnElement class >> editorPadding [
	"The padding of the editor of a prompt, an answer or an event. A collapsed section's line and a caption in a section start where an editor's text does."

	^ BlInsets
		top: 2
		left: 4
		bottom: 2
		right: 4
]

{ #category : #accessing }
GtLSessionChatTurnElement class >> isSectionExpandedByDefault: aName [
	"The prompt and the answer are open, the work collapsed to its summary, as in the other chats of gt4llm."

	^ aName ~= #work
]

{ #category : #accessing }
GtLSessionChatTurnElement class >> labelTextPadding [
	"The padding a label keeps around its text, which a label in a section takes off its own to start where an editor's text does."

	^ 1
]

{ #category : #accessing }
GtLSessionChatTurnElement class >> leftCardColor [
	"The background of a card that a rewind or a retry left: a light grey on which the triangles, their lines and the role's background show as on a white card."

	^ Color
		r: 0.97
		g: 0.97
		b: 0.97
]

{ #category : #accessing }
GtLSessionChatTurnElement class >> sectionIndent [
	"How far right of a section's left edge what it shows starts: the triangle's column (the 8 points wide triangle and 2 on each side, BrGlamorousExpanderSubtleAptitude>>#sidebarPadding) and the section's padding. The turn's events start as far right, to line up with the text of the sections."

	^ 2 + 8 + 2 + self sectionPadding left
]

{ #category : #accessing }
GtLSessionChatTurnElement class >> sectionPadding [
	"The padding of what a section shows, right of its triangle."

	^ BlInsets
		top: 0
		left: 4
		bottom: 0
		right: 4
]

{ #category : #accessing }
GtLSessionChatTurnElement class >> textLineCentre [
	"Where the first line of a prompt or an answer is centred, below the top of its section; the line of a collapsed section is centred there too (newPreviewOf:)."

	^ self editorPadding top + (self textLineHeight / 2)
]

{ #category : #accessing }
GtLSessionChatTurnElement class >> textLineHeight [
	"The height of a line of an editor in the regular 14 point font."

	^ 18
]

{ #category : #accessing }
GtLSessionChatTurnElement class >> triangleHeight [
	"The height of an expander's triangle (BrGlamorousExpanderAptitude>>#newToggle)."

	^ 7
]

{ #category : #building }
GtLSessionChatTurnElement >> addTurnChildren [
	turn trigger
		ifNotNil: [ self addChild: self newTriggerCaption as: #'session-chat-trigger' ].
	turn prompt
		ifNotNil: [ self addChild: self promptCard as: #'session-chat-prompt' ].
	(turn items notEmpty or: [ turn prompt isNil or: [ state isLive ] ])
		ifTrue: [ self addChild: self newAgentCard as: #'session-chat-agent' ]
]

{ #category : #private }
GtLSessionChatTurnElement >> agentCaptionParts [
	"What the agent's caption says after the agent's name: GtLSessionChatTurn>>#agentCaptionPartsWith:, for my turn in my state."

	^ turn agentCaptionPartsWith: state
]

{ #category : #private }
GtLSessionChatTurnElement >> answerPreviewText [
	"The line of the collapsed answer, with the characters of the turn's answerPreview: the beginning of the answer's open text, styled as it (GtLSessionChatPreviewElement class>>#previewOf:), an error in red, and what the chat says in the place of an answer in the grey of a caption."

	| theAnswers |
	theAnswers := turn shownAnswers.
	theAnswers
		ifEmpty: [ ^ turn answerPreview asRopedText
				foreground: GtLSessionChatElement captionColor ].
	(theAnswers allSatisfy: [ :each | each isError ])
		ifTrue: [ ^ turn answerPreview asRopedText
				foreground: BrGlamorousColors errorBorderColor ].
	^ GtLSessionChatPreviewElement previewOf: self answerStyledText
]

{ #category : #private }
GtLSessionChatTurnElement >> answerStyledText [
	^ self styledText: (self cappedTextOf: turn shownAnswerText) key: #answer
]

{ #category : #private }
GtLSessionChatTurnElement >> cappedTextOf: aString [
	^ aString size > self textLimit
		ifTrue: [ (aString first: self textLimit) , '…' ]
		ifFalse: [ aString ]
]

{ #category : #private }
GtLSessionChatTurnElement >> cardMargin [
	"The space a card leaves on its side: a sixth of my width, at most cardMarginLimit, so that a narrow pane keeps its width for the text."

	^ (self width / 6) rounded min: self class cardMarginLimit
]

{ #category : #accessing }
GtLSessionChatTurnElement >> cardWidthLimit [
	"The widest a card grows in a wide pane, so that a step's status stays near its tool."

	^ 900
]

{ #category : #accessing }
GtLSessionChatTurnElement >> chat [
	^ turn chat
]

{ #category : #accessing }
GtLSessionChatTurnElement >> chatElement: aChatElement [
	chatElement := aChatElement
]

{ #category : #private }
GtLSessionChatTurnElement >> commandOutputOf: aPrompt [
	"The output of a command, without the tags Claude Code wraps it in."

	^ GtLSessionChat cut: (aPrompt untaggedText ifEmpty: [ 'none' ]) to: 300
]

{ #category : #private }
GtLSessionChatTurnElement >> critical: aBlock [
	^ self chat critical: aBlock
]

{ #category : #private }
GtLSessionChatTurnElement >> hideSeparatorOfWrappedStepIn: aRow [
	"The grey dot before the latest step of the work's line (newWorkSummary) separates the step from the badges: it is hidden when the step starts a line of its own in a narrow pane. Hidden, not gone, so that the step keeps its width and stays on its line."

	| aStep aSeparator isWrapped aVisibility |
	aStep := aRow
			childWithId: #'session-chat-work-latest-step'
			ifFound: [ :each | each ]
			ifNone: [ ^ self ].
	aSeparator := aStep
			childWithId: #'session-chat-work-separator'
			ifFound: [ :each | each ]
			ifNone: [ ^ self ].
	isWrapped := aRow children first ~~ aStep
			and: [ aStep position y > (aRow children first position y + 1) ].
	aVisibility := isWrapped
			ifTrue: [ BlVisibility hidden ]
			ifFalse: [ BlVisibility visible ].
	aSeparator visibility class = aVisibility class ifTrue: [ ^ self ].
	aSeparator visibility: aVisibility
]

{ #category : #initialization }
GtLSessionChatTurnElement >> initialize [
	super initialize.
	self
		hMatchParent;
		vFitContent;
		cellSpacing: 8;
		padding: (BlInsets
				top: 4
				left: 10
				bottom: 8
				right: 10).
	self when: BlElementExtentChangedEvent do: [ :anEvent | self limitCardWidths ]
]

{ #category : #private }
GtLSessionChatTurnElement >> isLeft [
	^ turn isOnLatestBranch not
]

{ #category : #private }
GtLSessionChatTurnElement >> isSectionExpanded: aName [
	^ chatElement
		ifNil: [ self class isSectionExpandedByDefault: aName ]
		ifNotNil: [ :aChatElement | aChatElement isSection: aName expandedIn: turn ]
]

{ #category : #testing }
GtLSessionChatTurnElement >> isShowingWhatItsTurnHas [
	"Whether what I show of my turn is what it has now (GtLSessionChatElement>>#signatureOf:)."

	^ chatElement isNil or: [ signature = (chatElement signatureOf: turn) ]
]

{ #category : #private }
GtLSessionChatTurnElement >> limitCardWidths [
	"A card leaves cardMargin on its side and is as wide as my width leaves it, at most cardWidthLimit: a linear layout does not keep to a maximum width."

	| aMargin |
	self width > 0 ifFalse: [ ^ self ].
	aMargin := self cardMargin.
	{#'session-chat-prompt' -> (BlInsets left: aMargin).
		#'session-chat-agent' -> (BlInsets right: aMargin).
		#'session-chat-trigger' -> (BlInsets left: aMargin)}
		do: [ :aNameAndMargin | 
			self
				directChildNamed: aNameAndMargin key
				ifFound: [ :aChild | 
					| aWidth |
					aChild margin = aNameAndMargin value
						ifFalse: [ aChild margin: aNameAndMargin value ].
					aNameAndMargin key = #'session-chat-trigger'
						ifFalse: [ aWidth := self width - self padding width - aNameAndMargin value width
									min: self cardWidthLimit.
							aChild width = aWidth ifFalse: [ aChild hExact: aWidth ] ] ]
				ifNone: [  ] ]
]

{ #category : #building }
GtLSessionChatTurnElement >> newAgentCard [
	| theChildren |
	theChildren := OrderedCollection new.
	turn isLocalCommand
		ifFalse: [ theChildren
				add: (self newCaptionOf: self chat agentName parts: self agentCaptionParts).
			turn work ifNotEmpty: [ theChildren add: self newWorkSection ].
			(turn shownAnswers notEmpty or: [ state isWorking not ])
				ifTrue: [ theChildren add: self newAnswerSection ] ].
	turn events
		do: [ :each | (each accept: self) ifNotNil: [ :anElement | theChildren add: anElement ] ].
	^ (self newCardWith: theChildren)
		background: (self isLeft ifTrue: [ self class leftCardColor ] ifFalse: [ Color white ]);
		margin: (BlInsets right: self class cardMarginLimit);
		yourself
]

{ #category : #building }
GtLSessionChatTurnElement >> newAnswerElements [
	"The answer, styled and capped; below it, grey and where the answer's text starts, the answers a retry left, which show only with the left branches."

	^ self newShownAnswerElements
		, (turn leftAnswers
				collect: [ :each | 
					(GtLSessionChatElement
						newCaption: GtLSessionChat leftText , ': '
								, (GtLSessionChat cut: (each text ifNil: [ '' ]) to: 300))
						id: #'session-chat-left-answer';
						padding: (BlInsets left: self class editorPadding left - self class labelTextPadding);
						yourself ]) asOrderedCollection
]

{ #category : #building }
GtLSessionChatTurnElement >> newAnswerSection [
	^ self
		newSection: #answer
		header: [ (self newPreviewWithText: self answerPreviewText)
				id: #'session-chat-answer-preview' ]
		content: [ self newSectionContentWith: self newAnswerElements ]
		lineCentre: self class textLineCentre
]

{ #category : #building }
GtLSessionChatTurnElement >> newCaptionOf: aRole parts: theParts [
	"A caption as the ACP chat's message header: the role on the faded background, then the details, small and grey, one label per part, each part after the first behind a dot. In a narrow pane the parts wrap to the next lines with their dots, so that no line ends with a dot, and a part wider than the pane ends with an ellipsis."

	| aCaption |
	aCaption := BrHorizontalFlow new
			hMatchParent;
			vFitContent;
			id: #'session-chat-caption';
			addChild: (BrLabel new
					aptitude: GtLSessionChatEllipsisLabelAptitude new;
					text: aRole;
					hFitContentLimited;
					background: self theme button fadedBackgroundColor;
					geometry: (BlRoundedRectangleGeometry cornerRadius: 2);
					padding: (BlInsets left: 2 right: 2);
					margin: (BlInsets right: 6);
					id: #'session-chat-role');
			yourself.
	theParts
		withIndexDo: [ :aPart :anIndex | 
			aCaption
				addChild: ((GtLSessionChatElement
						newCaption: (anIndex > 1 ifTrue: [ '· ' , aPart ] ifFalse: [ aPart ]))
						id: #'session-chat-caption-details';
						hFitContentLimited;
						margin: (BlInsets right: 4);
						constraintsDo: [ :c | c flow vertical alignCenter ];
						yourself) ].
	^ aCaption
]

{ #category : #building }
GtLSessionChatTurnElement >> newCardWith: theChildren [
	^ BrVerticalPane new
		hMatchParent;
		vFitContent;
		padding: (BlInsets all: 6);
		cellSpacing: 2;
		geometry: (BlRoundedRectangleGeometry cornerRadius: 4);
		border: (BlBorder paint: (Color gray alpha: 0.2) width: 1);
		addChildren: theChildren
]

{ #category : #building }
GtLSessionChatTurnElement >> newErrorElementOf: aString [
	"An error written in the place of an answer, in red, with Error before it unless its first line says so already."

	| aText |
	aText := self cappedTextOf: aString.
	((GtLSessionChat lineOf: aText) asLowercase includesSubstring: 'error')
		ifFalse: [ aText := 'Error: ' , aText ].
	^ (self
		newTextEditor: (aText asRopedText foreground: BrGlamorousColors errorBorderColor))
		id: #'session-chat-error';
		yourself
]

{ #category : #building }
GtLSessionChatTurnElement >> newErrorRowOf: anError [
	"A turn that cannot be shown says so in its own row, so that it does not take the other turns with it; a click opens the error."

	| aLabel |
	aLabel := GtLSessionChatElement
			newLabel: 'Turn ' , turn index printString , ' cannot be shown: '
					, (GtLSessionChat lineOf: anError messageText)
			color: BrGlamorousColors errorBorderColor.
	aLabel
		when: BlClickEvent
		do: [ :anEvent | 
			anEvent consumed: true.
			aLabel phlow spawnObject: anError ].
	^ aLabel
]

{ #category : #building }
GtLSessionChatTurnElement >> newEventCaption: aString [
	"An event of the turn in small grey text that wraps, so that a long one is read whole, starting where the text of the sections does."

	^ (self
		newTextEditor: (aString asRopedText
				foreground: GtLSessionChatElement captionColor;
				fontSize: 11))
		id: #'session-chat-event';
		margin: (BlInsets left: self class sectionIndent);
		yourself
]

{ #category : #building }
GtLSessionChatTurnElement >> newLatestStepOf: aKindAndText [
	"The latest step of the work after a grey dot, as its row shows it: its kind in a badge (a tool's name, which for an MCP tool has a colon and a space), then its text, so that one sees where the name ends. The text ends with an ellipsis when the step is wider than the pane."

	| aStep |
	aStep := BrHorizontalPane new
			id: #'session-chat-work-latest-step';
			hFitContentLimited;
			vFitContent;
			constraintsDo: [ :c | c flow vertical alignCenter ];
			addChild: ((GtLSessionChatElement newCaption: '·')
					id: #'session-chat-work-separator';
					margin: (BlInsets left: 2 right: 6);
					constraintsDo: [ :c | c linear vertical alignCenter ];
					yourself);
			addChild: ((GtLSessionChatBadgeElement new text: aKindAndText key)
					id: #'session-chat-work-latest-kind';
					hFitContent;
					margin: (BlInsets right: 4);
					constraintsDo: [ :c | c linear vertical alignCenter ];
					yourself);
			yourself.
	aKindAndText value
		ifNotEmpty: [ :aText | 
			aStep
				addChild: ((GtLSessionChatElement newLineLabel: aText)
						id: #'session-chat-work-latest';
						hFitContentLimited;
						constraintsDo: [ :c | c linear vertical alignCenter ];
						yourself) ].
	^ aStep
]

{ #category : #building }
GtLSessionChatTurnElement >> newNoAnswerElement [
	^ (self
		newTextEditor: (self noAnswerText asRopedText foreground: GtLSessionChatElement captionColor))
		id: #'session-chat-answer';
		yourself
]

{ #category : #building }
GtLSessionChatTurnElement >> newPreviewWithText: aText [
	"The line a collapsed section shows, as the ACP chat's preview: the beginning of its open text in an editor like the open one, one line high (GtLSessionChatPreviewElement). Its first line is where the open editor's is, so that a section keeps its height and its text its place when it collapses."

	^ GtLSessionChatPreviewElement new text: aText
]

{ #category : #building }
GtLSessionChatTurnElement >> newPromptCard [
	^ (self
		newCardWith: {self newCaptionOf: turn promptRole parts: self promptCaptionParts.
				self newPromptSection})
		background: (self isLeft
				ifTrue: [ self class leftCardColor ]
				ifFalse: [ BrGlamorousColors primaryBorderColor alpha: 0.12 ]);
		margin: (BlInsets left: self class cardMarginLimit);
		constraintsDo: [ :c | c linear horizontal alignRight ];
		yourself
]

{ #category : #building }
GtLSessionChatTurnElement >> newPromptSection [
	^ self
		newSection: #prompt
		header: [ (self
				newPreviewWithText: (GtLSessionChatPreviewElement previewOf: self promptStyledText))
				id: #'session-chat-prompt-preview' ]
		content: [ self
				newSectionContentWith: {self newTextEditor: self promptStyledText}
						, (self showAllButtonFor: turn promptText spawning: turn prompt) ]
		lineCentre: self class textLineCentre
]

{ #category : #building }
GtLSessionChatTurnElement >> newSection: aName header: aHeaderBlock content: aContentBlock lineCentre: aNumber [
	"A section of the turn that collapses to the line its header shows, built only once shown and read under the chat's lock; a click on that line or on the triangle toggles it. The work keeps its line when it expands, with its steps below it; the prompt and the answer show their text in its place. The header's line and the content's first line are centred aNumber points below the top, where the triangle is centred. The triangle and its line are in the expander's own colour, as in the other chats of gt4llm. In a turn that a rewind or a retry left, the section is transparent, on the grey of its card. The chat element keeps what the user expanded or collapsed."

	| aSection anAptitude aTurn |
	aTurn := turn.
	anAptitude := BrGlamorousExpanderSubtleAptitude new
			padding: self class sectionPadding;
			sidebarExtraPadding: (BlInsets top: aNumber - (self class triangleHeight / 2));
			yourself.
	aName = #work ifTrue: [ anAptitude doNotReplaceHeader ].
	self isLeft
		ifTrue: [ anAptitude
				add: (BrLazyStyleCommonAptitude new
						default: [ :aStyle | aStyle background: Color transparent ]) ].
	aSection := BrExpander new.
	aSection
		aptitude: anAptitude;
		id: ('session-chat-' , aName , '-section') asSymbol;
		hMatchParent;
		vFitContent;
		header: [ (self critical: aHeaderBlock)
				when: BlClickEvent
					do: [ :anEvent | 
						anEvent consumed: true.
						aSection toggleExpanded ];
				yourself ];
		content: [ self critical: aContentBlock ];
		expanded: (self isSectionExpanded: aName).
	aSection
		whenExpandedDo: [ self
				section: aName
				of: aTurn
				expanded: true ];
		whenCollapsedDo: [ self
				section: aName
				of: aTurn
				expanded: false ].
	^ aSection
]

{ #category : #building }
GtLSessionChatTurnElement >> newSectionContentWith: theChildren [
	"The one element, or a pane of them without cell spacing: a linear layout puts it before the first child too, which would move the first line off the triangle. One element is not wrapped: a pane around an editor would measure it once more."

	theChildren size = 1 ifTrue: [ ^ theChildren first ].
	^ BrVerticalPane new
		hMatchParent;
		vFitContent;
		addChildren: theChildren
]

{ #category : #building }
GtLSessionChatTurnElement >> newShownAnswerElements [
	| theAnswers aText |
	theAnswers := turn shownAnswers.
	theAnswers ifEmpty: [ ^ OrderedCollection with: self newNoAnswerElement ].
	aText := turn shownAnswerText.
	(theAnswers allSatisfy: [ :each | each isError ])
		ifTrue: [ ^ OrderedCollection with: (self newErrorElementOf: aText) ].
	^ (OrderedCollection
		with: ((self newTextEditor: self answerStyledText)
				id: #'session-chat-answer';
				yourself))
		addAll: (self
				showAllButtonFor: aText
				action: (theAnswers size = 1
						ifTrue: [ [ :aButton | aButton phlow spawnObject: theAnswers first ] ]
						ifFalse: [ [ :aButton | aButton phlow spawnObject: turn viewName: 'Answer' ] ]));
		yourself
]

{ #category : #building }
GtLSessionChatTurnElement >> newTextEditor: aText [
	^ BrEditor new
		aptitude: BrGlamorousRegularEditorAptitude new;
		beReadOnlyWithSelection;
		hMatchParent;
		vFitContent;
		padding: self class editorPadding;
		text: aText
]

{ #category : #building }
GtLSessionChatTurnElement >> newTriggerCaption [
	^ (self
		newCaptionOf: 'A background task finished'
		parts: {(turn trigger time
					ifNil: [ '' ]
					ifNotNil: [ :aTime | (GtLStoredSession timeTextOf: aTime) , ': ' ])
					, (GtLSessionChat
							lineOf: (turn trigger taskSummary ifNil: [ turn trigger viewSummary ]))})
		margin: (BlInsets left: self class cardMarginLimit);
		yourself
]

{ #category : #building }
GtLSessionChatTurnElement >> newWorkBadgeOf: aPart [
	"The badge of a part of the work's summary, its text with its kind (GtLSessionChatTurn>>#workParts): the calls that failed on the colour of a failure, the others neutral."

	^ (GtLSessionChatBadgeElement new text: aPart key)
		id: #'session-chat-work-badge';
		kind: (aPart value = #failed ifTrue: [ #failed ] ifFalse: [ #neutral ]);
		constraintsDo: [ :c | c flow vertical alignCenter ];
		margin: (BlInsets
				top: 2
				left: 0
				bottom: 2
				right: 4);
		yourself
]

{ #category : #building }
GtLSessionChatTurnElement >> newWorkSection [
	^ self
		newSection: #work
		header: [ self newWorkSummary ]
		content: [ self workElement ]
		lineCentre: GtLSessionChatWorkElement rowHeight / 2
]

{ #category : #building }
GtLSessionChatTurnElement >> newWorkSummary [
	"The work's line, as the ACP chat's: a badge per part of its summary (GtLSessionChatTurn>>#workParts), the calls that failed on the colour of a failure, then, after a grey dot, the latest step as its row says it (newLatestStepOf:). In a narrow pane the badges and the step go on the next lines, and a step that starts a line has no dot (hideSeparatorOfWrappedStepIn:), and a badge or a step wider than the pane ends with an ellipsis. It stays when the work expands, with the steps below it, and its first line is as high as a step's row, so that the triangle stays on it."

	| aRow |
	aRow := BrHorizontalFlow new
			hMatchParent;
			vFitContent;
			constraintsDo: [ :c | c minHeight: GtLSessionChatWorkElement rowHeight ];
			padding: (BlInsets left: 4);
			id: #'session-chat-work-summary';
			addAptitude: (BrLazyStyleCommonAptitude new
					hovered: [ :aStyle | aStyle background: BrGlamorousColors neutralBackgroundColor ]);
			yourself.
	turn workParts do: [ :each | aRow addChild: (self newWorkBadgeOf: each) ].
	turn work
		ifNotEmpty: [ aRow addChild: (self newLatestStepOf: turn latestStepKindAndText).
			aRow
				when: BlElementLayoutComputedEvent
				do: [ :anEvent | self hideSeparatorOfWrappedStepIn: aRow ] ].
	^ aRow
]

{ #category : #private }
GtLSessionChatTurnElement >> noAnswerText [
	"What the chat says in the place of an answer my turn does not have, as its state says (GtLSessionChatTurnState>>#noAnswerText), the rule of GtLSessionChatTurn>>#answerPreview."

	^ state noAnswerText
]

{ #category : #private }
GtLSessionChatTurnElement >> promptCaptionParts [
	"GtLSessionChatTurn>>#promptCaptionParts."

	^ turn promptCaptionParts
]

{ #category : #private }
GtLSessionChatTurnElement >> promptCard [
	"The card of my turn's prompt, made again only when what it shows changed: its prompt, its caption's parts and whether a rewind or a retry left it. A turn that grows changes its agent's card, not its prompt's, so that its prompt's editor is not built and laid out again at each update."

	| aSignature |
	aSignature := {turn prompt.
			self isLeft.
			self promptCaptionParts}.
	(promptCard notNil and: [ promptCardSignature = aSignature ])
		ifTrue: [ ^ promptCard removeFromParent ].
	promptCardSignature := aSignature.
	^ promptCard := self newPromptCard
]

{ #category : #private }
GtLSessionChatTurnElement >> promptStyledText [
	^ self styledText: (self cappedTextOf: turn shownPromptText) key: #prompt
]

{ #category : #private }
GtLSessionChatTurnElement >> section: aName of: aTurn expanded: aBoolean [
	chatElement
		ifNotNil: [ :aChatElement | 
			aChatElement
				section: aName
				of: aTurn
				expanded: aBoolean ]
]

{ #category : #building }
GtLSessionChatTurnElement >> showAllButtonFor: aString action: aBlock [
	"A Show all button for a text cut at the text limit, or none for a shorter one."

	aString size > self textLimit ifFalse: [ ^ #() ].
	^ {BrButton new
			aptitude: BrGlamorousButtonWithLabelAptitude new;
			beSmallSize;
			id: #'session-chat-show-all';
			label: 'Show all (' , aString size printString , ' characters)';
			action: aBlock}
]

{ #category : #building }
GtLSessionChatTurnElement >> showAllButtonFor: aString spawning: anObject [
	^ self
		showAllButtonFor: aString
		action: [ :aButton | aButton phlow spawnObject: anObject ]
]

{ #category : #accessing }
GtLSessionChatTurnElement >> state [
	"What my turn said of its answer when I showed it (GtLSessionChat>>#stateOf:)."

	^ state
]

{ #category : #private }
GtLSessionChatTurnElement >> styledText: aString key: aName [
	"aString styled as Markdown, as the ACP chat styles its messages, once for my chat element and the section aName of my turn (GtLSessionChatElement>>#styledTextOf:key:)."

	^ chatElement
		ifNil: [ GtLSessionChatElement styledTextOf: aString ]
		ifNotNil: [ :anElement | 
			anElement
				styledTextOf: aString
				key: {turn key.
						aName} ]
]

{ #category : #accessing }
GtLSessionChatTurnElement >> textLimit [
	^ 4000
]

{ #category : #accessing }
GtLSessionChatTurnElement >> turn [
	^ turn
]

{ #category : #accessing }
GtLSessionChatTurnElement >> turn: aTurn [
	"Shows aTurn as its chat says it is now, read under the chat's lock. Bound again to the same turn, I keep its prompt's card while it shows the same (promptCard) and the rows of its work that still show what their steps have (GtLSessionChatWorkElement>>#turn:)."

	aTurn == turn
		ifFalse: [ workElement := nil.
			promptCard := nil ].
	turn := aTurn.
	self removeChildren.
	[ self
		critical: [ state := self chat stateOf: aTurn.
			signature := chatElement
					ifNotNil: [ :anElement | anElement signatureOf: aTurn ].
			self addTurnChildren ] ]
		on: Error
		do: [ :anError | 
			self
				removeChildren;
				addChild: (self newErrorRowOf: anError) as: #'session-chat-turn-error' ].
	self limitCardWidths
]

{ #category : #events }
GtLSessionChatTurnElement >> visitCompaction: aCompaction [
	^ self
		newEventCaption: '— The conversation was compacted ('
				, (aCompaction trigger ifNil: [ 'trigger not known' ]) asString
				, (aCompaction preTokens
						ifNil: [ '' ]
						ifNotNil: [ :aCount | ', ' , aCount printString , ' tokens before' ])
				, ') —'
]

{ #category : #events }
GtLSessionChatTurnElement >> visitEntry: anEntry [
	^ self newEventCaption: anEntry kindName , ': ' , anEntry viewSummary
]

{ #category : #visiting }
GtLSessionChatTurnElement >> visitPrompt: aPrompt [
	"An interruption is not repeated: the agent's caption says that the turn was interrupted."

	aPrompt kind = #interrupt ifTrue: [ ^ nil ].
	(#(#localCommandOutput #bashOutput) includes: aPrompt kind)
		ifTrue: [ ^ self newEventCaption: 'Command output: ' , (self commandOutputOf: aPrompt) ].
	aPrompt kind = #compactSummary
		ifTrue: [ ^ self
				newEventCaption: 'The summary that continues the conversation: '
						, (GtLSessionChat cut: (aPrompt text ifNil: [ '' ]) to: 300) ].
	^ self visitEntry: aPrompt
]

{ #category : #building }
GtLSessionChatTurnElement >> workElement [
	"The steps of my turn's work, made the first time the work shows and kept while I show the same turn: shown again, it keeps the rows of the steps that did not change."

	workElement
		ifNil: [ workElement := GtLSessionChatWorkElement new chatElement: chatElement ]
		ifNotNil: [ workElement removeFromParent ].
	^ workElement
		state: state;
		turn: turn;
		yourself
]
