"
I test the Chat view of a stored session ({{gtClass:GtLSessionChatElement}}) with a scripter, on the sessions of my superclass {{gtClass:GtLSessionChatFixtures}}. They cover:
- a turn per prompt, with its prompt card, its agent card and its answer ({{gtMethod:GtLSessionChatElementExamples>>#chatShowsATurnPerPrompt}})
- a local command shows only its output, without its tag ({{gtMethod:GtLSessionChatElementExamples>>#commandOutputShowsWithoutItsTag}}); a command run in bash mode shows so too, as the user typed it ({{gtMethod:GtLSessionChatElementExamples>>#aBashModeCommandShowsLikeALocalCommand}})
- a tool call the user interrupted shows interrupted, in the grey of a caption ({{gtMethod:GtLSessionChatElementExamples>>#anInterruptedCallShowsInterrupted}})
- a turn that ends without an answer because the user typed the next prompt meanwhile says that the agent went on ({{gtMethod:GtLSessionChatElementExamples>>#aTurnBeforeAQueuedPromptSaysTheAgentWentOn}})
- facts before the first prompt blank nothing ({{gtMethod:GtLSessionChatElementExamples>>#factsBeforeTheFirstPromptBlankNothing}}), and a turn whose row fails to build says so in its row ({{gtMethod:GtLSessionChatElementExamples>>#aTurnThatCannotBeShownSaysSoInItsRow}})
- captions write times date first, as the rest of the viewer ({{gtMethod:GtLSessionChatElementExamples>>#captionsWriteTimesDateFirst}}), in a readable grey ({{gtMethod:GtLSessionChatElementExamples>>#captionsAreReadableGrey}}), without a duration under a second ({{gtMethod:GtLSessionChatElementExamples>>#aTurnUnderASecondSaysNoDuration}})
- a turn a background task started says which task finished, in the place of a prompt ({{gtMethod:GtLSessionChatElementExamples>>#aTaskThatFinishedShowsInPlaceOfAPrompt}})
- a turn a rewind left shows its own answer ({{gtMethod:GtLSessionChatElementExamples>>#aLeftTurnShowsItsOwnAnswer}}), on a grey on which its triangles and its role show ({{gtMethod:GtLSessionChatElementExamples>>#aLeftCardShowsItsTrianglesAndItsRole}}); a step a retry in a later batch left is marked ({{gtMethod:GtLSessionChatElementExamples>>#aRetryInALaterBatchMarksTheStepsItLeft}})
- an error of the API shows as an error ({{gtMethod:GtLSessionChatElementExamples>>#anApiErrorShowsAsAnError}}), an interrupted turn says so once ({{gtMethod:GtLSessionChatElementExamples>>#anInterruptedTurnSaysSoOnce}}), an image prompt and a rejected call say what they are ({{gtMethod:GtLSessionChatElementExamples>>#anImageOnlyPromptAndARejectedCallSayWhatTheyAre}})
- the events of a turn wrap and show whole ({{gtMethod:GtLSessionChatElementExamples>>#eventsWrapAndShowWhole}})
- a session without turns says why ({{gtMethod:GtLSessionChatElementExamples>>#anEmptyChatSaysWhy}})
- cards keep to their width limit in a wide pane ({{gtMethod:GtLSessionChatElementExamples>>#cardsKeepToTheirWidthLimit}})
- the prompt and the answer are sections open at first, which collapse to their line and open again ({{gtMethod:GtLSessionChatElementExamples>>#promptAndAnswerAreSectionsOpenAtFirst}})
- the work of a turn is collapsed, and its rows are built only when it is expanded ({{gtMethod:GtLSessionChatElementExamples>>#workIsCollapsedUntilExpanded}}); a tool's name is a badge in the colour of how its call ended ({{gtMethod:GtLSessionChatElementExamples>>#toolNamesAreBadgesInTheColourOfHowTheCallsEnded}})
- each section's triangle is centred on the first line it shows, collapsed or expanded ({{gtMethod:GtLSessionChatElementExamples>>#trianglesAreCentredOnTheFirstLineOfWhatTheyShow}}), also when that line wraps ({{gtMethod:GtLSessionChatElementExamples>>#trianglesStayOnTheFirstLineOfATextThatWraps}})
- a section of one line keeps its height and its text its place when it collapses ({{gtMethod:GtLSessionChatElementExamples>>#aSectionKeepsItsHeightAndItsTextInPlaceWhenItCollapses}}); the events and a retried answer start where the text of the sections does ({{gtMethod:GtLSessionChatElementExamples>>#eventsAndLeftAnswersStartWhereTheTextOfTheSectionsDoes}})
- the work's line has badges of its tools and failures ({{gtMethod:GtLSessionChatElementExamples>>#workSummaryShowsBadgesOfToolsAndFailures}}) and stays when the work expands ({{gtMethod:GtLSessionChatElementExamples>>#theWorkKeepsItsSummaryWhenItExpands}}); tool rows use the fonts of the ACP chat ({{gtMethod:GtLSessionChatElementExamples>>#toolRowsUseTheFontsOfTheAcpChat}}); triangles and lines have the light grey of the expander ({{gtMethod:GtLSessionChatElementExamples>>#trianglesAndLinesHaveTheExpanderAptitudesPaint}}), and a collapsed section keeps the colour and the styling of its text ({{gtMethod:GtLSessionChatElementExamples>>#aCollapsedSectionKeepsTheTextColour}}) and shows the beginning of its open text ({{gtMethod:GtLSessionChatElementExamples>>#aCollapsedSectionShowsTheBeginningOfItsOpenText}}), on one line that ends with an ellipsis in a narrow pane ({{gtMethod:GtLSessionChatElementExamples>>#aNarrowPreviewEndsWithAnEllipsis}}); a narrow chat cuts none of its parts without an ellipsis ({{gtMethod:GtLSessionChatElementExamples>>#aNarrowChatCutsNoneOfItsParts}}) and its captions' parts wrap with their dots ({{gtMethod:GtLSessionChatElementExamples>>#aCaptionPartCarriesItsDot}})
- a long work shows its first hundred steps, then all of them in place ({{gtMethod:GtLSessionChatElementExamples>>#longWorkShowsTheFirstHundredStepsThenAllInPlace}}), the others added in slices ({{gtMethod:GtLSessionChatElementExamples>>#showAllOfALargeWorkAddsItsRowsInSlices}})
- a long answer is cut, with a Show all button that opens it whole ({{gtMethod:GtLSessionChatElementExamples>>#longAnswerIsCutWithShowAll}}); an answer in several messages opens on its turn's Answer view ({{gtMethod:GtLSessionChatElementExamples>>#showAllOfSeveralAnswersOpensTheTurnOnItsAnswer}})
- a sub-agent's button opens its sidecar session, and a tool call opens on a click ({{gtMethod:GtLSessionChatElementExamples>>#subagentButtonOpensTheSidecarSession}}); without a sidecar, the button says its file is gone ({{gtMethod:GtLSessionChatElementExamples>>#subagentButtonSaysWhenItsFileIsGone}})
- the Left branches toggle shows what a retry left, marked ({{gtMethod:GtLSessionChatElementExamples>>#leftBranchesToggleShowsTheRetriedAnswer}}), also on a growing chat ({{gtMethod:GtLSessionChatElementExamples>>#leftBranchesToggleWorksOnAGrowingChat}}), and two elements on one chat keep their views ({{gtMethod:GtLSessionChatElementExamples>>#twoElementsOnOneChatKeepTheirViews}})
- a large chat builds only the turns in view ({{gtMethod:GtLSessionChatElementExamples>>#largeChatBuildsOnlyTheTurnsInView}}); a row bound again keeps its styled answer and its sections as the user left them ({{gtMethod:GtLSessionChatElementExamples>>#rebindingKeepsTheStyledAnswerAndTheSectionsAsTheUserLeftThem}})
- an update of a grown chat shows the turn that came and keeps what the user opened ({{gtMethod:GtLSessionChatElementExamples>>#updateShowsANewTurnAndKeepsWhatTheUserOpened}}) and the turn the user scrolled to ({{gtMethod:GtLSessionChatElementExamples>>#updateKeepsTheTurnTheUserScrolledTo}}), follows only a user who saw the end ({{gtMethod:GtLSessionChatElementExamples>>#aUserWhoScrolledUpStaysWhereTheyAre}}), shows the end again when only the last turn grew ({{gtMethod:GtLSessionChatElementExamples>>#theEndStaysInViewWhenTheLastTurnGrows}}), and keeps the rows of a growing turn's open work ({{gtMethod:GtLSessionChatElementExamples>>#aGrowingTurnKeepsTheRowsOfItsOpenWork}}); the element reads the chat under its lock ({{gtMethod:GtLSessionChatElementExamples>>#readsTheChatUnderItsLock}})
- with a run of a running agent ({{gtClass:GtLSessionChatExampleRun}}): a working turn says so and its open calls run ({{gtMethod:GtLSessionChatElementExamples>>#aWorkingTurnSaysSoAndItsOpenCallsRun}}), the turn of a pending prompt shows it and that the agent works ({{gtMethod:GtLSessionChatElementExamples>>#thePendingTurnShowsItsPromptAndThatTheAgentWorks}}) and gives its place to the file's turn ({{gtMethod:GtLSessionChatElementExamples>>#theFileTurnTakesThePlaceOfThePendingTurn}}), and a tool call's row shows the run's extras ({{gtMethod:GtLSessionChatElementExamples>>#toolCallExtrasOfTheRunShowInTheRow}}), also when they change ({{gtMethod:GtLSessionChatElementExamples>>#whatTheRunChangesShowsAfterUpdate}}); the header counts the pending turn ({{gtMethod:GtLSessionChatElementExamples>>#theHeaderCountsThePendingTurn}})

{{gtExample:GtLSessionChatElementExamples>>#chatShowsATurnPerPrompt|codeExpanded=false|previewExpanded=true|previewHeight=450}}
"
Class {
	#name : #GtLSessionChatElementExamples,
	#superclass : #GtLSessionChatFixtures,
	#category : #'Gt4Llm-AgentSessions-UI-Examples-Chat'
}

{ #category : #examples }
GtLSessionChatElementExamples >> aBashModeCommandShowsLikeALocalCommand [
	"A command the user ran in bash mode shows in a card of the user, as typed (! git status), and its output without its tags in the place of an agent's card, as a local command's does."

	<gtExample>
	<return: #BlScripter>
	| aScripter aTurn |
	aScripter := self scripterOn: (self chatOfRecords: self bashModeRecords).
	aTurn := self turnElement: 2 in: aScripter.
	self
		assert: (self textsIn: (aTurn query // #'session-chat-prompt') anyOne)
		equals: {'You ran'.
				GtLStoredSession timeTextOf: aTurn turn prompt time.
				'! git status'}.
	self
		assert: (self textsIn: (aTurn query // #'session-chat-agent') anyOne)
		equals: #('Command output: On branch main, 3 files changed').
	self assert: (aTurn query // #'session-chat-answer') all isEmpty.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> aCaptionPartCarriesItsDot [
	"In a narrow pane a caption's parts wrap with the dot before them, so that no line ends with a dot."

	<gtExample>
	<return: #BlScripter>
	| aScripter theParts |
	aScripter := self
			scripterOn: (self chatOfRecords: self realShapeRecords)
			extent: 300 @ 900.
	theParts := ((aScripter element query // #'session-chat-caption-details') all
			collect: [ :each | each text asString ]) asArray.
	self assert: (theParts noneSatisfy: [ :each | each endsWith: '·' ]).
	self assert: (theParts anySatisfy: [ :each | each beginsWith: '· ' ]).
	self
		assert: ((aScripter element query // #'session-chat-caption') all
				allSatisfy: [ :aCaption | 
					| theDetails |
					theDetails := aCaption children asArray allButFirst.
					theDetails isEmpty
						or: [ (theDetails first text asString beginsWith: '·') not ] ]).
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> aCollapsedAnswerThatStartsWithACodeBlockShowsItsCodeWithoutItsFence [
	"An answer that starts with a code block shows on its collapsed line the code without the fence lines and their info string, so that no markup shows and no character of the line is grey."

	<gtExample>
	<return: #BlScripter>
	| aScripter anAnswer theRecords aVisible |
	theRecords := {self
				record: 'user'
				uuid: 'u1'
				parent: nil
				message: 'Write the greeting.'.
			(self
				record: 'assistant'
				uuid: 'e1'
				parent: 'u1'
				message: nil)
				at: 'message'
					put: (self
							assistantMessage: 'n1'
							blocks: {self
										text: '```smalltalk
greeting
	^ ''Hello''
```
The example passes.'});
				yourself}.
	aScripter := self scripterOn: (self chatOfRecords: theRecords).
	self
		clickTriangleOf: #'session-chat-answer-section'
		ofTurn: 1
		in: aScripter.
	anAnswer := (aScripter element query // #'session-chat-answer-preview') anyOne
			text.
	aVisible := self visibleStringOf: anAnswer.
	self assert: (aVisible includesSubstring: '``') not.
	self assert: (aVisible includesSubstring: 'smalltalk') not.
	self assert: (aVisible beginsWith: 'greeting').
	self assert: (aVisible includesSubstring: 'The example passes.').
	self
		assert: ((1 to: anAnswer size)
				allSatisfy: [ :anIndex | 
					((anAnswer attributesAt: anIndex)
						anySatisfy: [ :each | each isKindOf: BrTextHideAttribute ])
						or: [ (anAnswer attributesAt: anIndex)
								noneSatisfy: [ :each | 
									(each isKindOf: BlTextForegroundAttribute)
										and: [ each paint = GtLSessionChatElement captionColor ] ] ] ]).
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> aCollapsedSectionKeepsTheTextColour [
	"A collapsed prompt or answer shows its line in the colour and the styling of its text, as the ACP chat's preview: not grey, and Markdown styled, here bold, its markers hidden as in its open text. What the chat says in the place of an answer is grey open and collapsed."

	<gtExample>
	<return: #BlScripter>
	| aScripter aPreview anAnswer aNoAnswerScripter |
	aScripter := self scripterOn: (self chatOfRecords: self workOfManyToolsRecords).
	self
		clickTriangleOf: #'session-chat-answer-section'
		ofTurn: 1
		in: aScripter.
	self
		clickTriangleOf: #'session-chat-prompt-section'
		ofTurn: 1
		in: aScripter.
	aPreview := (aScripter element query // #'session-chat-answer-preview') anyOne.
	anAnswer := aPreview text.
	self assert: (self visibleStringOf: anAnswer) equals: 'Every part is checked.'.
	self
		assert: ((1 to: anAnswer size)
				allSatisfy: [ :anIndex | 
					(anAnswer attributesAt: anIndex)
						noneSatisfy: [ :each | 
							(each isKindOf: BlTextForegroundAttribute)
								and: [ each paint = GtLSessionChatElement captionColor ] ] ]).
	self
		assert: ((anAnswer attributesAt: (anAnswer asString indexOf: $c))
				anySatisfy: [ :each | 
					(each isKindOf: BlFontWeightAttribute)
						and: [ each weight > BlFontWeightAttribute normal weight ] ]).
	self
		assert: (((aScripter element query // #'session-chat-prompt-preview') anyOne text
				attributesAt: 1)
				noneSatisfy: [ :each | 
					(each isKindOf: BlTextForegroundAttribute)
						and: [ each paint = GtLSessionChatElement captionColor ] ]).
	aNoAnswerScripter := self
			scripterOn: (self chatOfRecords: self realShapeRecords).
	self
		clickTriangleOf: #'session-chat-answer-section'
		ofTurn: 1
		in: aNoAnswerScripter.
	aPreview := ((self turnElement: 1 in: aNoAnswerScripter) query
			// #'session-chat-answer-preview') anyOne.
	self
		assert: aPreview text asString
		equals: 'the agent went on after your next prompt'.
	self
		assert: ((aPreview text attributesAt: 1)
				anySatisfy: [ :each | 
					(each isKindOf: BlTextForegroundAttribute)
						and: [ each paint = GtLSessionChatElement captionColor ] ]).
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> aCollapsedSectionShowsTheBeginningOfItsOpenText [
	"A collapsed prompt or answer shows the beginning of its open text, as the ACP chat's preview: the same text styled by the same styler and shown by the same editor, so that a heading keeps its # inside, GT annotations show as in the open text, and no reading of its own loses or changes a character; it is one line high and ends with an ellipsis when it is cut. A table's rows keep their bars between them, as the open text shows them."

	<gtExample>
	<return: #BlScripter>
	| aScripter theOpenTexts |
	aScripter := self
			scripterOn: (self chatOfRecords: self previewSampleRecords)
			extent: 900 @ 1200.
	theOpenTexts := (1 to: 3)
			collect: [ :anIndex | 
				| aTurn |
				aTurn := self turnElement: anIndex in: aScripter.
				{(aTurn query // #'session-chat-prompt' // BrEditor) anyOne text.
					(aTurn query // #'session-chat-answer') anyOne text} ].
	1
		to: 3
		do: [ :anIndex | 
			self
				clickTriangleOf: #'session-chat-prompt-section'
				ofTurn: anIndex
				in: aScripter.
			self
				clickTriangleOf: #'session-chat-answer-section'
				ofTurn: anIndex
				in: aScripter ].
	aScripter pulseUntilReady.
	1
		to: 3
		do: [ :anIndex | 
			| aTurn |
			aTurn := self turnElement: anIndex in: aScripter.
			self
				assertPreview: (aTurn query // #'session-chat-prompt-preview') anyOne
				showsTheBeginningOf: (theOpenTexts at: anIndex) first.
			self
				assertPreview: (aTurn query // #'session-chat-answer-preview') anyOne
				showsTheBeginningOf: (theOpenTexts at: anIndex) second.
			self
				assert: (aTurn query // #'session-chat-answer-preview') anyOne text asString
				equals: aTurn turn answerPreview ].
	self
		assert: ((self turnElement: 1 in: aScripter) query // #'session-chat-prompt-preview')
				anyOne text asString
		equals: '## Fix the C# parser, issue #42 It is fixed.'.
	self
		assert: aScripter element chat turns third answerPreview
		equals: '| col | val | |---|---| | x | 1 |'.
	self
		assert: (self
				visibleStringOf: ((self turnElement: 3 in: aScripter) query // #'session-chat-answer-preview')
						anyOne shownText)
		equals: '| col | val | |---|---| | x | 1 |'.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> aGrowingTurnKeepsTheRowsOfItsOpenWork [
	"A turn whose work is open grows, here by calls and their results: after update its prompt's card and the rows of the steps that did not change are the same elements, the row of the call that ended is built again, and the rows of the new calls come after them."

	<gtExample>
	<return: #BlScripter>
	| theRecords aScripterAndReader aScripter aReader aChat aTurnElement thePromptCard theRows theNewRows |
	theRecords := self largeClaudeRecordsOfTurns: 1 callsPerTurn: 4.
	aScripterAndReader := self
			growingScripterOf: theRecords
			firstBytes: (self bytesOfRecords: (theRecords first: 4)).
	aScripter := aScripterAndReader key.
	aReader := aScripterAndReader value.
	aChat := aScripter element chat.
	self expandWorkOfTurn: 1 in: aScripter.
	aTurnElement := self turnElement: 1 in: aScripter.
	thePromptCard := (aTurnElement query // #'session-chat-prompt') anyOne.
	theRows := (aTurnElement query // #'session-chat-tool-call') all.
	self assert: theRows size equals: 2.
	self
		grow: aChat
		from: aReader
		inBatchesOf: 1000000.
	self updateIn: aScripter.
	aTurnElement := self turnElement: 1 in: aScripter.
	theNewRows := (aTurnElement query // #'session-chat-tool-call') all.
	self
		assert: (aTurnElement query // #'session-chat-prompt') anyOne == thePromptCard.
	self assert: theNewRows size equals: 4.
	self assert: theNewRows first == theRows first.
	self assert: (theNewRows second == theRows second) not.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> aLeftCardShowsItsTrianglesAndItsRole [
	"A card that a rewind left is on a light grey (GtLSessionChatTurnElement class>>#leftCardColor), on which the role's background and the triangles, both in the faded grey of the expander, show nearly as they do on a white card: with at least three quarters of the contrast."

	<gtExample>
	<return: #BlScripter>
	| aScripter aFirst aCard aRole aContrast aLuminance |
	aScripter := self scripterOn: (self chatOfRecords: self rewoundRecords).
	aScripter click
		// #'session-chat-left-branches';
		play.
	aFirst := self turnElement: 1 in: aScripter.
	self assert: aFirst turn isOnLatestBranch not.
	aLuminance := [ :aColor | 
		((aColor isKindOf: BlThemeableColor)
			ifTrue: [ aColor rawColor ]
			ifFalse: [ aColor ]) luminance ].
	aContrast := [ :aColor :anotherColor | ((aLuminance value: aColor) - (aLuminance value: anotherColor)) abs ].
	#(#'session-chat-prompt' #'session-chat-agent')
		do: [ :aName | 
			aCard := (aFirst query // aName) anyOne.
			aRole := (aCard query // #'session-chat-role') anyOne.
			self
				assert: aCard background paint color
				equals: GtLSessionChatTurnElement leftCardColor.
			self
				assert: (aContrast
						value: aCard background paint color
						value: aRole background paint color)
						>= (0.75 * (aContrast value: Color white value: aRole background paint color))
				description: 'the role shows on a left card nearly as on a white card' ].
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> aLeftTurnShowsItsOwnAnswer [
	"With the left branches shown, a turn that a rewind left is grey, its sections too, its caption says so, and it shows its own answer, not 'no answer'. The sections of a turn on the latest branch keep their background."

	<gtExample>
	<return: #BlScripter>
	| aScripter aFirst |
	aScripter := self scripterOn: (self chatOfRecords: self rewoundRecords).
	self
		assert: (aScripter element query // GtLSessionChatTurnElement) all size
		equals: 1.
	aScripter click
		// #'session-chat-left-branches';
		play.
	aFirst := self turnElement: 1 in: aScripter.
	self assert: aFirst turn isOnLatestBranch not.
	self
		assert: (aFirst query // #'session-chat-answer') anyOne text asString
		equals: 'First answer.'.
	self assert: (aFirst query // #'session-chat-left-answer') all isEmpty.
	self
		assert: ((self captionOf: (aFirst query // #'session-chat-agent') anyOne) second
				beginsWith: GtLSessionChat leftText).
	self
		assert: ((aFirst query // BrExpander) all
				collect: [ :each | each background isTransparent ]) asArray
		equals: #(true true).
	self
		assert: (((self turnElement: 2 in: aScripter) query // BrExpander) all
				collect: [ :each | each background isTransparent ]) asArray
		equals: #(false false).
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> aNarrowChatCutsNoneOfItsParts [
	"In a narrow pane, 300 and 380 points wide, the parts of a turn wrap and a text wider than its place ends with an ellipsis, so that none is cut: an Agent call's input and its sub-agent's button, the parts of the captions and the badge of the failed calls show whole; at 300 points the step that the work's line ends with and a wide badge of the tools end with an ellipsis."

	<gtExample>
	<return: #Array>
	| theScripters aScripter |
	theScripters := #(300 380)
			collect: [ :aWidth | 
				aScripter := self
						scripterOn: (self chatOfRecords: self realShapeRecords)
						extent: aWidth @ 900.
				self expandWorkOfTurn: 1 in: aScripter.
				self
					assertIsWhollyShown: ((aScripter element query // BlTextElement) all
							detect: [ :each | each text asString = 'Find' ])
					in: aScripter.
				self
					assertIsWhollyShown: (aScripter element query // #'session-chat-subagent') anyOne
					in: aScripter.
				(aScripter element query // #'session-chat-caption-details') all
					do: [ :each | self assertIsWhollyShown: each in: aScripter ].
				self
					assertIsWhollyShown: ((aScripter element query // #'session-chat-work-badge') all
							detect: [ :each | each text asString = '1 failed' ])
					in: aScripter.
				self assertCutsNoTextIn: aScripter.
				aScripter ].
	self
		assert: ((theScripters first element query // #'session-chat-work-latest') all
				anySatisfy: [ :each | (self shownTextOf: each) endsWith: '…' ]).
	aScripter := self
			scripterOn: (self chatOfRecords: self workOfManyToolsRecords)
			extent: 300 @ 900.
	self expandWorkOfTurn: 1 in: aScripter.
	self assertCutsNoTextIn: aScripter.
	self
		assert: ((aScripter element query // #'session-chat-work-badge') all
				anySatisfy: [ :each | (self shownTextOf: each) = 'gt-image: smalltalkCodeEvaluatio…' ]).
	^ theScripters , {aScripter}
]

{ #category : #examples }
GtLSessionChatElementExamples >> aNarrowPreviewEndsWithAnEllipsis [
	"In a narrow pane a collapsed answer shows the longest beginning of its text that fits on its one line, followed by an ellipsis; in a wide pane it shows more."

	<gtExample>
	<return: #BlScripter>
	| aScripter aPreview aNarrowSize |
	aScripter := self
			scripterOn: (self chatOfRecords: self previewSampleRecords)
			extent: 300 @ 1200.
	self
		clickTriangleOf: #'session-chat-answer-section'
		ofTurn: 1
		in: aScripter.
	aScripter pulseUntilReady.
	aPreview := ((self turnElement: 1 in: aScripter) query
			// #'session-chat-answer-preview') anyOne.
	self assert: (aPreview shownText asString endsWith: '…').
	self assert: aPreview isWrapping not.
	aNarrowSize := aPreview shownText size.
	aScripter element hExact: 900.
	aScripter pulseUntilReady.
	self assert: aPreview shownText size > aNarrowSize.
	self assert: aPreview isWrapping not.
	^ aScripter
]

{ #category : #'examples - following' }
GtLSessionChatElementExamples >> aResizedChatKeepsTheEndInView [
	"A chat whose end is in view keeps it in view when its pane gets narrower, wider, shorter or taller: the rows change their heights, and the list reaches the end again."

	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := (self followedChatOfTurns: 20) key.
	{360 @ 400.
		1400 @ 400.
		900 @ 250.
		900 @ 700}
		do: [ :anExtent | 
			aScripter extent: anExtent.
			aScripter pulseUntilReady.
			self assert: aScripter element isAtTheEnd.
			self assert: (self lastBoundTurnIndexIn: aScripter) equals: 18 ].
	^ aScripter
]

{ #category : #'examples - following' }
GtLSessionChatElementExamples >> aResizedChatScrolledUpStaysScrolledUp [
	"A chat whose end is not in view does not move to the end when its pane changes its size."

	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := (self followedChatOfTurns: 20) key.
	self seekScrollbarOf: aScripter to: 0.25.
	aScripter extent: 600 @ 400.
	aScripter pulseUntilReady.
	self assert: aScripter element isAtTheEnd not.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> aRetryInALaterBatchMarksTheStepsItLeft [
	"With the left branches shown and a turn's work open, a retry in a later batch leaves a step the work shows: after update its row is marked left after its input, its input grey and as far from its badge as in the other rows, as in an element made on the whole file."

	<gtExample>
	<return: #BlScripter>
	| theRecords aScripterAndReader aScripter aFresh theRows theInputs |
	theRecords := self retriedStepRecords.
	aScripterAndReader := self
			growingScripterOf: theRecords
			firstBytes: (self bytesOfRecords: (theRecords first: 5)).
	aScripter := aScripterAndReader key.
	aScripter element showLeftBranches: true.
	aScripter pulseUntilReady.
	self expandWorkOfTurn: 1 in: aScripter.
	self
		assert: (self textsIn: (aScripter element query // GtLSessionChatWorkElement) anyOne)
		equals: #('Bash' 'a' 'done' 'Read' 'a' 'done').
	self
		grow: aScripter element chat
		from: aScripterAndReader value
		inBatchesOf: 1000000.
	self updateIn: aScripter.
	theRows := self
			textsIn: (aScripter element query // GtLSessionChatWorkElement) anyOne.
	self
		assert: theRows
		equals: #('Bash' 'a' 'done' 'Read' 'a' 'left' 'done' 'Grep' 'a' 'done').
	theInputs := (aScripter element query // #'session-chat-step-input') all.
	self
		assert: (theInputs
				collect: [ :each | 
					(each bounds inSpace left - each parent children first bounds inSpace right)
						rounded ]) asSet size
		equals: 1.
	self
		assert: (theInputs
				collect: [ :each | 
					((each query // GtLSessionChatEllipsisTextElement) anyOne text attributesAt: 1)
						anySatisfy: [ :anAttribute | 
							(anAttribute isKindOf: BlTextForegroundAttribute)
								and: [ anAttribute paint = GtLSessionChatElement captionColor ] ] ])
				asArray
		equals: #(false true false).
	aFresh := self scripterOn: (self chatOfRecords: theRecords).
	aFresh element showLeftBranches: true.
	aFresh pulseUntilReady.
	self expandWorkOfTurn: 1 in: aFresh.
	self
		assert: (self textsIn: (aFresh element query // GtLSessionChatWorkElement) anyOne)
		equals: theRows.
	^ aScripter
]

{ #category : #'examples - following' }
GtLSessionChatElementExamples >> aScrollbarSeekUpKeepsItsPlaceWhenTurnsCome [
	"A user who moved up with the scrollbar, which sends no scroll event of its own, stays where they are when turns come: only being at the end when content comes counts."

	<gtExample>
	<return: #BlScripter>
	| aScripterAndReader aScripter aFirst |
	aScripterAndReader := self followedChatOfTurns: 20.
	aScripter := aScripterAndReader key.
	self seekScrollbarOf: aScripter to: 0.25.
	self assert: aScripter element isAtTheEnd not.
	aFirst := self firstBoundTurnIndexIn: aScripter.
	self assert: aFirst < 18.
	self
		grow: aScripter element chat
		from: aScripterAndReader value
		inBatchesOf: 1000000.
	self updateIn: aScripter.
	self assert: aScripter element isAtTheEnd not.
	self assert: (self firstBoundTurnIndexIn: aScripter) equals: aFirst.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> aSectionKeepsItsHeightAndItsTextInPlaceWhenItCollapses [
	"A prompt or an answer of one line is as high collapsed as open, and its line is where its text was: collapsing a section does not move what follows it nor the text it shows."

	<gtExample>
	<return: #BlScripter>
	| aScripter aTurn theSections theOpen |
	aScripter := self scripterOn: (self chatOfRecords: self realShapeRecords).
	aTurn := self turnElement: 2 in: aScripter.
	theSections := {(aTurn query // #'session-chat-prompt-section') anyOne.
			(aTurn query // #'session-chat-answer-section') anyOne}.
	theOpen := theSections
			collect: [ :each | each height -> (self firstLineOf: each) ].
	aScripter
		doStep: [ :aStep | aStep block: [ theSections do: [ :each | each collapse ] ] ].
	theSections
		with: theOpen
		do: [ :aSection :anOpen | 
			| aLine |
			self assert: aSection isCollapsed.
			aLine := self firstLineOf: aSection.
			self assert: (aSection height - anOpen key) abs < 0.5.
			self assert: (aLine left - anOpen value left) abs < 0.5.
			self assert: (aLine center y - anOpen value center y) abs < 0.5 ].
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> aTaskThatFinishedShowsInPlaceOfAPrompt [
	"A turn that a background task started shows, in the place of a prompt, a caption that says which task finished; the turn before keeps its answer."

	<gtExample>
	<return: #BlScripter>
	| aScripter aSecond |
	aScripter := self scripterOn: (self chatOfRecords: self triggeredTurnRecords).
	self
		assert: ((aScripter element query // #'session-chat-answer') all
				collect: [ :each | each text asString ]) asArray
		equals: #('Started the tests.' 'The tests passed.').
	aSecond := self turnElement: 2 in: aScripter.
	self assert: (aSecond query // #'session-chat-prompt') all isEmpty.
	self
		assert: (self textsIn: (aSecond query // #'session-chat-trigger') anyOne)
		equals: {'A background task finished'.
				(GtLStoredSession timeTextOf: aSecond turn trigger time)
					, ': Background command "make test" completed'}.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> aTurnBeforeAQueuedPromptSaysTheAgentWentOn [
	"A turn that ends without an answer because the user typed the next prompt while the agent worked says that the agent went on after it, not that there was no answer."

	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self scripterOn: (self chatOfRecords: self realShapeRecords).
	self assert: aScripter element chat turns second prompt kind equals: #queued.
	self
		assert: ((self turnElement: 1 in: aScripter) query // #'session-chat-answer') anyOne
				text asString
		equals: 'the agent went on after your next prompt'.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> aTurnThatCannotBeShownSaysSoInItsRow [
	"A turn whose row fails to build shows the error in that row, and the other turns show as they are."

	<gtExample>
	<return: #BlScripter>
	| aChat aScripter anError |
	aChat := self chatOfRecords: self claudeRecords.
	aChat turns
		at: 2
		put: (GtLFailingSessionChatTurn new
				setChat: aChat
				index: 2
				prompt: aChat turns second prompt).
	aScripter := self scripterOn: aChat.
	self
		assert: (aScripter element query // GtLSessionChatTurnElement) all size
		equals: 4.
	anError := ((self turnElement: 2 in: aScripter) query
			// #'session-chat-turn-error') anyOne.
	self assert: (anError text asString beginsWith: 'Turn 2 cannot be shown: ').
	self
		assert: ((aScripter element query // #'session-chat-answer') all
				collect: [ :each | each text asString ]) asArray
		equals: #('Both read.' 'Reviewed.' 'no answer').
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> aTurnTheRunKnowsWasInterruptedSaysSo [
	"A turn whose file does not say that it was interrupted, but whose run knows it (an ACP session's cancelled prompt), says interrupted in its caption, as a turn the file marks so."

	<gtExample>
	<return: #BlScripter>
	| aChat aRun aScripter |
	aChat := self chatOfRecords: (self largeClaudeRecordsOfTurns: 2 callsPerTurn: 2).
	self assert: aChat turns last isInterrupted not.
	aRun := GtLSessionChatExampleRun new.
	aRun interrupted: 2.
	aChat run: aRun.
	aScripter := self scripterOn: aChat.
	self assert: (aChat stateOf: aChat turns last) isInterrupted.
	self
		assert: ((self
				captionOf: ((self turnElement: 2 in: aScripter) query // #'session-chat-agent') anyOne)
				second includesSubstring: 'interrupted').
	self
		assert: ((self
				captionOf: ((self turnElement: 1 in: aScripter) query // #'session-chat-agent') anyOne)
				second includesSubstring: 'interrupted') not.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> aTurnUnderASecondSaysNoDuration [
	"The caption of a turn that took less than a second says no duration, as its steps' statuses do, rather than 0 s."

	<gtExample>
	<return: #BlScripter>
	| aScripter theDetails |
	aScripter := self scripterOn: (self chatOfRecords: self workOfManyToolsRecords).
	theDetails := (aScripter element query // GtLSessionChatTurnElement) all
			collect: [ :each | (self captionOf: (each query // #'session-chat-agent') anyOne) second ].
	self assert: theDetails size > 1.
	self
		assert: (theDetails noneSatisfy: [ :each | each includesSubstring: ' 0 s' ]).
	self assert: (theDetails first includesSubstring: ' s ·').
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> aUserWhoScrolledUpStaysWhereTheyAre [
	"While the last turn grows, update follows the end only when the user saw it, as the ACP chat does: a user who reads the top of a tall last turn, or the turn before it, stays where they are; at the end, the list shows the end again."

	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self
			followingTheLastTurnFrom: [ :anElement | anElement list scrollToIndex: 3 ]
			keepsItsTop: true.
	self
		followingTheLastTurnFrom: [ :anElement | anElement list scrollToIndex: 2 ]
		keepsItsTop: true.
	self
		followingTheLastTurnFrom: [ :anElement | anElement scrollToTheEnd ]
		keepsItsTop: false.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> aWorkflowCallHasOneButtonToItsSubagents [
	"A Workflow call's row has one Sub-agent button, whose label says how many sub-agents the call started; it opens the call, whose Sub-agents view lists them, as the button of an Agent call opens its one sub-agent."

	<gtExample>
	<return: #BlScripter>
	| aScripter aSpawned |
	aScripter := self
			scripterOn: (GtLSessionChat on: (self workflowSubagentStore sessionWithId: 's') readEntries).
	self expandWorkOfTurn: 1 in: aScripter.
	self
		assert: ((aScripter element query // #'session-chat-subagent') all
				collect: [ :each | each label asString ]) asArray
		equals: #('Sub-agents: 2').
	aSpawned := self
			spawnedBy: [ aScripter click
					// #'session-chat-subagent';
					play ]
			in: aScripter.
	self assert: aSpawned name equals: 'Workflow'.
	self assert: aSpawned subagents size equals: 2.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> aWorkingTurnSaysSoAndItsOpenCallsRun [
	"When the chat's run says the agent works on a turn, its caption says working… and how long it has lasted, its calls without a result run, in blue, and its text is in the colour of an answer; the answer section waits for an answer."

	<gtExample>
	<return: #BlScripter>
	| theRecords aChat aRun aScripter aTurn aDetails theStatuses |
	theRecords := self largeClaudeRecordsOfTurns: 2 callsPerTurn: 2.
	aChat := self chatOfRecords: theRecords allButLast allButLast.
	aRun := GtLSessionChatExampleRun new.
	aRun working: 2.
	aChat run: aRun.
	aScripter := self scripterOn: aChat.
	aTurn := self turnElement: 2 in: aScripter.
	aDetails := (self captionOf: (aTurn query // #'session-chat-agent') anyOne)
			second.
	self assert: (aDetails endsWith: ' · working…').
	self
		assert: (aDetails
				includesSubstring: ((aChat stateOf: aChat turns last) durationTextOf: aChat turns last)).
	self assert: (aTurn query // #'session-chat-answer-section') all isEmpty.
	self expandWorkOfTurn: 2 in: aScripter.
	theStatuses := ((aScripter element query // #'session-chat-tool-status') all
			collect: [ :each | each text asString ]) asArray.
	self assert: (theStatuses first beginsWith: 'done').
	self assert: theStatuses last equals: 'running'.
	self
		assert: (aScripter element query // #'session-chat-tool-name') all last background paint
				color
		equals: (BrGlamorousColors primaryBorderColor alpha: 0.35).
	aRun := GtLSessionChatExampleRun new.
	aRun waitingForPermission: 2.
	aChat run: aRun.
	self updateIn: aScripter.
	self
		assert: ((self
				captionOf: ((self turnElement: 2 in: aScripter) query // #'session-chat-agent') anyOne)
				second endsWith: ' · waiting for your permission').
	^ aScripter
]

{ #category : #'examples - work' }
GtLSessionChatElementExamples >> aWrappedLatestStepHasNoDot [
	"The work's line puts its latest step after a grey dot; in a pane so narrow that the step starts a line of its own, the dot is hidden (GtLSessionChatTurnElement>>#hideSeparatorOfWrappedStepIn:), and in a wide one it shows."

	<gtExample>
	<return: #BlScripter>
	| aChat aScripter aSeparator |
	aChat := self chatOfRecords: self workOfManyToolsRecords.
	aScripter := self scripterOn: aChat extent: 1200 @ 600.
	aSeparator := (aScripter element query // #'session-chat-work-separator')
			anyOne.
	self assert: aSeparator visibility isVisible.
	aScripter extent: 220 @ 600.
	aScripter pulseUntilReady.
	aScripter pulseUntilReady.
	aSeparator := (aScripter element query // #'session-chat-work-separator')
			anyOne.
	self assert: aSeparator visibility isHidden.
	^ aScripter
]

{ #category : #support }
GtLSessionChatElementExamples >> addTextsOf: anElement to: theTexts [
	((anElement isKindOf: BrLabel) or: [ anElement isKindOf: BrEditor ])
		ifTrue: [ ^ theTexts add: anElement text asString ].
	anElement children do: [ :each | self addTextsOf: each to: theTexts ]
]

{ #category : #examples }
GtLSessionChatElementExamples >> anApiErrorShowsAsAnError [
	"An error of the API, written in the place of an answer, shows in red as an error, not as the agent's answer; its text says Error already, so it is not said twice."

	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self scripterOn: (self chatOfRecords: self apiErrorRecords).
	self
		assert: ((aScripter element query // #'session-chat-error') all
				collect: [ :each | each text asString ]) asArray
		equals: #('API Error: Request timed out.').
	self
		assert: ((aScripter element query // #'session-chat-answer') all
				collect: [ :each | each text asString ]) asArray
		equals: #('Done.').
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> anEmptyChatSaysWhy [
	"A session without turns says why above the empty list, here that its file is empty."

	<gtExample>
	<return: #BlScripter>
	| aScripter aReason |
	aScripter := self scripterOn: (self chatOfRecords: #()).
	aReason := (aScripter element query // #'session-chat-empty-reason') anyOne.
	self assert: aReason visibility isVisible.
	self assert: aReason text asString equals: 'The file is empty'.
	self
		assert: (aScripter element query // #'session-chat-summary') anyOne text asString
		equals: '0 turns, 0 tool calls'.
	^ aScripter
]

{ #category : #'examples - following' }
GtLSessionChatElementExamples >> anExpandAtTheEndKeepsTheOpenedSectionInPlace [
	"A user at the end who opens the work of the last turn sees its start where its summary was: the layout the click causes does not scroll the list, since no content came."

	<gtExample>
	<return: #BlScripter>
	| aScripter aSummary aTop |
	aScripter := self
			scripterOn: (self chatOfRecords: (self largeClaudeRecordsOfTurns: 3 callsPerTurn: 60))
			extent: 900 @ 500.
	aScripter element showTheEnd.
	aScripter pulseUntilReady.
	self assert: aScripter element isAtTheEnd.
	aSummary := ((aScripter element query // GtLSessionChatTurnElement) all
			detect: [ :each | each turn index = 3 ]) query
			// #'session-chat-work-summary'.
	aSummary := aSummary anyOne.
	aTop := aSummary bounds inSpace top.
	BlSpace simulateClickOn: aSummary.
	aScripter pulseUntilReady.
	self
		assert: (aScripter element query // #'session-chat-tool-call') all size > 0.
	self assert: (aSummary bounds inSpace top - aTop) abs < 1.
	self assert: aScripter element isAtTheEnd not.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> anImageOnlyPromptAndARejectedCallSayWhatTheyAre [
	"A prompt that is only an image shows Image, not an empty card; a tool call the user rejected shows as rejected, not failed."

	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self scripterOn: (self chatOfRecords: self oddTurnRecords).
	self
		assert: ((aScripter element query // #'session-chat-prompt' // BrEditor) all
				collect: [ :each | each text asString ]) asArray first
		equals: 'Image'.
	self expandWorkOfTurn: 1 in: aScripter.
	self
		assert: ((aScripter element query // #'session-chat-tool-status') anyOne text asString
				beginsWith: 'rejected').
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> anInterruptedCallShowsInterrupted [
	"The row of a tool call the user interrupted says interrupted in the grey of a caption, not in the colour of a failure; the caption says once that the turn was interrupted."

	<gtExample>
	<return: #BlScripter>
	| aScripter aTurn aStatus |
	aScripter := self scripterOn: (self chatOfRecords: self interruptedToolRecords).
	aTurn := self turnElement: 1 in: aScripter.
	self
		assert: ((self captionOf: (aTurn query // #'session-chat-agent') anyOne) second
				endsWith: ' · interrupted').
	self
		assert: ((self textsIn: aTurn) count: [ :each | each = '· interrupted' ])
		equals: 1.
	self expandWorkOfTurn: 1 in: aScripter.
	aStatus := (aScripter element query // #'session-chat-tool-status') anyOne.
	self assert: (aStatus text asString beginsWith: 'interrupted').
	self
		assert: ((aStatus text attributesAt: 1)
				detect: [ :each | each isKindOf: BlTextForegroundAttribute ]) paint
		equals: GtLSessionChatElement captionColor.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> anInterruptedTurnSaysSoOnce [
	"A turn the user interrupted says so once, in its agent's caption; the interruption is not repeated as an event."

	<gtExample>
	<return: #BlScripter>
	| aScripter aTurn |
	aScripter := self scripterOn: (self chatOfRecords: self claudeRecords).
	aTurn := self turnElement: 4 in: aScripter.
	self
		assert: ((self textsIn: aTurn)
				count: [ :each | each asLowercase includesSubstring: 'interrupt' ])
		equals: 1.
	self
		assert: ((self captionOf: (aTurn query // #'session-chat-agent') anyOne) second
				endsWith: ' · interrupted').
	^ aScripter
]

{ #category : #'examples - following' }
GtLSessionChatElementExamples >> anUpdateWhileTheEndIsInViewShowsTheNewEnd [
	"When the user sees the end and turns come, update shows the end of the last new turn: the end counts when content comes, as in the ACP chat, and the end stays in view until the user moves the list."

	<gtExample>
	<return: #BlScripter>
	| aScripterAndReader aScripter aChat |
	aScripterAndReader := self followedChatOfTurns: 20.
	aScripter := aScripterAndReader key.
	aChat := aScripter element chat.
	self assert: aScripter element isAtTheEnd.
	self assert: (self lastBoundTurnIndexIn: aScripter) equals: 18.
	self
		grow: aChat
		from: aScripterAndReader value
		inBatchesOf: 1000000.
	self updateIn: aScripter.
	self assert: aChat turns size equals: 20.
	self assert: aScripter element isAtTheEnd.
	self assert: aScripter element isReachingTheEnd.
	self assert: (self lastBoundTurnIndexIn: aScripter) equals: 20.
	^ aScripter
]

{ #category : #support }
GtLSessionChatElementExamples >> assertCutsNoTextIn: aScripter [
	"No text in the chat is wider than an element it is in, unless it ends with an ellipsis; a text is measured across, so that a turn the list shows only in part counts too."

	| aChat |
	aChat := aScripter element.
	(aChat query // BlTextElement) all
		do: [ :aText | 
			(aText text asString endsWith: '…')
				ifFalse: [ | theBounds anAncestor |
					theBounds := aText bounds inSpace bounds.
					anAncestor := aText parent.
					[ anAncestor notNil and: [ anAncestor ~~ aChat ] ]
						whileTrue: [ | theOuter |
							theOuter := anAncestor bounds inSpace bounds.
							self
								assert: (theOuter left - 0.5 <= theBounds left
										and: [ theBounds right <= (theOuter right + 0.5) ])
								description: [ aText text asString printString , ' is cut' ].
							anAncestor := anAncestor parent ] ] ]
]

{ #category : #support }
GtLSessionChatElementExamples >> assertIsWhollyShown: anElement in: aScripter [
	"anElement is shown whole: no element it is in, up to the chat, cuts it."

	| anAncestor aBounds |
	aBounds := anElement bounds inSpace bounds.
	self assert: aBounds width > 0.
	anAncestor := anElement parent.
	[ anAncestor notNil and: [ anAncestor ~~ aScripter element ] ]
		whileTrue: [ self
				assert: ((anAncestor bounds inSpace bounds expandBy: 0.5) containsRect: aBounds).
			anAncestor := anAncestor parent ]
]

{ #category : #support }
GtLSessionChatElementExamples >> assertPreview: aPreview showsTheBeginningOf: anOpenText [
	"aPreview's text is the beginning of anOpenText with the same characters and, but at its line breaks, which are spaces, and in its blocks, which show their characters, the same attributes; what it shows on its one line is a beginning of what the open text shows, followed by an ellipsis when it is cut."

	| aShown aVisible theBlocks |
	self
		assert: aPreview text asString
		equals: (GtLSessionChatPreviewElement previewStringOf: anOpenText asString).
	theBlocks := GtLSessionChatPreviewElement blockIntervalsOf: anOpenText.
	1
		to: (aPreview text size min: GtLSessionChatPreviewElement previewLimit)
		do: [ :anIndex | 
			((anOpenText at: anIndex) isLineBreak
				or: [ theBlocks anySatisfy: [ :each | each includes: anIndex ] ])
				ifFalse: [ self
						assert: ((aPreview text attributesAt: anIndex) collect: [ :each | each class ])
						equals: ((anOpenText attributesAt: anIndex) collect: [ :each | each class ]) ] ].
	aShown := self visibleStringOf: aPreview shownText.
	(aShown endsWith: '…') ifTrue: [ aShown := aShown allButLast ].
	aVisible := self visibleStringOf: anOpenText.
	self
		assert: (aVisible beginsWith: aShown)
		description: [ aShown printString , ' does not begin ' , aVisible printString ].
	self assert: aPreview isWrapping not.
	self
		assert: aPreview height
		equals: GtLSessionChatTurnElement editorPadding height
				+ GtLSessionChatTurnElement textLineHeight
]

{ #category : #support }
GtLSessionChatElementExamples >> assertTriangleIsOnTheFirstLineOf: aSection [
	"The triangle is centred on the first line aSection shows, to the pixel it is drawn at, and its text starts four to fifteen points after it (fifteen for the name of a tool in its badge)."

	| aTriangle aLine |
	aTriangle := (aSection childNamed: #sidebar) children first bounds inSpace
			bounds.
	aLine := self firstLineOf: aSection.
	self assert: (aTriangle center y - aLine center y) abs <= 1.5.
	self assert: aLine left - aTriangle right >= 4.
	self assert: aLine left - aTriangle right <= 15
]

{ #category : #support }
GtLSessionChatElementExamples >> captionOf: aCard [
	"The texts of the caption of a card: its role, then its details, the parts after their dots."

	| theTexts |
	theTexts := self textsIn: (aCard query // #'session-chat-caption') all first.
	^ {theTexts first.
		' ' join: theTexts allButFirst}
]

{ #category : #examples }
GtLSessionChatElementExamples >> captionsAreReadableGrey [
	"The details of a caption (time, duration, tokens) and the status of a step are in the secondary grey of text, not in the grey of what is disabled, and in the small size of the ACP chat's captions; the role before them is in the text's colour on the faded background, as the ACP chat's sender."

	<gtExample>
	<return: #BlScripter>
	| aScripter aDetails aColor aRole |
	aScripter := self scripterOn: (self chatOfRecords: self realShapeRecords).
	aDetails := (aScripter element query // #'session-chat-caption-details') all
			first.
	aColor := ((aDetails text attributesAt: 1)
			detect: [ :each | each isKindOf: BlTextForegroundAttribute ]) paint.
	self assert: aColor equals: GtLSessionChatElement captionColor.
	self assert: aColor ~= BrGlamorousColors disabledButtonTextColor.
	self assert: (aDetails states hasState: BrSizeAdjustmentState small).
	aRole := (aScripter element query // #'session-chat-role') all first.
	self
		assert: aRole background paint color
		equals: aRole theme button fadedBackgroundColor.
	self assert: (aRole states hasState: BrSizeAdjustmentState small) not.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> captionsWriteTimesDateFirst [
	"A caption writes its time as the rest of the viewer does (GtLStoredSession class>>#timeTextOf:): local, date first, to the minute, after the role."

	<gtExample>
	<return: #BlScripter>
	| aScripter aPrompt aCaption |
	aScripter := self scripterOn: (self chatOfRecords: self realShapeRecords).
	aPrompt := aScripter element chat turns first prompt.
	self
		assert: (GtLStoredSession timeTextOf: aPrompt time)
		equals: aPrompt time asLocal printToMinute.
	aCaption := self
			captionOf: ((self turnElement: 1 in: aScripter) query // #'session-chat-prompt') anyOne.
	self
		assert: aCaption
		equals: {'You'.
				GtLStoredSession timeTextOf: aPrompt time}.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> cardsKeepToTheirWidthLimit [
	"In a wide pane a card grows to its width limit and no further, so that a step's status stays near its tool."

	<gtExample>
	<return: #BlScripter>
	| aScripter theCards |
	aScripter := self
			scripterOn: (self chatOfRecords: self realShapeRecords)
			extent: 1800 @ 700.
	theCards := (aScripter element query // #'session-chat-agent') all.
	self assert: theCards notEmpty.
	self
		assert: (theCards
				allSatisfy: [ :each | each width <= GtLSessionChatTurnElement new cardWidthLimit ]).
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> chatShowsATurnPerPrompt [
	"The chat shows a turn per prompt: the prompt in its card, the agent's card with its caption, which names the agent, and its answer; the line above the turns counts them and the tool calls, and offers the left branches of the file."

	<gtExample>
	<return: #BlScripter>
	| aScripter theTurns |
	aScripter := self scripterOn: (self chatOfRecords: self realShapeRecords).
	theTurns := (aScripter element query // GtLSessionChatTurnElement) all.
	self assert: theTurns size equals: 3.
	self
		assert: ((aScripter element query // #'session-chat-prompt' // BrEditor) all
				collect: [ :each | each text asString ]) asArray
		equals: #('Look around.' 'Also check the docs.' 'Go on.').
	self
		assert: ((aScripter element query // #'session-chat-answer') all
				collect: [ :each | each text asString ]) asArray
		equals: #('the agent went on after your next prompt' 'The agent found 3 files.' 'Done.').
	self
		assert: (theTurns
				allSatisfy: [ :each | 
					(self captionOf: (each query // #'session-chat-agent') anyOne) first
						= 'Claude Code' ]).
	self
		assert: (aScripter element query // #'session-chat-summary') anyOne text asString
		equals: '3 turns, 4 tool calls'.
	self
		assert: (aScripter element query // #'session-chat-left-branches') anyOne visibility
				isVisible.
	^ aScripter
]

{ #category : #support }
GtLSessionChatElementExamples >> clickTriangleOf: aSectionName ofTurn: anIndex in: aScripter [
	aScripter click
		// GtLSessionChatTurnElement;
		@ anIndex;
		// aSectionName;
		// #'expander--toggle';
		play
]

{ #category : #examples }
GtLSessionChatElementExamples >> commandOutputShowsWithoutItsTag [
	"A local command (/model) that Claude Code ran itself shows only its output, without the tag Claude Code wraps it in: no agent's caption and no 'no answer'."

	<gtExample>
	<return: #BlScripter>
	| aScripter aCommandTurn theTexts |
	aScripter := self scripterOn: (self chatOfRecords: self claudeRecords).
	aCommandTurn := self turnElement: 2 in: aScripter.
	theTexts := self textsIn: (aCommandTurn query // #'session-chat-agent') anyOne.
	self assert: theTexts equals: #('Command output: Set model').
	self assert: (aCommandTurn query // #'session-chat-answer') all isEmpty.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> eventsAndLeftAnswersStartWhereTheTextOfTheSectionsDoes [
	"The events of a turn, here a compaction, and an answer that a retry left start where the text of the turn's sections does."

	<gtExample>
	<return: #BlScripter>
	| aScripter aTurn anAnswerLeft |
	aScripter := self
			scripterOn: ((self chatOfRecords: self realShapeRecords) withLeftBranches: true).
	aTurn := self turnElement: 2 in: aScripter.
	anAnswerLeft := (self
			firstLineOf: (aTurn query // #'session-chat-answer') anyOne) left.
	self
		assert: ((self firstLineOf: (aTurn query // #'session-chat-left-answer') anyOne) left
				- anAnswerLeft) abs < 0.5.
	(aTurn query // #'session-chat-event') all
		do: [ :each | self assert: ((self firstLineOf: each) left - anAnswerLeft) abs < 0.5 ].
	self assert: (aTurn query // #'session-chat-event') all size equals: 2.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> eventsWrapAndShowWhole [
	"The events of a turn, a command's output and a compaction, are grey texts that wrap: a long output is read whole, on several lines."

	<gtExample>
	<return: #BlScripter>
	| aScripter anOutput theCompactions |
	aScripter := self scripterOn: (self chatOfRecords: self oddTurnRecords).
	anOutput := (aScripter element query // #'session-chat-event') anyOne.
	self assert: (anOutput isKindOf: BrEditor).
	self
		assert: anOutput text asString
		equals: 'Command output: ' , self longCommandOutput.
	self assert: anOutput height > (2 * 14).
	aScripter := self scripterOn: (self chatOfRecords: self realShapeRecords).
	theCompactions := (aScripter element query // #'session-chat-event') all
			select: [ :each | each text asString beginsWith: '—' ].
	self
		assert: (theCompactions collect: [ :each | each text asString ]) asArray
		equals: #('— The conversation was compacted (auto, 150000 tokens before) —').
	^ aScripter
]

{ #category : #support }
GtLSessionChatElementExamples >> expandWorkOfTurn: anIndex in: aScripter [
	aScripter click
		// GtLSessionChatTurnElement;
		@ anIndex;
		// #'session-chat-work-summary';
		play
]

{ #category : #examples }
GtLSessionChatElementExamples >> factsBeforeTheFirstPromptBlankNothing [
	"A file whose first conversation entries are the end of a turn and a usage shows its turns: each row is built."

	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self
			scripterOn: (self chatOfRecords: self factsBeforeThePromptRecords).
	self
		assert: (aScripter element query // GtLSessionChatTurnElement) all size
		equals: 1.
	self
		assert: ((aScripter element query // #'session-chat-answer') all
				collect: [ :each | each text asString ]) asArray
		equals: #('Done.').
	^ aScripter
]

{ #category : #support }
GtLSessionChatElementExamples >> firstBoundTurnIndexIn: aScripter [
	^ ((aScripter element query // GtLSessionChatTurnElement) all
		collect: [ :each | each turn index ]) min
]

{ #category : #support }
GtLSessionChatElementExamples >> firstLineOf: anElement [
	"The bounds, in the space, of the first line of text that anElement shows, not in a section within it, from where its text starts: the left-most of its top-most texts (a badge and a label on one line), a label's line without its padding, or the first line of an editor's paragraph, which may wrap."

	| theTexts aTop theFirstLine aText aBounds aCursor |
	theTexts := (anElement query // BlTextElement) all
			, (anElement query // BrTextEditorParagraphElement) all
			select: [ :each | 
				(self isShown: each in: anElement)
					and: [ each bounds inSpace bounds height > 0
							and: [ (each isKindOf: BlTextElement) not or: [ each text isNotEmpty ] ] ] ].
	aTop := theTexts detectMin: [ :each | each bounds inSpace bounds top ].
	theFirstLine := theTexts
			select: [ :each | 
				(each bounds inSpace bounds center y - aTop bounds inSpace bounds center y) abs
					<= 3 ].
	aText := theFirstLine detectMin: [ :each | each bounds inSpace bounds left ].
	aBounds := aText bounds inSpace bounds.
	(aText isKindOf: BrTextEditorParagraphElement)
		ifTrue: [ aCursor := aText globalCursorBoundsForIndex: 0.
			^ Rectangle
				origin: aCursor left @ aBounds top
				corner: aBounds right @ aCursor bottom ].
	^ Rectangle
		origin: (aBounds left + aText padding left) @ (aBounds top + aText padding top)
		corner: (aBounds right - aText padding right) @ (aBounds bottom - aText padding bottom)
]

{ #category : #support }
GtLSessionChatElementExamples >> followedChatOfTurns: aCount [
	"A chat element of 900x400 on a growing chat of aCount turns with one call each, of which all but the last two turns were read, shown at its end (GtLSessionChatElement>>#showTheEnd); the reader reads the rest."

	| theRecords aReader aChat aScripter |
	theRecords := self largeClaudeRecordsOfTurns: aCount callsPerTurn: 1.
	aReader := GtLSessionEntryReader
			claudeCodeOn: (self fileWithRecords: theRecords).
	aChat := self growingChatOf: aReader.
	aChat
		addBatch: (aReader
				nextBatchMaxBytes: (self
						bytesOfRecords: (theRecords first: theRecords size - (theRecords size // aCount * 2)))).
	aScripter := self scripterOn: aChat extent: 900 @ 400.
	aScripter element showTheEnd.
	aScripter pulseUntilReady.
	^ aScripter -> aReader
]

{ #category : #support }
GtLSessionChatElementExamples >> followingTheLastTurnFrom: aScrollBlock keepsItsTop: aBoolean [
	"A chat of three turns whose last one grows with its work open, taller than the pane, scrolled by aScrollBlock: after one more call and update, the turns in view stay where they were, or, when aBoolean is false, the end of the list is at its bottom."

	| theRecords aReader aChat aScripter theTops theTopsAfter |
	theRecords := self largeClaudeRecordsOfTurns: 3 callsPerTurn: 80.
	aReader := GtLSessionEntryReader
			claudeCodeOn: (self fileWithRecords: theRecords).
	aChat := self growingChatOf: aReader.
	aChat
		addBatch: (aReader
				nextBatchMaxBytes: (self bytesOfRecords: (theRecords first: theRecords size - 41))).
	aScripter := self scripterOn: aChat extent: 900 @ 600.
	aScripter element scrollToLastTurn.
	aScripter pulseUntilReady.
	self expandWorkOfTurn: 3 in: aScripter.
	aScripter
		doStep: [ :aStep | aStep block: [ aScrollBlock value: aScripter element ] ].
	aScripter pulseUntilReady.
	theTops := self topsOfTheTurnsIn: aScripter.
	aChat
		addBatch: (aReader
				nextBatchMaxBytes: (self
						bytesOfRecords: (theRecords copyFrom: theRecords size - 40 to: theRecords size - 39))).
	self updateIn: aScripter.
	theTopsAfter := self topsOfTheTurnsIn: aScripter.
	aBoolean
		ifTrue: [ self assert: theTopsAfter equals: theTops ]
		ifFalse: [ self
				assert: (aScripter element list childNamed: #scrollable) canScrollDown not.
			self assert: theTopsAfter last value < theTops last value ].
	^ aScripter
]

{ #category : #support }
GtLSessionChatElementExamples >> growingScripterOf: theRecords firstBytes: aSize [
	"A chat element on a chat that grew with the first aSize bytes of the file of theRecords, and the reader that reads the rest."

	| aReader aChat aScripter |
	aReader := GtLSessionEntryReader
			claudeCodeOn: (self fileWithRecords: theRecords).
	aChat := self growingChatOf: aReader.
	aChat addBatch: (aReader nextBatchMaxBytes: aSize).
	aScripter := self scripterOn: aChat.
	^ aScripter -> aReader
]

{ #category : #support }
GtLSessionChatElementExamples >> isShown: anElement in: aSection [
	"Whether anElement is visible in aSection and not in a section within it."

	| anAncestor |
	anAncestor := anElement.
	[ anAncestor == aSection ]
		whileFalse: [ (anAncestor visibility isVisible not or: [ anAncestor isKindOf: BrExpander ])
				ifTrue: [ ^ false ].
			anAncestor := anAncestor parent ].
	^ true
]

{ #category : #examples }
GtLSessionChatElementExamples >> largeChatBuildsOnlyTheTurnsInView [
	"A chat of 300 turns builds an element only for the turns in view, and Last turn shows the last one."

	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self
			scripterOn: (self chatOfRecords: (self largeClaudeRecordsOfTurns: 300 callsPerTurn: 2)).
	self
		assert: (aScripter element query // GtLSessionChatTurnElement) all size < 20.
	aScripter click
		// #'session-chat-last-turn';
		play.
	self
		assert: ((aScripter element query // GtLSessionChatTurnElement) all
				anySatisfy: [ :each | each turn index = 300 ]).
	^ aScripter
]

{ #category : #support }
GtLSessionChatElementExamples >> lastBoundTurnIndexIn: aScripter [
	^ ((aScripter element query // GtLSessionChatTurnElement) all
		collect: [ :each | each turn index ]) max
]

{ #category : #'examples - following' }
GtLSessionChatElementExamples >> lastTurnShowsTheEndAndTurnsThatComeAreFollowed [
	"After the user scrolled up, Last turn shows the end of the chat; turns that come then are followed."

	<gtExample>
	<return: #BlScripter>
	| aScripterAndReader aScripter |
	aScripterAndReader := self followedChatOfTurns: 20.
	aScripter := aScripterAndReader key.
	self seekScrollbarOf: aScripter to: 0.25.
	self assert: aScripter element isAtTheEnd not.
	BlSpace
		simulateClickOn: (aScripter element query // #'session-chat-last-turn') anyOne.
	aScripter pulseUntilReady.
	self assert: aScripter element isAtTheEnd.
	self
		grow: aScripter element chat
		from: aScripterAndReader value
		inBatchesOf: 1000000.
	self updateIn: aScripter.
	self assert: aScripter element isAtTheEnd.
	self assert: (self lastBoundTurnIndexIn: aScripter) equals: 20.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> leftBranchesToggleShowsTheRetriedAnswer [
	"The Left branches toggle shows the chat with what a rewind or a retry left: the retried answer appears grey below the answer, and the toggle hides it again. The toggle changes what the element shows, not the chat."

	<gtExample>
	<return: #BlScripter>
	| aScripter aChat |
	aChat := self chatOfRecords: self realShapeRecords.
	aScripter := self scripterOn: aChat.
	self
		assert: (aScripter element query // #'session-chat-left-answer') all isEmpty.
	aScripter click
		// #'session-chat-left-branches';
		play.
	self assert: aScripter element includesLeftBranches.
	self assert: aChat includesLeftBranches not.
	self assert: aScripter element chat == aChat.
	self
		assert: (aScripter element query // #'session-chat-left-answer') anyOne text asString
		equals: 'Left by a rewind or a retry: An answer that was retried.'.
	aScripter click
		// #'session-chat-left-branches';
		play.
	self assert: aScripter element includesLeftBranches not.
	self
		assert: (aScripter element query // #'session-chat-left-answer') all isEmpty.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> leftBranchesToggleWorksOnAGrowingChat [
	"The Left branches toggle of a chat that grows: turned on before the retry is in the file, it shows the retried answer after the chat grew and the element updated; turned off, it shows the chat without it, grown as far."

	<gtExample>
	<return: #BlScripter>
	| theRecords aScripterAndReader aScripter aReader aChat |
	theRecords := self realShapeRecords.
	aScripterAndReader := self
			growingScripterOf: theRecords
			firstBytes: (self bytesOfRecords: (theRecords first: 2)).
	aScripter := aScripterAndReader key.
	aReader := aScripterAndReader value.
	aChat := aScripter element chat.
	aScripter element showLeftBranches: true.
	aScripter pulseUntilReady.
	self
		grow: aChat
		from: aReader
		inBatchesOf: 200.
	self updateIn: aScripter.
	self
		assert: (aScripter element query // #'session-chat-left-answer') anyOne text asString
		equals: 'Left by a rewind or a retry: An answer that was retried.'.
	self
		assert: (aScripter element query // #'session-chat-left-branches') anyOne visibility
				isVisible.
	aScripter click
		// #'session-chat-left-branches';
		play.
	self assert: aScripter element includesLeftBranches not.
	self
		assert: (aScripter element query // #'session-chat-left-answer') all isEmpty.
	self assert: aScripter element list items size equals: aChat turns size.
	self assert: aChat includesLeftBranches not.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> longAnswerIsCutWithShowAll [
	"An answer longer than the text limit is cut there; Show all opens the answer's entry, whose Text view shows it whole."

	<gtExample>
	<return: #BlScripter>
	| aLongText aScripter anAnswer aSpawned |
	aLongText := String new: 5000 withAll: $a.
	aScripter := self
			scripterOn: (self
					chatOfRecords: {self
								record: 'user'
								uuid: 'u1'
								parent: nil
								message: 'Write a lot.'.
							(self
								record: 'assistant'
								uuid: 'a1'
								parent: 'u1'
								message: nil)
								at: 'message'
									put: (self assistantMessage: 'm1' blocks: {self text: aLongText});
								yourself})
			extent: 900 @ 1800.
	anAnswer := (aScripter element query // #'session-chat-answer') anyOne.
	self
		assert: anAnswer text size
		equals: GtLSessionChatTurnElement new textLimit + 1.
	aSpawned := self
			spawnedBy: [ aScripter click
					// #'session-chat-show-all';
					play ]
			in: aScripter.
	self assert: aSpawned text equals: aLongText.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> longWorkShowsTheFirstHundredStepsThenAllInPlace [
	"A work of 122 steps shows the first 100 once expanded, then one button, Show all; it adds the other steps after them, in the same rows, and opens nothing: the rows shown stay where they were, so the reader keeps their place, and every step is a row, in the file's order. A turn shown again still shows them all."

	<gtExample>
	<return: #BlScripter>
	| aScripter aButton aSpawned theRows aRow aTop |
	aScripter := self
			scripterOn: (self chatOfRecords: self workOfManyToolsRecords)
			extent: 900 @ 2600.
	self expandWorkOfTurn: 1 in: aScripter.
	theRows := (aScripter element query // #'session-chat-tool-call') all.
	self assert: theRows size equals: 100.
	aRow := theRows last.
	aTop := aRow bounds inSpace top.
	aButton := (aScripter element query // #'session-chat-show-all-steps') anyOne.
	self assert: aButton label asString equals: 'Show all (122 steps)'.
	aSpawned := self
			spawnedBy: [ aScripter click
					// #'session-chat-show-all-steps';
					play ]
			in: aScripter.
	self assert: aSpawned isNil.
	self
		assert: (aScripter element query // #'session-chat-show-all-steps') all isEmpty.
	theRows := (aScripter element query // #'session-chat-tool-call') all.
	self assert: theRows size equals: 122.
	self assert: (theRows at: 100) == aRow.
	self assert: (aRow bounds inSpace top - aTop) abs < 1.
	self
		assert: (theRows
				collect: [ :each | (each query // #'session-chat-step-input') anyOne text asString ])
				asArray
		equals: ((1 to: 122) collect: [ :i | 'bash check-' , i printString , '.sh' ])
				asArray.
	aScripter
		doStep: [ :aStep | 
			aStep
				block: [ (self turnElement: 1 in: aScripter)
						turn: (self turnElement: 1 in: aScripter) turn ] ].
	aScripter pulseUntilReady.
	self
		assert: (aScripter element query // #'session-chat-tool-call') all size
		equals: 122.
	^ aScripter
]

{ #category : #fixtures }
GtLSessionChatElementExamples >> markdownRecords [
	"A prompt and two answers in Markdown: inline code, a link, a method reference and tables."

	^ {self
			record: 'user'
			uuid: 'u1'
			parent: nil
			message: 'Please run `make test` and see [the docs](http://x.y).'.
		(self
			record: 'assistant'
			uuid: 'a1'
			parent: 'u1'
			message: nil)
			at: 'message'
				put: (self
						assistantMessage: 'm1'
						blocks: {self
									text: 'Run `GtLSessionChat>>#addBatch:` then:' , String lf , '| a | b |' , String lf
											, '|---|---|' , String lf , '| 1 | 2 |'});
			yourself.
		self
			record: 'user'
			uuid: 'u2'
			parent: 'a1'
			message: 'Next.'.
		(self
			record: 'assistant'
			uuid: 'a2'
			parent: 'u2'
			message: nil)
			at: 'message'
				put: (self
						assistantMessage: 'm2'
						blocks: {self text: '| col | val |' , String lf , '|---|---|' , String lf , '| x | 1 |'});
			yourself}
]

{ #category : #'examples - tool calls' }
GtLSessionChatElementExamples >> partsOfAToolCallLineGiveWayWidestFirst [
	"The badge and the flags of a tool call's line keep their whole widths while they fit; else the widest give way first, each down to partMinWidth (GtLSessionChatWorkElement class>>#widthsOf:within:)."

	<gtExample>
	<return: #Array>
	| theWidths |
	self
		assert: (GtLSessionChatWorkElement widthsOf: #(50 120) within: 200)
		equals: #(50 120).
	theWidths := GtLSessionChatWorkElement widthsOf: #(50 120) within: 130.
	self assert: theWidths equals: #(50 80).
	theWidths := GtLSessionChatWorkElement widthsOf: #(150 120) within: 130.
	self assert: theWidths equals: #(65 65).
	theWidths := GtLSessionChatWorkElement widthsOf: #(150 120) within: 20.
	self
		assert: theWidths
		equals: {GtLSessionChatWorkElement partMinWidth.
				GtLSessionChatWorkElement partMinWidth}.
	^ theWidths
]

{ #category : #fixtures }
GtLSessionChatElementExamples >> previewSampleRecords [
	"Three turns whose prompts and answers are the preview samples."

	| theTexts theRecords |
	theTexts := self previewSampleTexts.
	theRecords := OrderedCollection new.
	1
		to: 3
		do: [ :anIndex | 
			theRecords
				add: (self
						record: 'user'
						uuid: 'u' , anIndex printString
						parent: (anIndex = 1
								ifTrue: [ nil ]
								ifFalse: [ 'a' , (anIndex - 1) printString ])
						message: (theTexts at: anIndex * 2 - 1));
				add: ((self
						record: 'assistant'
						uuid: 'a' , anIndex printString
						parent: 'u' , anIndex printString
						message: nil)
						at: 'message'
							put: (self
									assistantMessage: 'm' , anIndex printString
									blocks: {self text: (theTexts at: anIndex * 2)});
						yourself) ].
	^ theRecords asArray
]

{ #category : #fixtures }
GtLSessionChatElementExamples >> previewSampleTexts [
	"Markdown that a preview of its own reading lost or changed: a heading with # inside, GT annotations, a bracket before a link, bold inside a word, double-backtick code, a bar in a code span, nested quotes, escapes, and a table."

	| aLf |
	aLf := String lf.
	^ {'## Fix the C# parser, issue #42' , aLf , 'It is fixed.'.
		'See {{gtClass:GtLSessionChat}} and {{gtMethod:GtLSessionChat>>#addBatch:}}.'.
		'See array[0] and [docs](http://x). Call foo__init__bar now.'.
		'Use ``a`b`` here, and | a `x|y` | b |'.
		'> > nested quote' , aLf , 'Escaped \*star\* and \`tick\`'.
		'| col | val |' , aLf , '|---|---|' , aLf , '| x | 1 |'}
]

{ #category : #examples }
GtLSessionChatElementExamples >> promptAndAnswerAreSectionsOpenAtFirst [
	"A turn shows its prompt and its answer each in a section, open at first, and its work collapsed; a section's line is built only when it is collapsed. The triangle collapses the answer to its line, and a click on the line opens it again."

	<gtExample>
	<return: #BlScripter>
	| aScripter aTurn anAnswer |
	aScripter := self scripterOn: (self chatOfRecords: self realShapeRecords).
	aTurn := self turnElement: 2 in: aScripter.
	self assert: (aTurn query // #'session-chat-prompt-section') anyOne isExpanded.
	self assert: (aTurn query // #'session-chat-work-section') anyOne isCollapsed.
	anAnswer := (aTurn query // #'session-chat-answer-section') anyOne.
	self assert: anAnswer isExpanded.
	self
		assert: (aTurn query // #'session-chat-answer') anyOne text asString
		equals: 'The agent found 3 files.'.
	self assert: (aTurn query // #'session-chat-prompt-preview') all isEmpty.
	self assert: (aTurn query // #'session-chat-answer-preview') all isEmpty.
	self
		clickTriangleOf: #'session-chat-answer-section'
		ofTurn: 2
		in: aScripter.
	self assert: anAnswer isCollapsed.
	self assert: (aTurn query // #'session-chat-answer') all isEmpty.
	self
		assert: (aTurn query // #'session-chat-answer-preview') anyOne text asString
		equals: aTurn turn answerPreview.
	aScripter click
		// GtLSessionChatTurnElement;
		@ 2;
		// #'session-chat-answer-preview';
		play.
	self assert: anAnswer isExpanded.
	self
		assert: (aTurn query // #'session-chat-answer') anyOne text asString
		equals: 'The agent found 3 files.'.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> readsTheChatUnderItsLock [
	"Every read of the chat by the element takes the chat's lock (GtLSessionChat>>#critical:), so that a chat that grows in another process is read whole: binding a turn, the header, a section built only when it is expanded, the rows Show all adds a slice per frame, and what a click on a row opens. The chat's run here notes each read of it made without the lock held (GtLSessionChatLockCheckingRun): the element reads it where it reads the model, for a turn's state, a row's extras and what a click opens."

	<gtExample>
	<return: #BlScripter>
	| aChat aLock aRun aScripter aCount |
	aChat := self chatOfRecords: self workOfManyToolsRecords.
	aLock := GtLSessionChatCountingLock new.
	aChat lock: aLock.
	aRun := GtLSessionChatLockCheckingRun new
			lock: aLock;
			yourself.
	aChat run: aRun.
	aScripter := self scripterOn: aChat extent: 900 @ 2600.
	self assert: aLock count > 0.
	aCount := aLock count.
	self expandWorkOfTurn: 1 in: aScripter.
	self assert: aLock count > aCount.
	self
		clickTriangleOf: #'session-chat-answer-section'
		ofTurn: 1
		in: aScripter.
	aScripter click
		// #'session-chat-show-all-steps';
		play.
	self
		spawnedBy: [ aScripter click
				// #'session-chat-tool-call';
				@ 110;
				play ]
		in: aScripter.
	self assert: aRun reads > 0.
	self assert: aRun unlockedReads asArray equals: #().
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> rebindingKeepsTheStyledAnswerAndTheSectionsAsTheUserLeftThem [
	"A row of the list is bound again when it scrolls back into view: the answer styled the first time is shown again, not styled again, and the sections stay as the user left them, here the work of the first turn expanded and the answer of the second collapsed, whose content is not built."

	<gtExample>
	<return: #BlScripter>
	| aScripter aTurnElement aStyled |
	aScripter := self scripterOn: (self chatOfRecords: self realShapeRecords).
	self expandWorkOfTurn: 1 in: aScripter.
	aTurnElement := self turnElement: 2 in: aScripter.
	aStyled := (aTurnElement query // #'session-chat-answer') anyOne text.
	aScripter
		doStep: [ :aStep | aStep block: [ aTurnElement turn: aTurnElement turn ] ].
	self
		assert: (aTurnElement query // #'session-chat-answer') anyOne text == aStyled.
	self
		clickTriangleOf: #'session-chat-answer-section'
		ofTurn: 2
		in: aScripter.
	aScripter
		doStep: [ :aStep | aStep block: [ aTurnElement turn: aTurnElement turn ] ].
	aScripter pulseUntilReady.
	self
		assert: (aTurnElement query // #'session-chat-answer-section') anyOne isCollapsed.
	self assert: (aTurnElement query // #'session-chat-answer') all isEmpty.
	self
		assert: (aTurnElement query // #'session-chat-answer-preview') anyOne text asString
		equals: 'The agent found 3 files.'.
	aTurnElement := self turnElement: 1 in: aScripter.
	aScripter
		doStep: [ :aStep | aStep block: [ aTurnElement turn: aTurnElement turn ] ].
	aScripter pulseUntilReady.
	self
		assert: (aTurnElement query // GtLSessionChatWorkElement) all size
		equals: 1.
	^ aScripter
]

{ #category : #support }
GtLSessionChatElementExamples >> scripterOn: aChat [
	^ self scripterOn: aChat extent: 900 @ 700
]

{ #category : #support }
GtLSessionChatElementExamples >> scripterOn: aChat extent: aPoint [
	| aScripter |
	aScripter := BlScripter new
			extent: aPoint;
			element: (GtLSessionChatElement new chat: aChat);
			yourself.
	aScripter pulseUntilReady.
	^ aScripter
]

{ #category : #support }
GtLSessionChatElementExamples >> sectionsIn: aScripter [
	^ (aScripter element query // BrExpander) all
		select: [ :each | each id asSymbol beginsWith: 'session-chat-' ]
]

{ #category : #support }
GtLSessionChatElementExamples >> seekScrollbarOf: aScripter to: aFraction [
	"A click on the track of the list's scrollbar at aFraction of its height, as a user drags or clicks it: the scrollbar scrolls the list without a scroll event of its own."

	| aBar aPosition |
	aBar := (aScripter element query // BlVerticalScrollbarElement) anyOne.
	aPosition := aBar track boundsInSpace center x
			@ (aBar boundsInSpace top + ((aBar height - aBar thumb height) * aFraction)).
	aScripter space
		dispatchEvent: (BlMouseDownEvent primary
				position: aPosition;
				timestamp: DateAndTime now).
	aScripter pulse.
	aScripter space
		dispatchEvent: (BlMouseUpEvent primary
				position: aPosition;
				timestamp: DateAndTime now).
	aScripter pulseUntilReady
]

{ #category : #examples }
GtLSessionChatElementExamples >> showAllOfALargeWorkAddsItsRowsInSlices [
	"Show all of a work of 1000 steps adds the rows of the other steps a slice per frame (GtLSessionChatWorkElement class>>#sliceSize), so that no frame builds them all: the button's action, run outside a frame, adds only the first slice; once the frames added them, every step has its row."

	<gtExample>
	<return: #BlScripter>
	| aScripter aWork aCount |
	aScripter := self
			scripterOn: (self chatOfRecords: (self largeClaudeRecordsOfTurns: 1 callsPerTurn: 1000))
			extent: 900 @ 2600.
	self expandWorkOfTurn: 1 in: aScripter.
	aWork := (aScripter element query // GtLSessionChatWorkElement) anyOne.
	(aScripter element query // #'session-chat-show-all-steps') anyOne action value.
	aCount := (aScripter element query // #'session-chat-tool-call') all size.
	self assert: aCount <= (100 + GtLSessionChatWorkElement sliceSize).
	self assert: aWork hasStepsToShow.
	aScripter pulseUntilReady.
	self assert: aWork hasStepsToShow not.
	self
		assert: (aScripter element query // #'session-chat-tool-call') all size
		equals: 1000.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> showAllOfSeveralAnswersOpensTheTurnOnItsAnswer [
	"When the agent answered in several messages and their text is cut, Show all opens the turn on its Answer view, which shows them all."

	<gtExample>
	<return: #BlScripter>
	| aScripter anEvent |
	aScripter := self
			scripterOn: (self chatOfRecords: self severalAnswersRecords)
			extent: 900 @ 1800.
	anEvent := nil.
	aScripter element
		when: GtPhlowObjectToSpawn
		do: [ :theEvent | 
			theEvent consumed: true.
			anEvent := theEvent ].
	aScripter click
		// #'session-chat-show-all';
		play.
	self assert: anEvent object == aScripter element chat turns first.
	self assert: anEvent selectionState tabIdentifier string equals: 'Answer'.
	^ aScripter
]

{ #category : #support }
GtLSessionChatElementExamples >> shownTextOf: aLabel [
	"What a one-line label shows of its text: the start of it and an ellipsis when it is cut."

	^ (aLabel query // GtLSessionChatEllipsisTextElement) anyOne text asString
]

{ #category : #support }
GtLSessionChatElementExamples >> spawnedBy: aBlock in: aScripter [
	"The object that aBlock spawns from the scripter's element, caught before any pager shows it."

	| aSpawned |
	aSpawned := nil.
	aScripter element
		when: GtPhlowObjectToSpawn
		do: [ :anEvent | 
			anEvent consumed: true.
			aSpawned := anEvent object ].
	aBlock value.
	aScripter pulseUntilReady.
	^ aSpawned
]

{ #category : #examples }
GtLSessionChatElementExamples >> subagentButtonOpensTheSidecarSession [
	"The Sub-agent button of an Agent call opens the stored session of its sidecar, which opens on its own chat; a click on the call's row opens the call."

	<gtExample>
	<return: #BlScripter>
	| aSession aScripter aSpawned |
	aSession := self nestedSubagentStore sessionWithId: 's'.
	aScripter := self scripterOn: (GtLSessionChat on: aSession readEntries).
	self expandWorkOfTurn: 1 in: aScripter.
	aSpawned := self
			spawnedBy: [ aScripter click
					// #'session-chat-subagent';
					@ 1;
					play ]
			in: aScripter.
	self assert: aSpawned agentId equals: 'a1'.
	self assert: aSpawned parentSession == aSession.
	self
		assert: (aSpawned gtDefaultInspectorTool tools first isKindOf: GtLStoredSessionTool).
	aSpawned := self
			spawnedBy: [ aScripter click
					// #'session-chat-tool-call';
					@ 2;
					play ]
			in: aScripter.
	self assert: aSpawned name equals: 'Workflow'.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> subagentButtonSaysWhenItsFileIsGone [
	"An Agent call whose sub-agent has no file of its own to open (its sidecar is gone) says so on its Sub-agent button."

	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self scripterOn: (self chatOfRecords: self realShapeRecords).
	self expandWorkOfTurn: 1 in: aScripter.
	self
		assert: ((aScripter element query // #'session-chat-subagent') all
				collect: [ :each | each label asString ]) asArray
		equals: #('Sub-agent: file gone').
	^ aScripter
]

{ #category : #support }
GtLSessionChatElementExamples >> textsIn: anElement [
	"The texts of the labels and editors in anElement, in order."

	| theTexts |
	theTexts := OrderedCollection new.
	self addTextsOf: anElement to: theTexts.
	^ theTexts asArray
]

{ #category : #examples }
GtLSessionChatElementExamples >> theEndStaysInViewWhenTheLastTurnGrows [
	"When the user saw the end of the chat and only the last turn grew, here by a long answer, update shows the end again: the end of the answer is at the bottom of the list."

	<gtExample>
	<return: #BlScripter>
	| theRecords aLongAnswer aScripterAndReader aScripter aReader aChat aLast anAnswer |
	theRecords := (self largeClaudeRecordsOfTurns: 30 callsPerTurn: 1)
			asOrderedCollection.
	aLongAnswer := String lf
			join: ((1 to: 60)
					collect: [ :each | 'Line ' , each printString , ' of the long answer.' ]).
	(theRecords last at: 'message') at: 'content' put: {self text: aLongAnswer}.
	aScripterAndReader := self
			growingScripterOf: theRecords
			firstBytes: (self bytesOfRecords: theRecords allButLast).
	aScripter := aScripterAndReader key.
	aReader := aScripterAndReader value.
	aChat := aScripter element chat.
	aScripter element scrollToLastTurn.
	aScripter pulseUntilReady.
	self
		grow: aChat
		from: aReader
		inBatchesOf: 1000000.
	self updateIn: aScripter.
	aLast := (aScripter element query // GtLSessionChatTurnElement) all
			detect: [ :each | each turn == aChat turns last ].
	anAnswer := (aLast query // #'session-chat-answer') all last.
	self
		assert: (anAnswer bounds inSpace bottom - aScripter element list bounds inSpace bottom)
				abs < 30.
	^ aScripter
]

{ #category : #'examples - tool calls' }
GtLSessionChatElementExamples >> theExtrasOfARunAreAButtonAndAFlagInTheRow [
	"What a chat's run adds to a tool call's row is data (GtLSessionChatToolCallExtra): a button shows as a tiny icon button with its label as the tooltip, a flag as a coloured label; at 900 px the flag is whole, in a narrow pane it ends with an ellipsis and keeps a few characters, and the input keeps some too (GtLSessionChatWorkElement>>#fitPartsOf:)."

	<gtExample>
	<return: #BlScripter>
	| aChat aRun aScripter aRow aFlag anInput |
	aChat := self
			chatOfRecords: (self largeClaudeRecordsOfTurns: 1 callsPerTurn: 2).
	aRun := GtLSessionChatExampleRun new.
	aRun withExtras.
	aChat run: aRun.
	self
		assert: (aRun extrasOfToolCall: aChat turns first toolCalls first) first isButton.
	self
		assert: (aRun extrasOfToolCall: aChat turns first toolCalls first) last isButton not.
	aScripter := self scripterOn: aChat extent: 900 @ 600.
	self expandWorkOfTurn: 1 in: aScripter.
	aRow := (aScripter element query // #'session-chat-tool-call') all first.
	self
		assert: ((aRow query // #'session-chat-example-extra') anyOne isKindOf: BrButton).
	aFlag := (aRow query // #'session-chat-example-flag') anyOne.
	self assert: aFlag width >= ((aFlag userData at: #chatNaturalWidth) - 0.5).
	aScripter extent: 330 @ 600.
	aScripter pulseUntilReady.
	aScripter pulseUntilReady.
	aRow := (aScripter element query // #'session-chat-tool-call') all first.
	aFlag := (aRow query // #'session-chat-example-flag') anyOne.
	anInput := (aRow query // #'session-chat-step-input') anyOne.
	self assert: aFlag width < (aFlag userData at: #chatNaturalWidth).
	self assert: aFlag width >= (GtLSessionChatWorkElement partMinWidth - 0.5).
	self assert: anInput width >= 28.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> theFileTurnTakesThePlaceOfThePendingTurn [
	"When the file shows the prompt of the pending turn (thePendingTurnShowsItsPromptAndThatTheAgentWorks), update shows the file's turn in its place."

	<gtExample>
	<return: #BlScripter>
	| aScripter aChat aReader |
	aScripter := self thePendingTurnShowsItsPromptAndThatTheAgentWorks.
	aChat := aScripter element chat.
	aReader := aChat entries reader.
	self
		grow: aChat
		from: aReader
		inBatchesOf: 1000000.
	self updateIn: aScripter.
	self assert: (self turnElement: 2 in: aScripter) turn == aChat turns second.
	self
		assert: (aScripter element query // GtLSessionChatTurnElement) all size
		equals: 2.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> theHeaderCountsThePendingTurn [
	"The line above the turns counts the turn of a prompt the agent was given that the file does not show yet, as the list shows it."

	<gtExample>
	<return: #BlScripter>
	| theRecords aScripter aChat aRun |
	theRecords := self largeClaudeRecordsOfTurns: 2 callsPerTurn: 1.
	aScripter := (self
			growingScripterOf: theRecords
			firstBytes: (self bytesOfRecords: (theRecords first: 4))) key.
	aChat := aScripter element chat.
	self
		assert: ((aScripter element query // #'session-chat-summary') anyOne text asString
				beginsWith: '1 turn,').
	aRun := GtLSessionChatExampleRun new.
	aRun
		pendingPrompt: 'Prompt 2: read the files of part 2.'
		at: aChat turns last lastTime.
	aChat run: aRun.
	self updateIn: aScripter.
	self assert: aScripter element list items size equals: 2.
	self
		assert: ((aScripter element query // #'session-chat-summary') anyOne text asString
				beginsWith: '2 turns,').
	^ aScripter
]

{ #category : #'examples - work' }
GtLSessionChatElementExamples >> theLatestStepOfAnMcpToolShowsItsNameApartFromItsInput [
	"The work's line ends with the latest step as its row shows it: the name of an MCP tool, which has a colon and a space, in its badge, and its input after it in the chat's text."

	<gtExample>
	<return: #BlScripter>
	| aScripter aStep |
	aScripter := self
			scripterOn: (self chatOfRecords: (self workOfManyToolsRecords first: 225))
			extent: 640 @ 600.
	aStep := ((self turnElement: 1 in: aScripter) query
			// #'session-chat-work-latest-step') anyOne.
	self
		assert: ((aStep query // #'session-chat-work-latest-kind') anyOne
				isKindOf: GtLSessionChatBadgeElement).
	self
		assert: (aStep query // #'session-chat-work-latest-kind') anyOne text asString
		equals: 'gt-image: smalltalkCodeEvaluation'.
	self
		assert: (aStep query // #'session-chat-work-latest') anyOne text asString
		equals: 'bash check-112.sh'.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> thePendingTurnShowsItsPromptAndThatTheAgentWorks [
	"A prompt the agent was given that the file does not show yet shows as the last turn: its prompt, and the agent's card that says it works on it."

	<gtExample>
	<return: #BlScripter>
	| theRecords aScripterAndReader aScripter aReader aChat aRun aPending |
	theRecords := self largeClaudeRecordsOfTurns: 2 callsPerTurn: 1.
	aScripterAndReader := self
			growingScripterOf: theRecords
			firstBytes: (self bytesOfRecords: (theRecords first: 4)).
	aScripter := aScripterAndReader key.
	aReader := aScripterAndReader value.
	aChat := aScripter element chat.
	aRun := GtLSessionChatExampleRun new.
	aRun
		pendingPrompt: 'Prompt 2: read the files of part 2.'
		at: aChat turns last lastTime.
	aRun working: 2.
	aChat run: aRun.
	self updateIn: aScripter.
	aPending := self turnElement: 2 in: aScripter.
	self assert: aPending turn == (aChat run pendingTurnIn: aChat).
	self
		assert: (aPending query // #'session-chat-prompt' // BrEditor) anyOne text asString
		equals: 'Prompt 2: read the files of part 2.'.
	self
		assert: ((self captionOf: (aPending query // #'session-chat-agent') anyOne) second
				endsWith: 'working…').
	^ aScripter
]

{ #category : #'examples - work' }
GtLSessionChatElementExamples >> theStatusOfACallIsJustAfterItsInputWithOrWithoutAFlag [
	"In a pane of 640 points the status of a tool call is just after its input, with or without what the chat's run adds to the call; the flags and buttons the run adds are at the right end of the row."

	<gtExample>
	<return: #Array>
	| thePlaces |
	thePlaces := #(false true)
			collect: [ :hasExtras | 
				| aChat aRun aScripter aRow anInput aStatus |
				aChat := self
						chatOfRecords: (self largeClaudeRecordsOfTurns: 1 callsPerTurn: 2).
				aRun := GtLSessionChatExampleRun new.
				hasExtras ifTrue: [ aRun withExtras ].
				aChat run: aRun.
				aScripter := self scripterOn: aChat extent: 640 @ 600.
				self expandWorkOfTurn: 1 in: aScripter.
				aRow := (aScripter element query // #'session-chat-tool-call') all first.
				anInput := (aRow query // #'session-chat-step-input') anyOne.
				aStatus := (aRow query // #'session-chat-tool-status') anyOne.
				self
					assert: (aStatus bounds inParent left - anInput bounds inParent right - 6) abs < 1.
				hasExtras
					ifTrue: [ self
							assert: (aRow query // #'session-chat-example-flag') anyOne bounds inParent right
									>= (aRow width - 40) ].
				aStatus bounds inParent left ].
	self assert: (thePlaces first - thePlaces last) abs < 1.
	^ thePlaces
]

{ #category : #examples }
GtLSessionChatElementExamples >> theWorkKeepsItsSummaryWhenItExpands [
	"The work's line stays the same, in the same place, when the work expands, with its steps below it, and the triangle stays on it; collapsed again, it is the same line."

	<gtExample>
	<return: #BlScripter>
	| aScripter aSection theTexts aTop |
	aScripter := self scripterOn: (self chatOfRecords: self workOfManyToolsRecords).
	aSection := ((self turnElement: 1 in: aScripter) query
			// #'session-chat-work-section') anyOne.
	theTexts := self
			textsIn: (aSection query // #'session-chat-work-summary') anyOne.
	aTop := (aSection query // #'session-chat-work-summary') anyOne bounds inSpace
			top.
	self expandWorkOfTurn: 1 in: aScripter.
	self assert: aSection isExpanded.
	self
		assert: (self textsIn: (aSection query // #'session-chat-work-summary') anyOne)
		equals: theTexts.
	self
		assert: (aSection query // #'session-chat-work-summary') anyOne bounds inSpace top
		equals: aTop.
	self assert: (aSection query // #'session-chat-tool-call') all notEmpty.
	self assertTriangleIsOnTheFirstLineOf: aSection.
	self expandWorkOfTurn: 1 in: aScripter.
	self assert: aSection isCollapsed.
	self
		assert: (self textsIn: (aSection query // #'session-chat-work-summary') anyOne)
		equals: theTexts.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> toolCallExtrasOfTheRunShowInTheRow [
	"A chat's run can add elements to the row of a tool call, after its status, and say what a click on the row opens: here its button and the call's tool use. A stored chat adds none and opens the call."

	<gtExample>
	<return: #BlScripter>
	| aChat aRun aScripter aSpawned |
	aChat := self
			chatOfRecords: (self largeClaudeRecordsOfTurns: 1 callsPerTurn: 2).
	aRun := GtLSessionChatExampleRun new.
	aRun withExtras.
	aChat run: aRun.
	aScripter := self scripterOn: aChat.
	self expandWorkOfTurn: 1 in: aScripter.
	self
		assert: (aScripter element query // #'session-chat-tool-call'
				// #'session-chat-example-extra') all size
		equals: 2.
	aSpawned := self
			spawnedBy: [ aScripter click
					// #'session-chat-tool-call';
					@ 1;
					play ]
			in: aScripter.
	self assert: aSpawned == aChat turns first toolCalls first use.
	aScripter := self
			scripterOn: (self chatOfRecords: (self largeClaudeRecordsOfTurns: 1 callsPerTurn: 2)).
	self expandWorkOfTurn: 1 in: aScripter.
	self
		assert: (aScripter element query // #'session-chat-example-extra') all isEmpty.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> toolNamesAreBadgesInTheColourOfHowTheCallsEnded [
	"In the expanded work, a tool's name is a badge in the colour of how its call ended, as the other chats of gt4llm show a call: green when it ended, red when it failed, and the neutral grey of the work's line, which shows on a card, when the user rejected it (GtLSessionChatBadgeElement class>>#colorOf:)."

	<gtExample>
	<return: #BlScripter>
	| aScripter theBadges aColor aRejected |
	aColor := [ :aBadge | aBadge background paint color ].
	aScripter := self scripterOn: (self chatOfRecords: self realShapeRecords).
	self expandWorkOfTurn: 1 in: aScripter.
	theBadges := (aScripter element query // #'session-chat-tool-call') all
			collect: [ :each | (each query // #'session-chat-tool-name') anyOne ].
	self
		assert: (theBadges collect: [ :each | each text asString ]) asArray
		equals: #('Read' 'Read' 'Agent' 'Bash').
	self
		assert: (theBadges collect: aColor) asArray
		equals: ({BrGlamorousColors successBackgroundColor.
				BrGlamorousColors successBackgroundColor.
				BrGlamorousColors successBackgroundColor.
				BrGlamorousColors errorBackgroundColor}
				collect: [ :each | each alpha: 0.35 ]).
	aScripter := self scripterOn: (self chatOfRecords: self oddTurnRecords).
	self expandWorkOfTurn: 1 in: aScripter.
	aRejected := (aScripter element query // #'session-chat-tool-name') anyOne.
	self
		assert: (aColor value: aRejected)
		equals: BrGlamorousColors neutralBackgroundColor.
	self
		assert: (aColor value: aRejected)
		equals: (aColor value: (aScripter element query // #'session-chat-work-badge') anyOne).
	self assert: (aColor value: aRejected) alpha equals: 1.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> toolRowsUseTheFontsOfTheAcpChat [
	"A step's row is as the ACP chat's tool line: the tool's name in a small badge, its input in the chat's text, black and in the regular size, and its status small and grey, with how long the call took when it took a second or more."

	<gtExample>
	<return: #BlScripter>
	| aScripter aRow anInput aStatus |
	aScripter := self
			scripterOn: (self chatOfRecords: (self largeClaudeRecordsOfTurns: 1 callsPerTurn: 2)).
	self expandWorkOfTurn: 1 in: aScripter.
	aRow := (aScripter element query // #'session-chat-tool-call') all first.
	self
		assert: ((aRow query // #'session-chat-tool-name') anyOne states
				hasState: BrSizeAdjustmentState small).
	anInput := (aRow query // BrLabel) all
			detect: [ :each | each text asString = '/tmp/p/file-1.st' ].
	self assert: (anInput states hasState: BrSizeAdjustmentState small) not.
	self
		assert: ((anInput text attributesAt: 1)
				noneSatisfy: [ :each | each isKindOf: BlTextForegroundAttribute ]).
	aStatus := (aRow query // #'session-chat-tool-status') anyOne.
	self assert: (aStatus states hasState: BrSizeAdjustmentState small).
	self
		assert: aScripter element chat turns first toolCalls first duration < 1 second.
	self assert: aStatus text asString equals: 'done'.
	^ aScripter
]

{ #category : #support }
GtLSessionChatElementExamples >> topsOfTheTurnsIn: aScripter [
	"The index of each turn in view with the top of its element in the space, in the order of the turns."

	^ ((aScripter element query // GtLSessionChatTurnElement) all
		collect: [ :each | each turn index -> each bounds inSpace top rounded ])
		asSortedCollection asArray
]

{ #category : #examples }
GtLSessionChatElementExamples >> trianglesAndLinesHaveTheExpanderAptitudesPaint [
	"The triangles of the sections and their lines are in the paint of the expander's own aptitude, as in the ACP chat and the other chats of gt4llm, the light grey of the theme, not the grey of the captions."

	<gtExample>
	<return: #BlScripter>
	| aScripter aPaint theParts |
	aScripter := self scripterOn: (self chatOfRecords: self realShapeRecords).
	self expandWorkOfTurn: 1 in: aScripter.
	aPaint := BrGlamorousExpanderSubtleAptitude new borderPaint.
	theParts := (aScripter element query // #'expander--toggle') all
			, (aScripter element query // #'expander--toggle-line') all.
	self assert: theParts size > 6.
	self
		assert: (theParts
				allSatisfy: [ :each | each background paint color rawColor = aPaint rawColor ]).
	self assert: aPaint rawColor ~= GtLSessionChatElement captionColor.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> trianglesAreCentredOnTheFirstLineOfWhatTheyShow [
	"Each section's triangle is centred on the first line that the section shows and just before it: with the prompt and the answer open and the work collapsed to its summary, then with each of them toggled, the work expanded to its steps and the prompt and the answer collapsed to their lines."

	<gtExample>
	<return: #BlScripter>
	| aScripter theSections |
	aScripter := self scripterOn: (self chatOfRecords: self realShapeRecords).
	theSections := self sectionsIn: aScripter.
	self
		assert: (theSections collect: [ :each | each id asSymbol ]) asSet
		equals: #(#'session-chat-prompt-section' #'session-chat-work-section' #'session-chat-answer-section')
				asSet.
	theSections do: [ :each | self assertTriangleIsOnTheFirstLineOf: each ].
	aScripter
		doStep: [ :aStep | aStep block: [ theSections do: [ :each | each toggleExpanded ] ] ].
	self assert: (theSections select: [ :each | each isExpanded ]) size equals: 2.
	theSections do: [ :each | self assertTriangleIsOnTheFirstLineOf: each ].
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> trianglesStayOnTheFirstLineOfATextThatWraps [
	"In a narrow chat the texts wrap, here the first turn's answer, and so does the work's line: the triangle stays on the first line of the text, not in the middle of its paragraph, open and collapsed. The chat is high enough to show all turns open."

	<gtExample>
	<return: #BlScripter>
	| aScripter theSections anAnswer aParagraph |
	aScripter := self
			scripterOn: (self chatOfRecords: self realShapeRecords)
			extent: 300 @ 1000.
	theSections := self sectionsIn: aScripter.
	anAnswer := ((self turnElement: 1 in: aScripter) query
			// #'session-chat-answer-section') anyOne.
	aParagraph := (anAnswer query // BrTextEditorParagraphElement) anyOne.
	self
		assert: aParagraph bounds inSpace bounds height
				> (2 * (self firstLineOf: anAnswer) height - 1).
	theSections do: [ :each | self assertTriangleIsOnTheFirstLineOf: each ].
	aScripter
		doStep: [ :aStep | aStep block: [ theSections do: [ :each | each toggleExpanded ] ] ].
	theSections do: [ :each | self assertTriangleIsOnTheFirstLineOf: each ].
	^ aScripter
]

{ #category : #support }
GtLSessionChatElementExamples >> turnElement: anIndex in: aScripter [
	^ (aScripter element query // GtLSessionChatTurnElement) all
		detect: [ :each | each turn index = anIndex ]
]

{ #category : #examples }
GtLSessionChatElementExamples >> twoElementsOnOneChatKeepTheirViews [
	"Two elements on one chat, as the Chat view and another view of the same file: the Left branches toggle of one shows the retried answer in it only, and the other, updated, still shows the chat without it. The chat stays as it was."

	<gtExample>
	<return: #BlScripter>
	| aChat aFirst aSecond |
	aChat := self chatOfRecords: self realShapeRecords.
	aFirst := self scripterOn: aChat.
	aSecond := self scripterOn: aChat.
	aFirst click
		// #'session-chat-left-branches';
		play.
	self
		assert: (aFirst element query // #'session-chat-left-answer') all size
		equals: 1.
	self updateIn: aSecond.
	self assert: aSecond element includesLeftBranches not.
	self assert: (aSecond element query // #'session-chat-left-answer') all isEmpty.
	self
		assert: (aSecond element list items asArray
				with: aChat turns asArray
				collect: [ :aShown :aTurn | aShown == aTurn ]) asSet
		equals: #(true) asSet.
	self assert: aChat includesLeftBranches not.
	^ aFirst
]

{ #category : #support }
GtLSessionChatElementExamples >> updateIn: aScripter [
	aScripter doStep: [ :aStep | aStep block: [ aScripter element update ] ].
	aScripter pulseUntilReady
]

{ #category : #examples }
GtLSessionChatElementExamples >> updateKeepsTheTurnTheUserScrolledTo [
	"A user who scrolled up to read an earlier turn stays there when the chat grows by a turn and is updated; a user who sees the last turn is taken to the new one."

	<gtExample>
	<return: #BlScripter>
	| theRecords aScripterAndReader aScripter aReader aChat theIndexes |
	theRecords := self largeClaudeRecordsOfTurns: 30 callsPerTurn: 1.
	aScripterAndReader := self
			growingScripterOf: theRecords
			firstBytes: (self bytesOfRecords: (theRecords first: 4 * 28)).
	aScripter := aScripterAndReader key.
	aReader := aScripterAndReader value.
	aChat := aScripter element chat.
	self assert: aChat turns size equals: 28.
	aScripter
		doStep: [ :aStep | aStep block: [ aScripter element list scrollToIndex: 5 ] ].
	aScripter pulseUntilReady.
	theIndexes := [ ((aScripter element query // GtLSessionChatTurnElement) all
			collect: [ :each | each turn index ]) asSet ].
	self assert: (theIndexes value includes: 28) not.
	aChat
		addBatch: (aReader
				nextBatchMaxBytes: (self bytesOfRecords: (theRecords copyFrom: 113 to: 116))).
	self updateIn: aScripter.
	self assert: aChat turns size equals: 29.
	self assert: (theIndexes value includes: 5).
	self assert: (theIndexes value includes: 29) not.
	aScripter element scrollToLastTurn.
	aScripter pulseUntilReady.
	self
		grow: aChat
		from: aReader
		inBatchesOf: 1000000.
	self updateIn: aScripter.
	self assert: (theIndexes value includes: 30).
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> updateShowsANewTurnAndKeepsWhatTheUserOpened [
	"The chat grew while it was shown: update shows the new turn after the others, binds again only the turn that changed, here the last one, which got its answer, and keeps the work the user expanded; the first turn's row is the same and was not bound again."

	<gtExample>
	<return: #BlScripter>
	| theRecords aScripterAndReader aScripter aReader aFirstRow aFirstChild aChat |
	theRecords := self largeClaudeRecordsOfTurns: 3 callsPerTurn: 2.
	aScripterAndReader := self
			growingScripterOf: theRecords
			firstBytes: (self bytesOfRecords: (theRecords first: 11)).
	aScripter := aScripterAndReader key.
	aReader := aScripterAndReader value.
	aChat := aScripter element chat.
	self assert: aChat turns size equals: 2.
	self expandWorkOfTurn: 1 in: aScripter.
	aFirstRow := self turnElement: 1 in: aScripter.
	aFirstChild := aFirstRow children first.
	self
		assert: ((self turnElement: 2 in: aScripter) query // #'session-chat-answer') anyOne
				text asString
		equals: 'no answer'.
	self
		grow: aChat
		from: aReader
		inBatchesOf: 1000000.
	self updateIn: aScripter.
	self
		assert: (aScripter element query // GtLSessionChatTurnElement) all size
		equals: 3.
	self assert: (self turnElement: 1 in: aScripter) == aFirstRow.
	self assert: aFirstRow children first == aFirstChild.
	self
		assert: (aFirstRow query // #'session-chat-work-section') anyOne isExpanded.
	self
		assert: (((self turnElement: 2 in: aScripter) query // #'session-chat-answer') anyOne
				text asString beginsWith: 'Part 2 is read').
	self
		assert: (aScripter element query // #'session-chat-summary') anyOne text asString
		equals: '3 turns, 6 tool calls'.
	^ aScripter
]

{ #category : #support }
GtLSessionChatElementExamples >> visibleStringOf: aText [
	"The characters of aText an editor shows as text, line breaks as spaces: those not hidden as Markdown markers, and those of a block the open text shows as an element of its own (GtLSessionChatPreviewElement class>>#blockIntervalsOf:), which a preview shows as text."

	| theBlocks |
	theBlocks := GtLSessionChatPreviewElement blockIntervalsOf: aText.
	^ String
		streamContents: [ :aStream | 
			1
				to: aText size
				do: [ :anIndex | 
					((theBlocks anySatisfy: [ :each | each includes: anIndex ])
						or: [ ((aText attributesAt: anIndex)
								anySatisfy: [ :each | 
									(each isKindOf: BrTextInvisibleMarkerAttribute)
										or: [ each isKindOf: BrTextHideAttribute ] ]) not ])
						ifTrue: [ | aCharacter |
							aCharacter := aText at: anIndex.
							aStream
								nextPut: (aCharacter isLineBreak ifTrue: [ Character space ] ifFalse: [ aCharacter ]) ] ] ]
]

{ #category : #examples }
GtLSessionChatElementExamples >> whatTheRunChangesShowsAfterUpdate [
	"What a chat's run adds to the rows of the tool calls shows at the next update, though the turns did not change: the run's version changed (GtLSessionChatRun>>#version)."

	<gtExample>
	<return: #BlScripter>
	| aChat aRun aScripter |
	aChat := self
			chatOfRecords: (self largeClaudeRecordsOfTurns: 1 callsPerTurn: 2).
	aRun := GtLSessionChatExampleRun new.
	aChat run: aRun.
	aScripter := self scripterOn: aChat.
	self expandWorkOfTurn: 1 in: aScripter.
	self
		assert: (aScripter element query // #'session-chat-example-extra') all isEmpty.
	aRun withExtras.
	self updateIn: aScripter.
	self
		assert: (aScripter element query // #'session-chat-tool-call'
				// #'session-chat-example-extra') all size
		equals: 2.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> workIsCollapsedUntilExpanded [
	"A turn's work is one line, its summary in badges and its latest step; its rows (a tool call each, with its input and status, and a Sub-agent button for the Agent call) are built only once a click on the line expands it."

	<gtExample>
	<return: #BlScripter>
	| aScripter theRows aSummary |
	aScripter := self scripterOn: (self chatOfRecords: self realShapeRecords).
	self assert: (aScripter element query // GtLSessionChatWorkElement) all isEmpty.
	aSummary := (aScripter element query // #'session-chat-work-summary') all first.
	self
		assert: ((aSummary query // #'session-chat-work-badge') all
				collect: [ :each | each text asString ]) asArray
		equals: #('4 tool calls' 'Read 2' 'Agent 1' 'Bash 1' '1 failed').
	self
		assert: (aSummary query // #'session-chat-work-latest-kind') anyOne text asString
				-> (aSummary query // #'session-chat-work-latest') anyOne text asString
		equals: aScripter element chat turns first latestStepKindAndText.
	self expandWorkOfTurn: 1 in: aScripter.
	self
		assert: (aScripter element query // GtLSessionChatWorkElement) all size
		equals: 1.
	theRows := (aScripter element query // #'session-chat-tool-call') all.
	self assert: theRows size equals: 4.
	self
		assert: (aScripter element query // #'session-chat-subagent') all size
		equals: 1.
	^ aScripter
]

{ #category : #examples }
GtLSessionChatElementExamples >> workSummaryShowsBadgesOfToolsAndFailures [
	"The work's line has, as the ACP chat's, a badge per part of its summary: the tool calls, the tools called most with their counts (five here, so none is left for a badge of other tools), MCP tools named by their server, and the calls that failed on the colour of a failure; then the latest step."

	<gtExample>
	<return: #BlScripter>
	| aScripter theBadges |
	aScripter := self scripterOn: (self chatOfRecords: self workOfManyToolsRecords).
	theBadges := ((self turnElement: 1 in: aScripter) query
			// #'session-chat-work-badge') all.
	self
		assert: (theBadges collect: [ :each | each text asString ]) asArray
		equals: #('122 tool calls' 'Bash 102' 'gt-image: smalltalkCodeEvaluation 10' 'Monitor 4' 'Read 3' 'Write 3' '7 failed').
	self
		assert: theBadges last background paint color
		equals: (BrGlamorousColors errorBackgroundColor alpha: 0.35).
	self
		assert: theBadges first background paint color
		equals: theBadges first theme status neutralBackgroundColor.
	self
		assert: (theBadges
				allSatisfy: [ :each | each states hasState: BrSizeAdjustmentState small ]).
	self
		assert: ((self turnElement: 1 in: aScripter) query // #'session-chat-work-latest-kind')
				anyOne text asString
		equals: 'Write'.
	self
		assert: ((self turnElement: 1 in: aScripter) query // #'session-chat-work-latest')
				anyOne text asString
		equals: 'bash check-122.sh'.
	^ aScripter
]
