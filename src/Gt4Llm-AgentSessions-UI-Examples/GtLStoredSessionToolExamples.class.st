"
I test the tool that shows a stored session ({{gtClass:GtLStoredSessionTool}}), on the store of my superclass {{gtClass:GtLStoredSessionToolFixtures}}. They cover:
- a stored session with a conversation file opens on the tool, its plain views next; the chat is read in the background and shown in tabs ({{gtMethod:GtLStoredSessionToolExamples>>#storedSessionOpensOnTheSessionTool}})
- a session without a conversation file opens on its plain views ({{gtMethod:GtLStoredSessionToolExamples>>#sessionWithoutAConversationFileOpensOnItsPlainViews}}); one whose file cannot be opened says why in the place of the chat ({{gtMethod:GtLStoredSessionToolExamples>>#aFileThatCannotBeOpenedShowsWhy}})
- a Codex thread opens on the same tool, its repeated answer shown once ({{gtMethod:GtLStoredSessionToolExamples>>#codexSessionOpensOnItsChat}})
- the toolbar has the session's own actions and Refresh, which reads the file again ({{gtMethod:GtLStoredSessionToolExamples>>#toolbarHasTheSessionActionsAndRefresh}})
- switching to another session shows it in place, as the tool's object, and forgets what the detail views read of the session before ({{gtMethod:GtLStoredSessionToolExamples>>#switchingShowsAnotherSessionInPlace}}), also while the conversation before is still read ({{gtMethod:GtLStoredSessionToolExamples>>#switchingWhileAReadRunsShowsTheSessionSwitchedTo}}); the session switched to is prepared as the first one was ({{gtMethod:GtLStoredSessionToolExamples>>#aSwitchedToSessionIsPreparedAsTheFirstWas}}), and so is each session the viewer opens: a sub-agent's, its parent ({{gtMethod:GtLStoredSessionToolExamples>>#sessionsOpenedFromTheViewerArePrepared}})
- a sub-agent's session links to the session that started it ({{gtMethod:GtLStoredSessionToolExamples>>#subagentLinksToItsParent}}); a Codex child thread is in the Sub-agents tab of its thread ({{gtMethod:GtLStoredSessionToolExamples>>#codexChildThreadIsInTheSubagentsTab}})
- the Chat tab's Left branches toggle leaves the other tabs as they were ({{gtMethod:GtLStoredSessionToolExamples>>#theChatToggleLeavesTheOtherTabsAsTheyWere}})
- maximizing the pane of a stored session's inspector shows the navigation beside the chat ({{gtMethod:GtLStoredSessionToolExamples>>#maximizedPaneShowsTheNavigation}})

{{gtExample:GtLStoredSessionToolExamples>>#storedSessionOpensOnTheSessionTool|codeExpanded=false|previewExpanded=true|previewHeight=450}}
"
Class {
	#name : #GtLStoredSessionToolExamples,
	#superclass : #GtLStoredSessionToolFixtures,
	#category : #'Gt4Llm-AgentSessions-UI-Examples-Tool'
}

{ #category : #examples }
GtLStoredSessionToolExamples >> aFileThatCannotBeOpenedShowsWhy [
	"A session whose file cannot be opened shows, in the place of the chat, one line that says so; the toolbar is there, to read the file again."

	<gtExample>
	<return: #BlScripter>
	| aScripter aReason |
	aScripter := self
			scripterOnToolOf: (GtLClaudeCodeStoredSession
					on: (GtLSessionFixtures new
							unopenableFileWithRecords: GtLSessionFixtures new claudeRecords)).
	aReason := (aScripter element query // #'session-chat-empty-reason') anyOne.
	self assert: aReason visibility isVisible.
	self assert: aReason text asString equals: 'The file cannot be opened or read'.
	self
		assert: (aScripter element query // #'stored-session-refresh') all size
		equals: 1.
	^ aScripter
]

{ #category : #examples }
GtLStoredSessionToolExamples >> aSwitchedToSessionIsPreparedAsTheFirstWas [
	"A consumer that prepared the session it opened gives it a block that prepares a session shown in its place: a switch prepares the session switched to with that block and hands it the block."

	<gtExample>
	<return: #BlScripter>
	| aStore aFirst anOther aScripter |
	aStore := self conversationStore.
	aFirst := aStore sessionWithId: 'look'.
	aFirst
		sessionPreparation: [ :aSession | aSession propertyAt: #preparedForExample put: true ].
	anOther := aStore sessionWithId: 'read'.
	aScripter := self scripterOnToolOf: aFirst.
	self assert: (anOther propertyAt: #preparedForExample ifAbsent: [ false ]) not.
	aScripter element switchToSession: anOther.
	self waitForChatOf: aScripter element in: aScripter.
	self assert: (anOther propertyAt: #preparedForExample ifAbsent: [ false ]).
	self assert: anOther sessionPreparation == aFirst sessionPreparation.
	^ aScripter
]

{ #category : #examples }
GtLStoredSessionToolExamples >> codexChildThreadIsInTheSubagentsTab [
	"Codex writes a sub-agent as a thread of its own whose session_meta names its parent thread: the Sub-agents tab of the parent thread lists it, not a call."

	<gtExample>
	<return: #BlScripter>
	| aRoot theRecords aStore aSession aChild aScripter |
	aRoot := self codexConversationRoot.
	theRecords := GtLSessionFixtures new codexRecords.
	(theRecords first at: 'payload')
		at: 'id' put: 'codex-child';
		at: 'cwd' put: '/tmp/p';
		at: 'source'
			put: {'subagent'
						-> {'thread_spawn'
									-> {'parent_thread_id' -> 'codex-p'.
											'agent_path' -> '/root/check'} asDictionary} asDictionary}
					asDictionary.
	self
		writeRecords: theRecords
		to: aRoot / 'sessions' / '2026' / '12' / '02'
				/ 'rollout-2026-12-02T09-00-00-codex-child.jsonl'.
	aStore := (GtLCodexSessionStore on: aRoot) read.
	aSession := aStore sessionWithId: 'codex-p'.
	aChild := aStore sessionWithId: 'codex-child'.
	aScripter := self scripterOnToolOf: aSession.
	self assert: aScripter element chat subagents asArray equals: {aChild}.
	self
		assert: (aScripter element chat toolCalls allSatisfy: [ :each | each subagents isEmpty ]).
	aScripter click
		// BrTab;
		@ [ :aTab | aTab label asString = 'Sub-agents' ];
		play.
	self
		waitFor: [ (aScripter element query // BrColumnedList) all
				anySatisfy: [ :each | each items asArray = {aChild} ] ]
		in: aScripter.
	self
		assert: ((aScripter element query // BrColumnedList) all
				anySatisfy: [ :each | each items asArray = {aChild} ]).
	^ aScripter
]

{ #category : #examples }
GtLStoredSessionToolExamples >> codexSessionOpensOnItsChat [
	"A Codex thread opens on the same tool: its chat shows the answer that Codex records more than once a single time, and the tool, maximized, moves through the threads of its store."

	<gtExample>
	<return: #BlScripter>
	| aStore aSession aScripter aToolElement |
	aStore := (GtLCodexSessionStore on: self codexConversationRoot) read.
	aSession := aStore sessionWithId: 'codex-p'.
	aScripter := self detailedScripterOnToolOf: aSession.
	aToolElement := aScripter element.
	self
		assert: (aToolElement query // #'stored-session-title') anyOne text asString
		equals: 'List the files.'.
	self
		assert: ((aToolElement query // #'session-chat-answer') all
				collect: [ :each | each text asString ]) asArray
		equals: #('Two files.').
	self
		assert: (aToolElement navigationElement list items collect: [ :each | each sessionId ])
				asArray
		equals: #('codex-p' 'codex-q').
	^ aScripter
]

{ #category : #examples }
GtLStoredSessionToolExamples >> maximizedPaneShowsTheNavigation [
	"Maximizing the pane of a stored session's inspector puts its tool in the detailed state: the navigation shows beside the chat, with the sessions of the store and the shown one selected. Minimizing hides it."

	<gtExample>
	<return: #BlScripter>
	| aSession aPager aScripter aToolElement |
	aSession := self conversationStore sessionWithId: 'look'.
	aPager := GtTreePager createWrappedOn: aSession gtDefaultInspectorTool.
	aScripter := BlScripter new
			extent: 1300 @ 700;
			element: aPager;
			yourself.
	aScripter pulseUntilReady.
	aToolElement := (aPager query // GtLStoredSessionToolElement) anyOne.
	self waitForChatOf: aToolElement in: aScripter.
	self assert: (aToolElement query // #'stored-session-navigation') all isEmpty.
	aScripter
		doStep: [ :aStep | 
			aStep
				block: [ (aPager query // GtTreePagerPaneElement) anyOne showMaximizeButton ] ].
	aScripter click
		// #'tree-pager--maximize-pane-button';
		play.
	self
		waitFor: [ aToolElement navigationElement notNil
				and: [ aToolElement navigationElement list items notEmpty ] ]
		in: aScripter.
	self
		assert: (aToolElement query // #'stored-session-navigation') anyOne isNotNil.
	self
		assert: (aToolElement navigationElement list items collect: [ :each | each sessionId ])
				asArray
		equals: #('look' 'read' 'other').
	self
		assert: aToolElement navigationElement list selectedIndices asArray
		equals: #(1).
	aScripter click
		// BrButton;
		@ [ :aButton | aButton label asString = 'Minimize pane' ];
		play.
	self
		assert: (aToolElement query // #'stored-session-navigation-host') anyOne visibility
		equals: BlVisibility gone.
	^ aScripter
]

{ #category : #examples }
GtLStoredSessionToolExamples >> sessionWithoutAConversationFileOpensOnItsPlainViews [
	"A Codex thread known only from its index has no conversation file to read: it opens on its plain inspector views alone."

	<gtExample>
	<return: #GtLCodexStoredSession>
	| aSession |
	aSession := self codexStore sessionWithId: self secondId.
	self assert: aSession hasConversationFile not.
	self
		assert: aSession gtDefaultInspectorTool class
		equals: Object new gtDefaultInspectorTool class.
	^ aSession
]

{ #category : #examples }
GtLStoredSessionToolExamples >> sessionsOpenedFromTheViewerArePrepared [
	"A prepared session prepares each stored session its viewer opens with the same block, which it hands on: the sub-agent of a call's Sub-agent button, of the Sub-agents tab, and the parent a sub-agent links to."

	<gtExample>
	<return: #BlScripter>
	| aSession aPreparation isPrepared aScripter aSpawned aSubagent anOpener |
	aSession := GtLSessionFixtures new nestedSubagentStore sessionWithId: 's'.
	aPreparation := [ :each | each propertyAt: #preparedForExample put: true ].
	isPrepared := [ :each | 
		(each propertyAt: #preparedForExample ifAbsent: [ false ])
			and: [ each sessionPreparation == aPreparation ] ].
	aSession sessionPreparation: aPreparation.
	aScripter := self scripterOnToolOf: aSession.
	anOpener := GtLSessionChatElementExamples new.
	anOpener expandWorkOfTurn: 1 in: aScripter.
	aSpawned := anOpener
			spawnedBy: [ aScripter click
					// #'session-chat-subagent';
					@ 1;
					play ]
			in: aScripter.
	self assert: aSpawned agentId equals: 'a1'.
	self assert: (isPrepared value: aSpawned).
	aSubagent := aScripter element chat subagents
			detect: [ :each | each agentId = 'a2' ].
	self assert: (isPrepared value: aSubagent) not.
	self assert: (aScripter element chat prepared: aSubagent) == aSubagent.
	self assert: (isPrepared value: aSubagent).
	aScripter := self scripterOnToolOf: aSpawned.
	aSpawned := anOpener
			spawnedBy: [ aScripter click
					// #'stored-session-parent';
					play ]
			in: aScripter.
	self assert: aSpawned sessionId equals: 's'.
	self assert: (isPrepared value: aSpawned).
	^ aScripter
]

{ #category : #examples }
GtLStoredSessionToolExamples >> storedSessionOpensOnTheSessionTool [
	"Inspecting a stored session with a conversation file opens it on the session tool, its plain inspector views next. The tool reads the conversation in the background and shows its chat with the Chat, Turns and Tool calls tabs; a session that started sub-agents has a Sub-agents tab too."

	<gtExample>
	<return: #BlScripter>
	| aSession aScripter aToolElement |
	aSession := self conversationStore sessionWithId: 'look'.
	self
		assert: (aSession gtDefaultInspectorTool tools collect: [ :each | each class ]) first
		equals: GtLStoredSessionTool.
	aScripter := self scripterOnInspectorOf: aSession.
	aToolElement := (aScripter element query // GtLStoredSessionToolElement) anyOne.
	self assert: aToolElement storedSession == aSession.
	self
		assert: (aToolElement query // #'stored-session-title') anyOne text asString
		equals: 'Looking around'.
	self
		assert: ((aToolElement query // BrTab) all collect: [ :each | each label asString ])
				asArray
		equals: #('Chat' 'Turns' 'Tool calls').
	self
		assert: (aToolElement query // GtLSessionChatTurnElement) all size
		equals: 3.
	self assert: aSession readCount equals: 1.
	^ aScripter
]

{ #category : #examples }
GtLStoredSessionToolExamples >> subagentLinksToItsParent [
	"A sub-agent's own file opens on its own chat; its header links to the session whose call started it."

	<gtExample>
	<return: #BlScripter>
	| aSession aSubagent aScripter |
	aSession := GtLSessionFixtures new nestedSubagentStore sessionWithId: 's'.
	aSubagent := aSession subagentSessions detect: [ :each | each agentId = 'a1' ].
	aScripter := self scripterOnToolOf: aSubagent.
	self
		assert: (aScripter element query // #'stored-session-parent') anyOne label asString
		equals: 'Sub-agent of ' , aSession title.
	self
		assert: (aScripter element query // GtLSessionChatTurnElement) all size
		equals: 1.
	^ aScripter
]

{ #category : #examples }
GtLStoredSessionToolExamples >> switchingShowsAnotherSessionInPlace [
	"Switching shows another session in the same tool: its title and chat, as the tool's object, which the inspector beside it follows. What the detail views of the session before read is forgotten, and its chat is dropped."

	<gtExample>
	<return: #BlScripter>
	| aStore aSession anOther aScripter aToolElement aWished |
	aStore := self conversationStore.
	aSession := aStore sessionWithId: 'look'.
	anOther := aStore sessionWithId: 'read'.
	aScripter := self scripterOnInspectorOf: aSession.
	aToolElement := (aScripter element query // GtLStoredSessionToolElement) anyOne.
	aSession allRecords.
	self assert: aSession hasParsedRecords.
	aToolElement
		when: GtPhlowToolObjectChangeWish
		do: [ :aWish | aWished := aWish object ].
	aToolElement switchToSession: anOther.
	self waitForChatOf: aToolElement in: aScripter.
	self assert: aWished == anOther.
	self assert: aToolElement storedSession == anOther.
	self assert: aToolElement phlow entity storedSession == anOther.
	self assert: aToolElement chat storedSession == anOther.
	self
		assert: (aToolElement query // #'stored-session-title') anyOne text asString
		equals: 'Reading files'.
	self assert: aSession hasParsedRecords not.
	^ aScripter
]

{ #category : #examples }
GtLStoredSessionToolExamples >> switchingWhileAReadRunsShowsTheSessionSwitchedTo [
	"A switch while the conversation of the session before is still read shows the session switched to; the read before, once it goes on, does not replace it."

	<gtExample>
	<return: #BlScripter>
	| aStore aSlow anOther aGate aScripter aToolElement |
	aStore := self conversationStore.
	aScripter := self scripterOnToolOf: (aStore sessionWithId: 'read').
	aToolElement := aScripter element.
	aSlow := aStore sessionWithId: 'look'.
	anOther := aStore sessionWithId: 'other'.
	aGate := Semaphore new.
	aSlow readGate: aGate.
	[ aToolElement switchToSession: aSlow.
	aScripter pulse.
	self assert: aToolElement chat isNil.
	aToolElement switchToSession: anOther.
	self waitFor: [ aToolElement chat notNil ] pulsing: aScripter ]
		ensure: [ aGate signal ].
	self waitFor: [ aSlow readGate isNil ] pulsing: aScripter.
	aScripter pulseUntilReady.
	self assert: aToolElement storedSession == anOther.
	self assert: aToolElement chat storedSession == anOther.
	self
		assert: (aToolElement query // #'stored-session-title') anyOne text asString
		equals: 'Reading elsewhere'.
	^ aScripter
]

{ #category : #examples }
GtLStoredSessionToolExamples >> theChatToggleLeavesTheOtherTabsAsTheyWere [
	"The Left branches toggle of the Chat tab changes what that tab shows, not the tool's chat: the Turns tab shows the same turns after it, without the retried answer."

	<gtExample>
	<return: #BlScripter>
	| aSession aScripter aChat theTurns aChatElement aTurnsList |
	aSession := GtLSessionChatFixtures new
			storedSessionWithRecords: GtLSessionChatFixtures new realShapeRecords.
	aScripter := self scripterOnToolOf: aSession.
	aChat := aScripter element chat.
	theTurns := aChat turns asArray.
	aScripter click
		// BrTab;
		@ [ :aTab | aTab label asString = 'Chat' ];
		play.
	self
		waitFor: [ (aScripter element query // GtLSessionChatElement) all notEmpty ]
		in: aScripter.
	aChatElement := (aScripter element query // GtLSessionChatElement) anyOne.
	self assert: aChatElement chat == aChat.
	aChatElement showLeftBranches: true.
	aScripter pulseUntilReady.
	self assert: aChat includesLeftBranches not.
	aScripter click
		// BrTab;
		@ [ :aTab | aTab label asString = 'Turns' ];
		play.
	self
		waitFor: [ (aScripter element query // BrColumnedList) all notEmpty ]
		in: aScripter.
	aTurnsList := (aScripter element query // BrColumnedList) all first.
	self assert: aTurnsList items asArray equals: theTurns.
	self assert: aChat turns asArray equals: theTurns.
	self
		assert: (theTurns second answers collect: [ :each | each text ]) asArray
		equals: #('The agent found 3 files.').
	^ aScripter
]

{ #category : #examples }
GtLStoredSessionToolExamples >> toolbarHasTheSessionActionsAndRefresh [
	"The toolbar shows the session's own actions (here the Reads action of the counting session), none of those every object has, and Refresh, which reads the conversation again."

	<gtExample>
	<return: #BlScripter>
	| aSession aScripter aToolElement |
	aSession := self conversationStore sessionWithId: 'look'.
	aScripter := self scripterOnToolOf: aSession.
	aToolElement := aScripter element.
	self
		assert: (aToolElement query // #'counting-session-reads') all size
		equals: 1.
	self
		assert: (aToolElement sessionActions
				allSatisfy: [ :each | each definingMethod methodClass instanceSide includesBehavior: GtLStoredSession ]).
	self assert: aSession readCount equals: 1.
	aScripter click
		// #'stored-session-refresh';
		play.
	self waitForChatOf: aToolElement in: aScripter.
	self assert: aSession readCount equals: 2.
	^ aScripter
]
