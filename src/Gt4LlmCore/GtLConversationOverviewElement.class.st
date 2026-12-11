Class {
	#name : #GtLConversationOverviewElement,
	#superclass : #BrVerticalPane,
	#instVars : [
		'overview',
		'navigationHost',
		'list',
		'emptyLabel',
		'updater'
	],
	#category : #'Gt4LlmCore-UI - Registry'
}

{ #category : #navigation }
GtLConversationOverviewElement class >> existingPaneForConversationTool: aTool inWorld: aWorldElement ifFound: aBlock [
	| matchedTool pane |
	pane := (GtWorldPreviewerModel new worldElement: aWorldElement)
			paneMatchingTool: [ :anExistingTool | 
				matchedTool := aTool matchingConversationToolIn: anExistingTool.
				matchedTool notNil ].
	^ pane ifNotNil: [ aBlock value: pane value: matchedTool ]
]

{ #category : #'instance creation' }
GtLConversationOverviewElement class >> forOverview: anOverview [
	| result |
	self
		assert: [ anOverview notNil ]
		description: [ 'A conversation overview is required' ].
	result := self basicNew.
	result overview: anOverview.
	result initialize.
	^ result
]

{ #category : #'instance creation' }
GtLConversationOverviewElement class >> new [
	^ self error: 'Use #forOverview: to supply a conversation overview'
]

{ #category : #building }
GtLConversationOverviewElement >> contextMenuFor: anEntry hostElement: anElement [
	| selected |
	selected := list selectedItems.
	(selected size > 1
		and: [ (selected identityIncludes: anEntry)
				and: [ selected allSatisfy: [ :each | each source == anEntry source ] ] ])
		ifTrue: [ (anEntry source
				contextMenuForConversations: (selected collect: #conversation)
				hostElement: anElement) ifNotNil: [ :aMenu | ^ aMenu ] ].
	^ anEntry contextMenuFor: anElement
]

{ #category : #building }
GtLConversationOverviewElement >> creationMenu [
	^ overview creationMenuFor: self navigationHost
]

{ #category : #'private - accessing' }
GtLConversationOverviewElement >> displayedEntries [
	^ overview entries
]

{ #category : #initialization }
GtLConversationOverviewElement >> initialize [
	super initialize.
	self
		matchParent;
		cellSpacing: 5.
	updater := BrElementUpdater new
			postponedDuration: 100 milliSeconds;
			element: self selector: #refresh.
	self addChild: self newHeader as: #header.
	emptyLabel := BrLabel new
			hMatchParent;
			aptitude: BrGlamorousLabelAptitude new;
			margin: (BlInsets left: BrColumn defaultCellSpacing);
			text: 'No conversations yet'.
	self addChild: emptyLabel as: #empty.
	list := self newList.
	self addChild: list.
	self addChild: self newFooter as: #footer.
	self refresh
]

{ #category : #accessing }
GtLConversationOverviewElement >> navigationHost [
	^ navigationHost ifNil: [ self ]
]

{ #category : #accessing }
GtLConversationOverviewElement >> navigationHost: anElement [
	navigationHost := anElement
]

{ #category : #building }
GtLConversationOverviewElement >> newCellLabel [
	^ GtPhlowTextColumn new createCellElement
]

{ #category : #building }
GtLConversationOverviewElement >> newFooter [
	| aButton |
	aButton := (GtPhlowDropdownAction new
			id: #'conversation-overview-new';
			icon: BrGlamorousVectorIcons add;
			label: 'New';
			menu: [ self creationMenu ];
			yourself) asElement: [ :anElement | anElement ] withHostElement: self.
	^ BrHorizontalPane new
		hMatchParent;
		vFitContent;
		cellSpacing: BrColumn defaultCellSpacing;
		alignCenterLeft;
		addChild: aButton;
		yourself
]

{ #category : #building }
GtLConversationOverviewElement >> newHeader [
	^ BrHorizontalPane new
		hMatchParent;
		vFitContent;
		cellSpacing: BrColumn defaultCellSpacing;
		alignCenterLeft;
		addChild: (BrLabel new
				aptitude: BrGlamorousMetadataLabelAptitude new;
				text: 'Conversations');
		yourself
]

{ #category : #building }
GtLConversationOverviewElement >> newList [
	| anElement |
	anElement := BrColumnedList new
			id: #'conversation-overview-list';
			matchParent;
			aptitude: BrColumnedMultiListAptitude;
			items: #();
			withHeaders;
			yourself.
	anElement
		rowStencil: (BrGlamorousColumnedListItemElementWithContextMenuDecorator new
				stencilBuilder: (BrGlamorousColumnedListSelectableRowElementStencilBuilder new
						cellSpacing: anElement cellSpacing);
				contextMenuStencil: [ :aHost :anEntry :anIndex :anItemType | self contextMenuFor: anEntry hostElement: aHost ]);
		when: BrSelectionDoubleClicked
			do: [ :anEvent | self openConversationForDoubleClick: anEvent in: anElement ].
	anElement viewModel
		itemTypeStencil: [ :aTypeFactory :anEntry | aTypeFactory named: anEntry source class name ].
	anElement column
		title: 'Title';
		weight: 1;
		cellStencil: [ self newCellLabel ];
		dataBinder: [ :aLabel :anEntry | aLabel text: anEntry title ].
	anElement column
		title: 'Source';
		width: 97;
		cellStencil: [ self newCellLabel ];
		dataBinder: [ :aLabel :anEntry | aLabel text: anEntry sourceLabel ].
	anElement column
		title: 'Status';
		width: 104;
		cellStencil: [ :anItemType | (Smalltalk globals at: anItemType name) newStatusCell ];
		dataBinder: [ :aCell :anEntry | anEntry bindStatusCell: aCell ].
	anElement column
		title: 'Last change';
		width: 120;
		cellStencil: [ self newCellLabel id: #'conversation-last-change' ];
		dataBinder: [ :aLabel :anEntry | 
			aLabel
				text: (anEntry lastChange
						ifNil: [ '' ]
						ifNotNil: [ :aTimestamp | aTimestamp asLocal printToMinute ]) ].
	^ anElement
]

{ #category : #lifecycle }
GtLConversationOverviewElement >> onAddedToSceneGraph [
	super onAddedToSceneGraph.
	self subscribeToOverview.
	self refresh
]

{ #category : #announcements }
GtLConversationOverviewElement >> onOverviewChanged: anAnnouncement [
	updater requestUpdate
]

{ #category : #lifecycle }
GtLConversationOverviewElement >> onRemovedFromSceneGraph [
	self unsubscribeFromOverview.
	super onRemovedFromSceneGraph
]

{ #category : #'private - event handling' }
GtLConversationOverviewElement >> openConversationForDoubleClick: anEvent in: aList [
	anEvent selection
		ifNotEmpty: [ :selectedIndices | 
			| anEntry |
			anEntry := aList items at: selectedIndices first.
			self navigationHost phlow spawnOrShowObject: anEntry conversation ]
]

{ #category : #accessing }
GtLConversationOverviewElement >> overview [
	^ overview
]

{ #category : #accessing }
GtLConversationOverviewElement >> overview: anObject [

	overview := anObject
]

{ #category : #updating }
GtLConversationOverviewElement >> refresh [
	| entries selected indices |
	entries := self displayedEntries.
	selected := IdentitySet withAll: (list selectedItems collect: #conversation).
	list items: entries.
	selected
		ifNotEmpty: [ indices := OrderedCollection new.
			entries
				withIndexDo: [ :anEntry :index | (selected includes: anEntry conversation) ifTrue: [ indices add: index ] ].
			indices
				ifEmpty: [ list deselectAll ]
				ifNotEmpty: [ list selectSeveral: indices ] ].
	emptyLabel
		visibility: (entries isEmpty ifTrue: [ BlVisibility visible ] ifFalse: [ BlVisibility gone ]).
	list
		visibility: (entries isEmpty
				ifTrue: [ BlVisibility hidden ]
				ifFalse: [ BlVisibility visible ])
]

{ #category : #announcements }
GtLConversationOverviewElement >> subscribeToOverview [
	self unsubscribeFromOverview.
	overview announcer weak
		when: GtLConversationOverviewChanged
		send: #onOverviewChanged:
		to: self
]

{ #category : #announcements }
GtLConversationOverviewElement >> unsubscribeFromOverview [
	overview announcer unsubscribe: self
]
