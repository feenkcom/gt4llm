Class {
	#name : #GtLConversationOverviewExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples'
}

{ #category : #examples }
GtLConversationOverviewExamples >> emptyOverview [
	<gtExample>
	| overview |
	overview := GtLConversationOverview
			forChatRegistry: GtLChatRegistry new
			acpRegistry: GtLACPSessionRegistry new.
	self assert: overview entries isEmpty.
	self assert: overview activitySummary isEmpty.
	self assert: overview activityTooltip equals: 'Conversations'.
	^ overview
]

{ #category : #examples }
GtLConversationOverviewExamples >> headingAlignsWithTitleColumn [
	<gtExample>
	| scripter heading list labels columnTitle conversationTitle |
	scripter := self rowOpensOneConversation.
	heading := (scripter element query // #'conversation-overview-heading') anyOne.
	list := (scripter element query // #'conversation-overview-list') anyOne.
	labels := (list query // BrLabel) all.
	columnTitle := labels detect: [ :aLabel | aLabel text asString = 'Title' ].
	conversationTitle := labels
			detect: [ :aLabel | aLabel text asString = 'New chat' ].
	self
		assert: heading bounds inSpace left
		equals: columnTitle bounds inSpace left.
	self
		assert: heading bounds inSpace left
		equals: conversationTitle bounds inSpace left.
	^ scripter
]

{ #category : #examples }
GtLConversationOverviewExamples >> lastChangeRefreshesWhenAChatAddsAMessage [
	<gtExample>
	| overview chat olderChat oldTimestamp element scripter list assertTimestamp |
	overview := self emptyOverview.
	oldTimestamp := DateAndTime fromString: '2024-01-15T12:34:00Z'.
	chat := overview chatRegistry newChatWithProvider: GtLProvider new.
	chat lastUpdate: oldTimestamp.
	olderChat := overview chatRegistry newChatWithProvider: GtLProvider new.
	olderChat lastUpdate: nil.
	element := GtLConversationOverviewElement forOverview: overview.
	scripter := BlScripter new
			extent: 500 @ 400;
			model: overview;
			element: element;
			yourself.
	list := (element query // #'conversation-overview-list') anyOne.
	self
		assert: (list columns anySatisfy: [ :aColumn | aColumn title asString = 'Last change' ]).
	assertTimestamp := [ :aDateAndTime | 
		scripter assert
			// #'conversation-overview-list';
			value: [ :aList | 
					((aList query // #'conversation-last-change') all
						collect: [ :aLabel | aLabel text asString ]) asBag ]
				equals: (Bag
						withAll: {aDateAndTime asLocal printToMinute.
								''});
			play ].
	assertTimestamp value: oldTimestamp.
	scripter
		doStep: [ :aStep | 
			aStep
				block: [ list
						selectOne: (list items findFirst: [ :anEntry | anEntry conversation == chat ]).
					chat ensureReplyMessage ] ].
	self assert: chat lastUpdate > oldTimestamp.
	assertTimestamp value: chat lastUpdate.
	self assert: list selectedItems first conversation == chat.
	^ scripter
]

{ #category : #examples }
GtLConversationOverviewExamples >> listPreservesSelectionByConversation [
	<gtExample>
	| overview element scripter list newerChat olderChat recentTime |
	overview := self emptyOverview.
	recentTime := DateAndTime now - 1 day.
	newerChat := overview chatRegistry newChatWithProvider: GtLProvider new.
	newerChat lastUpdate: recentTime.
	olderChat := overview chatRegistry newChatWithProvider: GtLProvider new.
	olderChat lastUpdate: recentTime - 1 minute.
	element := (GtLConversationOverviewElement forOverview: overview)
			background: Color white;
			yourself.
	scripter := BlScripter new
			extent: 480 @ 400;
			model: overview;
			element: element;
			yourself.
	scripter pulseUntilReady.
	list := (element query // #'conversation-overview-list') anyOne.
	self
		assert: (list items collect: #conversation) asArray
		equals: {newerChat.
				olderChat}.
	scripter
		doStep: [ :aStep | 
			aStep
				block: [ list selectOne: 2.
					olderChat ensureReplyMessage ] ].
	scripter pulseUntilReady.
	self
		assert: (list items collect: #conversation) asArray
		equals: {olderChat.
				newerChat}.
	self
		assert: (list selectedItems collect: #conversation) asArray
		equals: {olderChat}.
	^ scripter
]

{ #category : #examples }
GtLConversationOverviewExamples >> nativeRegistryUpdatesInternalStatusBadge [
	<gtExample>
	| provider registry element scripter theme |
	provider := GtLProvider new.
	registry := GtLChatRegistry new.
	registry newChatWithProvider: provider.
	element := (registry gtViewChatsOn: GtPhlowView empty) asElement.
	scripter := BlScripter new
			extent: 440 @ 220;
			model: registry;
			element: element;
			yourself.
	scripter pulseUntilReady.
	theme := element theme.
	{{GtLProviderState scheduled.
			#activityBackgroundColor}.
		{GtLProviderState running.
			#activityBackgroundColor}.
		{GtLProviderState stopping.
			#activityBackgroundColor}.
		{GtLProviderState idle.
			#neutralBackgroundColor}}
		do: [ :aSample | 
			| expectedColor |
			expectedColor := (theme status perform: aSample second)
					blocResolveColorForTheme: theme.
			scripter
				doStep: [ :aStep | aStep block: [ provider privateExecutionState: aSample first ] ].
			scripter assert
				// #'internal-chat-state-badge';
				value: [ :aBadge | 
						{aBadge text asString.
							aBadge background paint color blocResolveColorForTheme: aBadge theme} ]
					equals: {aSample first label.
							expectedColor};
				play ].
	^ scripter
]

{ #category : #examples }
GtLConversationOverviewExamples >> newButtonStaysAtBottomLeft [
	<gtExample>
	| scripter element heading footer externalButton internalButton buttonBottom list |
	scripter := self headingAlignsWithTitleColumn.
	element := scripter element.
	heading := (element query // #'conversation-overview-heading') anyOne.
	footer := element childNamed: #footer.
	self
		assert: (footer children collect: [ :aButton | aButton label asString ]) asArray
		equals: #('External agent' 'GT agent' 'Conversations').
	externalButton := (footer query // #'conversation-overview-new-acp-session')
			anyOne.
	internalButton := (footer query // #'conversation-overview-new-internal-chat')
			anyOne.
	buttonBottom := externalButton bounds inSpace bottom.
	self
		assert: internalButton bounds inSpace left > externalButton bounds inSpace right.
	self assert: internalButton bounds inSpace bottom equals: buttonBottom.
	list := (element query // #'conversation-overview-list') anyOne.
	self
		assert: externalButton bounds inSpace left
		equals: heading bounds inSpace left.
	self
		assert: buttonBottom
		equals: element bounds inSpace bottom - element layout cellSpacing.
	scripter
		doStep: [ :aStep | aStep block: [ scripter model chatRegistry clearChats ] ].
	scripter pulseUntilReady.
	self assert: list items isEmpty.
	self assert: list visibility equals: BlVisibility hidden.
	self
		assert: (element childNamed: #empty) bounds inSpace left
		equals: heading bounds inSpace left.
	self
		assert: externalButton bounds inSpace left
		equals: heading bounds inSpace left.
	self assert: externalButton bounds inSpace bottom equals: buttonBottom.
	^ scripter
]

{ #category : #examples }
GtLConversationOverviewExamples >> rowOpensOneConversation [
	<gtExample>
	| overview chat element scripter opened |
	overview := self emptyOverview.
	chat := overview chatRegistry newChatWithProvider: GtLProvider new.
	opened := OrderedCollection new.
	element := (GtLConversationOverviewElement forOverview: overview)
			background: Color white;
			when: GtPhlowObjectToSpawn
				do: [ :anEvent | 
					opened add: anEvent object.
					anEvent consumed: true ];
			yourself.
	scripter := BlScripter new
			extent: 480 @ 400;
			model: overview;
			element: element;
			yourself.
	scripter pulseUntilReady.
	scripter doubleClick
		// #'conversation-overview-list';
		// BrLabel;
		@ [ :aLabel | aLabel text asString = 'New chat' ];
		play.
	self assert: opened asArray equals: {chat}.
	^ scripter
]

{ #category : #examples }
GtLConversationOverviewExamples >> selectedInternalChatsRetainGroupActions [
	<gtExample>
	| overview element scripter list menu removeAction |
	overview := self emptyOverview.
	overview chatRegistry newChatWithProvider: GtLProvider new.
	overview chatRegistry newChatWithProvider: GtLProvider new.
	element := GtLConversationOverviewElement forOverview: overview.
	scripter := BlScripter new
			extent: 350 @ 400;
			model: overview;
			element: element;
			yourself.
	scripter pulseUntilReady.
	list := (element query // #'conversation-overview-list') anyOne.
	scripter doStep: [ :aStep | aStep block: [ list selectSeveral: #(1 2) ] ].
	menu := element contextMenuFor: list items first hostElement: element.
	removeAction := (menu items detect: [ :anItem | anItem id = #'chat--remove' ])
			action.
	scripter
		doStep: [ :aStep | 
			aStep
				block: [ removeAction
						gtValueWithArgs: {BrButton new.
								nil.
								nil} ] ].
	scripter pulseUntilReady.
	self assert: overview entries isEmpty.
	self assert: list items isEmpty.
	^ scripter
]

{ #category : #examples }
GtLConversationOverviewExamples >> sortsNewestConversationsFirst [
	<gtExample>
	| overview registry recentTime olderActive undated tiedChats |
	overview := self emptyOverview.
	registry := overview chatRegistry.
	recentTime := DateAndTime fromString: '2024-01-15T12:34:08Z'.
	olderActive := registry newChatWithProvider: GtLProvider new.
	olderActive
		addMessage: (GtLModelUserMessage new
				string: 'Aardvark';
				yourself).
	olderActive lastUpdate: recentTime - 1 second.
	olderActive provider privateExecutionState: GtLProviderState running.
	undated := registry newChatWithProvider: GtLProvider new.
	undated lastUpdate: nil.
	tiedChats := #('Beta' 'alpha')
			collect: [ :aTitle | 
				| chat |
				chat := registry newChatWithProvider: GtLProvider new.
				chat
					addMessage: (GtLModelUserMessage new
							string: aTitle;
							yourself).
				chat lastUpdate: recentTime.
				chat ].
	self
		assert: (overview entries collect: #conversation) asArray
		equals: {tiedChats second.
				tiedChats first.
				olderActive.
				undated}.
	^ overview
]

{ #category : #examples }
GtLConversationOverviewExamples >> textCellsUsePhlowListStyle [
	<gtExample>
	| scripter list bodyLabels |
	scripter := self headingAlignsWithTitleColumn.
	list := (scripter element query // #'conversation-overview-list') anyOne.
	bodyLabels := (list query // BrLabel) all
			select: [ :aLabel | #('New chat' 'Internal chat') includes: aLabel text asString ].
	self assert: bodyLabels size equals: 2.
	bodyLabels
		do: [ :aLabel | self assert: (aLabel aptitude isKindOf: BrGlamorousListLabelAptitude) ].
	^ scripter
]

{ #category : #examples }
GtLConversationOverviewExamples >> tracksInternalActivity [
	<gtExample>
	| overview provider chat changes |
	overview := self emptyOverview.
	provider := GtLProvider new.
	changes := OrderedCollection new.
	overview announcer
		when: GtLConversationOverviewChanged
		do: [ :anAnnouncement | changes add: anAnnouncement ]
		for: self.
	chat := overview chatRegistry newChatWithProvider: provider.
	self assert: overview entries first conversation == chat.
	self assert: overview activitySummary isEmpty.
	{GtLProviderState scheduled.
		GtLProviderState running.
		GtLProviderState stopping}
		do: [ :aState | 
			provider privateExecutionState: aState.
			self assert: overview activitySummary equals: '1 active' ].
	self assert: overview activityTooltip equals: '1 active'.
	provider privateExecutionState: GtLProviderState idle.
	self assert: overview activitySummary isEmpty.
	overview chatRegistry clearChats.
	self assert: overview entries isEmpty.
	self assert: changes size equals: 6.
	^ overview
]
