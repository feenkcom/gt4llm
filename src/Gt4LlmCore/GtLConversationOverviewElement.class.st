Class {
	#name : #GtLConversationOverviewElement,
	#superclass : #BrVerticalPane,
	#instVars : [
		'overview',
		'navigationHost',
		'list',
		'emptyLabel',
		'updater',
		'mcpServer',
		'mcpPortEditor',
		'mcpToggleButton',
		'mcpErrorLabel',
		'mcpPortLabel',
		'mcpStatusBadge',
		'mcpPopoverStatusBadge',
		'mcpInspectButton'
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
	result
		overview: anOverview;
		initialize.
	^ result
]

{ #category : #'instance creation' }
GtLConversationOverviewElement class >> new [
	^ self error: 'Use #forOverview: to supply a conversation overview'
]

{ #category : #building }
GtLConversationOverviewElement >> applyCardSpacing [
	self
		padding: (BlInsets
				top: 10
				left: 10
				bottom: 5
				right: 10).
	(self childNamed: #footer) cellSpacing: 5.
	(self childNamed: #'mcp-server') cellSpacing: 5
]

{ #category : #building }
GtLConversationOverviewElement >> contextMenuFor: anEntry hostElement: anElement [
	^ anEntry contextMenuForSelection: list selectedItems hostElement: anElement
]

{ #category : #'private - ui' }
GtLConversationOverviewElement >> defaultMcpServerPort [
	^ 3000
]

{ #category : #'private - accessing' }
GtLConversationOverviewElement >> displayedEntries [
	^ overview entries
]

{ #category : #'private - ui' }
GtLConversationOverviewElement >> enteredMcpPort [
	| portText |
	portText := mcpPortEditor text asString trimBoth.
	(portText isEmpty
		or: [ portText size > 5 or: [ (portText allSatisfy: #isDigit) not ] ])
		ifTrue: [ self error: 'Enter a port from 1 to 65535' ].
	^ portText asInteger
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
	self addChild: self newMcpServerRow as: #'mcp-server'.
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
	| footer actions |
	footer := BrHorizontalPane new
			hMatchParent;
			vFitContent;
			cellSpacing: BrColumn defaultCellSpacing;
			alignCenterLeft;
			yourself.
	actions := GtPhlowActionsCollector new
			pragmaName: #gtToolAction;
			fromObject: overview;
			selectUsing: [ :anAction | (anAction isKindOf: GtPhlowNoAction) not ];
			collect.
	actions
		do: [ :anAction | 
			anAction
				asElement: [ :anElement | footer addChild: anElement ]
				withHostElement: self ].
	^ footer
]

{ #category : #building }
GtLConversationOverviewElement >> newHeader [
	^ BrHorizontalPane new
		hMatchParent;
		vFitContent;
		cellSpacing: BrColumn defaultCellSpacing;
		alignCenterLeft;
		addChild: (BrLabel new
				id: #'conversation-overview-heading';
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
		itemTypeStencil: [ :aTypeFactory :anEntry | aTypeFactory named: anEntry class ].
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
		cellStencil: [ :anItemType | anItemType name newStatusCell ];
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

{ #category : #'private - ui' }
GtLConversationOverviewElement >> newMcpInspectButton [
	^ BrButton new
		id: #'conversation-overview-mcp-inspect';
		beFocusable;
		aptitude: BrGlamorousButtonWithIconAptitude new;
		beSmallSize;
		label: 'Inspect MCP server';
		icon: BrGlamorousVectorIcons inspect;
		action: [ GtLACPSession mcpServer
				ifNotNil: [ :aServer | self navigationHost phlow spawnOrShowObject: aServer ] ];
		yourself
]

{ #category : #'private - ui' }
GtLConversationOverviewElement >> newMcpPopoverHandle [
	| handle |
	handle := self newMcpServerHandle
			id: #'conversation-overview-mcp-popover-handle';
			yourself.
	mcpPopoverStatusBadge := handle childNamed: #'conversation-overview-mcp-status'.
	mcpPopoverStatusBadge background: mcpStatusBadge background.
	^ handle
]

{ #category : #'private - ui' }
GtLConversationOverviewElement >> newMcpServerControls [
	mcpPortLabel := BrLabel new
			id: #'conversation-overview-mcp-port';
			aptitude: BrGlamorousMetadataLabelAptitude new;
			yourself.
	mcpPortEditor := BrEditor new
			id: #'conversation-overview-mcp-port';
			aptitude: BrGlamorousRegularEditorAptitude new;
			addAptitude: BrGlamorousEditorSpacingAptitude new;
			padding: (BlInsets
					top: 1
					left: 4
					bottom: 1
					right: 4);
			inputFilter: BrTextEditorNoLineBreakInputFilter new;
			hExact: 46;
			vFitContent;
			text: self defaultMcpServerPort asString;
			yourself.
	mcpToggleButton := BrButton new
			id: #'conversation-overview-mcp-toggle';
			beFocusable;
			aptitude: BrGlamorousButtonWithIconAptitude new;
			beSmallSize;
			label: 'Start MCP';
			icon: BrGlamorousVectorIcons play;
			action: [ self toggleMcpServer ];
			yourself.
	mcpInspectButton := self newMcpInspectButton.
	^ BrHorizontalPane new
		fitContent;
		cellSpacing: 5;
		alignCenterLeft;
		addChild: (BrLabel new
				id: #'conversation-overview-mcp-details-label';
				aptitude: BrGlamorousMetadataLabelAptitude new;
				text: 'MCP server on port');
		addChild: mcpPortEditor;
		addChild: mcpToggleButton;
		addChild: mcpInspectButton;
		yourself
]

{ #category : #'private - ui' }
GtLConversationOverviewElement >> newMcpServerDetails [
	| details |
	details := BrVerticalPane new
			id: #'conversation-overview-mcp-details';
			fitContent;
			padding: (BlInsets all: 5);
			cellSpacing: 5;
			yourself.
	details addChild: self newMcpServerControls.
	mcpErrorLabel := BrLabel new
			id: #'conversation-overview-mcp-error';
			aptitude: BrGlamorousLabelAptitude new;
			visibility: BlVisibility gone;
			yourself.
	details addChild: mcpErrorLabel.
	mcpServer := nil.
	self refreshMcpServerControls.
	^ details
]

{ #category : #'private - ui' }
GtLConversationOverviewElement >> newMcpServerHandle [
	^ BrHorizontalPane new
		fitContent;
		cellSpacing: 4;
		alignCenterLeft;
		addChild: (BrLabel new
				id: #'conversation-overview-mcp-label';
				aptitude: BrGlamorousMetadataLabelAptitude new;
				text: 'MCP');
		addChild: (BlElement new
				id: #'conversation-overview-mcp-status';
				geometry: BlCircleGeometry new;
				size: 8 asPoint);
		yourself
]

{ #category : #'private - ui' }
GtLConversationOverviewElement >> newMcpServerRow [
	| handle |
	mcpPortEditor := nil.
	mcpPopoverStatusBadge := nil.
	handle := self newMcpServerHandle.
	handle id: #'conversation-overview-mcp-handle'.
	mcpStatusBadge := handle childNamed: #'conversation-overview-mcp-status'.
	handle
		addAptitude: ((BrWithExplicitPopoverAptitude
				handle: [ self newMcpPopoverHandle ]
				content: [ self newMcpServerDetails ])
				beDropdown;
				withTopLeftHandle;
				withContainerAreaBuilders: {BlSteppedLayoutAreaBuilder dropdownUpRight.
						BlSteppedLayoutAreaBuilder dropdownUpLeft.
						BlSteppedLayoutAreaBuilder allToUp.
						BlSteppedLayoutAreaBuilder dropdownBottomRight.
						BlSteppedLayoutAreaBuilder dropdownBottomLeft.
						BlSteppedLayoutAreaBuilder allToBottom};
				yourself).
	^ BrHorizontalPane new
		hMatchParent;
		vFitContent;
		cellSpacing: BrColumn defaultCellSpacing;
		alignCenterLeft;
		addChild: handle;
		yourself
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
				ifFalse: [ BlVisibility visible ]).
	self refreshMcpServerControls
]

{ #category : #'private - ui' }
GtLConversationOverviewElement >> refreshMcpServerControls [
	| server running port portText statusColor |
	server := GtLACPSession mcpServer.
	running := server notNil and: [ server isRunning ].
	statusColor := running
			ifTrue: [ self theme status successBackgroundColor ]
			ifFalse: [ self theme label metadataTextForeground ].
	mcpStatusBadge background: statusColor.
	mcpPopoverStatusBadge
		ifNotNil: [ mcpPopoverStatusBadge background: statusColor ].
	mcpPortEditor ifNil: [ ^ self ].
	mcpInspectButton ifNotNil: [ mcpInspectButton enabled: server notNil ].
	running
		ifTrue: [ port := server server
					ifNil: [ server port ]
					ifNotNil: [ :listener | listener port ].
			portText := port asString.
			mcpPortLabel text asString = portText
				ifFalse: [ mcpPortLabel text: portText ].
			mcpPortEditor hasParent
				ifTrue: [ mcpPortEditor parent replaceChild: mcpPortEditor with: mcpPortLabel.
					mcpToggleButton
						label: 'Stop MCP';
						icon: BrGlamorousVectorIcons stop ] ]
		ifFalse: [ (server ~~ mcpServer or: [ mcpPortLabel hasParent ])
				ifTrue: [ port := server ifNil: [ 0 ] ifNotNil: [ server port ].
					mcpPortEditor
						text: (port isZero ifTrue: [ self defaultMcpServerPort ] ifFalse: [ port ]) asString ].
			mcpPortLabel hasParent
				ifTrue: [ mcpPortLabel parent replaceChild: mcpPortLabel with: mcpPortEditor.
					mcpToggleButton
						label: 'Start MCP';
						icon: BrGlamorousVectorIcons play ] ].
	mcpServer := server
]

{ #category : #'private - ui' }
GtLConversationOverviewElement >> startMcpServerOnPort: aPort [
	| server previousPort probe |
	self
		assert: [ aPort isInteger and: [ aPort between: 1 and: 65535 ] ]
		description: [ 'Enter a port from 1 to 65535' ].
	server := GtLACPSession mcpServer
			ifNil: [ GtLMcpServer new
					bindingAddress: #[127 0 0 1];
					addTools: GtLTools gt;
					addSummarizerSpecifications: GtLToolCallSummarizersRegistry defaultSpecifications;
					yourself ].
	server isRunning ifTrue: [ ^ self ].
	previousPort := server port.
	[ [ probe := Socket newTCP.
	[ Smalltalk os isWindows
		ifTrue: [ (probe setOption: 'SO_REUSEADDR' value: 0) first = 0
				ifFalse: [ SocketError signal: probe socketErrorMessage ] ].
	probe bindTo: (server bindingAddress ifNil: [ SocketAddress zero ]) port: aPort ]
		ensure: [ probe destroy ].
	server
		port: aPort;
		start ]
		on: SocketError
		do: [ :anError | 
			SocketError
				signal: 'Could not listen on port ' , aPort asString , '. ' , anError messageText ] ]
		ifCurtailed: [ server port: previousPort ].
	GtLACPSession mcpServer: server
]

{ #category : #announcements }
GtLConversationOverviewElement >> subscribeToOverview [
	self unsubscribeFromOverview.
	overview announcer weak
		when: GtLConversationOverviewChanged
		send: #onOverviewChanged:
		to: self
]

{ #category : #'private - ui' }
GtLConversationOverviewElement >> toggleMcpServer [
	| server running |
	server := GtLACPSession mcpServer.
	running := server notNil and: [ server isRunning ].
	mcpErrorLabel visibility: BlVisibility gone.
	[ mcpPortLabel hasParent
		ifTrue: [ (running and: [ server == mcpServer ]) ifTrue: [ server stop ] ]
		ifFalse: [ running ifFalse: [ self startMcpServerOnPort: self enteredMcpPort ] ] ]
		on: Error
		do: [ :anError | 
			mcpErrorLabel
				text: anError messageText;
				visibility: BlVisibility visible ].
	self refreshMcpServerControls
]

{ #category : #announcements }
GtLConversationOverviewElement >> unsubscribeFromOverview [
	overview announcer unsubscribe: self
]
