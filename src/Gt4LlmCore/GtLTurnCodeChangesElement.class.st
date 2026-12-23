"
I show one turn with code changes in the way a chat shows it: a card with the prompt of the user, then a card with the reply of the agent. The prompt starts as a one-line preview that expands; the reply starts expanded and shows its code changes and its text as tabs. A turn without a prompt, such as one of a subagent, has only the reply card.

My GtLTurnCodeChangesViewModel keeps what is expanded and the selected tab, so a list can rebuild me without losing them. I style the texts with the object storage of the turn, so their object links resolve as in the chat.
"
Class {
	#name : #GtLTurnCodeChangesElement,
	#superclass : #BrVerticalPane,
	#instVars : [
		'viewModel'
	],
	#category : #'Gt4LlmCore-Summaries'
}

{ #category : #'instance creation' }
GtLTurnCodeChangesElement class >> newTextElementFor: aString objectStorage: anObjectStorage [
	"Without a padding, a long text (about 600 lines and more) fails to lay out with 'Position is out of bounds!'"

	^ BrEditor new
		aptitude: BrGlamorousRegularEditorAptitude;
		padding: (BlInsets
				top: 5
				left: 5
				bottom: 0
				right: 5);
		beReadOnlyWithSelection;
		hMatchParent;
		vFitContentLimited;
		text: (GtLMessageStyler new
				objectRegistry: anObjectStorage;
				privateStyle: aString asRopedText);
		yourself
]

{ #category : #'private - building' }
GtLTurnCodeChangesElement >> buildPromptCard [
	^ self newCard
		addChild: (self newHeaderWithSender: 'You' details: '');
		addChild: (self
					newExpanderWithPreview: self turn promptText
					content: [ self newTextElementFor: self turn promptText ]
					expanded: viewModel isPromptExpanded
					whenChanged: [ :isExpanded | viewModel promptExpanded: isExpanded ])
			as: #'turn-prompt';
		yourself
]

{ #category : #'private - building' }
GtLTurnCodeChangesElement >> buildReplyCard [
	^ self newCard
		addChild: (self
				newHeaderWithSender: self turn agentLabel
				details: viewModel changesDescription);
		addChild: (self
					newExpanderWithPreview: self turn replyText
					content: [ self buildReplyTabs ]
					expanded: viewModel isReplyExpanded
					whenChanged: [ :isExpanded | viewModel replyExpanded: isExpanded ])
			as: #'turn-reply';
		yourself
]

{ #category : #'private - building' }
GtLTurnCodeChangesElement >> buildReplyTabs [
	| turnCodeChanges tabs |
	turnCodeChanges := viewModel turnCodeChanges.
	tabs := GtPhlowCompositeView new
			views: {turnCodeChanges gtPackageChangeHistoriesFor: GtPhlowView empty.
					turnCodeChanges gtReplyFor: GtPhlowView empty};
			asElementDo: [ :anElement | 
				anElement
					hMatchParent;
					vFitContentLimited ].
	tabs id: #'turn-reply-tabs'.
	viewModel selectedTabTitle
		ifNotNil: [ :aTitle | tabs selectTabWithLabelString: aTitle ].
	tabs viewModel
		when: BrTabSelectedEvent
		do: [ :anEvent | viewModel selectedTabTitle: anEvent tab tabLabel text asString ].
	^ tabs
]

{ #category : #initialization }
GtLTurnCodeChangesElement >> initialize [
	super initialize.
	self
		hMatchParent;
		vFitContent
]

{ #category : #'private - instance creation' }
GtLTurnCodeChangesElement >> newCard [
	^ BrVerticalPane new
		hMatchParent;
		vFitContentLimited;
		padding: (BlInsets all: 5);
		margin: (BlInsets all: 5);
		background: self theme default contentBackground;
		addAptitude: BlGlamorousExpanderShadowAptitude new;
		geometry: (BlRoundedRectangleGeometry cornerRadius: 4);
		yourself
]

{ #category : #'private - instance creation' }
GtLTurnCodeChangesElement >> newExpanderWithPreview: aString content: aContentBlock expanded: aBoolean whenChanged: aBlock [
	| expander |
	expander := BrExpander new
			aptitude: (BrGlamorousExpanderSubtleAptitude new
					padding: (BlInsets
							top: 0
							left: 4
							bottom: 0
							right: 4);
					sidebarExtraPadding: (BlInsets top: 10);
					yourself);
			hMatchParent;
			vFitContentLimited;
			margin: (BlInsets top: 4);
			header: [ (self newTextElementFor: (self previewOf: aString))
					padding: (BlInsets
							top: 4
							left: 5
							bottom: 0
							right: 5);
					vFitContent;
					yourself ];
			content: aContentBlock;
			yourself.
	expander expanded: aBoolean.
	expander whenExpandedDo: [ aBlock value: true ].
	expander whenCollapsedDo: [ aBlock value: false ].
	^ expander
]

{ #category : #'private - instance creation' }
GtLTurnCodeChangesElement >> newHeaderWithSender: aSenderString details: aDetailsString [
	| header |
	header := BrHorizontalPane new
			hMatchParent;
			vFitContent;
			addChild: (BrLabel new
						aptitude: BrGlamorousLabelAptitude;
						text: aSenderString;
						background: self theme button fadedBackgroundColor;
						geometry: (BlRoundedRectangleGeometry cornerRadius: 2);
						padding: (BlInsets left: 2 right: 2);
						yourself)
				as: #'turn-sender';
			yourself.
	aDetailsString
		ifNotEmpty: [ header
				addChild: (BrLabel new
						aptitude: BrGlamorousMetadataLabelAptitude;
						text: aDetailsString;
						margin: (BlInsets left: 10);
						yourself)
				as: #'turn-details' ].
	^ header
]

{ #category : #'private - instance creation' }
GtLTurnCodeChangesElement >> newTextElementFor: aString [
	^ self class
		newTextElementFor: aString
		objectStorage: viewModel turnCodeChanges objectStorage
]

{ #category : #'private - building' }
GtLTurnCodeChangesElement >> previewOf: aString [
	| line |
	line := ((aString copyReplaceAll: String cr with: ' ')
			copyReplaceAll: String lf
			with: ' ') trimBoth.
	^ line size > self previewTextLimit
		ifTrue: [ (line first: self previewTextLimit) , '…' ]
		ifFalse: [ line ]
]

{ #category : #'private - instance creation' }
GtLTurnCodeChangesElement >> previewTextLimit [
	^ 180
]

{ #category : #accessing }
GtLTurnCodeChangesElement >> turn [
	^ viewModel turn
]

{ #category : #accessing }
GtLTurnCodeChangesElement >> viewModel [
	^ viewModel
]

{ #category : #accessing }
GtLTurnCodeChangesElement >> viewModel: aTurnCodeChangesViewModel [
	viewModel := aTurnCodeChangesViewModel.
	self removeChildren.
	self turn promptText trimBoth
		ifNotEmpty: [ self addChild: self buildPromptCard as: #'turn-prompt-card' ].
	self addChild: self buildReplyCard as: #'turn-reply-card'
]
