"
I exercise negotiated subagent sessions, nested conversation trees, directed messages, restricted controls and replay using only in-image ACP fixtures.
"
Class {
	#name : #GtLACPSubagentExamples,
	#superclass : #Object,
	#category : #'Gt4Llm-ACP-Examples'
}

{ #category : #examples }
GtLACPSubagentExamples >> agentHeaderOpensSessionOnRight [
	<gtExample>
	| root child chat hash scripter |
	root := self conversationTreeWithMessagesAndTools.
	child := root childSessions first.
	chat := root asElement.
	hash := child currentTurn identityHash asString.
	scripter := BlScripter new
			extent: 1600 @ 1000;
			model: root;
			element: (GtPagerSettings usedPager createWrappedOn: (GtInspector forObject: chat));
			yourself.
	scripter click
		id: #'acp-work-toggle';
		play.
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-section-' , hash) asSymbol;
				satisfies: #isCollapsed ].
	scripter click
		id: ('acp-agent-header-' , hash) asSymbol;
		play.
	scripter
		assertStep: [ :step | 
			step
				onPagerPaneWithIndex: 2;
				// GtLACPChatElement;
				satisfies: [ :element | element viewModel session == child ] ].
	scripter
		assertStep: [ :step | 
			step
				onPagerPaneWithIndex: 1;
				id: ('acp-agent-section-' , hash) asSymbol;
				satisfies: #isCollapsed ].
	scripter
		clickStep: [ :step | 
			step
				onPagerPaneWithIndex: 1;
				id: ('acp-agent-toggle-' , hash) asSymbol ].
	scripter
		assertStep: [ :step | 
			step
				onPagerPaneWithIndex: 1;
				id: ('acp-agent-section-' , hash) asSymbol;
				satisfies: #isExpanded ].
	scripter
		assertStep: [ :step | 
			step
				onPagerPaneWithIndex: 1;
				id: ('acp-agent-header-' , hash) asSymbol;
				notExists ].
	scripter
		clickStep: [ :step | 
			step
				onPagerPaneWithIndex: 1;
				id: ('acp-agent-toggle-' , hash) asSymbol ].
	scripter
		assertStep: [ :step | 
			step
				onPagerPaneWithIndex: 1;
				id: ('acp-agent-header-' , hash) asSymbol;
				exists ].
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLACPSubagentExamples >> agentReplyTabSurvivesRefresh [
	<gtExample>
	| scripter root child grandchild childTabs nestedTabs |
	scripter := self delegatedToolCallsInMainChat.
	root := scripter model.
	child := root childSessions first.
	grandchild := child childSessions first.
	childTabs := ('acp-agent-final-tabs-' , child currentTurn identityHash asString)
			asSymbol.
	nestedTabs := ('acp-agent-final-tabs-'
			, grandchild currentTurn identityHash asString) asSymbol.
	scripter
		clickStep: [ :step | 
			step
				id: childTabs;
				// #tabbar;
				onChildFromBlock: [ :bar | bar children detect: [ :tab | tab label asString = 'Grouped tools' ] ] ].
	scripter
		doStep: [ :step | 
			step
				label: 'Refresh the parent while a worker summary is selected';
				block: [ self
						update: {'sessionUpdate' -> 'tool_call_update'.
								'toolCallId' -> 'main-call'.
								'status' -> 'completed'} asDictionary
						for: root ] ].
	scripter pulseUntilReady.
	scripter
		assertStep: [ :step | 
			step
				id: childTabs;
				satisfies: [ :tabs | tabs viewModel selectedTab tabLabel text asString = 'Grouped tools' ] ].
	{nestedTabs.
		#'acp-final-tabs'}
		do: [ :anId | 
			scripter
				assertStep: [ :step | 
					step
						id: anId;
						satisfies: [ :tabs | tabs viewModel selectedTab tabLabel text asString = 'Markdown' ] ] ].
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLACPSubagentExamples >> agentReplyWithoutTools [
	<gtExample>
	| root child hash scripter |
	root := GtLACPExamples new session.
	root prompt: 'Ask a worker for a greeting'.
	child := self
			announce: 'greeting-worker'
			title: 'Greeting worker'
			in: root.
	self reply: 'Hello from the worker.' in: child.
	self idle: child.
	hash := child currentTurn identityHash asString.
	self assert: child currentTurn toolCalls isEmpty.
	self assert: child currentTurn assistantMessage activityItems isEmpty.
	scripter := BlScripter new
			extent: 1100 @ 800;
			model: root;
			element: root asElement;
			yourself.
	scripter click
		id: #'acp-work-toggle';
		play.
	scripter click
		id: ('acp-agent-toggle-' , hash) asSymbol;
		play.
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-header-' , hash) asSymbol;
				notExists ].
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-final-content-' , hash) asSymbol;
				satisfies: [ :pane | 
					(GtLACPSessionExamples new editorsIn: pane)
						anySatisfy: [ :editor | editor text asString = 'Hello from the worker.' ] ] ].
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #fixtures }
GtLACPSubagentExamples >> announce: anId title: aTitle in: aParent [
 self update: { 'sessionUpdate' -> 'subagent_update'. 'sessionId' -> anId.
  'title' -> aTitle. 'description' -> ('Task for ', aTitle).
  'state' -> { 'state' -> 'running' } asDictionary } asDictionary for: aParent.
 ^ aParent connection sessions at: anId
]

{ #category : #asserting }
GtLACPSubagentExamples >> assertWaitingForOwnedWorkIn: aScripter [
	| root turn |
	root := aScripter model.
	turn := root currentTurn.
	aScripter pulseUntilReady.
	self assert: root isWaitingForBackgroundWork.
	self assert: root canPrompt not.
	self assert: turn isWaitingForBackgroundWork.
	self assert: turn finalMessage isNil.
	aScripter
		assertStep: [ :step | 
			step
				id: #'acp-final-section';
				notExists ]
]

{ #category : #examples }
GtLACPSubagentExamples >> cancelChild [
	<gtExample>
	| root child sibling request |
	root := GtLACPExamples new session.
	child := self
			announce: 'cancel-child'
			title: 'Worker'
			in: root.
	sibling := self
			announce: 'other-child'
			title: 'Other worker'
			in: root.
	self
		update: {'sessionUpdate' -> 'subagent_update'.
				'sessionId' -> child remoteSessionId.
				'capabilities' -> {'cancel' -> Dictionary new} asDictionary} asDictionary
		for: root.
	root connection transport
		receive: {'jsonrpc' -> '2.0'.
				'id' -> 'child-permission'.
				'method' -> 'session/request_permission'.
				'params'
					-> {'sessionId' -> child remoteSessionId.
							'toolCall'
								-> {'toolCallId' -> 'child-tool'.
										'title' -> 'Inspect'.
										'status' -> 'pending'} asDictionary.
							'options'
								-> {{'optionId' -> 'allow'.
											'name' -> 'Allow'.
											'kind' -> 'allow_once'} asDictionary}} asDictionary} asDictionary.
	request := child currentTurn permissionRequests first.
	self assert: request state equals: #pending.
	self assert: child canCancel.
	child cancelTurn.
	self assert: request state equals: #cancelled.
	self
		assert: ((root connection transport sentMessages last at: 'params') at: 'sessionId')
		equals: child remoteSessionId.
	self assert: sibling currentTurn isRunning.
	self
		update: {'sessionUpdate' -> 'subagent_update'.
				'sessionId' -> child remoteSessionId.
				'state'
					-> {'state' -> 'idle'.
							'stopReason' -> 'cancelled'} asDictionary} asDictionary
		for: root.
	self assert: child currentTurn isCancelled.
	self assert: child conversationState equals: #idle.
	^ root
]

{ #category : #examples }
GtLACPSubagentExamples >> childCancelControlDisplayed [
 <gtExample>
 | root child scripter |
 root := GtLACPExamples new session.
 child := self announce: 'controllable-child' title: 'Worker' in: root.
 self update: { 'sessionUpdate' -> 'subagent_update'. 'sessionId' -> child remoteSessionId.
  'capabilities' -> { 'cancel' -> Dictionary new } asDictionary } asDictionary for: root.
 scripter := BlScripter new extent: 1000 @ 700; model: child; element: child asElement; yourself.
 scripter assertStep: [ :step | step id: #'acp-composer'; satisfies: [ :pane | pane visibility = BlVisibility visible ] ].
 scripter assertStep: [ :step | step id: #'acp-input'; satisfies: [ :editor | editor visibility = BlVisibility gone ] ].
 scripter assertStep: [ :step | step id: #'acp-action'; satisfies: [ :button | button label asString = 'Stop' ] ].
 GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
 ^ scripter
]

{ #category : #examples }
GtLACPSubagentExamples >> childChatDisplayed [
 <gtExample>
 | root child scripter |
 root := self nestedConversations.
 child := root childSessions first.
 scripter := BlScripter new extent: 1000 @ 700; model: child; element: child asElement; yourself.
 scripter assertStep: [ :step | step id: #'acp-final-content';
  satisfies: [ :pane | (GtLACPSessionExamples new editorsIn: pane)
   anySatisfy: [ :editor | editor text asString = 'The changes look consistent.' ] ] ].
 self assert: child asChatViewModel messageViewModels first label equals: 'From Codex'.
 scripter assertStep: [ :step | step id: #'acp-action'; satisfies: [ :button | button visibility = BlVisibility gone ] ].
 GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
 ^ scripter
]

{ #category : #examples }
GtLACPSubagentExamples >> childToolCallsDisplayed [
	<gtExample>
	| root child turn scripter |
	root := GtLACPExamples new session.
	turn := root prompt: 'Delegate the lookup'.
	child := self
			announce: 'tool-worker'
			title: 'Lookup worker'
			in: root.
	self
		task: 'Find the class'
		from: root
		to: child
		id: 'lookup-task'.
	scripter := BlScripter new
			extent: 1000 @ 700;
			model: child;
			element: child asElement;
			yourself.
	self
		update: {'sessionUpdate' -> 'tool_call'.
				'toolCallId' -> 'parent-call'.
				'title' -> 'Parent lookup'.
				'status' -> 'completed'} asDictionary
		for: root.
	scripter
		doStep: [ :step | 
			step
				label: 'Receive a tool call addressed to the child session';
				block: [ self
						update: {'sessionUpdate' -> 'tool_call'.
								'toolCallId' -> 'child-call'.
								'title' -> 'Child lookup'.
								'status' -> 'in_progress'} asDictionary
						for: child ] ].
	scripter pulseUntilReady.
	scripter click
		id: #'acp-work-toggle';
		play.
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-tool-summary-child-call';
				satisfies: [ :label | label label asString includesSubstring: 'Child lookup' ] ].
	scripter
		doStep: [ :step | 
			step
				label: 'Finish the child tool call and reply';
				block: [ self
						update: {'sessionUpdate' -> 'tool_call_update'.
								'toolCallId' -> 'child-call'.
								'status' -> 'completed'} asDictionary
						for: child.
					self reply: 'The class was found.' in: child.
					self idle: child ] ].
	scripter pulseUntilReady.
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-tool-summary-child-call';
				satisfies: [ :label | label label asString includesSubstring: 'Child lookup' ] ].
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-final-text';
				value: [ :editor | editor text asString ]
					equals: [ 'The class was found.' ] ].
	self assert: child currentTurn toolCalls size equals: 1.
	self assert: turn toolCalls size equals: 1.
	self assert: turn toolCalls first id equals: 'parent-call'.
	self
		assert: (turn assistantMessage activityItems includes: turn toolCalls first).
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLACPSubagentExamples >> childUsesParentSummarizerSpecifications [
	"A subagent session summarizes with the specifications of its parent, also when the parent's registry is customized"

	<gtExample>
	| root registry child grandchild |
	root := GtLACPSummarizerExamples new session.
	registry := GtLToolCallSummarizersRegistry new
			addSpecification: GtLToolCallsByTypeSummarizer asSpecification;
			yourself.
	root summarizersRegistry: registry.
	child := self
			announce: 'customized-child'
			title: 'Worker'
			in: root.
	grandchild := self
			announce: 'customized-grandchild'
			title: 'Nested'
			in: child.
	{child.
		grandchild}
		do: [ :each | 
			self assert: each summarizersRegistry ~~ registry.
			self
				assert: each summarizersRegistry specifications asArray
				equals: registry specifications asArray ].
	^ child
]

{ #category : #examples }
GtLACPSubagentExamples >> childUsesScopedMcpSummaries [
 <gtExample>
 | examples root child message |
 examples := GtLACPSummarizerExamples new.
 root := examples session.
 child := self announce: 'summarized-child' title: 'Worker' in: root.
 message := examples messageWithId: 'child-mcp-call'.
 root mcpServer privateAddToolMessage: message.
 self update: { 'sessionUpdate' -> 'tool_call'. 'toolCallId' -> message toolCall id.
  'title' -> 'Lookup'. 'status' -> 'completed' } asDictionary for: child.
 self reply: 'The class was found.' in: child.
 self idle: child.
 self assert: child objectStorage == root mcpServer objectStorage.
 self assert: child mcpToolMessages first == message.
 self assert: child summarizersRegistry relevantCurrentSummarizers notEmpty.
 self assert: child currentTurn assistantMessage relevantToolCallsSummarizers first relevantToolCalls first == message toolCall.
 self assert: root mcpToolMessages first == message.
 self assert: root summarizersRegistry relevantCurrentSummarizers notEmpty.
 ^ child
]

{ #category : #examples }
GtLACPSubagentExamples >> clearingChildStateAndCapabilities [
 <gtExample>
 | root child |
 root := GtLACPExamples new session.
 child := self announce: 'cleared-child' title: 'Worker' in: root.
 self update: { 'sessionUpdate' -> 'subagent_update'. 'sessionId' -> child remoteSessionId.
  'capabilities' -> { 'cancel' -> Dictionary new } asDictionary } asDictionary for: root.
 self assert: child canCancel.
 self update: { 'sessionUpdate' -> 'subagent_update'. 'sessionId' -> child remoteSessionId.
  'state' -> nil. 'capabilities' -> nil } asDictionary for: root.
 self assert: child canCancel not.
 self assert: child conversationState equals: #unconfirmed.
 self assert: child currentTurn stopReason isNil.
 ^ child
]

{ #category : #examples }
GtLACPSubagentExamples >> closingRootDetachesChildren [
	<gtExample>
	| root child |
	root := self nestedConversations.
	child := root childSessions first.
	root close.
	self assert: root connection sessions isEmpty.
	self assert: root connection state equals: #stopped.
	{child.
		child childSessions first}
		do: [ :closedChild | 
			| workState |
			self assert: closedChild isClosed.
			workState := closedChild parentSubagent workState.
			self assert: workState class equals: GtLACPSubagentClosedWorkState.
			self assert: workState name equals: #closed.
			self assert: workState isActive not ].
	self assert: root childSessions size equals: 2.
	^ root
]

{ #category : #examples }
GtLACPSubagentExamples >> codexFinalReplyWaitsForOwnedNestedTools [
	<gtExample>
	| root turn reviewer researcher candidate scripter |
	root := GtLACPExamples new session.
	turn := root prompt: 'Review the project and summarize.'.
	reviewer := self
			announce: 'working-reviewer'
			title: 'Reviewer'
			in: root.
	researcher := self
			announce: 'working-researcher'
			title: 'Researcher'
			in: reviewer.
	self
		task: 'Inspect the project'
		from: root
		to: reviewer
		id: 'review-work'.
	self
		task: 'Check the public API'
		from: reviewer
		to: researcher
		id: 'research-work'.
	self
		update: {'sessionUpdate' -> 'tool_call'.
				'toolCallId' -> 'review-tool'.
				'title' -> 'Inspect the project'.
				'status' -> 'in_progress'} asDictionary
		for: reviewer.
	self
		update: {'sessionUpdate' -> 'tool_call'.
				'toolCallId' -> 'research-tool'.
				'title' -> 'Check the public API'.
				'status' -> 'in_progress'} asDictionary
		for: researcher.
	self reply: 'The project review is complete.' in: root.
	candidate := turn lastAgentMessage.
	self assert: reviewer currentTurn parentTurn == turn.
	self assert: researcher currentTurn parentTurn == reviewer currentTurn.
	scripter := BlScripter new
			model: root;
			element: root asElement;
			yourself.

	scripter
		doStep: [ :step | 
			step
				block: [ root connection transport
						replyTo: turn request asDictionary
						result: {'stopReason' -> 'end_turn'} asDictionary ] ].
	self assert: turn request state equals: #completed.
	self assertWaitingForOwnedWorkIn: scripter.

	scripter
		doStep: [ :step | 
			step
				block: [ self
						update: {'sessionUpdate' -> 'tool_call_update'.
								'toolCallId' -> 'review-tool'.
								'status' -> 'completed'} asDictionary
						for: reviewer ] ].
	self assert: reviewer isPrompting.
	self assertWaitingForOwnedWorkIn: scripter.

	scripter
		doStep: [ :step | 
			step
				block: [ self idle: reviewer.
					self
						update: {'sessionUpdate' -> 'tool_call_update'.
								'toolCallId' -> 'research-tool'.
								'status' -> 'completed'} asDictionary
						for: researcher ] ].
	(Delay forMilliseconds: 950) wait.
	self assert: reviewer isReady.
	self assert: researcher isPrompting.
	self assertWaitingForOwnedWorkIn: scripter.

	scripter doStep: [ :step | step block: [ self idle: researcher ] ].
	turn waitForSeconds: 3.
	scripter pulseUntilReady.
	self assert: researcher isReady.
	self assert: root isReady.
	self assert: root canPrompt.
	self assert: turn finalMessage == candidate.
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-final-section';
				exists ].
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-final-content';
				satisfies: [ :pane | 
					(GtLACPSessionExamples new editorsIn: pane)
						anySatisfy: [ :element | element text asString = candidate text ] ] ].
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLACPSubagentExamples >> collapsedAgentRefreshPreservesParent [
	<gtExample>
	| scripter root child sibling hash siblingHash parentRow parentChildren localTool agent siblingHeader version |
	scripter := self runningAgentsChat.
	root := scripter model.
	child := root childSessions first.
	sibling := root childSessions second.
	hash := child currentTurn identityHash asString.
	siblingHash := sibling currentTurn identityHash asString.
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-message-2';
				satisfies: [ :row | 
					parentRow := row.
					parentChildren := row children asArray.
					version := row viewModel renderingVersion.
					true ] ].
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-tool-summary-local-call';
				satisfies: [ :line | 
					localTool := line.
					true ] ].
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-section-' , hash) asSymbol;
				satisfies: [ :element | 
					agent := element.
					element isExpanded not ] ].
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-header-' , siblingHash) asSymbol;
				satisfies: [ :header | 
					siblingHeader := header.
					true ] ].
	scripter
		doStep: [ :step | 
			step
				label: 'Stream reasoning into a collapsed worker';
				block: [ self
						update: {'sessionUpdate' -> 'agent_thought_chunk'.
								'content'
									-> {'type' -> 'text'.
											'text' -> 'I am inspecting the worker result.'} asDictionary}
								asDictionary
						for: child.
					self
						update: {'sessionUpdate' -> 'usage_update'.
								'used' -> 53000.
								'size' -> 200000} asDictionary
						for: child.
					self
						update: {'sessionUpdate' -> 'tool_call'.
								'toolCallId' -> 'additional-nested-call'.
								'title' -> 'Additional nested lookup'.
								'status' -> 'in_progress'} asDictionary
						for: child childSessions first ] ].
	scripter pulseUntilReady.
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-message-2';
				satisfies: [ :row | 
					row == parentRow
						and: [ row children asArray = parentChildren
								and: [ row viewModel renderingVersion = version ] ] ] ].
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-tool-summary-local-call';
				satisfies: [ :line | line == localTool ] ].
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-section-' , hash) asSymbol;
				satisfies: [ :element | element == agent and: [ element isExpanded not ] ] ].
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-header-' , siblingHash) asSymbol;
				satisfies: [ :header | header == siblingHeader ] ].
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-summary-' , hash) asSymbol;
				notExists ].
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-counts-' , hash) asSymbol;
				value: [ :pane | pane children collect: [ :label | label text asString ] as: Array ]
					equals: [ #('1 agent' '3 tools') ] ].
	self assert: child contextWindow usedTokens equals: 53000.
	self assert: child contextWindow totalTokens equals: 200000.
	self assert: root contextWindow isReported not.
	self assert: sibling contextWindow isReported not.
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLACPSubagentExamples >> collapsedAgentShowsLatestContentOnExpansion [
	<gtExample>
	| scripter root child hash |
	scripter := self collapsedAgentRefreshPreservesParent.
	root := scripter model.
	child := root childSessions first.
	hash := child currentTurn identityHash asString.
	scripter click
		id: ('acp-agent-toggle-' , hash) asSymbol;
		play.
	scripter click
		id: ('acp-agent-work-toggle-' , hash) asSymbol;
		play.
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-work-content-' , hash) asSymbol;
				satisfies: [ :pane | 
					(GtLACPSessionExamples new editorsIn: pane)
						anySatisfy: [ :editor | editor text asString = 'I am inspecting the worker result.' ] ] ].
	scripter
		doStep: [ :step | 
			step
				block: [ self reply: 'The worker is done.' in: child.
					self idle: child ] ].
	scripter pulseUntilReady.
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-final-section-' , hash) asSymbol;
				satisfies: #isExpanded ].
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-final-content-' , hash) asSymbol;
				satisfies: [ :pane | 
					(GtLACPSessionExamples new editorsIn: pane)
						anySatisfy: [ :editor | editor text asString = 'The worker is done.' ] ] ].
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLACPSubagentExamples >> conversationTreeAfterPromptResponse: response [
	| root turn element scripter |
	root := GtLACPExamples new session.
	element := (root gtConversationTreeFor: GtPhlowView empty)
			asElementDo: [ :widget | 
				widget
					background: widget theme default contentBackground;
					yourself ].
	scripter := BlScripter new
			extent: 1100 @ 700;
			model: root;
			element: element;
			yourself.
	scripter
		assertStep: [ :step | 
			step
				label: 'The conversation initially displays ready';
				onPhlowCellWithString: 'ready';
				exists ].
	scripter
		doStep: [ :step | 
			step
				label: 'Start a prompt while the conversation tree is open';
				block: [ turn := root prompt: 'Hello' ] ].
	scripter pulseUntilReady.
	scripter
		assertStep: [ :step | 
			step
				label: 'The conversation displays prompting';
				onPhlowCellWithString: 'prompting';
				exists ].
	scripter
		doStep: [ :step | 
			step
				label: 'Stream an assistant reply';
				block: [ self
						update: {'sessionUpdate' -> 'agent_message_chunk'.
								'content'
									-> {'type' -> 'text'.
											'text' -> 'Hello world'} asDictionary} asDictionary
						for: root ] ].
	self assert: turn messages last text equals: 'Hello world'.
	scripter
		doStep: [ :step | 
			step
				label: 'Receive the final prompt response';
				block: [ root connection transport
						receive: ({'jsonrpc' -> '2.0'.
								'id' -> turn request id} asDictionary
								addAll: response;
								yourself) ] ].
	scripter pulseUntilReady.
	self assert: root isReady.
	scripter
		assertStep: [ :step | 
			step
				label: 'The conversation returns to ready without a manual refresh';
				onPhlowCellWithString: 'ready';
				exists ].
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLACPSubagentExamples >> conversationTreeContentsDisplayed [
	<gtExample>
	| root element scripter |
	root := self conversationTreeWithMessagesAndTools.
	element := (((GtLACPSessionGroup withAll: {root})
			gtConversationTreeFor: GtPhlowView empty)
			expandAll;
			yourself)
			asElementDo: [ :widget | 
				widget
					background: widget theme default contentBackground;
					yourself ].
	scripter := BlScripter new
			extent: 1400 @ 900;
			model: root;
			element: element;
			yourself.
	#('Turn 1: Inspect the project' 'Turn' 'Tree worker' 'Inspect project' 'Inspect class' 'Checking the class protocol' 'Class inspection complete' 'Project inspection complete' 'Agent' 'Tool' 'Reasoning')
		do: [ :text | 
			scripter
				assertStep: [ :step | 
					step
						onPhlowCellWithString: text;
						exists ] ].
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLACPSubagentExamples >> conversationTreeDisplayed [
	<gtExample>
	| root element scripter |
	root := self nestedConversations.
	element := (((GtLACPSessionGroup withAll: {root})
			gtConversationTreeFor: GtPhlowView empty)
			expandAll;
			yourself)
			asElementDo: [ :widget | 
				widget
					background: widget theme default contentBackground;
					yourself ].
	scripter := BlScripter new
			extent: 1100 @ 700;
			model: root;
			element: element;
			yourself.
	#('Codex' 'Code reviewer' 'Test investigator' 'API researcher')
		do: [ :title | 
			scripter
				assertStep: [ :step | 
					step
						onPhlowCellWithString: title;
						exists ] ].
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLACPSubagentExamples >> conversationTreeUpdates [
	<gtExample>
	| root element scripter |
	root := GtLACPExamples new session.
	element := (root gtConversationTreeFor: GtPhlowView empty)
			asElementDo: [ :widget | 
				widget
					background: widget theme default contentBackground;
					yourself ].
	scripter := BlScripter new
			extent: 1100 @ 700;
			model: root;
			element: element;
			yourself.
	scripter
		doStep: [ :step | 
			step
				block: [ self
						announce: 'live-child'
						title: 'New worker'
						in: root ] ].
	scripter pulseUntilReady.
	scripter
		assertStep: [ :step | 
			step
				onPhlowCellWithString: 'New worker';
				exists ].
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLACPSubagentExamples >> conversationTreeUpdatesAfterFinalReply [
 <gtExample>
 ^ self conversationTreeAfterPromptResponse: {
  'result' -> { 'stopReason' -> 'end_turn' } asDictionary } asDictionary
]

{ #category : #examples }
GtLACPSubagentExamples >> conversationTreeUpdatesAfterPromptFailure [
 <gtExample>
 ^ self conversationTreeAfterPromptResponse: {
  'error' -> { 'code' -> -32603. 'message' -> 'Example failure' } asDictionary } asDictionary
]

{ #category : #examples }
GtLACPSubagentExamples >> conversationTreeUpdatesForMessagesAndTools [
	<gtExample>
	| root child element scripter |
	root := GtLACPExamples new session.
	child := self
			announce: 'live-tree-worker'
			title: 'Live tree worker'
			in: root.
	self assert: child currentTurn parentTurn isNil.
	element := (((GtLACPSessionGroup withAll: {root})
			gtConversationTreeFor: GtPhlowView empty)
			expandAll;
			yourself)
			asElementDo: [ :widget | 
				widget
					background: widget theme default contentBackground;
					yourself ].
	scripter := BlScripter new
			extent: 1400 @ 900;
			model: root;
			element: element;
			yourself.
	scripter
		doStep: [ :step | 
			step
				block: [ self
						update: {'sessionUpdate' -> 'tool_call'.
								'toolCallId' -> 'live-tree-tool'.
								'title' -> 'Read live class'.
								'status' -> 'in_progress'} asDictionary
						for: child.
					GtLACPMessagePresentationExamples new
						text: 'Inspecting'
						id: 'live-tree-progress'
						in: child ] ].
	scripter pulseUntilReady.
	#('Read live class' 'Inspecting' 'in_progress')
		do: [ :text | 
			scripter
				assertStep: [ :step | 
					step
						onPhlowCellWithString: text;
						exists ] ].
	scripter
		doStep: [ :step | 
			step
				block: [ self
						update: {'sessionUpdate' -> 'tool_call_update'.
								'toolCallId' -> 'live-tree-tool'.
								'status' -> 'completed'} asDictionary
						for: child.
					GtLACPMessagePresentationExamples new
						text: ' the protocol'
						id: 'live-tree-progress'
						in: child.
					GtLACPMessagePresentationExamples new
						text: 'Live class checked'
						id: 'live-tree-answer'
						in: child.
					self idle: child ] ].
	scripter pulseUntilReady.
	#('Inspecting the protocol' 'Live class checked' 'completed' 'final')
		do: [ :text | 
			scripter
				assertStep: [ :step | 
					step
						onPhlowCellWithString: text;
						exists ] ].
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLACPSubagentExamples >> conversationTreeWithMessagesAndTools [
	<gtExample>
	| root child turn cache rootNode childNode turnNode childTurnNode objects |
	root := GtLACPExamples new session.
	turn := root prompt: 'Inspect the project'.
	child := self
			announce: 'tree-worker'
			title: 'Tree worker'
			in: root.
	self
		task: 'Inspect the class'
		from: root
		to: child
		id: 'tree-assignment'.
	self
		update: {'sessionUpdate' -> 'tool_call'.
				'toolCallId' -> 'tree-parent-tool'.
				'title' -> 'Inspect project'.
				'status' -> 'completed'} asDictionary
		for: root.
	self
		update: {'sessionUpdate' -> 'tool_call'.
				'toolCallId' -> 'tree-child-tool'.
				'title' -> 'Inspect class'.
				'status' -> 'completed'} asDictionary
		for: child.
	self
		update: {'sessionUpdate' -> 'agent_thought_chunk'.
				'messageId' -> 'tree-reasoning'.
				'content'
					-> {'type' -> 'text'.
							'text' -> 'Checking the class protocol'} asDictionary} asDictionary
		for: child.
	GtLACPMessagePresentationExamples new
		text: 'Class inspection complete'
		id: 'tree-child-answer'
		in: child.
	self idle: child.
	GtLACPMessagePresentationExamples new
		text: 'Project inspection complete'
		id: 'tree-parent-answer'
		in: root.
	root connection transport
		receive: {'jsonrpc' -> '2.0'.
				'id' -> turn request id.
				'result' -> {'stopReason' -> 'end_turn'} asDictionary} asDictionary.
	cache := IdentityDictionary new.
	rootNode := root asConversationTreeNode.
	objects := (rootNode childrenIn: cache) collect: #object.
	self assert: objects size equals: root childSessions size + root turns size.
	self assert: (objects includes: turn).
	turnNode := (rootNode childrenIn: cache)
			detect: [ :node | node object == turn ].
	objects := (turnNode childrenIn: cache) collect: #object.
	self assert: objects equals: turn conversationTreeItems.
	self assert: (objects includes: turn messages first).
	self assert: (objects includes: turn toolCalls first).
	self assert: (objects includes: turn finalMessage).
	childNode := (rootNode childrenIn: cache)
			detect: [ :node | node object == child ].
	self
		assert: ((childNode childrenIn: cache) collect: #object)
		equals: child turns.
	childTurnNode := (childNode childrenIn: cache) first.
	objects := (childTurnNode childrenIn: cache) collect: #object.
	self assert: (objects includes: child currentTurn toolCalls first).
	self assert: (objects includes: child currentTurn finalMessage).
	self
		assert: ((childTurnNode childrenIn: cache)
				detect: [ :node | node object == child currentTurn finalMessage ]) state
		equals: #final.
	self assert: (rootNode childrenIn: cache) first == childNode.
	^ root
]

{ #category : #examples }
GtLACPSubagentExamples >> delegatedToolCallsAreScopedToTurns [
 <gtExample>
 | root first second child firstChildTurn |
 root := GtLACPSummarizerExamples new session.
 first := root prompt: 'First assignment'.
 child := self announce: 'reusable-worker' title: 'Worker' in: root.
 self mcpToolCallWithId: 'first-worker-call' in: child.
 firstChildTurn := child currentTurn.
 self idle: child.
 self reply: 'First result' in: root.
 root connection transport receive: { 'jsonrpc' -> '2.0'. 'id' -> first request id.
  'result' -> { 'stopReason' -> 'end_turn' } asDictionary } asDictionary.
 second := root prompt: 'Second assignment'.
 self update: { 'sessionUpdate' -> 'subagent_update'. 'sessionId' -> child remoteSessionId.
  'state' -> { 'state' -> 'running' } asDictionary } asDictionary for: root.
 self mcpToolCallWithId: 'second-worker-call' in: child.
 self idle: child.
 self assert: firstChildTurn parentTurn == first.
 self assert: child currentTurn parentTurn == second.
 self assert: first delegatedTurns asArray equals: { firstChildTurn }.
 self assert: first assistantMessage toolCalls size equals: 1.
 self assert: first assistantMessage toolCalls first id equals: 'first-worker-call'.
 self assert: second assistantMessage toolCalls size equals: 1.
 self assert: second assistantMessage toolCalls first id equals: 'second-worker-call'.
 self assert: first assistantMessage mcpToolMessages size equals: 1.
 self assert: second assistantMessage mcpToolMessages size equals: 1.
 self assert: root mcpToolMessages size equals: 2.
 self assert: first assistantMessage text equals: 'First result'.
 ^ root
]

{ #category : #examples }
GtLACPSubagentExamples >> delegatedToolCallsInMainChat [
	<gtExample>
	| root turn child grandchild scripter |
	root := GtLACPSummarizerExamples new session.
	turn := root prompt: 'Delegate the lookup'.
	scripter := BlScripter new
			extent: 1100 @ 900;
			model: root;
			element: root asElement;
			yourself.
	scripter
		doStep: [ :step | 
			step
				label: 'Receive parent and nested worker tool calls';
				block: [ self mcpToolCallWithId: 'main-call' in: root.
					child := self
							announce: 'main-worker'
							title: 'Lookup worker'
							in: root.
					self mcpToolCallWithId: 'worker-call' in: child.
					grandchild := self
							announce: 'nested-worker'
							title: 'Nested worker'
							in: child.
					self mcpToolCallWithId: 'nested-call' in: grandchild ] ].
	scripter pulseUntilReady.
	self assert: turn assistantMessage toolCalls size equals: 3.
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-work-summary';
				satisfies: [ :line | 
					((line children asArray first: 2)
						collect: [ :label | label text asString ]
						as: Array) = #('2 agents' '3 tools') ] ].
	scripter click
		id: #'acp-work-toggle';
		play.
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-tool-summary-worker-call';
				notExists ].
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-kind-' , child currentTurn identityHash asString) asSymbol;
				value: [ :label | label text asString ] equals: [ 'agent' ] ].
	scripter click
		id: ('acp-agent-toggle-' , child currentTurn identityHash asString) asSymbol;
		play.
	scripter click
		id: ('acp-agent-work-toggle-' , child currentTurn identityHash asString) asSymbol;
		play.
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-tool-summary-nested-call';
				notExists ].
	scripter click
		id: ('acp-agent-toggle-' , grandchild currentTurn identityHash asString) asSymbol;
		play.
	scripter click
		id: ('acp-agent-work-toggle-' , grandchild currentTurn identityHash asString)
				asSymbol;
		play.
	#('main-call' 'worker-call' 'nested-call')
		do: [ :anId | 
			scripter
				assertStep: [ :step | 
					step
						id: ('acp-tool-summary-' , anId) asSymbol;
						exists ] ].
	scripter
		doStep: [ :step | 
			step
				label: 'Complete the workers and parent reply';
				block: [ self reply: 'Nested result' in: grandchild.
					self idle: grandchild.
					self reply: 'Worker result' in: child.
					self idle: child.
					self reply: 'Combined result' in: root.
					root connection transport
						receive: {'jsonrpc' -> '2.0'.
								'id' -> turn request id.
								'result' -> {'stopReason' -> 'end_turn'} asDictionary} asDictionary ] ].
	scripter pulseUntilReady.
	#('main-call' 'worker-call' 'nested-call')
		do: [ :anId | 
			scripter
				assertStep: [ :step | 
					step
						id: ('acp-tool-summary-' , anId) asSymbol;
						exists ] ].
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-final-content';
				satisfies: [ :pane | 
					(GtLACPSessionExamples new editorsIn: pane)
						anySatisfy: [ :editor | editor text asString = 'Combined result' ] ] ].
	{child -> 'Worker result'.
		grandchild -> 'Nested result'}
		do: [ :pair | 
			scripter
				assertStep: [ :step | 
					step
						id: ('acp-agent-final-content-' , pair key currentTurn identityHash asString)
								asSymbol;
						satisfies: [ :pane | 
							(GtLACPSessionExamples new editorsIn: pane)
								anySatisfy: [ :editor | editor text asString = pair value ] ] ] ].
	self assert: root mcpToolMessages size equals: 3.
	self assert: turn assistantMessage mcpToolMessages size equals: 3.
	self assert: child currentTurn assistantMessage mcpToolMessages size equals: 2.
	self
		assert: grandchild currentTurn assistantMessage mcpToolMessages size
		equals: 1.
	self
		assert: (root summarizersRegistry relevantCurrentSummarizers
				summarizerKindOf: GtLToolCallsByTypeSummarizer) relevantToolCalls size
		equals: 3.
	self
		assert: turn assistantMessage relevantToolCallsSummarizers first relevantToolCalls size
		equals: 3.
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLACPSubagentExamples >> delegatedToolCallsPreserveExpansion [
	<gtExample>
	| scripter root child grandchild childHash nestedHash |
	scripter := self delegatedToolCallsInMainChat.
	root := scripter model.
	child := root childSessions first.
	grandchild := child childSessions first.
	childHash := child currentTurn identityHash asString.
	nestedHash := grandchild currentTurn identityHash asString.
	scripter click
		id: ('acp-agent-toggle-' , childHash) asSymbol;
		play.
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-tool-summary-worker-call';
				notExists ].
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-tool-summary-nested-call';
				notExists ].
	scripter click
		id: ('acp-agent-toggle-' , childHash) asSymbol;
		play.
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-tool-summary-worker-call';
				exists ].
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-tool-summary-nested-call';
				exists ].
	scripter click
		id: ('acp-agent-toggle-' , nestedHash) asSymbol;
		play.
	scripter
		doStep: [ :step | 
			step
				label: 'Refresh the parent message after a tool update';
				block: [ self
						update: {'sessionUpdate' -> 'tool_call_update'.
								'toolCallId' -> 'main-call'.
								'status' -> 'completed'} asDictionary
						for: root ] ].
	scripter pulseUntilReady.
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-section-' , childHash) asSymbol;
				satisfies: #isExpanded ].
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-section-' , nestedHash) asSymbol;
				satisfies: [ :section | section isExpanded not ] ].
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-tool-summary-worker-call';
				exists ].
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-tool-summary-nested-call';
				notExists ].
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLACPSubagentExamples >> directedMessagePatches [
 <gtExample>
 | root child message |
 root := GtLACPExamples new session.
 child := self announce: 'message-child' title: 'Worker' in: root.
 #('Check ' 'tests') do: [ :text |
  self update: { 'sessionUpdate' -> 'session_message_chunk'. 'messageId' -> 'assignment'.
   'content' -> { 'type' -> 'text'. 'text' -> text } asDictionary } asDictionary for: child ].
 message := child interSessionMessages first.
 self assert: message text equals: 'Check tests'.
 self update: { 'sessionUpdate' -> 'session_message'. 'messageId' -> 'assignment'.
  'senderSessionId' -> root remoteSessionId. 'recipientSessionId' -> child remoteSessionId } asDictionary for: child.
 self assert: message chatLabel equals: 'From Codex'.
 self assert: message text equals: 'Check tests'.
 self update: { 'sessionUpdate' -> 'session_message'. 'messageId' -> 'assignment'.
  'content' -> { { 'type' -> 'text'. 'text' -> 'Replace the assignment' } asDictionary } } asDictionary for: child.
 self assert: message text equals: 'Replace the assignment'.
 self update: { 'sessionUpdate' -> 'session_message'. 'messageId' -> 'assignment'. 'content' -> nil } asDictionary for: child.
 self assert: message text isEmpty.
 self assert: child interSessionMessages size equals: 1.
 self assert: child currentTurn inputMessages first == message.
 ^ message
]

{ #category : #examples }
GtLACPSubagentExamples >> disconnectedChildren [
	<gtExample>
	| root child workState |
	root := GtLACPExamples new session.
	child := self
			announce: 'lost-child'
			title: 'Worker'
			in: root.
	self reply: 'Partial output' in: child.
	self assert: child parentSubagent workState isActive.
	root connection failed: 'Fixture disconnect'.
	workState := child parentSubagent workState.
	self assert: workState class equals: GtLACPSubagentDisconnectedWorkState.
	self assert: workState name equals: #disconnected.
	self assert: workState isActive not.
	self assert: child conversationState equals: #disconnected.
	self assert: child currentTurn isDisconnected.
	self assert: child currentTurn stopReason isNil.
	self assert: child currentTurn assistantMessage finalMessages isEmpty.
	self
		assert: child currentTurn assistantMessage activityItems last text
		equals: 'Partial output'.
	self assert: child canCancel not.
	^ root
]

{ #category : #updating }
GtLACPSubagentExamples >> expandedAgentRefreshIsLocal [
	<gtExample>
	| scripter root child nested hash nestedHash parentRow childElement nestedElement siblingHeader siblingHash |
	scripter := self runningAgentsChat.
	root := scripter model.
	child := root childSessions first.
	nested := child childSessions first.
	hash := child currentTurn identityHash asString.
	nestedHash := nested currentTurn identityHash asString.
	siblingHash := root childSessions second currentTurn identityHash asString.
	scripter click
		id: ('acp-agent-toggle-' , hash) asSymbol;
		play.
	scripter click
		id: ('acp-agent-work-toggle-' , hash) asSymbol;
		play.
	scripter click
		id: ('acp-agent-toggle-' , nestedHash) asSymbol;
		play.
	scripter click
		id: ('acp-agent-work-toggle-' , nestedHash) asSymbol;
		play.
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-message-2';
				satisfies: [ :row | 
					parentRow := row.
					true ] ].
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-section-' , hash) asSymbol;
				satisfies: [ :agent | 
					childElement := agent messageElement.
					childElement class = GtLACPAssistantMessageElement
						and: [ childElement parent == (agent childNamed: #content) ] ] ].
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-section-' , nestedHash) asSymbol;
				satisfies: [ :agent | 
					nestedElement := agent messageElement.
					nestedElement class = GtLACPAssistantMessageElement
						and: [ nestedElement parent == (agent childNamed: #content) ] ] ].
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-header-' , siblingHash) asSymbol;
				satisfies: [ :header | 
					siblingHeader := header.
					true ] ].
	scripter
		doStep: [ :step | 
			step
				label: 'Stream only into the nested worker';
				block: [ self
						update: {'sessionUpdate' -> 'agent_thought_chunk'.
								'content'
									-> {'type' -> 'text'.
											'text' -> 'A new nested observation.'} asDictionary} asDictionary
						for: nested ] ].
	scripter pulseUntilReady.
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-message-2';
				satisfies: [ :row | row == parentRow ] ].
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-section-' , hash) asSymbol;
				satisfies: [ :agent | agent messageElement == childElement ] ].
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-section-' , nestedHash) asSymbol;
				satisfies: [ :agent | agent messageElement == nestedElement ] ].
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-header-' , siblingHash) asSymbol;
				satisfies: [ :header | header == siblingHeader ] ].
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-work-content-' , nestedHash) asSymbol;
				satisfies: [ :pane | 
					(GtLACPSessionExamples new editorsIn: pane)
						anySatisfy: [ :editor | editor text asString = 'A new nested observation.' ] ] ].
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-header-' , hash) asSymbol;
				notExists ].
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-header-' , nestedHash) asSymbol;
				notExists ].
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLACPSubagentExamples >> hiddenNestedAgentReflectsStreaming [
	<gtExample>
	| scripter root child nested hash nestedHash |
	scripter := self expandedAgentRefreshIsLocal.
	root := scripter model.
	child := root childSessions first.
	nested := child childSessions first.
	hash := child currentTurn identityHash asString.
	nestedHash := nested currentTurn identityHash asString.
	scripter click
		id: ('acp-agent-toggle-' , hash) asSymbol;
		play.
	scripter
		doStep: [ :step | 
			step
				block: [ self
						update: {'sessionUpdate' -> 'agent_thought_chunk'.
								'content'
									-> {'type' -> 'text'.
											'text' -> ' Updated while the outer agent was collapsed.'}
											asDictionary} asDictionary
						for: nested ] ].
	scripter pulseUntilReady.
	scripter click
		id: ('acp-agent-toggle-' , hash) asSymbol;
		play.
	scripter pulseUntilReady.
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-work-content-' , nestedHash) asSymbol;
				satisfies: [ :pane | 
					(GtLACPSessionExamples new editorsIn: pane)
						anySatisfy: [ :editor | 
							editor text asString
								includesSubstring: 'Updated while the outer agent was collapsed.' ] ] ].
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #fixtures }
GtLACPSubagentExamples >> idle: aChild [
 self update: { 'sessionUpdate' -> 'subagent_update'. 'sessionId' -> aChild remoteSessionId.
  'state' -> { 'state' -> 'idle'. 'stopReason' -> 'end_turn' } asDictionary } asDictionary
  for: aChild parentSubagent parentSession
]

{ #category : #examples }
GtLACPSubagentExamples >> lateParentMessagePreservesReply [
 <gtExample>
 | root child first |
 root := self nestedConversations.
 child := root childSessions first.
 first := root turns first assistantMessage text.
 self update: { 'sessionUpdate' -> 'session_message'. 'messageId' -> 'late-child-report'.
  'senderSessionId' -> child remoteSessionId. 'recipientSessionId' -> root remoteSessionId.
  'content' -> { { 'type' -> 'text'. 'text' -> 'A late finding' } asDictionary } } asDictionary for: root.
 self assert: root turns size equals: 2.
 self assert: root turns first assistantMessage text equals: first.
 self assert: root currentTurn inputMessages isEmpty.
 self assert: root currentTurn childCoordinationMessages first text equals: 'A late finding'.
 self assert: root asChatViewModel messageViewModels size equals: 2.
 ^ root
]

{ #category : #examples }
GtLACPSubagentExamples >> legacySubagentUpdates [
	<gtExample>
	| root child |
	root := GtLACPExamples new session.
	self
		update: {'sessionUpdate' -> 'subagent_spawned'.
				'subagentSessionId' -> 'legacy-child'.
				'name' -> 'Legacy worker'.
				'task' -> 'Recorded task'} asDictionary
		for: root.
	child := root childSessions first.
	self reply: 'Legacy output' in: child.
	self
		update: {'sessionUpdate' -> 'subagent_state_update'.
				'subagentSessionId' -> child remoteSessionId.
				'state' -> 'completed'} asDictionary
		for: root.
	self assert: child conversationState equals: #idle.
	self assert: child currentTurn isCompleted.
	self assert: child conversationTitle equals: 'Legacy worker'.
	^ root
]

{ #category : #examples }
GtLACPSubagentExamples >> mcpToolCallWithId: anId in: aSession [
 | message |
 message := GtLACPSummarizerExamples new messageWithId: anId.
 aSession rootSession mcpServer privateAddToolMessage: message.
 self update: { 'sessionUpdate' -> 'tool_call'. 'toolCallId' -> anId.
  'title' -> 'Lookup'. 'status' -> 'completed' } asDictionary for: aSession.
 ^ message
]

{ #category : #examples }
GtLACPSubagentExamples >> metadataPatches [
 <gtExample>
 | root child association |
 root := GtLACPExamples new session.
 child := self announce: 'patch-child' title: 'Initial title' in: root.
 association := child parentSubagent.
 self update: { 'sessionUpdate' -> 'subagent_update'. 'sessionId' -> child remoteSessionId.
  'cwd' -> FileLocator home fullName. 'title' -> 'Renamed worker' } asDictionary for: root.
 self assert: child directory equals: FileLocator home asFileReference asAbsolute.
 self update: { 'sessionUpdate' -> 'subagent_update'. 'sessionId' -> child remoteSessionId.
  'description' -> nil. 'cwd' -> nil } asDictionary for: root.
 self assert: association title equals: 'Renamed worker'.
 self assert: association description isEmpty.
 self assert: child directory equals: root directory.
 self assert: root subagents size equals: 1.
 self assert: child parentSubagent == association.
 ^ child
]

{ #category : #examples }
GtLACPSubagentExamples >> negotiatedSubagents [
 <gtExample>
 | root initialize |
 root := GtLACPExamples new session.
 initialize := root connection transcript messages first data.
 self assert: (((initialize at: 'params') at: 'clientCapabilities') at: 'subagents') isEmpty.
 ^ root connection
]

{ #category : #examples }
GtLACPSubagentExamples >> nestedConversations [
 <gtExample>
 | root reviewer tester researcher turn |
 root := GtLACPExamples new session.
 turn := root prompt: 'Review the implementation and test it'.
 reviewer := self announce: 'reviewer' title: 'Code reviewer' in: root.
 tester := self announce: 'tester' title: 'Test investigator' in: root.
 researcher := self announce: 'researcher' title: 'API researcher' in: reviewer.
 self task: 'Review the changes' from: root to: reviewer id: 'review-task'.
 self task: 'Investigate the API' from: reviewer to: researcher id: 'research-task'.
 self task: 'Run the tests' from: root to: tester id: 'test-task'.
 self reply: 'The API is compatible.' in: researcher.
 self idle: researcher.
 self reply: 'The changes look consistent.' in: reviewer.
 self idle: reviewer.
 self reply: 'All tests pass.' in: tester.
 self idle: tester.
 self reply: 'Review and tests are complete.' in: root.
 root connection transport receive: { 'jsonrpc' -> '2.0'. 'id' -> turn request id.
  'result' -> { 'stopReason' -> 'end_turn' } asDictionary } asDictionary.
 self assert: root childSessions size equals: 2.
 self assert: reviewer childSessions first == researcher.
 self assert: researcher rootSession == root.
 self assert: root connection sessions size equals: 4.
 self assert: researcher connection == root connection.
 self assert: reviewer currentTurn assistantMessage text equals: 'The changes look consistent.'.
 self assert: researcher currentTurn assistantMessage text equals: 'The API is compatible.'.
 self assert: reviewer interSessionMessages first counterpartMessage == root interSessionMessages first.
 self assert: (root connection transcript messages count: [ :message | message operation = 'session/new' ]) equals: 1.
 ^ root
]

{ #category : #examples }
GtLACPSubagentExamples >> reasoningStatusInHeaders [
	<gtExample>
	| root child hash scripter |
	root := GtLACPExamples new session.
	root prompt: 'Compare the results'.
	child := self
			announce: 'reasoning-worker'
			title: 'Reasoning worker'
			in: root.
	hash := child currentTurn identityHash asString.
	self
		update: {'sessionUpdate' -> 'agent_thought_chunk'.
				'content'
					-> {'type' -> 'text'.
							'text' -> 'I will compare the results.'} asDictionary} asDictionary
		for: root.
	self
		update: {'sessionUpdate' -> 'agent_thought_chunk'.
				'content'
					-> {'type' -> 'text'.
							'text' -> 'I will inspect the class.'} asDictionary} asDictionary
		for: child.
	scripter := BlScripter new
			extent: 1100 @ 700;
			model: root;
			element: root asElement;
			yourself.
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-work-indicator';
				value: [ :label | label text asString ] equals: [ 'Working…' ] ].
	scripter click
		id: #'acp-work-toggle';
		play.
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-work-indicator-' , hash) asSymbol;
				satisfies: [ :label | 
					label text asString = 'Working…'
						and: [ label parent id asSymbol = ('acp-agent-header-' , hash) asSymbol ] ] ].
	scripter click
		id: ('acp-agent-toggle-' , hash) asSymbol;
		play.
	scripter click
		id: ('acp-agent-work-toggle-' , hash) asSymbol;
		play.
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-work-content';
				satisfies: [ :pane | 
					| labels editors |
					labels := OrderedCollection new.
					pane
						withAllChildrenBreadthFirstDo: [ :each | (each isKindOf: BrLabel) ifTrue: [ labels add: each text asString ] ].
					editors := GtLACPSessionExamples new editorsIn: pane.
					(labels includes: 'Thinking') not
						and: [ (editors
								anySatisfy: [ :each | each text asString = 'I will compare the results.' ])
								and: [ editors
										anySatisfy: [ :each | each text asString = 'I will inspect the class.' ] ] ] ] ].
	scripter doStep: [ :step | step block: [ self idle: child ] ].
	scripter pulseUntilReady.
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-work-indicator-' , hash) asSymbol;
				notExists ].
	scripter
		assertStep: [ :step | 
			step
				id: #'acp-work-indicator';
				exists ].
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLACPSubagentExamples >> rejectCyclesAndReparenting [
 <gtExample>
 | root child sibling before |
 root := GtLACPExamples new session.
 child := self announce: 'cycle-child' title: 'Child' in: root.
 sibling := self announce: 'cycle-sibling' title: 'Sibling' in: root.
 before := root connection sessions size.
 self assert: ([ self announce: root remoteSessionId title: 'Cycle' in: child. false ] on: Error do: [ :error | true ]).
 self assert: ([ self announce: child remoteSessionId title: 'Moved' in: sibling. false ] on: Error do: [ :error | true ]).
 self assert: ([ self announce: child remoteSessionId title: 'Self' in: child. false ] on: Error do: [ :error | true ]).
 self assert: root connection sessions size equals: before.
 self assert: child parentSubagent parentSession == root.
 ^ root
]

{ #category : #examples }
GtLACPSubagentExamples >> reopenedAgentReflectsStreaming [
	<gtExample>
	| scripter root child hash |
	scripter := self runningAgentsChat.
	root := scripter model.
	child := root childSessions first.
	hash := child currentTurn identityHash asString.
	scripter click
		id: ('acp-agent-toggle-' , hash) asSymbol;
		play.
	scripter click
		id: ('acp-agent-work-toggle-' , hash) asSymbol;
		play.
	scripter click
		id: ('acp-agent-toggle-' , hash) asSymbol;
		play.
	scripter
		doStep: [ :step | 
			step
				block: [ self
						update: {'sessionUpdate' -> 'agent_thought_chunk'.
								'content'
									-> {'type' -> 'text'.
											'text' -> 'An observation received while collapsed.'} asDictionary}
								asDictionary
						for: child ] ].
	scripter pulseUntilReady.
	scripter click
		id: ('acp-agent-toggle-' , hash) asSymbol;
		play.
	scripter pulseUntilReady.
	scripter
		assertStep: [ :step | 
			step
				id: ('acp-agent-work-content-' , hash) asSymbol;
				satisfies: [ :pane | 
					(GtLACPSessionExamples new editorsIn: pane)
						anySatisfy: [ :editor | editor text asString = 'An observation received while collapsed.' ] ] ].
	GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
	^ scripter
]

{ #category : #examples }
GtLACPSubagentExamples >> replayClearsLiveControls [
 <gtExample>
 | root child association |
 root := GtLACPExamples new session.
 child := self announce: 'freshness-child' title: 'Worker' in: root.
 self update: { 'sessionUpdate' -> 'subagent_update'. 'sessionId' -> child remoteSessionId.
  'capabilities' -> { 'cancel' -> Dictionary new } asDictionary } asDictionary for: root.
 association := child parentSubagent.
 self assert: child canCancel.
 root connection transport responder: [ :request :transport |
  (request at: 'method' ifAbsent: [ '' ]) = 'session/load' ifTrue: [
   self update: { 'sessionUpdate' -> 'subagent_update'. 'sessionId' -> child remoteSessionId.
    'state' -> { 'state' -> 'running' } asDictionary.
    'capabilities' -> { 'cancel' -> Dictionary new } asDictionary } asDictionary for: root.
   transport replyTo: request result: Dictionary new ] ].
 root load: root remoteSessionId.
 self assert: child parentSubagent == association.
 self assert: child canCancel not.
 self assert: child conversationState equals: #unconfirmed.
 ^ root
]

{ #category : #examples }
GtLACPSubagentExamples >> replayedChildren [
	<gtExample>
	| root child |
	root := GtLACPExamples new session.
	root connection transport
		responder: [ :request :transport | 
			(request at: 'method' ifAbsent: [ '' ]) = 'session/load'
				ifTrue: [ child := self
							announce: 'replayed-child'
							title: 'Historical worker'
							in: root.
					self
						update: {'sessionUpdate' -> 'subagent_update'.
								'sessionId' -> child remoteSessionId.
								'capabilities' -> {'cancel' -> Dictionary new} asDictionary}
								asDictionary
						for: root.
					self
						task: 'A recorded assignment'
						from: root
						to: child
						id: 'recorded-message'.
					self reply: 'A recorded reply' in: child.
					transport replyTo: request result: Dictionary new ] ].
	root load: root remoteSessionId.
	self assert: child conversationState equals: #unconfirmed.
	self assert: child canCancel not.
	self assert: child currentTurn isReplayed.
	self assert: child currentTurn assistantMessage text equals: 'A recorded reply'.
	self
		update: {'sessionUpdate' -> 'subagent_update'.
				'sessionId' -> child remoteSessionId.
				'state' -> {'state' -> 'idle'} asDictionary} asDictionary
		for: root.
	self assert: child conversationState equals: #idle.
	^ root
]

{ #category : #examples }
GtLACPSubagentExamples >> replayedCoordinationStaysWithItsPrompt [
	<gtExample>
	| root child first |
	root := GtLACPExamples new session.
	[ root connection transport
		responder: [ :request :transport | 
			(request at: 'method' ifAbsent: [ '' ]) = 'session/load'
				ifTrue: [ self
						update: {'sessionUpdate' -> 'user_message_chunk'.
								'content'
									-> {'type' -> 'text'.
											'text' -> 'Inspect the project'} asDictionary} asDictionary
						for: root.
					self reply: 'I will delegate the inspection.' in: root.
					child := self
							announce: 'replayed-worker'
							title: 'Worker'
							in: root.
					self
						task: 'Inspect the project'
						from: root
						to: child
						id: 'assignment'.
					self
						update: {'sessionUpdate' -> 'session_message_chunk'.
								'messageId' -> 'report'.
								'content'
									-> {'type' -> 'text'.
											'text' -> 'Inspection complete'} asDictionary} asDictionary
						for: root.
					self
						update: {'sessionUpdate' -> 'session_message'.
								'messageId' -> 'report'.
								'senderSessionId' -> child remoteSessionId.
								'recipientSessionId' -> root remoteSessionId} asDictionary
						for: root.
					self reply: 'First answer' in: root.
					self
						update: {'sessionUpdate' -> 'user_message_chunk'.
								'content'
									-> {'type' -> 'text'.
											'text' -> 'Summarize the findings'} asDictionary} asDictionary
						for: root.
					self reply: 'Second answer' in: root.
					transport replyTo: request result: Dictionary new ] ].
	root load: root remoteSessionId.
	self assert: root turns size equals: 2.
	first := root turns first.
	self assert: first userMessages first text equals: 'Inspect the project'.
	self assert: first finalMessage text equals: 'First answer'.
	self
		assert: first childCoordinationMessages asArray
		equals: root interSessionMessages asArray.
	self assert: first childCoordinationMessages size equals: 2.
	self
		assert: first childCoordinationMessages last text
		equals: 'Inspection complete'.
	self
		assert: root currentTurn userMessages first text
		equals: 'Summarize the findings'.
	self assert: root currentTurn finalMessage text equals: 'Second answer'.
	self assert: root asChatViewModel messageViewModels size equals: 4 ]
		ensure: [ root close ].
	^ root
]

{ #category : #fixtures }
GtLACPSubagentExamples >> reply: aString in: aSession [
 self update: { 'sessionUpdate' -> 'agent_message_chunk'.
  'content' -> { 'type' -> 'text'. 'text' -> aString } asDictionary } asDictionary for: aSession
]

{ #category : #examples }
GtLACPSubagentExamples >> restrictedChildren [
 <gtExample>
 | root child before model |
 root := GtLACPExamples new session.
 child := self announce: 'restricted-child' title: 'Worker' in: root.
 before := root connection transport sentMessages size.
 { [ child prompt: 'Do this' ]. [ child load: child remoteSessionId ].
   [ child setMode: 'code' ]. [ child setConfigOption: 'model' value: 'another' ]. [ child close ] }
  do: [ :operation | self assert: ([ operation value. false ] on: Error do: [ :error | true ]) ].
 self assert: root connection transport sentMessages size equals: before.
 self assert: child canCancel not.
 model := child asChatViewModel.
 model draft: 'A human prompt'.
 self assert: model canSend not.
 ^ child
]

{ #category : #examples }
GtLACPSubagentExamples >> reusedChildConversation [
 <gtExample>
 | root child assignment |
 root := GtLACPExamples new session.
 child := self announce: 'reused-child' title: 'Worker' in: root.
 self task: 'First assignment' from: root to: child id: 'first-assignment'.
 self reply: 'First result' in: child.
 self idle: child.
 self task: 'Second assignment' from: root to: child id: 'second-assignment'.
 assignment := child currentTurn.
 self update: { 'sessionUpdate' -> 'subagent_update'. 'sessionId' -> child remoteSessionId.
  'state' -> { 'state' -> 'running' } asDictionary } asDictionary for: root.
 self assert: child currentTurn == assignment.
 self reply: 'Second result' in: child.
 self idle: child.
 self assert: root subagents size equals: 1.
 self assert: child turns size equals: 2.
 self assert: child turns first assistantMessage text equals: 'First result'.
 self assert: child turns second inputMessages first text equals: 'Second assignment'.
 self assert: child turns second assistantMessage text equals: 'Second result'.
 ^ child
]

{ #category : #examples }
GtLACPSubagentExamples >> runningAgentsChat [
 <gtExample>
 | root child nested sibling scripter |
 root := GtLACPSummarizerExamples new session.
 root prompt: 'Delegate independent lookups'.
 self mcpToolCallWithId: 'local-call' in: root.
 child := self announce: 'independent-worker' title: 'Lookup worker' in: root.
 self mcpToolCallWithId: 'independent-call' in: child.
 nested := self announce: 'independent-nested' title: 'Nested worker' in: child.
 self mcpToolCallWithId: 'independent-nested-call' in: nested.
 sibling := self announce: 'independent-sibling' title: 'Other worker' in: root.
 self mcpToolCallWithId: 'independent-sibling-call' in: sibling.
 scripter := BlScripter new extent: 1200 @ 1000; model: root; element: root asElement; yourself.
 scripter click id: #'acp-work-toggle'; play.
 GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
 ^ scripter
]

{ #category : #examples }
GtLACPSubagentExamples >> subagentWorkStateNeedsProtocolConfirmation [
	<gtExample>
	| root turn child association reportState idle |
	root := GtLACPExamples new session.
	turn := root prompt: 'Inspect the project with a worker.'.
	self
		update: {'sessionUpdate' -> 'subagent_update'.
				'sessionId' -> 'reported-state-worker'.
				'title' -> 'Worker'} asDictionary
		for: root.
	child := root childSessions first.
	association := child parentSubagent.
	self assert: (association workState isKindOf: GtLACPSubagentWorkState).
	self assert: association workState name equals: #unconfirmed.
	self assert: association workState isActive not.

	reportState := [ :snapshot | 
		self
			update: {'sessionUpdate' -> 'subagent_update'.
					'sessionId' -> child remoteSessionId.
					'state' -> snapshot} asDictionary
			for: root ].
	reportState value: {'state' -> 'unknown'} asDictionary.
	self
		update: {'sessionUpdate' -> 'tool_call'.
				'toolCallId' -> 'inferred-work'.
				'title' -> 'Read the project files'.
				'status' -> 'in_progress'} asDictionary
		for: child.
	self assert: child isPrompting.
	self assert: child currentTurn parentTurn == turn.
	self assert: association workState name equals: #unknown.
	self assert: association workState isActive not.
	self assert: turn hasActiveDelegatedWork not.

	reportState value: {'state' -> 'running'} asDictionary.
	self assert: association workState name equals: #running.
	self assert: association workState isActive.
	self assert: turn hasActiveDelegatedWork.
	reportState value: {'state' -> 'requires_action'} asDictionary.
	self assert: association workState name equals: #requires_action.
	self assert: association workState isActive.
	self assert: turn hasActiveDelegatedWork.

	self idle: child.
	idle := association workState.
	self assert: idle name equals: #idle.
	self assert: idle stopReason equals: 'end_turn'.
	self assert: idle isActive not.
	self assert: child currentTurn isCompleted.
	self assert: turn hasActiveDelegatedWork not.

	reportState value: nil.
	self
		update: {'sessionUpdate' -> 'tool_call'.
				'toolCallId' -> 'late-inferred-work'.
				'title' -> 'Check the latest file'.
				'status' -> 'in_progress'} asDictionary
		for: child.
	self assert: child isPrompting.
	self assert: association workState name equals: #unconfirmed.
	self assert: association workState isActive not.
	self assert: turn hasActiveDelegatedWork not.
	self reply: 'The project was inspected.' in: root.
	root connection transport
		replyTo: turn request asDictionary
		result: {'stopReason' -> 'end_turn'} asDictionary.
	self assert: root isReady.
	self assert: turn finalMessage text equals: 'The project was inspected.'.
	^ association
]

{ #category : #fixtures }
GtLACPSubagentExamples >> task: text from: parent to: child id: anId [
 self update: { 'sessionUpdate' -> 'session_message'. 'messageId' -> anId.
  'senderSessionId' -> parent remoteSessionId. 'recipientSessionId' -> child remoteSessionId.
  'recipientMessageId' -> (anId, '-incoming').
  'content' -> { { 'type' -> 'text'. 'text' -> text } asDictionary } } asDictionary for: parent.
 self update: { 'sessionUpdate' -> 'session_message'. 'messageId' -> (anId, '-incoming').
  'senderSessionId' -> parent remoteSessionId. 'recipientSessionId' -> child remoteSessionId.
  'senderMessageId' -> anId.
  'content' -> { { 'type' -> 'text'. 'text' -> text } asDictionary } } asDictionary for: child
]

{ #category : #fixtures }
GtLACPSubagentExamples >> update: update for: aSession [
 aSession connection transport receive: {
  'jsonrpc' -> '2.0'. 'method' -> 'session/update'.
  'params' -> { 'sessionId' -> aSession remoteSessionId. 'update' -> update } asDictionary } asDictionary
]

{ #category : #examples }
GtLACPSubagentExamples >> workSummaryCountsReusedAgentsOnce [
 <gtExample>
 | root turn child |
 root := GtLACPExamples new session.
 turn := root prompt: 'Reuse a worker'.
 child := self announce: 'summary-reused-worker' title: 'Worker' in: root.
 self task: 'First assignment' from: root to: child id: 'summary-first-task'.
 self reply: 'First result' in: child.
 self idle: child.
 self task: 'Second assignment' from: root to: child id: 'summary-second-task'.
 self update: { 'sessionUpdate' -> 'subagent_update'. 'sessionId' -> child remoteSessionId.
  'state' -> { 'state' -> 'running' } asDictionary } asDictionary for: root.
 self assert: turn delegatedTurns size equals: 2.
 self assert: turn allDelegatedSessions size equals: 1.
 self assert: turn assistantMessage workSummary equals: '1 agent · Worker'.
 self idle: child.
 GtLACPMessagePresentationExamples new text: 'Worker tasks are complete' id: 'summary-last-progress' in: root.
 GtLACPMessagePresentationExamples new text: 'Final answer' id: 'summary-final-answer' in: root.
 root connection transport receive: { 'jsonrpc' -> '2.0'. 'id' -> turn request id.
  'result' -> { 'stopReason' -> 'end_turn' } asDictionary } asDictionary.
 self assert: turn assistantMessage workSummary equals: '1 agent · Worker tasks are complete'.
 root prompt: 'Independent task'.
 self assert: root currentTurn allDelegatedSessions isEmpty.
 self assert: turn allDelegatedSessions size equals: 1.
 ^ root
]

{ #category : #examples }
GtLACPSubagentExamples >> workSummaryDisplayed [
 <gtExample>
 | root scripter child nested |
 root := self workSummaryTracksLatestActivity.
 scripter := BlScripter new extent: 1100 @ 700; model: root; element: root asElement; yourself.
 scripter assertStep: [ :step | step id: #'acp-work-summary';
  value: [ :line | line children collect: [ :label | label text asString ] as: Array ] equals: [ #('3 agents' '2 tools' 'Test worker') ] ].
 scripter doStep: [ :step | step block: [
  GtLACPMessagePresentationExamples new text: 'The review is now running' id: 'summary-live-comment' in: root ] ].
 scripter assertStep: [ :step | step id: #'acp-work-summary';
  value: [ :line | line children collect: [ :label | label text asString ] as: Array ] equals: [ #('3 agents' '2 tools' 'The review is now running') ] ].
 child := root childSessions first.
 scripter doStep: [ :step | step block: [
  GtLACPMessagePresentationExamples new text: 'The class is ready' id: 'summary-child-comment' in: child ] ].
 scripter assertStep: [ :step | step id: #'acp-work-summary-text';
  value: [ :label | label text asString ] equals: [ 'Implementation worker: The class is ready' ] ].
 nested := child childSessions first.
 scripter doStep: [ :step | step block: [
  self update: { 'sessionUpdate' -> 'tool_call'. 'toolCallId' -> 'summary-nested-tool'.
   'title' -> 'Inspect protocol'. 'status' -> 'in_progress' } asDictionary for: nested ] ].
 scripter assertStep: [ :step | step id: #'acp-work-summary-text';
  value: [ :label | label text asString ] equals: [ 'Review worker: Inspect protocol' ] ].
 scripter assertStep: [ :step | step id: #'acp-work-summary-count-2';
  value: [ :label | label text asString ] equals: [ '3 tools' ] ].
 GtLACPSessionExamples new assertNoRenderingErrorsIn: scripter.
 ^ scripter
]

{ #category : #examples }
GtLACPSubagentExamples >> workSummaryNamesDelegatedActivity [
 <gtExample>
 | root child nested |
 root := self workSummaryTracksLatestActivity.
 child := root childSessions first.
 nested := child childSessions first.
 GtLACPMessagePresentationExamples new text: 'Checking the class' id: 'summary-child-check' in: child.
 self assert: root currentTurn assistantMessage workSummaryDetails equals: 'Implementation worker: Checking the class'.
 self assert: child currentTurn assistantMessage workSummaryDetails equals: 'Checking the class'.
 self update: { 'sessionUpdate' -> 'tool_call'. 'toolCallId' -> 'summary-prefixed-tool'.
  'title' -> 'Inspect protocol'. 'status' -> 'in_progress' } asDictionary for: nested.
 self assert: root currentTurn assistantMessage workSummaryDetails equals: 'Review worker: Inspect protocol'.
 self assert: child currentTurn assistantMessage workSummaryDetails equals: 'Review worker: Inspect protocol'.
 self assert: nested currentTurn assistantMessage workSummaryDetails equals: 'Inspect protocol'.
 GtLACPMessagePresentationExamples new text: 'Combining the results' id: 'summary-parent-combine' in: root.
 self assert: root currentTurn assistantMessage workSummaryDetails equals: 'Combining the results'.
 ^ root
]

{ #category : #examples }
GtLACPSubagentExamples >> workSummaryTracksLatestActivity [
 <gtExample>
 | root turn child nested |
 root := GtLACPExamples new session.
 turn := root prompt: 'Track work'.
 GtLACPMessagePresentationExamples new text: 'Planning the work' id: 'summary-comment-1' in: root.
 self assert: turn assistantMessage workSummary equals: 'Planning the work'.
 child := self announce: 'summary-worker' title: 'Implementation worker' in: root.
 self assert: turn assistantMessage workSummary equals: '1 agent · Implementation worker'.
 self update: { 'sessionUpdate' -> 'tool_call'. 'toolCallId' -> 'summary-parent-tool'.
  'title' -> 'Inspect files'. 'status' -> 'in_progress' } asDictionary for: root.
 self assert: turn assistantMessage workSummary equals: '1 agent · 1 tool · Inspect files'.
 self update: { 'sessionUpdate' -> 'tool_call'. 'toolCallId' -> 'summary-child-tool'.
  'title' -> 'Read class'. 'status' -> 'completed' } asDictionary for: child.
 self assert: turn assistantMessage workSummary equals: '1 agent · 2 tools · Implementation worker: Read class'.
 GtLACPMessagePresentationExamples new text: 'The class is ready for review' id: 'summary-comment-2' in: root.
 self assert: turn assistantMessage workSummary equals: '1 agent · 2 tools · The class is ready for review'.
 self update: { 'sessionUpdate' -> 'tool_call_update'. 'toolCallId' -> 'summary-parent-tool'.
  'status' -> 'completed' } asDictionary for: root.
 self assert: turn assistantMessage workSummary equals: '1 agent · 2 tools · Inspect files'.
 nested := self announce: 'summary-nested-worker' title: 'Review worker' in: child.
 self assert: turn assistantMessage workSummary equals: '2 agents · 2 tools · Review worker'.
 self announce: 'summary-test-worker' title: 'Test worker' in: root.
 self assert: turn assistantMessage workSummary equals: '3 agents · 2 tools · Test worker'.
 self assert: nested currentTurn parentTurn == child currentTurn.
 ^ root
]
