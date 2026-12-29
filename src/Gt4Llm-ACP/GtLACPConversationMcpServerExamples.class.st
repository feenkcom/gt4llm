"
I exercise the MCP server row of the conversations overview: its status and details for a running server, inspecting the server, and starting and stopping it, with the errors shown for an invalid port and for a port that is taken. Each example puts back the MCP server that {{gtClass:GtLACPSession}} had.
"
Class {
	#name : #GtLACPConversationMcpServerExamples,
	#superclass : #Object,
	#category : #'Gt4Llm-ACP-Examples'
}

{ #category : #private }
GtLACPConversationMcpServerExamples >> availablePort [
	| socket |
	socket := Socket newTCP.
	^ [ socket bindTo: #[127 0 0 1] port: 0.
	socket localPort ] ensure: [ socket closeAndDestroy ]
]

{ #category : #examples }
GtLACPConversationMcpServerExamples >> overviewShowsExistingMcpServer [
	<gtExample>
	| server previousServer overview scripter row footer handle label badge popupHandle details portLabel button opened |
	server := GtLMcpServer new bindingAddress: #[127 0 0 1].
	previousServer := GtLACPSession classPool at: #McpServer.
	overview := GtLConversationOverviewExamples new emptyOverview.
	[ server start.
	self assert: server server port > 0.
	GtLACPSession mcpServer: server.
	scripter := BlScripter new
			extent: 480 @ 400;
			element: (GtLConversationOverviewElement forOverview: overview);
			yourself.
	scripter pulseUntilReady.
	row := scripter element childNamed: #'mcp-server'.
	footer := scripter element childNamed: #footer.
	handle := row childNamed: #'conversation-overview-mcp-handle'.
	label := handle childNamed: #'conversation-overview-mcp-label'.
	badge := handle childNamed: #'conversation-overview-mcp-status'.
	self
		assert: (scripter element childIndexOf: row) + 1
		equals: (scripter element childIndexOf: footer).
	self assert: row bounds inSpace bottom <= footer bounds inSpace top.
	self assert: row children size equals: 1.
	self assert: handle children size equals: 2.
	self assert: label text asString equals: 'MCP'.
	self assert: badge geometry class equals: BlCircleGeometry.
	self assert: badge children isEmpty.
	scripter click
		// #'conversation-overview-mcp-label';
		play.
	popupHandle := (scripter space root query
			// #'conversation-overview-mcp-popover-handle') anyOne.
	self assert: popupHandle children size equals: 2.
	self
		assert: (popupHandle childNamed: #'conversation-overview-mcp-status') background
		equals: badge background.
	details := (scripter space root query // #'conversation-overview-mcp-details')
			anyOne.
	portLabel := (details query // #'conversation-overview-mcp-port') anyOne.
	button := (details query // #'conversation-overview-mcp-toggle') anyOne.
	self assert: portLabel text asString equals: server server port asString.
	self assert: (details query // BrEditor) all isEmpty.
	self assert: button label asString equals: 'Stop MCP'.
	opened := OrderedCollection new.
	scripter element
		when: GtPhlowObjectToSpawn
		do: [ :anEvent | 
			opened add: anEvent object.
			anEvent consumed: true ].
	scripter click
		onSpaceRoot;
		// #'conversation-overview-mcp-inspect';
		play.
	self assert: opened asArray equals: {server} ]
		ensure: [ [ server stop ] ensure: [ GtLACPSession mcpServer: previousServer ] ].
	^ scripter
]

{ #category : #examples }
GtLACPConversationMcpServerExamples >> overviewStartsAndStopsMcpServer [
	<gtExample>
	| server previousServer overview scripter root badge popupBadge stoppedColor details editor button errorLabel occupied port |
	server := GtLMcpServer new bindingAddress: #[127 0 0 1].
	previousServer := GtLACPSession classPool at: #McpServer.
	overview := GtLConversationOverviewExamples new emptyOverview.
	occupied := Socket newTCP.
	[ GtLACPSession mcpServer: server.
	scripter := BlScripter new
			extent: 480 @ 400;
			element: (GtLConversationOverviewElement forOverview: overview);
			yourself.
	scripter pulseUntilReady.
	root := scripter space root.
	badge := (scripter element query // #'conversation-overview-mcp-status') anyOne.
	self assert: badge geometry class equals: BlCircleGeometry.
	stoppedColor := badge background.
	self assert: (root query // #'conversation-overview-mcp-details') all isEmpty.
	scripter click
		// #'conversation-overview-mcp-status';
		play.
	popupBadge := (root query // #'conversation-overview-mcp-popover-handle')
			anyOne childNamed: #'conversation-overview-mcp-status'.
	details := (root query // #'conversation-overview-mcp-details') anyOne.
	editor := (details query // #'conversation-overview-mcp-port') anyOne.
	button := (details query // #'conversation-overview-mcp-toggle') anyOne.
	errorLabel := (details query // #'conversation-overview-mcp-error') anyOne.
	self assert: button label asString equals: 'Start MCP'.
	self assert: button icon notNil.
	self assert: editor text asString equals: '3000'.
	self assert: editor isEditable.
	occupied
		listenOn: 0
		backlogSize: 1
		interface: #[127 0 0 1].
	scripter doStep: [ :aStep | aStep block: [ editor text: '70000' ] ].
	scripter click
		onSpaceRoot;
		// #'conversation-overview-mcp-toggle';
		play.
	self assert: server isRunning not.
	self assert: errorLabel text asString equals: 'Enter a port from 1 to 65535'.
	scripter
		doStep: [ :aStep | aStep block: [ editor text: occupied localPort asString ] ].
	scripter click
		onSpaceRoot;
		// #'conversation-overview-mcp-toggle';
		play.
	self
		assert: server isRunning not
		description: 'Starting MCP on an occupied port must leave it stopped'.
	self
		assert: errorLabel visibility = BlVisibility visible
		description: 'Starting MCP on an occupied port must show an error'.
	port := self availablePort.
	scripter doStep: [ :aStep | aStep block: [ editor text: port asString ] ].
	scripter click
		onSpaceRoot;
		// #'conversation-overview-mcp-toggle';
		play.
	self
		assert: server isRunning
		description: [ 'Starting MCP on an available port failed. ' , errorLabel text asString ].
	self assert: GtLACPSession mcpServer == server.
	self assert: server server port equals: port.
	self assert: badge background ~= stoppedColor.
	self assert: popupBadge background equals: badge background.
	self
		assert: (root query // #'conversation-overview-mcp-details') anyOne == details.
	self assert: button label asString equals: 'Stop MCP'.
	self assert: button icon notNil.
	self assert: editor hasParent not.
	self
		assert: (details query // #'conversation-overview-mcp-port') anyOne text asString
		equals: port asString.
	self assert: errorLabel visibility equals: BlVisibility gone.
	scripter click
		onSpaceRoot;
		// #'conversation-overview-mcp-toggle';
		play.
	self assert: server isRunning not.
	self assert: badge background equals: stoppedColor.
	self assert: popupBadge background equals: stoppedColor.
	self
		assert: (root query // #'conversation-overview-mcp-details') anyOne == details.
	self assert: button label asString equals: 'Start MCP'.
	self assert: editor hasParent.
	self assert: editor isEditable.
	self assert: editor text asString equals: port asString.
	scripter click
		onSpaceRoot;
		// #'conversation-overview-mcp-popover-handle';
		// #'conversation-overview-mcp-status';
		play.
	self assert: (root query // #'conversation-overview-mcp-details') all isEmpty ]
		ensure: [ [ server stop ]
				ensure: [ occupied closeAndDestroy.
					GtLACPSession mcpServer: previousServer ] ].
	^ scripter
]
