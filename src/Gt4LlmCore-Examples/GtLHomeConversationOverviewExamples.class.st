Class {
	#name : #GtLHomeConversationOverviewExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples-UI'
}

{ #category : #examples }
GtLHomeConversationOverviewExamples >> cardFollowsWorldRegistry [
	<gtExample>
	| firstRegistry secondRegistry firstChat secondChat world element scripter list |
	firstRegistry := GtLChatRegistry new.
	secondRegistry := GtLChatRegistry new.
	firstChat := firstRegistry newChatWithProvider: GtLProvider new.
	secondChat := secondRegistry newChatWithProvider: GtLProvider new.
	world := GtWorldElement new.
	world removeChildren.
	world llmChatRegistry: firstRegistry.
	element := self cardFor: GtLChatRegistry new.
	world addChild: element.
	scripter := BlScripter new
			element: world;
			extent: 530 @ 450;
			yourself.
	scripter pulseUntilReady.
	list := (element query // #'conversation-overview-list') anyOne.
	self assert: element navigationHost worldElement == world.
	self assert: list items first conversation == firstChat.
	scripter
		doStep: [ :step | step block: [ world llmChatRegistry: secondRegistry ] ].
	scripter pulseUntilReady.
	self assert: list items first conversation == secondChat.
	scripter doStep: [ :step | step block: [ element removeFromParent ] ].
	scripter pulseUntilReady.
	self assert: (world announcer hasSubscriber: element) not.
	self assert: element navigationHost == element.
	scripter doStep: [ :step | step block: [ world addChild: element ] ].
	scripter pulseUntilReady.
	self assert: element navigationHost worldElement == world.
	self assert: list items first conversation == secondChat.
	^ scripter
]

{ #category : #support }
GtLHomeConversationOverviewExamples >> cardFor: aRegistry [
	^ (GtHomeMultiCardGetStartedSection new
		conversationOverviewCardFor: [ GtLConversationOverview
				forChatRegistry: aRegistry
				acpRegistry: GtLACPSessionRegistry new ]) asElement
]

{ #category : #examples }
GtLHomeConversationOverviewExamples >> cardShowsConversationAndOpensNativeTool [
	<gtExample>
	| registry chat element scripter list opened |
	registry := GtLChatRegistry new.
	chat := registry newChatWithProvider: GtLProvider new.
	element := self cardFor: registry.
	opened := OrderedCollection new.
	element
		when: GtPhlowObjectToSpawn
		do: [ :anEvent | 
			opened add: anEvent object.
			anEvent consumed: true ].
	scripter := BlScripter new
			element: element;
			extent: 530 @ 450;
			yourself.
	scripter pulseUntilReady.
	list := (element query // #'conversation-overview-list') anyOne.
	self
		assert: (list columns collect: #title) asArray
		equals: #('Title' 'Source' 'Status' 'Last change').
	self assert: list items size equals: 1.
	self assert: list items first conversation == chat.
	scripter assert
		// #'conversation-overview-new-internal-chat';
		exists;
		play.
	scripter click
		// #'conversation-overview-list';
		// BrLabel;
		@ [ :aLabel | aLabel text asString = 'New chat' ];
		play.
	self assert: (list selectedItems collect: #conversation) asArray equals: {chat}.
	self assert: opened isEmpty.
	scripter doubleClick
		// #'conversation-overview-list';
		// BrLabel;
		@ [ :aLabel | aLabel text asString = 'New chat' ];
		play.
	self assert: opened asArray equals: {chat}.
	^ scripter
]

{ #category : #examples }
GtLHomeConversationOverviewExamples >> homeSectionProvidesOneConversationsCard [
	<gtExample>
	| cards card |
	cards := GtHomeMultiCardGetStartedSection new cards
			select: [ :each | each title = 'Conversations' ].
	self assert: cards size equals: 1.
	card := cards first.
	self assert: (card asElement isKindOf: GtLHomeConversationOverviewElement).
	^ card
]

{ #category : #examples }
GtLHomeConversationOverviewExamples >> mountedCardOpensChatInNormalPane [
	<gtExample>
	| registry chat world card scripter tab pager chatTool |
	registry := GtLChatRegistry new.
	chat := registry newChatWithProvider: GtLModelProvider new.
	world := GtWorldElement new llmChatRegistry: registry.
	card := self cardFor: registry.
	world home
		removeChildren;
		addChild: card.
	scripter := BlScripter new
			extent: 800 @ 600;
			element: world;
			model: registry;
			yourself.
	scripter pulseUntilReady.
	scripter doubleClick
		// #'home-conversation-overview';
		// #'conversation-overview-list';
		// BrLabel;
		@ [ :aLabel | aLabel text asString = 'New chat' ];
		play.
	self assert: world tabs tabs size equals: 2.
	tab := world tabs tabs second.
	self assert: tab isSelected.
	pager := tab model root children first.
	chatTool := (pager query // GtPhlowChatToolElement) anyOne.
	self assert: chatTool chat == chat.
	GtPagerSettings isTreePager
		ifTrue: [ self
				assert: (pager query // GtTreePagerPaneElement // GtTreePagerPaneContentElement) anyOne
						notNil.
			self assert: (pager query // #'tree-pager--maximized-toolbar') anyOne isNil ]
		ifFalse: [ self
				assert: (pager query // GtPagerMaximizedPageElementId) anyOne isNil ].
	^ scripter
]

{ #category : #examples }
GtLHomeConversationOverviewExamples >> navigationHostShowsNotificationsInTheWorld [
	"The navigation host of the Home card is not in the scene: it shows notifications in its world"

	<gtExample>
	| world host |
	world := GtWorldElement new.
	host := GtLHomeConversationNavigationElement new
			worldElement: world;
			yourself.
	self assert: world currentNotificationsBadge notifications size equals: 0.
	host showNotification: (GtNotificationMessage new message: 'From Home').
	self assert: world currentNotificationsBadge notifications size equals: 1.
	self
		assert: world currentNotificationsBadge notifications asArray first message
		equals: 'From Home'.
	^ world
]
