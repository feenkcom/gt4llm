"
I show a {{gtClass:GtLStoredSessionNavigation}} beside a stored session's chat ({{gtClass:GtLStoredSessionToolElement}}): its sessions, newest first, with the title and last update of each, the one shown selected. A click on another one shows it in the tool, in place.

When This folder is on and the tool switches to a session of another folder, I list that folder. My header counts the sessions, toggles between all of them and those of the shown session's project folder (This folder), reads the store again (Refresh) and searches the sessions with the navigation's searches ({{gtMethod:GtLStoredSessionNavigation>>#gtSessionsSearchFor:}}, {{gtMethod:GtLStoredSessionNavigation>>#gtFirstPromptsSearchFor:}}); a session found is shown in the tool too. The store is read in the background, and a row reads the title of its session only when it is in view.

{{gtExample:GtLStoredSessionNavigationExamples>>#clickSwitchesTheSessionInPlace|codeExpanded=false|previewExpanded=true|previewHeight=400}}
"
Class {
	#name : #GtLStoredSessionNavigationElement,
	#superclass : #BrVerticalPane,
	#instVars : [
		'navigation',
		'toolElement',
		'countLabel',
		'folderToggle',
		'list',
		'listHost',
		'listedDirectory'
	],
	#category : #'Gt4Llm-AgentSessions-UI-Tool'
}

{ #category : #initialization }
GtLStoredSessionNavigationElement >> initialize [
	super initialize.
	self
		matchParent;
		padding: (BlInsets all: 5);
		cellSpacing: 4;
		background: self theme default navigationBackground.
	countLabel := BrLabel new
			aptitude: (BrGlamorousLabelAptitude new foreground: GtLSessionChatElement captionColor);
			hMatchParent;
			id: #'stored-session-navigation-count';
			text: ''.
	folderToggle := self newFolderToggle.
	list := self newList.
	listHost := self newListHost.
	listHost addChild: list
]

{ #category : #accessing }
GtLStoredSessionNavigationElement >> list [
	^ list
]

{ #category : #accessing }
GtLStoredSessionNavigationElement >> navigation: aNavigation [
	navigation := aNavigation.
	self removeChildren.
	self addChild: self newHeaderPane as: #'stored-session-navigation-header'.
	self addChild: listHost.
	folderToggle activated: aNavigation folderOnly.
	self readSessions
]

{ #category : #building }
GtLStoredSessionNavigationElement >> newFolderToggle [
	^ BrToggle new
		aptitude: BrGlamorousButtonWithLabelAptitude + BrGlamorousToggleBackgroundAptitude;
		beTinySize;
		id: #'stored-session-navigation-folder';
		label: 'This folder';
		when: BrToggleActivatedEvent do: [ :anEvent | self showFolderOnly: true ];
		when: BrToggleDeactivatedEvent do: [ :anEvent | self showFolderOnly: false ]
]

{ #category : #building }
GtLStoredSessionNavigationElement >> newHeaderPane [
	^ BrHorizontalPane new
		hMatchParent;
		vFitContent;
		alignCenterLeft;
		cellSpacing: 4;
		addChild: countLabel;
		addChild: folderToggle;
		addChild: (BrButton new
				aptitude: BrGlamorousButtonWithIconAptitude new;
				icon: BrGlamorousVectorIcons refresh;
				id: #'stored-session-navigation-refresh';
				label: 'Read the sessions again';
				action: [ self refresh ]);
		addChild: self newSearchButton as: #'stored-session-navigation-search';
		yourself
]

{ #category : #building }
GtLStoredSessionNavigationElement >> newList [
	| aList |
	aList := BrColumnedList new
			matchParent;
			id: #'stored-session-navigation-list';
			cellSpacing: 10;
			yourself.
	aList column
		title: 'Title';
		stencil: [ :aSession | 
			BrLabel new
				aptitude: BrGlamorousLabelAptitude new;
				text: (self titleTextOf: aSession) ];
		weight: 1.
	aList column
		title: 'Updated';
		stencil: [ :aSession | 
			GtLSessionChatElement
				newLabel: aSession timeText
				color: GtLSessionChatElement captionColor ];
		width: 110.
	aList
		when: BrSelectionChanged
		do: [ :anEvent | anEvent selectedDo: [ :theIndices | self onSelected: theIndices ] ].
	^ aList
]

{ #category : #building }
GtLStoredSessionNavigationElement >> newListHost [
	^ BrFrame new
		matchParent;
		withAsyncFutureDo: [ :aFuture | 
			aFuture
				whenPending: [ :aHost | countLabel text: 'Reading the sessions…' ];
				whenError: [ :aHost :anError | 
					aHost
						removeChildren;
						addChild: anError asDebuggableElement ];
				whenSuccess: [ :aHost :theSessions | 
					(aHost children includes: list)
						ifFalse: [ aHost
								removeChildren;
								addChild: list ].
					self showSessions: theSessions ] ];
		yourself
]

{ #category : #building }
GtLStoredSessionNavigationElement >> newSearchButton [
	^ GtSpotterDropdownButtonStencil new
		valuable: navigation;
		tooltip: 'Search the sessions';
		objectActOn: [ :anEvent :anItem :aButton | self onFound: anItem event: anEvent ];
		asElement
]

{ #category : #actions }
GtLStoredSessionNavigationElement >> onFound: anItem event: anEvent [
	anEvent beActed.
	toolElement ifNotNil: [ :aTool | aTool switchToSession: anItem ]
]

{ #category : #actions }
GtLStoredSessionNavigationElement >> onSelected: theIndices [
	| aSession |
	aSession := list items at: theIndices first ifAbsent: [ ^ self ].
	(toolElement isNil
		or: [ aSession sessionId = toolElement storedSession sessionId ])
		ifTrue: [ ^ self ].
	toolElement switchToSession: aSession
]

{ #category : #updating }
GtLStoredSessionNavigationElement >> readSessions [
	| aNavigation |
	aNavigation := navigation.
	listHost asyncFuture future: [ aNavigation sessions ] asAsyncFuture
]

{ #category : #actions }
GtLStoredSessionNavigationElement >> refresh [
	| aNavigation |
	aNavigation := navigation.
	listHost asyncFuture
		future: [ aNavigation refresh.
			aNavigation sessions ] asAsyncFuture
]

{ #category : #updating }
GtLStoredSessionNavigationElement >> selectSession: aStoredSession [
	"Select the session the tool shows; with This folder on, list its folder first when it is another one."

	| anIndex |
	(navigation folderOnly and: [ listedDirectory ~= aStoredSession directory ])
		ifTrue: [ ^ self readSessions ].
	folderToggle
		visibility: (navigation canShowFolderOnly
				ifTrue: [ BlVisibility visible ]
				ifFalse: [ BlVisibility gone ]).
	anIndex := list items
			findFirst: [ :each | each sessionId = aStoredSession sessionId ].
	anIndex > 0
		ifTrue: [ list
				selectOne: anIndex;
				scrollToIndex: anIndex ]
		ifFalse: [ list deselectAll ]
]

{ #category : #actions }
GtLStoredSessionNavigationElement >> showFolderOnly: aBoolean [
	navigation folderOnly = aBoolean ifTrue: [ ^ self ].
	navigation folderOnly: aBoolean.
	self readSessions
]

{ #category : #updating }
GtLStoredSessionNavigationElement >> showSessions: theSessions [
	listedDirectory := navigation folderOnly
			ifTrue: [ navigation session directory ].
	countLabel
		text: navigation agentName , ' sessions (' , theSessions size printString , ')'.
	list items: theSessions.
	toolElement ifNotNil: [ :aTool | self selectSession: aTool storedSession ]
]

{ #category : #accessing }
GtLStoredSessionNavigationElement >> titleLimit [
	^ 36
]

{ #category : #private }
GtLStoredSessionNavigationElement >> titleTextOf: aStoredSession [
	"A session's title as a row shows it, cut with an ellipsis so that it does not run into the time."

	| aTitle |
	aTitle := aStoredSession titleOrId.
	^ aTitle size > self titleLimit
		ifTrue: [ (aTitle first: self titleLimit) , '…' ]
		ifFalse: [ aTitle ]
]

{ #category : #accessing }
GtLStoredSessionNavigationElement >> toolElement: aToolElement [
	toolElement := aToolElement
]
