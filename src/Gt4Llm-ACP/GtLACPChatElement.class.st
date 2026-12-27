"
I display an ACP conversation and persistent input area. I append new message rows and notify only changed rows of the virtualized list. Assistant rows refresh in place and retain their message editors during streaming. Unchanged elements retain hover and selection. Session announcements identify affected messages; updates are coalesced onto the UI thread, and rendering versions are captured together so concurrent changes remain pending for a later update.
"
Class {
	#name : #GtLACPChatElement,
	#superclass : #BrVerticalPane,
	#instVars : [
		'viewModel',
		'listElement',
		'inputElement',
		'actionButton',
		'errorLabel',
		'listUpdater',
		'followEndRequested',
		'renderedVersions',
		'endMarker',
		'interactionToReveal'
	],
	#category : #'Gt4Llm-ACP-UI'
}

{ #category : #accessing }
GtLACPChatElement >> actionButton [
 ^ actionButton
]

{ #category : #building }
GtLACPChatElement >> buildComposer [
	| composer toolbar |
	inputElement := BrEditor new
			id: #'acp-input';
			aptitude: BrGlamorousRegularEditorAptitude;
			hMatchParent;
			vFitContentLimited;
			padding: (BlInsets all: 5);
			yourself.
	inputElement editor
		when: BrTextEditorModifiedEvent
		do: [ :event | 
			viewModel
				ifNotNil: [ viewModel draft: event text asString.
					self updateControls ] ].
	inputElement
		addShortcut: (BrEditorShortcut new
				name: 'Send message';
				description: 'Send the prompt to the ACP agent';
				combination: BlKeyCombination primaryReturn;
				performBlock: [ :editor | self sendDraft ];
				yourself).
	actionButton := BrButton new
			id: #'acp-action';
			aptitude: BrGlamorousButtonWithIconAptitude;
			beSmallSize;
			label: 'Send';
			icon: BrGlamorousVectorIcons accept;
			action: [ self sendOrStop ];
			disable;
			margin: (BlInsets all: 3);
			yourself.
	toolbar := BrHorizontalPane new
			hMatchParent;
			vFitContent;
			addChild: actionButton;
			yourself.
	composer := BrVerticalPane new
			hMatchParent;
			vFitContentLimited;
			geometry: (BlRoundedRectangleGeometry cornerRadius: 4);
			padding: (BlInsets all: 5);
			margin: (BlInsets
					top: 8
					bottom: 4
					left: 2
					right: 2);
			background: self theme default contentBackground;
			addAptitude: BrGlamorousFocusableShadowAptitude new;
			yourself.
	composer
		addChild: inputElement;
		addChild: toolbar.
	self
		when: BlElementExtentChangedEvent
		do: [ :event | 
			event target == self
				ifTrue: [ | availableHeight editorHeightLimit |
					availableHeight := self height - self insets height
							- composer outsets height.
					editorHeightLimit := availableHeight * 3 / 4 - composer insets height
							- toolbar measuredHeight max: 0.
					inputElement
						constraintsDo: [ :constraints | constraints maxHeight: editorHeightLimit ] ] ].
	^ composer
]

{ #category : #updating }
GtLACPChatElement >> configureMessageList [
	self messageViewport layout allowEndGap: true.
	listElement padding: (BlInsets all: 5).
	listElement
		itemId: [ :item :index | item id ];
		itemType: [ :factory :item :index | factory named: item renderingKey ];
		itemStencil: [ :type | type name first asElement ];
		itemDataBinder: [ :element :item :index | 
			(element isKindOf: GtLACPAssistantMessageElement) ifTrue: [ element refresh ].
			element id: (item elementIdAt: index) ]
]

{ #category : #accessing }
GtLACPChatElement >> endMarker [
 ^ endMarker ifNil: [ endMarker := GtLACPChatEndMarker new ]
]

{ #category : #accessing }
GtLACPChatElement >> errorLabel [
 ^ errorLabel
]

{ #category : #scrolling }
GtLACPChatElement >> followStreamAfterLayout [
 (followEndRequested and: [ self isAtStreamEnd not ]) ifTrue: [
  listElement scrollToItem: self endMarker ]
]

{ #category : #initialization }
GtLACPChatElement >> initialize [
	super initialize.
	renderedVersions := IdentityDictionary new.
	followEndRequested := false.
	self
		hMatchParent;
		vMatchParent;
		padding: (BlInsets all: 3).
	errorLabel := BrEditor new
			aptitude: BrGlamorousRegularEditorAptitude;
			beReadOnlyWithSelection;
			hMatchParent;
			vFitContent;
			visibility: BlVisibility gone;
			yourself.
	listElement := BrSimpleList vertical
			hMatchParent;
			vMatchParent;
			items: OrderedCollection new;
			yourself.
	self configureMessageList.
	self initializeScrollFollowing.
	listUpdater := BrElementUpdater new
			element: self selector: #updateMessages;
			postponedDuration: 150 milliseconds;
			yourself.
	self addChild: listElement as: #'acp-messages'.
	self addChild: errorLabel as: #'acp-error'.
	self addChild: self buildComposer as: #'acp-composer'.
]

{ #category : #building }
GtLACPChatElement >> initializeScrollFollowing [
	self messageViewport
		when: BlElementLayoutComputedEvent
		do: [ :event | 
			self followStreamAfterLayout.
			self revealInteractionAfterLayout ].
	self messageViewport
		when: BlElementScrolledEvent
		do: [ :event | event delta y < 0 ifTrue: [ followEndRequested := false ] ].
	self messageViewport
		when: BlScrollbarSeekRequestedEvent
		do: [ :event | followEndRequested := false ].
	self messageViewport
		addEventFilter: (BlEventHandler
				on: BlMouseDownEvent
				do: [ :event | followEndRequested := false ])
]

{ #category : #accessing }
GtLACPChatElement >> inputElement [
 ^ inputElement
]

{ #category : #scrolling }
GtLACPChatElement >> isAtStreamEnd [
 listElement items isEmpty ifTrue: [ ^ true ].
 ^ self messageViewport canScrollDown not
]

{ #category : #accessing }
GtLACPChatElement >> listElement [
 ^ listElement
]

{ #category : #scrolling }
GtLACPChatElement >> messageViewport [
 ^ listElement childNamed: #scrollable
]

{ #category : #updating }
GtLACPChatElement >> onAddedToSceneGraph [
	super onAddedToSceneGraph.
	viewModel
		ifNotNil: [ viewModel session announcer unsubscribe: self.
			viewModel session announcer weak
				when: GtLACPSessionChanged
				send: #onSessionChanged:
				to: self.
			viewModel session announcer weak
				when: GtLACPCommandsChanged
				send: #onCommandsChanged:
				to: self.
			listUpdater requestUpdate ]
]

{ #category : #updating }
GtLACPChatElement >> onCommandsChanged: anAnnouncement [
	self enqueueTask: (BlTaskAction new action: [ self updateInputStyler ])
]

{ #category : #lifecycle }
GtLACPChatElement >> onRemovedFromSceneGraph [
 viewModel ifNotNil: [ viewModel session announcer unsubscribe: self ].
 super onRemovedFromSceneGraph
]

{ #category : #announcing }
GtLACPChatElement >> onSessionChanged: anAnnouncement [
 self enqueueTask: (BlTaskAction new action: [ listUpdater requestUpdate ])
]

{ #category : #navigation }
GtLACPChatElement >> revealInteraction: aRequest [
	| index |
	index := viewModel revealInteraction: aRequest.
	index ifNil: [ ^ self ].
	interactionToReveal := aRequest.
	self updateMessages.
	followEndRequested := false.
	listElement scrollToIndex: index
]

{ #category : #navigation }
GtLACPChatElement >> revealInteractionAfterLayout [
	| target row index offset workSections targetTop |
	interactionToReveal ifNil: [ ^ self ].
	self messageViewport
		withAllChildrenBreadthFirstDo: [ :each | 
			each id asSymbol = interactionToReveal interactionElementId
				ifTrue: [ target := each ] ].
	target ifNil: [ ^ self ].
	target := target attentionTarget.
	target height = 0 ifTrue: [ ^ self ].
	row := target.
	workSections := OrderedCollection new.
	[ row hasParent and: [ row parent ~~ self messageViewport ] ]
		whileTrue: [ row := row parent.
			(row isKindOf: GtLACPAssistantWorkElement) ifTrue: [ workSections add: row ] ].
	row parent == self messageViewport ifFalse: [ ^ self ].
	index := listElement items indexOf: row viewModel.
	index = 0 ifTrue: [ ^ self ].
	targetTop := target bounds inSpace top.
	workSections
		do: [ :work | targetTop := targetTop + (work scrollContentToRevealAt: targetTop) ].
	offset := targetTop - row bounds inSpace top.
	interactionToReveal := nil.
	followEndRequested := false.
	listElement scrollToIndex: index offset: 32 - offset
]

{ #category : #actions }
GtLACPChatElement >> sendDraft [
 | turn |
 viewModel ifNil: [ ^ self ].
 viewModel draft: inputElement text asString.
 turn := viewModel send.
 turn ifNotNil: [ inputElement text: viewModel draft ].
 self updateMessages.
 ^ turn
]

{ #category : #actions }
GtLACPChatElement >> sendOrStop [
 viewModel ifNil: [ ^ self ].
 viewModel canStop
  ifTrue: [ self stopTurn ]
  ifFalse: [ self sendDraft ]
]

{ #category : #actions }
GtLACPChatElement >> stopTurn [
 viewModel ifNotNil: [ viewModel stop. self updateControls ]
]

{ #category : #updating }
GtLACPChatElement >> updateControls [
	| error |
	viewModel ifNil: [ ^ self ].
	viewModel session isPrompting
		ifTrue: [ actionButton
				label: (viewModel canStop ifTrue: [ 'Stop' ] ifFalse: [ 'Stopping…' ]);
				icon: BrGlamorousVectorIcons stop.
			viewModel canStop
				ifTrue: [ actionButton enable ]
				ifFalse: [ actionButton disable ] ]
		ifFalse: [ actionButton
				label: 'Send';
				icon: BrGlamorousVectorIcons accept.
			viewModel canSend
				ifTrue: [ actionButton enable ]
				ifFalse: [ actionButton disable ] ].
	(viewModel session isSubagent or: [ viewModel session isClosed ])
		ifTrue: [ inputElement beReadOnlyWithSelection ]
		ifFalse: [ inputElement beEditable ].
	actionButton
		visibility: ((viewModel session isSubagent and: [ viewModel canStop not ])
				ifTrue: [ BlVisibility gone ]
				ifFalse: [ BlVisibility visible ]).
	inputElement
		visibility: (viewModel session isSubagent
				ifTrue: [ BlVisibility gone ]
				ifFalse: [ BlVisibility visible ]).
	(self childNamed: #'acp-composer')
		visibility: ((viewModel session isSubagent and: [ viewModel canStop not ])
				ifTrue: [ BlVisibility gone ]
				ifFalse: [ BlVisibility visible ]).
	error := viewModel errorText.
	errorLabel text: error.
	errorLabel
		visibility: (error isEmpty ifTrue: [ BlVisibility gone ] ifFalse: [ BlVisibility visible ])
]

{ #category : #updating }
GtLACPChatElement >> updateInputStyler [
	| styler strategy |
	strategy := GtLACPInputCompletionStrategy new session: viewModel session.
	styler := GtLACPInputStyler new session: viewModel session.
	inputElement
		styler: (BlCompositeStyler new
				stylers: {GtLMessageStyler new.
						styler});
		completionStrategy: strategy
]

{ #category : #updating }
GtLACPChatElement >> updateMessages [
	| items previous follow source oldCount changed versions |
	viewModel ifNil: [ ^ self ].
	follow := followEndRequested
			or: [ self isAtStreamEnd
					and: [ self messageViewport layout hasPendingScrollPosition not ] ].
	items := viewModel messageViewModels.
	versions := items collect: #renderingVersion.
	previous := listElement items.
	oldCount := previous size - 1.
	(oldCount >= 0
		and: [ previous last == self endMarker
				and: [ oldCount <= items size
						and: [ (1 to: oldCount)
								allSatisfy: [ :index | (previous at: index) == (items at: index) ] ] ] ])
		ifFalse: [ followEndRequested := follow and: [ items notEmpty ].
			listElement
				items: (items asOrderedCollection
						add: self endMarker;
						yourself).
			renderedVersions removeAll.
			items
				withIndexDo: [ :item :index | renderedVersions at: item put: (versions at: index) ].
			self updateControls.
			self followStreamAfterLayout.
			^ self ].
	changed := (1 to: oldCount)
			select: [ :index | 
				| item |
				item := items at: index.
				(renderedVersions at: item) ~= (versions at: index) ].
	followEndRequested := follow and: [ items notEmpty ].
	items
		withIndexDo: [ :item :index | renderedVersions at: item put: (versions at: index) ].
	source := self messageViewport dataSource.
	items size > oldCount
		ifTrue: [ previous removeLast.
			previous addAll: (items copyFrom: oldCount + 1 to: items size).
			previous add: self endMarker.
			source notifyItemsInserted: (oldCount + 1 to: items size) ].
	changed do: [ :index | source notifyItemsChanged: (index to: index) ].
	self updateControls.
	self followStreamAfterLayout
]

{ #category : #accessing }
GtLACPChatElement >> viewModel [
 ^ viewModel
]

{ #category : #accessing }
GtLACPChatElement >> viewModel: aViewModel [
	viewModel ifNotNil: [ viewModel session announcer unsubscribe: self ].
	viewModel := aViewModel.
	self updateInputStyler.
	inputElement text: viewModel draft.
	viewModel session announcer weak
		when: GtLACPSessionChanged
		send: #onSessionChanged:
		to: self.
	viewModel session announcer weak
		when: GtLACPCommandsChanged
		send: #onCommandsChanged:
		to: self.
	self updateMessages
]
