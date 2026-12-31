"
I show a stored session in its {{gtClass:GtLStoredSessionTool}}: a header with the agent, the title, the project folder, id and last update, a link to the session that started it when it is a sub-agent, and a toolbar; below it, the tabs of its {{gtClass:GtLSessionChat}} (the views with the `gtLStoredSessionToolView` pragma: Chat, Turns, Tool calls, Sub-agents, Read problems).

- The conversation is read in the background ({{gtMethod:GtLStoredSessionToolElement>>#readChat}}): a large file shows that it is being read, and nothing waits for it. I keep the chat of one session only.
- My toolbar has the session's own actions, the `gtAction` methods of the stored session classes, those of a consumer too (such as Continue and Load of Gt4Llm-ACP), and Refresh, which reads the file again.
- Expanded in the navigation, I show my {{gtClass:GtLStoredSessionNavigation}} in a sidebar ({{gtClass:GtLStoredSessionNavigationElement}}); {{gtMethod:GtLStoredSessionToolElement>>#switchToSession:}} shows another session in place, as the tool's object, and drops the chat of the one before.

{{gtExample:GtLStoredSessionToolExamples>>#storedSessionOpensOnTheSessionTool|codeExpanded=false|previewExpanded=true|previewHeight=450}}
"
Class {
	#name : #GtLStoredSessionToolElement,
	#superclass : #BlElement,
	#instVars : [
		'storedSession',
		'navigation',
		'chat',
		'sidebarHost',
		'chatHost',
		'agentLabel',
		'titleLabel',
		'detailsLabel',
		'parentHost',
		'toolbar',
		'titleNotifier'
	],
	#category : #'Gt4Llm-AgentSessions-UI-Tool'
}

{ #category : #accessing }
GtLStoredSessionToolElement >> chat [
	"The chat of my session, once read; nil while it is read."

	^ chat
]

{ #category : #private }
GtLStoredSessionToolElement >> detailsText [
	^ ' · '
		join: {storedSession directory
					ifNil: [ 'project folder not known' ]
					ifNotNil: [ :aFolder | aFolder fullName ].
				storedSession sessionId.
				storedSession timeText
					ifEmpty: [ 'time not known' ]
					ifNotEmpty: [ :aText | 'updated ' , aText ]}
]

{ #category : #navigating }
GtLStoredSessionToolElement >> hideNavigation [
	sidebarHost visibility: BlVisibility gone
]

{ #category : #initialization }
GtLStoredSessionToolElement >> initialize [
	super initialize.
	self
		layout: BlLinearLayout horizontal;
		constraintsDo: [ :c | 
			c horizontal matchParent.
			c vertical matchParent ].
	sidebarHost := BrHorizontalPane new
			hFitContent;
			vMatchParent;
			visibility: BlVisibility gone;
			yourself.
	chatHost := self newChatHost.
	self addChild: sidebarHost as: #'stored-session-navigation-host'.
	self addChild: self newContentPane as: #'stored-session-content'.
	self
		addAptitude: (GtPhlowToolDetailAptitude new
				leftDetailed: [ :aStyle | 
					aStyle
						do: [ :anElement | anElement showNavigation ]
						after: [ :anElement | anElement hideNavigation ] ])
]

{ #category : #accessing }
GtLStoredSessionToolElement >> navigation [
	^ navigation
]

{ #category : #accessing }
GtLStoredSessionToolElement >> navigation: aNavigation [
	navigation := aNavigation
]

{ #category : #navigating }
GtLStoredSessionToolElement >> navigationElement [
	^ (sidebarHost query // GtLStoredSessionNavigationElement) anyOne
]

{ #category : #building }
GtLStoredSessionToolElement >> newChatHost [
	"Where the chat shows once its read in the background is done, and, while it is read, that it is being read."

	^ BrFrame new
		matchParent;
		withAsyncFutureDo: [ :aFuture | 
			aFuture
				whenPending: [ :aHost | 
					aHost
						removeChildren;
						addChild: self newReadingLabel ];
				whenError: [ :aHost :anError | 
					aHost
						removeChildren;
						addChild: anError asDebuggableElement ];
				whenSuccess: [ :aHost :aChat | self showChat: aChat ] ];
		yourself
]

{ #category : #building }
GtLStoredSessionToolElement >> newContentPane [
	^ BrVerticalPane new
		matchParent;
		padding: (BlInsets all: 5);
		cellSpacing: 4;
		addChild: self newHeader as: #'stored-session-header';
		addChild: chatHost as: #'stored-session-chat';
		yourself
]

{ #category : #building }
GtLStoredSessionToolElement >> newHeader [
	agentLabel := BrLabel new
			aptitude: (BrGlamorousMetadataLabelAptitude new
					glamorousRegularFontAndSize;
					fontSize: 12);
			text: ''.
	titleLabel := self newTitleLabel.
	toolbar := BrToolbar new
			aptitude: BrGlamorousToolbarAptitude new;
			fitContent;
			id: #'stored-session-toolbar';
			yourself.
	detailsLabel := (GtLSessionChatElement newCaption: '')
			id: #'stored-session-details'.
	parentHost := BrHorizontalPane new fitContent.
	^ self newHeaderPane
]

{ #category : #building }
GtLStoredSessionToolElement >> newHeaderPane [
	"The toolbar is on the agent's line, so that a long title has the whole width of a narrow pane."

	^ BrVerticalPane new
		hMatchParent;
		vFitContent;
		padding: (BlInsets left: 5);
		addChild: (BrHorizontalPane new
				hMatchParent;
				vFitContent;
				alignCenterLeft;
				addChild: agentLabel;
				addChild: (BrFrame new
						hMatchParent;
						vExact: 0);
				addChild: toolbar;
				yourself);
		addChild: titleLabel;
		addChild: (BrHorizontalPane new
				hMatchParent;
				vFitContent;
				alignCenterLeft;
				cellSpacing: 6;
				addChild: detailsLabel;
				addChild: parentHost;
				yourself);
		yourself
]

{ #category : #building }
GtLStoredSessionToolElement >> newReadingLabel [
	^ BrLabel new
		aptitude: (BrGlamorousLabelAptitude new foreground: GtLSessionChatElement captionColor);
		id: #'stored-session-reading';
		margin: (BlInsets all: 10);
		text: 'Reading the conversation'
				, (([ storedSession file size ] on: Error do: [ :anError | nil ])
						ifNil: [ '' ]
						ifNotNil: [ :aSize | ' (' , aSize humanReadableSISizeString , ')' ]) , '…'
]

{ #category : #building }
GtLStoredSessionToolElement >> newTitleLabel [
	^ BrLabel new
		aptitude: (BrGlamorousLabelAptitude new
				bold;
				fontSize: 18);
		hFitContentLimited;
		id: #'stored-session-title';
		text: ''
]

{ #category : #hooks }
GtLStoredSessionToolElement >> onAddedToSceneGraph [
	super onAddedToSceneGraph.
	self titleNotifier notify
]

{ #category : #updating }
GtLStoredSessionToolElement >> readChat [
	| aSession |
	aSession := storedSession.
	chat := nil.
	chatHost asyncFuture
		future: [ GtLSessionChat on: aSession readEntries ] asAsyncFuture
]

{ #category : #private }
GtLStoredSessionToolElement >> sessionActions [
	"The actions of my session's own classes (the gtAction methods of the stored session classes, a consumer's too), not those every object has."

	^ GtPhlowActionsCollector new
		pragmaName: #gtAction;
		fromObject: storedSession;
		selectUsing: [ :anAction | 
			(anAction isKindOf: GtPhlowNoAction) not
				and: [ anAction definingMethod notNil
						and: [ anAction definingMethod methodClass instanceSide
								includesBehavior: GtLStoredSession ] ] ];
		collect
]

{ #category : #updating }
GtLStoredSessionToolElement >> showChat: aChat [
	| theViews |
	aChat storedSession == storedSession ifFalse: [ ^ self ].
	chat := aChat.
	theViews := GtPhlowViewsCollector new
			fromObject: aChat;
			pragmaName: #gtLStoredSessionToolView;
			collect.
	GtPhlowUtility sortByPriority: theViews.
	chatHost
		removeChildren;
		addChild: ((GtPhlowCompositeView new views: theViews)
				asElementDo: [ :anElement | anElement ])
]

{ #category : #navigating }
GtLStoredSessionToolElement >> showNavigation [
	navigation ifNil: [ ^ self ].
	sidebarHost children
		ifEmpty: [ sidebarHost
				addChild: (GtPhlowHorizontalSidebarElement new
						id: #'stored-session-navigation';
						beExact: 380;
						beLeft;
						expand;
						contentStencil: [ GtLStoredSessionNavigationElement new
								navigation: navigation;
								toolElement: self;
								yourself ];
						yourself) ].
	sidebarHost visibility: BlVisibility visible
]

{ #category : #accessing }
GtLStoredSessionToolElement >> storedSession [
	^ storedSession
]

{ #category : #accessing }
GtLStoredSessionToolElement >> storedSession: aStoredSession [
	storedSession := aStoredSession.
	self updateHeader.
	self readChat
]

{ #category : #navigating }
GtLStoredSessionToolElement >> switchToSession: aStoredSession [
	"Show aStoredSession in place, as the tool's object, prepared as the session before was (GtLStoredSession>>#prepareOther:), and forget what the detail views read of the session shown before."

	| aPrevious |
	aStoredSession == storedSession ifTrue: [ ^ self ].
	aPrevious := storedSession.
	(self phlow entity isKindOf: GtLStoredSessionTool)
		ifTrue: [ self phlow entity storedSession: aStoredSession ].
	aPrevious prepareOther: aStoredSession.
	navigation ifNotNil: [ :aNavigation | aNavigation session: aStoredSession ].
	self storedSession: aStoredSession.
	(aPrevious hasRawBytes or: [ aPrevious hasParsedRecords ])
		ifTrue: [ aPrevious forgetWhatWasRead ].
	self updateNavigationSelection.
	self fireEvent: (GtPhlowToolObjectChangeWish new object: aStoredSession)
]

{ #category : #private }
GtLStoredSessionToolElement >> title [
	^ storedSession titleOrId
]

{ #category : #private }
GtLStoredSessionToolElement >> titleNotifier [
	^ titleNotifier
		ifNil: [ titleNotifier := GtPhlowTitleIconAndLabelNotifier new
					longLabel: [ self title ];
					icon: [ GtLStoredSessionTool icon ].
			self addEventHandler: titleNotifier.
			titleNotifier ]
]

{ #category : #updating }
GtLStoredSessionToolElement >> updateHeader [
	agentLabel text: storedSession agentName , ' session'.
	titleLabel text: self title.
	detailsLabel text: self detailsText.
	self updateParentLink.
	self updateToolbar.
	self hasParent ifTrue: [ self titleNotifier notify ]
]

{ #category : #navigating }
GtLStoredSessionToolElement >> updateNavigationSelection [
	(sidebarHost query // GtLStoredSessionNavigationElement) all
		do: [ :anElement | anElement selectSession: storedSession ]
]

{ #category : #updating }
GtLStoredSessionToolElement >> updateParentLink [
	parentHost removeChildren.
	storedSession parentSession
		ifNotNil: [ :aParent | 
			parentHost
				addChild: (BrButton new
						aptitude: BrGlamorousButtonWithLabelAptitude new;
						beTinySize;
						id: #'stored-session-parent';
						label: 'Sub-agent of ' , aParent titleOrId;
						action: [ :aButton | aButton phlow spawnObject: (storedSession prepareOther: aParent) ]) ]
]

{ #category : #updating }
GtLStoredSessionToolElement >> updateToolbar [
	toolbar removeAllItems.
	self sessionActions
		do: [ :anAction | 
			anAction
				asElement: [ :anElement | toolbar addItem: anElement ]
				withHostElement: self ].
	toolbar
		addItem: (BrButton new
				aptitude: BrGlamorousButtonWithIconAptitude new;
				icon: BrGlamorousVectorIcons refresh;
				id: #'stored-session-refresh';
				label: 'Read the conversation again';
				action: [ self readChat ])
]
