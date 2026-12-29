"
I show that maximizing the pane of an ACP chat ({{gtClass:GtLACPSessionTool}}) shows the conversations index beside the chat with its session selected, and that minimizing and maximizing again hides and shows the same elements without building them again.
"
Class {
	#name : #GtLACPConversationIndexElementExamples,
	#superclass : #Object,
	#category : #'Gt4Llm-ACP-Examples'
}

{ #category : #examples }
GtLACPConversationIndexElementExamples >> maximizedPaneShowsConversationIndex [
	<gtExample>
	| session pager pane tool scripter host content sidebar overview parentChanges |
	session := GtLACPExamples new session.
	pager := GtTreePager createWrappedOn: (GtLACPSessionTool forSession: session).
	scripter := BlScripter new
			extent: 1050 @ 700;
			model: session;
			element: pager;
			yourself.
	pane := (pager query // GtTreePagerPaneElement) anyOne.
	tool := (pager query // GtLACPSessionToolElement) anyOne.
	host := (tool query // #'acp-conversations-index-host') anyOne.
	self assert: host visibility equals: BlVisibility gone.
	content := (tool query // #'acp-session-content') anyOne.
	self assert: host parent == content parent.
	self assert: host parent children first == host.
	scripter assert
		// #'acp-conversations-index';
		notExists;
		play.
	scripter assert
		// #'acp-conversations-index-toggle';
		notExists;
		play.
	scripter doStep: [ :aStep | aStep block: [ pane showMaximizeButton ] ].
	scripter click
		// #'tree-pager--maximize-pane-button';
		play.
	scripter assert
		// #'tree-pager--maximized-toolbar';
		exists;
		play.
	scripter assert
		// #'acp-conversations-index';
		satisfies: [ :anElement | 
			anElement bounds inSpace width = 500
				and: [ anElement bounds inSpace right
						<= (tool childNamed: #header) bounds inSpace left ] ];
		play.
	sidebar := (tool query // #'acp-conversations-index') anyOne.
	self assert: host visibility isVisible.
	self assert: sidebar parent == host.
	parentChanges := 0.
	{host.
		content.
		sidebar}
		do: [ :anElement | 
			anElement
				when: BlElementRemovedFromParentEvent
					do: [ parentChanges := parentChanges + 1 ];
				when: BlElementAddedToParentEvent
					do: [ parentChanges := parentChanges + 1 ] ].
	overview := (sidebar query // GtLACPConversationIndexElement) anyOne.
	self assert: overview navigationHost == tool.
	self
		assert: (GtLACPSessionRegistry current sessions identityIncludes: session) not.
	scripter assert
		// #'conversation-overview-list';
		satisfies: [ :aList | (aList selectedItems collect: #conversation) asArray = {session} ];
		play.
	scripter click
		// BrButton;
		@ [ :aButton | aButton label asString = 'Minimize pane' ];
		play.
	self assert: host visibility equals: BlVisibility gone.
	self assert: sidebar parent == host.
	self assert: (tool query // #'acp-conversations-index-host') anyOne == host.
	self assert: (tool query // #'acp-session-content') anyOne == content.
	scripter doStep: [ :aStep | aStep block: [ pane showMaximizeButton ] ].
	scripter click
		// #'tree-pager--maximize-pane-button';
		play.
	scripter assert
		// #'acp-conversations-index';
		satisfies: [ :anElement | anElement == sidebar ];
		play.
	self assert: host visibility isVisible.
	self assert: sidebar parent == host.
	self assert: (tool query // #'acp-conversations-index-host') anyOne == host.
	self assert: parentChanges equals: 0.
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]
