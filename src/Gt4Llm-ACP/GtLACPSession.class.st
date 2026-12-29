"
I am one conversation with an ACP agent, in one working directory (an absolute path). I hold the prompt turns of the conversation ({{gtClass:GtLACPPromptTurn}}) and the updates the agent sent, and I know my client and my connection ({{gtClass:GtLACPConnection}}), which a root session shares with its subagent sessions.

What I may do now (take a prompt, cancel the current turn, close, reopen) depends on my state, a {{gtClass:GtLACPSessionState}}; my Allowed view shows it. A subagent session is owned by its parent: it takes no prompt and is not reopened. A prompt answers its turn at once, and the turn fills in as the agent works. Closing the last session of a connection stops the connection and closes its transport; reopening continues the same conversation without replaying it and keeps its objects.

I announce every change of my state. My inspector opens on my chat ({{gtClass:GtLACPSessionTool}}), with my other views beside it.
"
Class {
	#name : #GtLACPSession,
	#superclass : #GtLACPObject,
	#instVars : [
		'client',
		'connection',
		'directory',
		'remoteSessionId',
		'state',
		'turns',
		'updates',
		'modes',
		'configOptions',
		'promptText',
		'announcer',
		'summarizersRegistry',
		'subagents',
		'parentSubagent',
		'interSessionMessages',
		'conversationTitle',
		'availableCommands',
		'chatViewModel',
		'systemPrompt',
		'lastChange',
		'latestContextUsage',
		'contextUsageScannedCount',
		'lastScannedUpdate',
		'note'
	],
	#classVars : [
		'McpServer'
	],
	#category : #'Gt4Llm-ACP-Core'
}

{ #category : #accessing }
GtLACPSession class >> mcpServer [
	^ McpServer ifNil: [ GtLMcpServer current ]
]

{ #category : #accessing }
GtLACPSession class >> mcpServer: aServer [
	"Use this MCP server instance. Pass nil to use the current default server."

	McpServer := aServer
]

{ #category : #accessing }
GtLACPSession >> allToolCalls [
	^ (turns copy flatCollect: [ :turn | turn toolCalls copy ])
		, (self childSessions flatCollect: [ :each | each allToolCalls ])
]

{ #category : #announcing }
GtLACPSession >> announceChanged [
	self
		announceMessageChanged: (self currentTurn ifNotNil: [ :aTurn | aTurn assistantMessage ])
]

{ #category : #updating }
GtLACPSession >> announceChatMessageChanged: aMessage [
 self announceChatMessageChanged: aMessage from: self
]

{ #category : #updating }
GtLACPSession >> announceChatMessageChanged: aMessage from: anOriginSession [
	self announcer
		announce: (GtLACPSessionChanged new
				session: self;
				sourceSession: anOriginSession;
				message: aMessage;
				yourself).
	aMessage ifNil: [ ^ self ].
	self currentTurn
		ifNotNil: [ :turn | 
			turn parentTurn
				ifNotNil: [ :parent | 
					parent session
						announceChatMessageChanged: parent assistantMessage
						from: anOriginSession ] ]
]

{ #category : #announcing }
GtLACPSession >> announceConversationTreeChanged [
	connection
		ifNotNil: [ :aConnection | aConnection announceConversationTreeChanged ]
]

{ #category : #announcing }
GtLACPSession >> announceMessageChanged: aMessage [
	self recordChangeAt: GtLACPClock now.
	self pendingInteractions do: #publishInputNeededNotification.
	self announceChatMessageChanged: aMessage.
	self announceConversationTreeChanged
]

{ #category : #announcing }
GtLACPSession >> announcePermissionChanged: aPermission [
	| turn |
	turn := turns
			detect: [ :each | each permissionRequests includes: aPermission ]
			ifNone: [ nil ].
	self
		announceMessageChanged: (turn ifNotNil: [ :aTurn | aTurn assistantMessage ])
]

{ #category : #accessing }
GtLACPSession >> announcer [
 ^ announcer ifNil: [ announcer := Announcer new ]
]

{ #category : #updating }
GtLACPSession >> applySubagentWorkState: aWorkState [
	aWorkState applyTo: self.
	self announceChanged
]

{ #category : #converting }
GtLACPSession >> asChatViewModel [
	"Retain presentation choices when the chat element or inspector view is rebuilt."

	^ chatViewModel
		ifNil: [ chatViewModel := GtLACPChatViewModel new
					session: self;
					yourself ]
]

{ #category : #converting }
GtLACPSession >> asConversationTreeNode [
 ^ GtLACPSessionTreeNode new object: self; yourself
]

{ #category : #ui }
GtLACPSession >> asElement [
 ^ GtLACPChatElement new viewModel: self asChatViewModel; yourself
]

{ #category : #converting }
GtLACPSession >> asWorkGraph [
	^ GtLACPWorkGraph new
		session: self;
		refresh;
		yourself
]

{ #category : #accessing }
GtLACPSession >> availableCommands [
	^ availableCommands
		ifNil: [ | advertisement |
			availableCommands := GtLACPCommandGroup new
					session: self;
					yourself.
			advertisement := updates reversed
					detect: [ :update | update kind = 'available_commands_update' ]
					ifNone: [ nil ].
			advertisement
				ifNotNil: [ availableCommands
						items: ((advertisement data at: 'availableCommands')
								collect: [ :each | client commandFrom: each for: self ]
								as: Array) ].
			availableCommands ]
]

{ #category : #testing }
GtLACPSession >> canCancel [
	^ self isSubagent
		ifTrue: [ parentSubagent canCancel
				and: [ self currentTurn isNil or: [ self currentTurn isCancelling not ] ] ]
		ifFalse: [ self state canCancel ]
]

{ #category : #testing }
GtLACPSession >> canClose [
	^ self isSubagent not and: [ self state canClose ]
]

{ #category : #testing }
GtLACPSession >> canPrompt [
	^ self isSubagent not and: [ self state canPrompt ]
]

{ #category : #private }
GtLACPSession >> cancelTurn [
	[ self canCancel ifFalse: [ ^ self ].
	self currentTurn ifNotNil: [ :aTurn | aTurn cancel ].
	connection
		notify: 'session/cancel'
		parameters: {'sessionId' -> remoteSessionId} asDictionary ]
		ensure: [ self announceChanged ]
]

{ #category : #updating }
GtLACPSession >> childSessions [
 ^ self subagents copy collect: #session
]

{ #category : #accessing }
GtLACPSession >> client [
 ^ client
]

{ #category : #accessing }
GtLACPSession >> client: anObject [
 client := anObject
]

{ #category : #lifecycle }
GtLACPSession >> close [
	self requireRootSession.
	^ self state close
]

{ #category : #private }
GtLACPSession >> closeLocally [
	self currentTurn ifNotNil: [ :aTurn | aTurn close ].
	self childSessions do: #closeLocally.
	connection sessions removeKey: remoteSessionId ifAbsent: [  ].
	self state: GtLACPSessionClosedState new.
	self announceChanged.
	self announceConversationTreeChanged
]

{ #category : #commands }
GtLACPSession >> commandNamed: aName [
	^ self availableCommands
		detect: [ :each | each name = aName or: [ each invocation = aName ] ]
		ifNone: [ self error: 'Unknown advertised command: ' , aName ]
]

{ #category : #accessing }
GtLACPSession >> commands [
	^ self availableCommands commands
]

{ #category : #accessing }
GtLACPSession >> configOptions [
 ^ configOptions
]

{ #category : #accessing }
GtLACPSession >> configOptions: anObject [
 configOptions := anObject
]

{ #category : #accessing }
GtLACPSession >> connection [
 ^ connection
]

{ #category : #accessing }
GtLACPSession >> connection: anObject [
 connection := anObject
]

{ #category : #lifecycle }
GtLACPSession >> connectionClosed: aReason [
	[ self isSubagent
		ifTrue: [ parentSubagent invalidateLiveState.
			self currentTurn ifNotNil: [ :aTurn | aTurn disconnect ] ]
		ifFalse: [ self currentTurn
				ifNotNil: [ :turn | turn connectionClosed: aReason ] ].
	self state connectionClosed ]
		ensure: [ self updateToolSummarizers.
			self announceChanged.
			self announceConversationTreeChanged ]
]

{ #category : #accessing }
GtLACPSession >> contextWindow [
	^ self latestContextUsageUpdate
		ifNil: [ GtLACPContextWindow new ]
		ifNotNil: [ :anUpdate | anUpdate contextWindow ]
]

{ #category : #accessing }
GtLACPSession >> conversationOverviewActivity [
	| aState |
	aState := self presentationState.
	aState isInputNeeded ifTrue: [ ^ #inputNeeded ].
	(#(new starting loading reopening prompting waitingForBackgroundWork)
		includes: aState name) ifTrue: [ ^ #active ].
	^ aState isReady ifTrue: [ #ready ] ifFalse: [ #idle ]
]

{ #category : #accessing }
GtLACPSession >> conversationState [
	^ self isSubagent
		ifTrue: [ parentSubagent workState name ]
		ifFalse: [ self stateName ]
]

{ #category : #accessing }
GtLACPSession >> conversationTitle [
	self isSubagent ifTrue: [ ^ parentSubagent title ].
	^ conversationTitle
		ifNil: [ client ifNil: [ 'ACP session' ] ifNotNil: [ client displayName ] ]
]

{ #category : #accessing }
GtLACPSession >> conversationTitle: aString [
	self requireRootSession.
	conversationTitle := aString.
	self announceMessageChanged: nil
]

{ #category : #lifecycle }
GtLACPSession >> create [
	self requireRootSession.
	^ self state create
]

{ #category : #private }
GtLACPSession >> creationParameters [
	| parameters metadata prompt |
	parameters := {'cwd' -> directory fullName.
			'mcpServers' -> client configuration mcpServers} asDictionary.
	metadata := client sessionCreationMetadataFor: connection.
	metadata ifNotEmpty: [ parameters at: '_meta' put: metadata ].
	prompt := self systemPrompt.
	prompt isEmpty ifTrue: [ ^ parameters ].
	prompt validateCapabilities: connection capabilities.
	parameters at: 'systemPrompt' put: prompt asDictionary.
	^ parameters
]

{ #category : #accessing }
GtLACPSession >> currentTurn [
 ^ turns ifEmpty: [ nil ] ifNotEmpty: [ turns last ]
]

{ #category : #accessing }
GtLACPSession >> descendantSessions [
	^ self childSessions flatCollect: [ :each | {each} , each descendantSessions ]
]

{ #category : #accessing }
GtLACPSession >> directory [
 ^ self isSubagent ifTrue: [ parentSubagent directory ] ifFalse: [ directory ]
]

{ #category : #accessing }
GtLACPSession >> directory: anObject [
 directory := anObject
]

{ #category : #accessing }
GtLACPSession >> draftText [
	"The unsent user message in the chat composer."

	^ promptText
]

{ #category : #accessing }
GtLACPSession >> draftText: aString [
	promptText := aString
]

{ #category : #'gt-views' }
GtLACPSession >> gtAllowedFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Allowed';
		priority: 18;
		question: 'May this session take a prompt, cancel its turn and be closed now, and how many interactions wait for an answer?';
		items: [ {'Prompt' -> self canPrompt.
				'Cancel the current turn' -> self canCancel.
				'Close' -> self canClose.
				'Pending interactions' -> self pendingInteractions size} ];
		column: 'Session' text: #key;
		column: 'Value' text: [ :entry | self viewTextOf: entry value ];
		updateWhen: GtLACPSessionChanged in: [ self announcer ];
		actionUpdateButtonTooltip: 'Refresh what the session may do'
]

{ #category : #updating }
GtLACPSession >> gtCancelFor: anAction [
 <gtAction>
 self canCancel ifFalse: [ ^ anAction noAction ].
 ^ anAction button label: 'Cancel turn'; priority: 10; action: [ self cancelTurn ]
]

{ #category : #views }
GtLACPSession >> gtChatFor: aView [
	<gtView>
	<gtLlmView>
	^ aView explicit
		title: 'Chat';
		priority: 0;
		stencil: [ self asElement ]
]

{ #category : #'gt - actions' }
GtLACPSession >> gtCloseFor: anAction [
	<gtAction>
	self canClose ifFalse: [ ^ anAction noAction ].
	^ anAction dropdown
		id: #'acp-close-session';
		label: 'Close session';
		icon: BrGlamorousVectorIcons close;
		priority: 50;
		target: GtPhlowObjectActionTarget;
		addTarget: GtLACPSessionActionTarget;
		menuItemGroup: BrMenuItemGroupConfiguration removal;
		content: [ :anActionElement :aTargetElement :anExplicitMenu | 
			GtLACPCloseSessionConfirmationStencil new
				session: self;
				menuModel: anExplicitMenu;
				asElement ]
]

{ #category : #views }
GtLACPSession >> gtCommandsFor: aView [
	<gtView>
	<gtLlmView>
	^ aView forward
		title: 'Commands';
		priority: 26;
		object: [ self availableCommands ];
		view: #gtCommandsFor:
]

{ #category : #views }
GtLACPSession >> gtConfigurationOptionsFor: aView [
 <gtView>
 <gtLlmView>
 ^ aView columnedList title: 'Configuration options'; priority: 25;
  items: [ configOptions ];
  column: 'Option' text: [ :each | each at: 'name' ifAbsent: [ each at: 'id' ] ];
  column: 'Current value' text: [ :each | (each at: 'currentValue' ifAbsent: [ nil ]) printString ];
  column: 'Choices' text: [ :each | (each at: 'options' ifAbsent: [ #() ]) printString ]
]

{ #category : #views }
GtLACPSession >> gtConversationTreeFor: aView [
	<gtView>
	<gtLlmView>
	^ aView forward
		title: 'Conversation tree';
		priority: 4;
		object: [ GtLACPSessionGroup withAll: {self rootSession} ];
		view: #gtConversationTreeFor:
]

{ #category : #'gt - actions' }
GtLACPSession >> gtCopySessionIdFor: anAction [
	<gtAction>
	(self remoteSessionId isNil or: [ self remoteSessionId isEmpty ])
		ifTrue: [ ^ anAction noAction ].
	^ anAction button
		id: #'acp-copy-session-id';
		label: 'Copy session id';
		tooltip: 'Copy session id to the clipboard';
		icon: BrGlamorousVectorIcons clipboard;
		priority: 30;
		target: GtLACPSessionActionTarget;
		menuItemGroup: BrMenuItemGroupConfiguration editing;
		action: [ Clipboard clipboardText: self remoteSessionId ]
]

{ #category : #'gt - extensions' }
GtLACPSession >> gtDefaultInspectorTool [
	^ GtPhlowCompositeTool new
		addTool: (GtLACPSessionTool forSession: self);
		addTool: super gtDefaultInspectorTool;
		name: 'ACP: ' , client gtDisplayString
]

{ #category : #'gt - actions' }
GtLACPSession >> gtInspectDirectoryFor: anAction [
	<gtAction>
	| aDirectory |
	aDirectory := self directory.
	(aDirectory isNotNil and: [ aDirectory isDirectory ])
		ifFalse: [ ^ anAction noAction ].
	^ anAction button
		id: #'acp-inspect-directory';
		label: 'Inspect directory';
		icon: BrGlamorousVectorIcons folder;
		priority: 30;
		target: GtLACPSessionActionTarget;
		menuItemGroup: BrMenuItemGroupConfiguration inspection;
		action: [ :anElement | anElement phlow spawnObject: aDirectory ]
]

{ #category : #views }
GtLACPSession >> gtInspectorTargetModels [
 ^ self summarizersRegistry relevantCurrentSummarizers
]

{ #category : #views }
GtLACPSession >> gtInterSessionMessagesFor: aView [
 <gtView>
 self interSessionMessages ifEmpty: [ ^ aView empty ].
 ^ aView columnedList title: 'Session messages'; priority: 7;
  items: [ self interSessionMessages copy ];
  column: 'Direction' text: #chatLabel;
  column: 'Message' text: #text;
  send: #yourself;
  actionUpdateButtonTooltip: 'Refresh session messages'
]

{ #category : #views }
GtLACPSession >> gtPermissionsFor: aView [
 <gtView>
 <gtLlmView>
 ^ aView list title: 'Permissions'; priority: 20; items: [ turns flatCollect: [ :each | each permissionRequests copy ] ]; itemText: #yourself; actionUpdateButtonTooltip: 'Refresh permissions'
]

{ #category : #actions }
GtLACPSession >> gtRefreshSummarizersFor: anAction [
 <gtAction>
 ^ anAction button
  icon: BrGlamorousVectorIcons refresh;
  tooltip: 'Refresh tool call summaries';
  action: [ self updateToolSummarizers ]
]

{ #category : #'gt - actions' }
GtLACPSession >> gtRenameFor: anAction [
	<gtAction>
	self canClose ifFalse: [ ^ anAction noAction ].
	^ anAction dropdown
		id: #'acp-rename-session';
		label: 'Rename session';
		icon: BrGlamorousVectorIcons edit;
		priority: 40;
		target: GtLACPSessionActionTarget;
		menuItemGroup: BrMenuItemGroupConfiguration editing;
		content: [ :anActionElement :aTargetElement :anExplicitMenu | 
			GtLACPRenameSessionForm new
				session: self;
				menuModel: anExplicitMenu;
				asElement ]
]

{ #category : #actions }
GtLACPSession >> gtReopenFor: anAction [
	<gtAction>
	self isClosed ifFalse: [ ^ anAction noAction ].
	^ anAction button
		id: #'acp-reopen-session';
		label: 'Reopen session';
		icon: BrGlamorousVectorIcons refresh;
		priority: 50;
		target: GtPhlowObjectActionTarget;
		addTarget: GtLACPSessionActionTarget;
		action: [ [ self reopen ] fork ]
]

{ #category : #actions }
GtLACPSession >> gtSessionActionsDropdownFor: anAction [
	<gtToolAction>
	(GtLACPSessionActionTarget actionsForObject: self)
		ifEmpty: [ ^ anAction noAction ].
	^ anAction dropdown
		tooltip: 'Session actions';
		icon: BrGlamorousVectorIcons hamburger;
		id: #'acp-session-actions';
		priority: 100;
		menuItemsForObject: self fromTarget: GtLACPSessionActionTarget
]

{ #category : #'gt-views' }
GtLACPSession >> gtSessionFor: aView [
	<gtView>
	<gtLlmView>
	^ aView columnedList
		title: 'Session';
		priority: 19;
		items: [ {'Project directory' -> directory.
				'Remote session ID' -> remoteSessionId.
				'Status' -> self state.
				'Context window' -> self contextWindow.
				'Client' -> client.
				'Connection' -> connection}
				, (note ifNil: [ #() ] ifNotNil: [ :aNote | {'Note' -> aNote} ]) ];
		column: 'Session' text: #key;
		column: 'Value'
			text: [ :entry | 
				entry value isString
					ifTrue: [ entry value ]
					ifFalse: [ entry value printString ] ]
			weight: 3;
		send: #value;
		updateWhen: GtLACPSessionChanged in: [ self announcer ];
		actionUpdateButtonTooltip: 'Refresh session'
]

{ #category : #views }
GtLACPSession >> gtSkillsFor: aView [
	<gtView>
	<gtLlmView>
	^ aView forward
		title: 'Skills';
		priority: 27;
		object: [ self availableCommands ];
		view: #gtSkillsFor:
]

{ #category : #views }
GtLACPSession >> gtSummarizersRegistryFor: aView [
 <gtView>
 <gtLlmView>
 ^ aView forward
  title: 'Summarizers';
  priority: 42;
  object: [ self summarizersRegistry ];
  view: #gtCurrentSummarizersFor:
]

{ #category : #views }
GtLACPSession >> gtSystemPromptFor: aView [
	<gtView>
	^ aView forward
		title: 'System prompt';
		priority: 20;
		object: [ systemPrompt ];
		view: #gtInstructionsFor:
]

{ #category : #views }
GtLACPSession >> gtUpdatesFor: aView [
	<gtView>
	<gtLlmView>
	^ aView list
		title: 'Updates';
		priority: 50;
		items: [ updates copy ];
		itemText: #kind;
		actionUpdateButtonTooltip: 'Refresh updates'
]

{ #category : #views }
GtLACPSession >> gtViewsInContext: aContext [
 | views |
 aContext objectRegistry: self objectStorage.
 views := (super gtViewsInContext: aContext),
  (self summarizerViewsFor: self gtInspectorTargetModels inContext: aContext).
 GtPhlowUtility sortByPriority: views.
 ^ views
]

{ #category : #views }
GtLACPSession >> gtWorkGraphFor: aView [
	<gtView>
	<gtLlmView>
	^ aView explicit
		title: 'Work graph';
		priority: 5;
		stencil: [ self asWorkGraph asElement ];
		actionUpdateButtonTooltip: 'Refresh agent work graph'
]

{ #category : #accessing }
GtLACPSession >> header [
	^ self conversationTitle
]

{ #category : #initialization }
GtLACPSession >> initialize [
	super initialize.
	self state: GtLACPSessionNewState new.
	turns := OrderedCollection new.
	updates := OrderedCollection new.
	modes := Dictionary new.
	configOptions := #().
	promptText := ''.
	lastChange := GtLACPClock now
]

{ #category : #accessing }
GtLACPSession >> interSessionMessages [
 ^ interSessionMessages ifNil: [ interSessionMessages := OrderedCollection new ]
]

{ #category : #updating }
GtLACPSession >> invalidateSubagentLiveState [
	parentSubagent ifNotNil: [ :aSubagent | aSubagent invalidateLiveState ].
	self state: GtLACPSessionObservingState new.
	self currentTurn ifNotNil: [ :aTurn | aTurn observe ].
	self childSessions do: #invalidateSubagentLiveState
]

{ #category : #commands }
GtLACPSession >> invokeCommand: aCommand arguments: arguments [
	(self availableCommands identityIncludes: aCommand)
		ifFalse: [ self error: 'The command is no longer available in this session' ].
	^ self prompt: (aCommand promptWith: arguments)
]

{ #category : #commands }
GtLACPSession >> invokeCommandNamed: aName arguments: arguments [
	^ self invokeCommand: (self commandNamed: aName) arguments: arguments
]

{ #category : #testing }
GtLACPSession >> isClosed [
	^ self state isClosed
]

{ #category : #testing }
GtLACPSession >> isDisconnected [
	^ self state isDisconnected
]

{ #category : #testing }
GtLACPSession >> isFailed [
	^ self state isFailed
]

{ #category : #testing }
GtLACPSession >> isLoading [
	^ self state isLoading
]

{ #category : #testing }
GtLACPSession >> isNew [
	^ self state isNew
]

{ #category : #testing }
GtLACPSession >> isObserving [
	^ self state isObserving
]

{ #category : #testing }
GtLACPSession >> isPrompting [
	^ self state isPrompting
]

{ #category : #testing }
GtLACPSession >> isReady [
	^ self state isReady
]

{ #category : #testing }
GtLACPSession >> isReopening [
	^ self state isReopening
]

{ #category : #testing }
GtLACPSession >> isReplaying [
	^ self rootSession state isLoading
]

{ #category : #testing }
GtLACPSession >> isStarting [
	^ self state isStarting
]

{ #category : #testing }
GtLACPSession >> isSubagent [
 ^ parentSubagent notNil
]

{ #category : #testing }
GtLACPSession >> isUnknown [
	^ self state isUnknown
]

{ #category : #testing }
GtLACPSession >> isWaitingForBackgroundWork [
	^ self state isWaitingForBackgroundWork
]

{ #category : #accessing }
GtLACPSession >> lastChange [
	| dates |
	lastChange ifNotNil: [ ^ lastChange ].
	dates := {updates
				ifEmpty: [ nil ]
				ifNotEmpty: [ :someUpdates | someUpdates last timestamp ].
			self currentTurn
				ifNotNil: [ :aTurn | aTurn finishedAt ifNil: [ aTurn startedAt ] ]}
			, (self childSessions collect: #lastChange).
	^ (dates reject: #isNil) ifEmpty: [ nil ] ifNotEmpty: #max
]

{ #category : #accessing }
GtLACPSession >> latestContextUsageUpdate [
	"The latest valid usage report, including reports between turns; invalid reports are ignored. Only the updates added since the last call are looked at. updates may also be changed from outside: appending, shortening and replacing the collection are followed, because when the update looked at last is no longer where it was, all are looked at again. An update added while I look is looked at next time."

	| size count |
	updates ifNil: [ ^ nil ].
	size := updates size.
	count := contextUsageScannedCount ifNil: [ 0 ].
	(count > 0
		and: [ count > size or: [ (updates at: count) ~~ lastScannedUpdate ] ])
		ifTrue: [ count := 0 ].
	count = 0 ifTrue: [ latestContextUsage := nil ].
	count + 1
		to: size
		do: [ :index | 
			| update |
			update := updates at: index.
			update isValidContextUsage ifTrue: [ latestContextUsage := update ] ].
	contextUsageScannedCount := size.
	lastScannedUpdate := size = 0 ifTrue: [ nil ] ifFalse: [ updates at: size ].
	^ latestContextUsage
]

{ #category : #lifecycle }
GtLACPSession >> load: anId [
	self requireRootSession.
	^ self state load: anId
]

{ #category : #accessing }
GtLACPSession >> mcpToolMessages [
 ^ self mcpToolMessagesFor: self allToolCalls
]

{ #category : #accessing }
GtLACPSession >> mcpToolMessagesFor: toolCalls [
	^ self isSubagent
		ifTrue: [ parentSubagent parentSession mcpToolMessagesFor: toolCalls ]
		ifFalse: [ self mcpToolMessagesFor: toolCalls in: self class mcpServer ]
]

{ #category : #summaries }
GtLACPSession >> mcpToolMessagesFor: toolCalls in: aServer [
 | messages seen |
 messages := GtLMessagesGroup new.
 seen := IdentitySet new.
 toolCalls do: [ :call |
  (call mcpToolMessageIn: aServer) ifNotNil: [ :message |
   (seen includes: message) ifFalse: [
    seen add: message.
    messages add: message ] ] ].
 ^ messages
]

{ #category : #accessing }
GtLACPSession >> mcpToolMessagesIn: aServer [
 ^ self mcpToolMessagesFor: self allToolCalls in: aServer
]

{ #category : #accessing }
GtLACPSession >> modes [
 ^ modes
]

{ #category : #accessing }
GtLACPSession >> modes: anObject [
 modes := anObject
]

{ #category : #updating }
GtLACPSession >> newObservedTurn [
	| turn |
	turn := GtLACPPromptTurn new
			session: self;
			state: (self isReplaying
					ifTrue: [ GtLACPPromptTurnReplayedState new ]
					ifFalse: [ GtLACPPromptTurnObservedState new ]);
			yourself.
	self isSubagent
		ifTrue: [ turn parentTurn: parentSubagent parentSession currentTurn ].
	turns add: turn.
	turn parentTurn
		ifNotNil: [ :parent | parent session announceMessageChanged: parent assistantMessage ].
	^ turn
]

{ #category : #accessing }
GtLACPSession >> note [
	"What the user should know of how I was opened, or nil: a stored Codex session whose adapter cannot resume was loaded by a replay instead (GtLStoredSession>>#noteOfLoadWithoutResume)."

	^ note
]

{ #category : #accessing }
GtLACPSession >> note: aStringOrNil [
	note := aStringOrNil
]

{ #category : #accessing }
GtLACPSession >> objectStorage [
	^ self isSubagent
		ifTrue: [ parentSubagent parentSession objectStorage ]
		ifFalse: [ self class mcpServer ifNotNil: [ :aServer | aServer objectStorage ] ]
]

{ #category : #accessing }
GtLACPSession >> parentSubagent [
 ^ parentSubagent
]

{ #category : #accessing }
GtLACPSession >> parentSubagent: anAssociation [
 parentSubagent := anAssociation
]

{ #category : #accessing }
GtLACPSession >> pendingInteractions [
	^ self currentTurn
		ifNil: [ #() ]
		ifNotNil: [ :aTurn | aTurn pendingInteractions ]
]

{ #category : #'private - lifecycle' }
GtLACPSession >> performClose [
	self closeLocally.
	connection sessions isEmpty ifTrue: [ connection stop ]
]

{ #category : #'private - lifecycle' }
GtLACPSession >> performCreate [
	| result |
	[ self state: GtLACPSessionStartingState new.
	[ result := connection
			request: 'session/new'
			parameters: self creationParameters.
	remoteSessionId := result at: 'sessionId'.
	connection registerSession: self.
	self updateSettingsFrom: result.
	self state operationSucceeded ]
		on: Error
		do: [ :ex | 
			self state operationFailed.
			ex pass ] ] ensure: [ self announceChanged ]
]

{ #category : #private }
GtLACPSession >> performLoad: anId [
	| params result |
	[ connection capabilities supportsLoad
		ifFalse: [ self error: 'Agent does not support loading sessions' ].
	params := self creationParameters
			at: 'sessionId' put: anId;
			yourself.
	self state: GtLACPSessionLoadingState new.
	self childSessions do: #invalidateSubagentLiveState.
	remoteSessionId := anId.
	connection registerSession: self.
	[ result := connection request: 'session/load' parameters: params.
	self updateSettingsFrom: result.
	self state operationSucceeded ]
		on: Error
		do: [ :ex | 
			self state operationFailed.
			ex pass ] ]
		ensure: [ self updateConversationSummarizers.
			self announceChanged ]
]

{ #category : #'private - prompting' }
GtLACPSession >> performPromptContent: blocks [
	| turn rpc |
	[ blocks
		do: [ :each | 
			(connection capabilities supportsPromptType: each type)
				ifFalse: [ GtLACPUnsupportedPromptContent
						signal: 'Agent does not support this content type' ] ].
	turn := GtLACPPromptTurn new
			session: self;
			yourself.
	turn addMessageWithRole: #user content: blocks.
	turns add: turn.
	self state: GtLACPSessionPromptingState new.
	rpc := connection
			newRequest: 'session/prompt'
			parameters: {'sessionId' -> remoteSessionId.
					'prompt' -> (blocks collect: #asDictionary) asArray} asDictionary.
	turn request: rpc.
	rpc
		onSuccess: [ :result | self promptSucceeded: result turn: turn ];
		onFailure: [ :reason | self promptFailed: reason turn: turn ].
	connection sendRequest: rpc.
	^ turn ]
		ensure: [ self
				announceMessageChanged: (turn ifNotNil: [ :aTurn | aTurn assistantMessage ]).
			self announceConversationTreeChanged ]
]

{ #category : #private }
GtLACPSession >> performReopen [
	"Reconnect the same conversation without replaying or replacing its history."

	| parameters result |
	(client isNil or: [ connection isNil or: [ remoteSessionId isEmptyOrNil ] ])
		ifTrue: [ self error: 'Reopening requires an existing client, connection and session ID' ].
	directory isDirectory ifFalse: [ self error: 'Session directory must exist' ].
	(connection isStopped or: [ connection isReady ])
		ifFalse: [ self error: 'The session connection must be stopped or ready' ].
	self state: GtLACPSessionReopeningState new.
	[ [ connection isStopped
		ifTrue: [ client restartConnection: connection in: directory ].
	connection capabilities supportsResume
		ifFalse: [ self error: 'Agent does not support resuming sessions without replay' ].
	parameters := self creationParameters
			at: 'sessionId' put: remoteSessionId;
			yourself.
	self registerSessionTreeForResume.
	result := connection request: 'session/resume' parameters: parameters.
	self updateSettingsFrom: result.
	self state operationSucceeded ]
		on: Error
		do: [ :error | 
			self close.
			error pass ] ]
		ensure: [ self announceChanged.
			self announceConversationTreeChanged ].
	^ self
]

{ #category : #views }
GtLACPSession >> phlowContext [
 ^ GtPhlowContext new objectRegistry: self objectStorage; yourself
]

{ #category : #accessing }
GtLACPSession >> presentationState [
	| pending |
	pending := self pendingInteractions.
	^ pending
		ifEmpty: [ self state ]
		ifNotEmpty: [ GtLACPSessionInputNeededState new
				lifecycleState: self state pendingInteractions: pending;
				yourself ]
]

{ #category : #printing }
GtLACPSession >> printOn: aStream [
	aStream
		nextPutAll: 'ACP session - ';
		nextPutAll: self state asString;
		nextPutAll: ' - ';
		nextPutAll: turns size asString;
		nextPutAll: ' turns'.

	directory
		ifNotNil: [ aStream
				nextPutAll: ' - ';
				nextPutAll: directory fullName ]
]

{ #category : #prompting }
GtLACPSession >> prompt: aString [
 ^ self promptContent: { GtLACPContentBlock text: aString }
]

{ #category : #lifecycle }
GtLACPSession >> promptContent: blocks [
	self requireRootSession.
	^ self state promptContent: blocks
]

{ #category : #'private - prompting' }
GtLACPSession >> promptFailed: aReason turn: aTurn [
	self state promptFailed: aReason turn: aTurn.
	self updateToolSummarizers.
	self announceMessageChanged: aTurn assistantMessage.
	self announceConversationTreeChanged
]

{ #category : #'private - prompting' }
GtLACPSession >> promptSucceeded: result turn: aTurn [
	self state promptSucceeded: result turn: aTurn.
	self updateToolSummarizers.
	self announceMessageChanged: aTurn assistantMessage.
	self announceConversationTreeChanged
]

{ #category : #updating }
GtLACPSession >> receiveClaudeSDKMessage: aDictionary [
	| turn |
	self isSubagent ifTrue: [ ^ self ].
	(self isPrompting or: [ self isWaitingForBackgroundWork ]) ifFalse: [ ^ self ].
	turn := self currentTurn.
	(turn isNil or: [ turn isActive not ]) ifTrue: [ ^ self ].
	turn claudeBackgroundWork receiveSDKMessage: aDictionary.
	self state backgroundWorkChanged
]

{ #category : #private }
GtLACPSession >> receiveElicitation: params requestId: anId [
	| turn elicitation toolId |
	[ turn := self currentTurn.
	(self isSubagent and: [ self isReplaying not ])
		ifTrue: [ (turn isNil or: [ turn isActive not and: [ turn isObserved not ] ])
				ifTrue: [ turn := self newObservedTurn ].
			turn start.
			self state: GtLACPSessionPromptingState new ].
	(turn isNil or: [ turn isActive not ])
		ifTrue: [ ^ connection replyTo: anId result: {'action' -> 'cancel'} asDictionary ].
	(turn elicitationRequests anySatisfy: [ :each | each requestId = anId ])
		ifTrue: [ ^ self ].
	elicitation := GtLACPElicitationRequest new
			session: self;
			turn: turn;
			requestId: anId;
			data: params;
			yourself.
	elicitation isSupported
		ifFalse: [ ^ connection
				replyErrorTo: anId
				code: -32602
				message: 'Unsupported elicitation form' ].
	toolId := params at: 'toolCallId' ifAbsent: [ nil ].
	toolId
		ifNotNil: [ elicitation
				toolCall: (turn toolCalls
						detect: [ :call | call id = toolId ]
						ifNone: [ turn
								updateToolCall: {'toolCallId' -> toolId.
										'title' -> 'User question'.
										'status' -> 'pending'} asDictionary ]) ].
	elicitation toolCall
		ifNotNil: [ :call | call elicitationRequests add: elicitation ].
	turn elicitationRequests add: elicitation ] ensure: [ self announceChanged ]
]

{ #category : #updating }
GtLACPSession >> receiveInterSessionMessage: aDictionary [
	| message turn |
	message := self interSessionMessages
			detect: [ :each | each messageId = (aDictionary at: 'messageId') ]
			ifNone: [ nil ].
	message
		ifNil: [ turn := self currentTurn.
			(turn isNil
				or: [ self isReplaying
						ifTrue: [ turn isReplayed not ]
						ifFalse: [ turn isActive not and: [ turn activity notEmpty ] ] ])
				ifTrue: [ turn := self newObservedTurn ].
			message := GtLACPInterSessionMessage new
					session: self;
					turn: turn;
					messageId: (aDictionary at: 'messageId');
					yourself.
			self interSessionMessages add: message.
			turn messages add: message ].
	message updateFrom: aDictionary.
	message isOutgoing
		ifTrue: [ (message turn activity includes: message)
				ifFalse: [ message turn activity add: message ] ]
		ifFalse: [ message turn activity remove: message ifAbsent: [  ] ].
	self
		announceMessageChanged: (message isOutgoing
				ifTrue: [ message turn assistantMessage ]
				ifFalse: [ message ]).
	^ message
]

{ #category : #updating }
GtLACPSession >> receiveLegacySubagentUpdate: anUpdate [
 | normalized snapshot status |
 normalized := anUpdate copy.
 normalized at: 'sessionId' put: (anUpdate at: 'subagentSessionId').
 normalized at: 'sessionUpdate' put: 'subagent_update'.
 (anUpdate includesKey: 'name') ifTrue: [ normalized at: 'title' put: (anUpdate at: 'name') ].
 (anUpdate includesKey: 'task') ifTrue: [ normalized at: 'description' put: (anUpdate at: 'task') ].
 (anUpdate at: 'state' ifAbsent: [ nil ]) ifNotNil: [ :value |
  value isString ifTrue: [
   status := value.
   snapshot := { 'state' -> ((#('running' 'requires_action' 'unknown') includes: status)
    ifTrue: [ status ] ifFalse: [ status = 'disconnected' ifTrue: [ 'unknown' ] ifFalse: [ 'idle' ] ]) } asDictionary.
   (#('completed' 'failed' 'cancelled') includes: status) ifTrue: [
    snapshot at: 'stopReason' put: ({ 'completed' -> 'end_turn'. 'failed' -> 'error'. 'cancelled' -> 'cancelled' } asDictionary at: status) ].
   normalized at: 'state' put: snapshot ] ].
 ^ self receiveSubagentUpdate: normalized
]

{ #category : #protocol }
GtLACPSession >> receivePermission: params requestId: anId [
	| turn permission call |
	[ turn := self currentTurn.
	(self isSubagent and: [ self isReplaying not ])
		ifTrue: [ (turn isNil or: [ turn isActive not and: [ turn isObserved not ] ])
				ifTrue: [ turn := self newObservedTurn ].
			turn start.
			self state: GtLACPSessionPromptingState new ].
	(turn isNil or: [ turn isActive not ])
		ifTrue: [ ^ connection
				replyTo: anId
				result: {'outcome' -> {'outcome' -> 'cancelled'} asDictionary} asDictionary ].
	(turn permissionRequests anySatisfy: [ :each | each requestId = anId ])
		ifTrue: [ ^ self ].
	call := turn updateToolCall: (params at: 'toolCall').
	permission := GtLACPPermissionRequest new
			connection: connection;
			session: self;
			requestId: anId;
			toolCall: call;
			yourself.
	permission
		options: ((params at: 'options')
				collect: [ :each | 
					GtLACPPermissionOption new
						request: permission;
						data: each;
						yourself ]).
	call permissionRequests add: permission.
	turn permissionRequests add: permission ] ensure: [ self announceChanged ]
]

{ #category : #lifecycle }
GtLACPSession >> receiveSubagentUpdate: aDictionary [
	| childId child association owner |
	childId := aDictionary at: 'sessionId'.
	(childId isString and: [ childId notEmpty ])
		ifFalse: [ self error: 'Invalid child session ID' ].
	childId = remoteSessionId ifTrue: [ self error: 'A session cannot own itself' ].
	child := connection sessions at: childId ifAbsent: [ nil ].
	child
		ifNotNil: [ (child isSubagent and: [ child parentSubagent parentSession == self ])
				ifFalse: [ self error: 'A child session cannot change parent or form a cycle' ].
			association := child parentSubagent ]
		ifNil: [ child := client newSessionIn: self directory connection: connection.
			association := GtLACPSubagent new
					parentSession: self;
					session: child;
					yourself.
			child
				parentSubagent: association;
				remoteSessionId: childId;
				summarizersRegistry: self summarizersRegistry copy;
				state: GtLACPSessionObservingState new.
			self subagents add: association.
			connection registerSession: child ].
	association updateFrom: aDictionary.
	owner := child currentTurn
			ifNil: [ self currentTurn ]
			ifNotNil: [ :turn | turn parentTurn ].
	owner
		ifNotNil: [ owner registerDelegatedSession: child.
			((aDictionary includesKey: 'state') and: [ child isReplaying not ])
				ifTrue: [ owner delegatedWorkChanged ] ].
	child announceChanged.
	self announceConversationTreeChanged.
	^ association
]

{ #category : #receiving }
GtLACPSession >> receiveUpdate: aDictionary [
	"Keep the update with its time, GtLACPClock now: when it arrived, or, while a stored session is built from its entries, its record's time (GtLACPRecordedTime); and with the latest context usage before it. Then apply it to my state or to the turn it belongs to."

	| kind turn changedMessage receivedUpdate |
	[ receivedUpdate := GtLACPSessionUpdate new
			data: aDictionary deepCopy;
			contextUsageUpdate: self latestContextUsageUpdate;
			timestamp: GtLACPClock now;
			yourself.
	updates add: receivedUpdate.
	kind := aDictionary at: 'sessionUpdate'.
	kind = 'usage_update' ifTrue: [ ^ self ].
	kind = 'available_commands_update'
		ifTrue: [ ^ self updateAvailableCommands: (aDictionary at: 'availableCommands') ].
	kind = 'subagent_update'
		ifTrue: [ ^ (aDictionary includesKey: 'sessionId')
				ifTrue: [ self receiveSubagentUpdate: aDictionary ]
				ifFalse: [ self receiveLegacySubagentUpdate: aDictionary ] ].
	(#('subagent_spawned' 'subagent_state_update') includes: kind)
		ifTrue: [ ^ self receiveLegacySubagentUpdate: aDictionary ].
	(#('session_message' 'session_message_chunk') includes: kind)
		ifTrue: [ ^ self receiveInterSessionMessage: aDictionary ].
	kind = 'session_info_update'
		ifTrue: [ (aDictionary includesKey: 'title')
				ifTrue: [ conversationTitle := aDictionary at: 'title'.
					self announceConversationTreeChanged ] ].
	kind = 'config_option_update'
		ifTrue: [ configOptions := aDictionary at: 'configOptions' ].
	kind = 'current_mode_update'
		ifTrue: [ modes at: 'currentModeId' put: (aDictionary at: 'currentModeId') ].
	(#('agent_message_chunk' 'agent_thought_chunk' 'user_message_chunk' 'tool_call' 'tool_call_update')
		includes: kind) ifFalse: [ ^ self ].
	turn := self currentTurn.
	(turn isNil
		or: [ (self isReplaying
				and: [ turn isReplayed not
						or: [ kind = 'user_message_chunk' and: [ turn activity notEmpty ] ] ])
				or: [ self isSubagent
						and: [ self isReplaying not and: [ turn isActive not and: [ turn isObserved not ] ] ] ] ])
		ifTrue: [ turn := self newObservedTurn.
			self isSubagent ifFalse: [ turn state: GtLACPPromptTurnReplayedState new ] ].
	(self isSubagent and: [ self isReplaying not ])
		ifTrue: [ turn start.
			self state: GtLACPSessionPromptingState new ].
	turn receiveSessionUpdate: receivedUpdate.
	changedMessage := kind = 'user_message_chunk'
			ifTrue: [ turn userMessages ifEmpty: [ nil ] ifNotEmpty: #last ]
			ifFalse: [ turn assistantMessage ] ]
		ensure: [ self announceMessageChanged: changedMessage ]
]

{ #category : #private }
GtLACPSession >> recordChangeAt: aDateAndTime [
	lastChange := aDateAndTime.
	self isSubagent
		ifTrue: [ parentSubagent parentSession recordChangeAt: aDateAndTime ]
]

{ #category : #'private - lifecycle' }
GtLACPSession >> registerSessionTreeForResume [
	connection registerSession: self.
	self childSessions
		do: [ :child | 
			child invalidateSubagentLiveState.
			child registerSessionTreeForResume ]
]

{ #category : #accessing }
GtLACPSession >> remoteSessionId [
 ^ remoteSessionId
]

{ #category : #accessing }
GtLACPSession >> remoteSessionId: anObject [
 remoteSessionId := anObject
]

{ #category : #lifecycle }
GtLACPSession >> reopen [
	self requireRootSession.
	^ self state reopen
]

{ #category : #private }
GtLACPSession >> requireRootSession [
	self isSubagent
		ifTrue: [ self error: 'This conversation is owned by its parent agent' ]
]

{ #category : #accessing }
GtLACPSession >> rootSession [
 ^ self isSubagent ifTrue: [ parentSubagent parentSession rootSession ] ifFalse: [ self ]
]

{ #category : #configuration }
GtLACPSession >> setConfigOption: anId value: aValue [
	| option parameters |
	self requireRootSession.
	option := configOptions
			detect: [ :each | (each at: 'id') = anId ]
			ifNone: [ self error: 'Unknown session configuration option' ].
	parameters := {'sessionId' -> remoteSessionId.
			'configId' -> (option at: 'id').
			'value' -> aValue} asDictionary.
	(option at: 'type' ifAbsent: [ 'select' ]) = 'boolean'
		ifTrue: [ parameters at: 'type' put: 'boolean' ].
	self
		updateSettingsFrom: (connection request: 'session/set_config_option' parameters: parameters).
	self announceChanged
]

{ #category : #updating }
GtLACPSession >> setMode: anId [
 | available |
 self requireRootSession.
 available := modes at: 'availableModes' ifAbsent: [ #() ].
 (available anySatisfy: [ :each | (each at: 'id') = anId ]) ifFalse: [ self error: 'Mode is not advertised by the agent' ].
 connection request: 'session/set_mode' parameters: { 'sessionId' -> remoteSessionId. 'modeId' -> anId } asDictionary.
 modes at: 'currentModeId' put: anId
]

{ #category : #updating }
GtLACPSession >> setModel: anId [
 | option |
 self requireRootSession.
 option := configOptions detect: [ :each | (each at: 'category' ifAbsent: [ '' ]) = 'model' ]
  ifNone: [ self error: 'Agent does not advertise a model configuration option' ].
 self setConfigOption: (option at: 'id') value: anId
]

{ #category : #accessing }
GtLACPSession >> skills [
	^ self availableCommands skills
]

{ #category : #accessing }
GtLACPSession >> state [
	^ state
]

{ #category : #accessing }
GtLACPSession >> state: aState [
	state := aState.
	state session: self
]

{ #category : #accessing }
GtLACPSession >> stateName [
	^ self state name
]

{ #category : #accessing }
GtLACPSession >> subagents [
 ^ subagents ifNil: [ subagents := OrderedCollection new ]
]

{ #category : #summaries }
GtLACPSession >> summarizedConversation [
	| messages |
	messages := self mcpToolMessages.
	^ self
		summarizedConversationOf: messages
		turns: (self summarizedPromptTurns collect: [ :each | each asSummarizedTurn ])
]

{ #category : #summaries }
GtLACPSession >> summarizedConversationFromTurn: aTurn item: anItem [
	| messages fromTurns |
	messages := self
			mcpToolMessagesFor: (self toolCallsFromTurn: aTurn item: anItem).
	fromTurns := self turnsFrom: aTurn.
	^ self
		summarizedConversationOf: messages
		turns: (fromTurns
				ifEmpty: [ #() ]
				ifNotEmpty: [ {aTurn summarizedTurnFrom: anItem}
						, (fromTurns allButFirst collect: [ :each | each asSummarizedTurn ]) ])
]

{ #category : #summaries }
GtLACPSession >> summarizedConversationOf: aMessagesGroup turns: aCollectionOfSummarizedTurns [
	"The turns are built after aMessagesGroup. A running session can get new tool calls in between; the turns leave them out, so that they hold the messages the other summarizers get, until the next refresh"

	| messages |
	messages := aMessagesGroup items asIdentitySet.
	^ GtLSummarizedConversation
		messages: aMessagesGroup
		turns: (aCollectionOfSummarizedTurns
				collect: [ :each | each withOnlyMessagesIn: messages ])
		objectStorage: self objectStorage
]

{ #category : #summaries }
GtLACPSession >> summarizedPromptTurns [
	"My turns hold the work of their delegated turns. The turns of subagents that started outside any turn hold their own work; they come in the order the turns started"

	^ turns copy
		, (self descendantSessions
				flatCollect: [ :each | each turns copy select: [ :aTurn | aTurn parentTurn isNil ] ])
		sorted: [ :a :b | a startedAt <= b startedAt ]
]

{ #category : #private }
GtLACPSession >> summarizerViewsFor: summarizers inContext: aContext [
	| views |
	views := summarizers
			flatCollect: [ :model | 
				GtPhlowViewsCollector new
					fromObject: model;
					pragmaNames: GtLSettings messageViewPragmaNames;
					context: aContext;
					collect ].
	GtPhlowUtility sortByPriority: views.
	^ views
]

{ #category : #summaries }
GtLACPSession >> summarizersRegistry [
 ^ summarizersRegistry ifNil: [
  summarizersRegistry := GtLToolCallSummarizersRegistry new
   addDefaultSpecifications;
   yourself ]
]

{ #category : #summaries }
GtLACPSession >> summarizersRegistry: aRegistry [
 summarizersRegistry := aRegistry
]

{ #category : #summaries }
GtLACPSession >> summaryFromTurn: aTurn item: anItem [
	^ self
		summaryOf: (self summarizedConversationFromTurn: aTurn item: anItem)
		startingAt: (anItem ifNil: [ aTurn ])
]

{ #category : #summaries }
GtLACPSession >> summaryOf: aSummarizedConversation startingAt: aStartItem [
	^ GtLMessagesSummary new
		startItem: aStartItem;
		messages: aSummarizedConversation messages;
		summarizers: (self summarizersRegistry copy
				summarizersForConversation: aSummarizedConversation);
		objectStorage: aSummarizedConversation objectStorage;
		yourself
]

{ #category : #summaries }
GtLACPSession >> summaryOfSession [
	"All my work, also the one of subagents that worked outside my turns"

	^ self summaryOf: self summarizedConversation startingAt: self
]

{ #category : #accessing }
GtLACPSession >> systemPrompt [
	^ systemPrompt ifNil: [ systemPrompt := GtLACPSystemPrompt new ]
]

{ #category : #accessing }
GtLACPSession >> systemPrompt: aSystemPrompt [
	systemPrompt := aSystemPrompt
			ifNil: [ GtLACPSystemPrompt new ]
			ifNotNil: [ aSystemPrompt copy ]
]

{ #category : #summaries }
GtLACPSession >> toolCallsFromTurn: aTurn item: anItem [
	| fromTurns |
	fromTurns := self turnsFrom: aTurn.
	fromTurns ifEmpty: [ ^ #() ].
	^ (aTurn toolCallsFrom: anItem)
		, (fromTurns allButFirst flatCollect: [ :each | each allToolCalls copy ])
]

{ #category : #accessing }
GtLACPSession >> turns [
 ^ turns
]

{ #category : #accessing }
GtLACPSession >> turns: anObject [
 turns := anObject
]

{ #category : #summaries }
GtLACPSession >> turnsFrom: aTurn [
	"aTurn and my turns after it, or none when aTurn is not one of my turns"

	| allTurns turnIndex |
	allTurns := turns copy.
	turnIndex := allTurns identityIndexOf: aTurn.
	turnIndex = 0 ifTrue: [ ^ #() ].
	^ allTurns allButFirst: turnIndex - 1
]

{ #category : #commands }
GtLACPSession >> updateAvailableCommands: aCollection [
	| previous |
	availableCommands
		ifNil: [ availableCommands := GtLACPCommandGroup new
					session: self;
					yourself ].
	previous := Dictionary new.
	availableCommands
		do: [ :command | 
			previous
				at: {command name.
						command class}
				put: command ].
	availableCommands
		items: (aCollection
				collect: [ :data | 
					previous
						at: {data at: 'name'.
								client commandClassFor: data}
						ifPresent: [ :command | 
							command
								data: data;
								yourself ]
						ifAbsent: [ client commandFrom: data for: self ] ]
				as: Array).
	self announcer
		announce: (GtLACPCommandsChanged new
				session: self;
				yourself)
]

{ #category : #updating }
GtLACPSession >> updateConversationSummarizers [
 self updateToolSummarizers.
 self childSessions do: #updateConversationSummarizers
]

{ #category : #updating }
GtLACPSession >> updateSettingsFrom: aDictionary [
	modes := aDictionary at: 'modes' ifAbsent: [ modes ].
	configOptions := aDictionary at: 'configOptions' ifAbsent: [ configOptions ].
	(aDictionary includesKey: 'availableCommands')
		ifTrue: [ self updateAvailableCommands: (aDictionary at: 'availableCommands') ]
]

{ #category : #summarizers }
GtLACPSession >> updateToolSummarizers [
	self summarizersRegistry
		updateSummarizersForConversation: self summarizedConversation.
	parentSubagent ifNotNil: [ parentSubagent parentSession updateToolSummarizers ]
]

{ #category : #accessing }
GtLACPSession >> updates [
 ^ updates
]

{ #category : #accessing }
GtLACPSession >> updates: anObject [
	updates := anObject.
	contextUsageScannedCount := nil
]

{ #category : #actions }
GtLACPSession >> waitForBackgroundWorkFor: aTurn stopReason: aString [
	aTurn waitForBackgroundWork.
	self
		state: (GtLACPSessionWaitingForBackgroundWorkState new
				turn: aTurn stopReason: aString;
				yourself).
	self state backgroundWorkChanged
]

{ #category : #accessing }
GtLACPSession >> workSummaryText [
 ^ self conversationTitle
]
