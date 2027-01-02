"
I test the sessions a stored session's tool moves through ({{gtClass:GtLStoredSessionNavigation}}) and its sidebar ({{gtClass:GtLStoredSessionNavigationElement}}), on the stores of my superclass {{gtClass:GtLStoredSessionToolFixtures}}. They cover:
- the navigation of a session listed by a store is that store ({{gtMethod:GtLStoredSessionNavigationExamples>>#navigationListsTheSessionsOfTheStore}}); a session that was looked up moves through a store of its own of that folder, Claude Code and Codex ({{gtMethod:GtLStoredSessionNavigationExamples>>#lookedUpSessionsBrowseAStoreOfTheirFolder}}); a session in no store's folder has none ({{gtMethod:GtLStoredSessionNavigationExamples>>#sessionWithoutAFolderHasNoNavigation}})
- This folder shows the sessions of the shown session's project folder ({{gtMethod:GtLStoredSessionNavigationExamples>>#thisFolderShowsTheSessionsOfTheShownSessionsFolder}}), and follows the tool to a session of another folder ({{gtMethod:GtLStoredSessionNavigationExamples>>#thisFolderFollowsTheToolToAnotherFolder}})
- a row cuts a long title with an ellipsis ({{gtMethod:GtLStoredSessionNavigationExamples>>#longTitlesEndWithAnEllipsis}})
- a list asked for while the store is read waits for the read: it is the whole store ({{gtMethod:GtLStoredSessionNavigationExamples>>#aListAskedForDuringAReadIsTheWholeStore}}); a list that failed shows the error, and Refresh shows the list again ({{gtMethod:GtLStoredSessionNavigationExamples>>#aFailedListShowsTheListAgainAfterRefresh}})
- the searches find sessions by title, folder, id, time, agent and first prompt, and read no conversation ({{gtMethod:GtLStoredSessionNavigationExamples>>#searchesReadNoConversation}}); the time they match is the one the sidebar shows ({{gtMethod:GtLStoredSessionNavigationExamples>>#theSearchFindsTheTimeTheSidebarShows}})
- a click on a session in the sidebar shows it in the tool, in place; the selection follows the tool ({{gtMethod:GtLStoredSessionNavigationExamples>>#clickSwitchesTheSessionInPlace}})

{{gtExample:GtLStoredSessionNavigationExamples>>#clickSwitchesTheSessionInPlace|codeExpanded=false|previewExpanded=true|previewHeight=400}}
"
Class {
	#name : #GtLStoredSessionNavigationExamples,
	#superclass : #GtLStoredSessionToolFixtures,
	#category : #'Gt4Llm-AgentSessions-UI-Examples-Tool'
}

{ #category : #examples }
GtLStoredSessionNavigationExamples >> aFailedListShowsTheListAgainAfterRefresh [
	"When the sessions cannot be listed, the sidebar shows the error in the place of the list; Refresh lists them again and shows the list."

	<gtExample>
	<return: #BlScripter>
	| aStore aScripter aNavigationElement |
	aStore := self conversationStore.
	aScripter := self detailedScripterOnToolOf: (aStore sessionWithId: 'look').
	aNavigationElement := aScripter element navigationElement.
	aStore failNextList.
	aScripter click
		// #'stored-session-navigation-refresh';
		play.
	self
		waitFor: [ aStore failsNextList not
				and: [ aNavigationElement list isAttachedToSceneGraph not ] ]
		in: aScripter.
	self assert: aNavigationElement list isAttachedToSceneGraph not.
	aScripter click
		// #'stored-session-navigation-refresh';
		play.
	self waitFor: [ aNavigationElement list isAttachedToSceneGraph ] in: aScripter.
	self assert: aNavigationElement list isAttachedToSceneGraph.
	self
		assert: (self sessionIdsIn: aNavigationElement)
		equals: #('look' 'read' 'other').
	^ aScripter
]

{ #category : #examples }
GtLStoredSessionNavigationExamples >> aListAskedForDuringAReadIsTheWholeStore [
	"A list of the sessions asked for while the store's first read runs waits for that read: it is the whole store, not the part read so far."

	<gtExample>
	<return: #GtLStoredSessionNavigation>
	| aStore aNavigation aGate theLists aDeadline |
	aStore := GtLCountingClaudeCodeSessionStore on: self conversationRoot.
	aNavigation := GtLStoredSessionNavigation
			store: aStore
			session: (self conversationStore sessionWithId: 'look').
	aGate := Semaphore new.
	aStore readGate: aGate.
	theLists := OrderedCollection new.
	[ theLists add: aNavigation sessions ] forkAt: Processor activePriority + 1.
	[ theLists add: aNavigation sessions ] forkAt: Processor activePriority + 1.
	aGate signal.
	aDeadline := Time millisecondClockValue + 5000.
	[ theLists size = 2 or: [ Time millisecondClockValue > aDeadline ] ]
		whileFalse: [ (Delay forMilliseconds: 10) wait ].
	self assert: (theLists collect: [ :each | each size ]) asArray equals: #(3 3).
	^ aNavigation
]

{ #category : #support }
GtLStoredSessionNavigationExamples >> assertCandidates: theIds in: aScripter [
	| aCandidates |
	aCandidates := [ :aSpotter | 
		((aSpotter query // GtStreamingSpotterCandidateElement) all
			collect: [ :anElement | anElement candidate item sessionId ]) asSet ].
	aScripter wait
		onSpaceRoot;
		// GtStreamingSpotterElement;
		forElementCondition: [ :aSpotter | (aCandidates value: aSpotter) = theIds asSet ]
			timeout: 5 seconds;
		play.
	aScripter assert
		onSpaceRoot;
		// GtStreamingSpotterElement;
		value: [ :aSpotter | aCandidates value: aSpotter ] equals: theIds asSet;
		play
]

{ #category : #examples }
GtLStoredSessionNavigationExamples >> clickSwitchesTheSessionInPlace [
	"A click on another session in the sidebar shows it in the tool, in place, and the sidebar selects it; switching the tool otherwise moves the selection too."

	<gtExample>
	<return: #BlScripter>
	| aStore aScripter aToolElement |
	aStore := self conversationStore.
	aScripter := self detailedScripterOnToolOf: (aStore sessionWithId: 'look').
	aToolElement := aScripter element.
	self
		assert: aToolElement navigationElement list selectedIndices asArray
		equals: #(1).
	aScripter click
		// #'stored-session-navigation-list';
		// BrLabel;
		@ [ :aLabel | aLabel text asString = 'Reading files' ];
		play.
	self waitForChatOf: aToolElement in: aScripter.
	self assert: aToolElement storedSession == (aStore sessionWithId: 'read').
	self
		assert: (aToolElement query // #'stored-session-title') anyOne text asString
		equals: 'Reading files'.
	self
		assert: aToolElement navigationElement list selectedIndices asArray
		equals: #(2).
	aToolElement switchToSession: (aStore sessionWithId: 'other').
	self waitForChatOf: aToolElement in: aScripter.
	self
		assert: aToolElement navigationElement list selectedIndices asArray
		equals: #(3).
	^ aScripter
]

{ #category : #examples }
GtLStoredSessionNavigationExamples >> longTitlesEndWithAnEllipsis [
	"A row cuts a title longer than the title limit with an ellipsis, so that it does not run into the time beside it."

	<gtExample>
	<return: #BlScripter>
	| aRoot theRecords aFile aStore aScripter aLimit |
	aRoot := self conversationRoot.
	theRecords := GtLSessionFixtures new claudeRecords
			collect: [ :aRecord | 
				aRecord copy
					at: 'sessionId' put: 'long';
					yourself ].
	theRecords first at: 'cwd' put: '/tmp/p'.
	theRecords last
		at: 'aiTitle'
		put: 'A title long enough to run into the time of its row'.
	aFile := aRoot / 'projects' / '-tmp-p' / 'long.jsonl'.
	self writeRecords: theRecords to: aFile.
	self
		modificationTime: (DateAndTime fromString: '2026-12-04T10:00:00Z')
		forFile: aFile.
	aStore := (GtLCountingClaudeCodeSessionStore on: aRoot) read.
	aScripter := self detailedScripterOnToolOf: (aStore sessionWithId: 'look').
	aLimit := aScripter element navigationElement titleLimit.
	self
		assert: ((aScripter element navigationElement query // BrLabel) all
				anySatisfy: [ :each | 
					each text asString
						= (('A title long enough to run into the time of its row' first: aLimit) , '…') ]).
	^ aScripter
]

{ #category : #examples }
GtLStoredSessionNavigationExamples >> lookedUpSessionsBrowseAStoreOfTheirFolder [
	"A Claude Code session made on its file, and a Codex thread looked up by its id, belong to a store that has not read its folder. Their navigation moves through a store of its own of that folder, read when its sessions are first asked for; the session's own store is left as it is."

	<gtExample>
	<return: #GtLStoredSessionNavigation>
	| aRoot aSession aNavigation aCodexSession aCodexNavigation |
	aRoot := self conversationRoot.
	aSession := GtLClaudeCodeStoredSession
			on: aRoot / 'projects' / '-tmp-p' / 'look.jsonl'.
	aNavigation := GtLStoredSessionNavigation forSession: aSession.
	self assert: aNavigation store ~~ aSession store.
	self assert: aNavigation store rootDirectory equals: aRoot.
	self assert: aNavigation store hasRead not.
	self
		assert: (aNavigation sessions collect: [ :each | each sessionId ]) asArray
		equals: #('look' 'read' 'other').
	self assert: aSession store hasRead not.
	aCodexSession := (GtLCodexSessionStore on: self codexRoot)
			storedSessionWithId: self firstId
			ifAbsent: [ nil ].
	aCodexNavigation := GtLStoredSessionNavigation forSession: aCodexSession.
	self assert: aCodexNavigation store ~~ aCodexSession store.
	self
		assert: ((aCodexNavigation sessions collect: [ :each | each sessionId ])
				includesAll: {self firstId.
						self secondId}).
	^ aNavigation
]

{ #category : #examples }
GtLStoredSessionNavigationExamples >> navigationListsTheSessionsOfTheStore [
	"A session that its store listed moves through that store's sessions, newest first; nothing more is read."

	<gtExample>
	<return: #GtLStoredSessionNavigation>
	| aStore aNavigation |
	aStore := self conversationStore.
	aNavigation := GtLStoredSessionNavigation
			forSession: (aStore sessionWithId: 'look').
	self assert: aNavigation store == aStore.
	self
		assert: (aNavigation sessions collect: [ :each | each sessionId ]) asArray
		equals: #('look' 'read' 'other').
	self assert: (aStore sessions allSatisfy: [ :each | each readCount = 0 ]).
	^ aNavigation
]

{ #category : #support }
GtLStoredSessionNavigationExamples >> search: aString in: aScripter [
	aScripter do
		onSpaceRoot;
		// GtStreamingSpotterElement;
		action: [ :anElement | anElement spotter currentStep searchQuery: aString ];
		play
]

{ #category : #examples }
GtLStoredSessionNavigationExamples >> searchesReadNoConversation [
	"The search button of the sidebar searches the sessions of the store. Sessions matches the title, the project folder, the id, the time and the agent of a session; First prompts matches the first line of its first prompt. Neither reads a conversation, and neither does the preview of a session found, which reads no line either: only the session the tool shows has been read. A session found shows in the tool, in place."

	<gtExample>
	<return: #BlScripter>
	| aStore aScripter aToolElement aLineCounts |
	aStore := self conversationStore.
	aScripter := self detailedScripterOnToolOf: (aStore sessionWithId: 'look').
	aToolElement := aScripter element.
	aScripter click
		// #'stored-session-navigation-search';
		play.
	self search: 'looking around' in: aScripter.
	self assertCandidates: #('look') in: aScripter.
	self search: (aStore sessionWithId: 'other') directory fullName in: aScripter.
	self assertCandidates: #('other') in: aScripter.
	aLineCounts := aStore sessions collect: [ :each | each linesRead ].
	aScripter wait
		onSpaceRoot;
		forElementCondition: [ :aRoot | 
				(aRoot query // BrLabel) all
					anySatisfy: [ :each | each text asString = 'other' ] ]
			timeout: 5 seconds;
		play.
	self
		assert: (aStore sessions collect: [ :each | each linesRead ])
		equals: aLineCounts.
	self search: 'Look around.' in: aScripter.
	self assertCandidates: #('look') in: aScripter.
	self search: 'Read the file' in: aScripter.
	self assertCandidates: #('read' 'other') in: aScripter.
	self
		assert: ((aStore sessions reject: [ :each | each sessionId = 'look' ])
				allSatisfy: [ :each | 
					each readCount = 0
						and: [ each hasRawBytes not and: [ each hasParsedRecords not ] ] ]).
	self assert: (aStore sessionWithId: 'look') readCount equals: 1.
	aScripter doubleClick
		onSpaceRoot;
		// GtStreamingSpotterCandidateElement;
		@ [ :anElement | anElement candidate item sessionId = 'other' ];
		play.
	self waitForChatOf: aToolElement in: aScripter.
	self assert: aToolElement storedSession == (aStore sessionWithId: 'other').
	self
		assert: aToolElement navigationElement list selectedIndices asArray
		equals: #(3).
	^ aScripter
]

{ #category : #examples }
GtLStoredSessionNavigationExamples >> sessionWithoutAFolderHasNoNavigation [
	"A session file outside any store's folder belongs to a store without a root: there are no sessions to move through, and the tool, detailed, shows its chat alone."

	<gtExample>
	<return: #BlScripter>
	| aFile aSession aScripter |
	aFile := FileSystem memory root / 'loose.jsonl'.
	self writeRecords: GtLSessionFixtures new claudeRecords to: aFile.
	aSession := GtLClaudeCodeStoredSession on: aFile.
	self assert: (GtLStoredSessionNavigation forSession: aSession) isNil.
	aScripter := self scripterOnToolOf: aSession.
	aScripter element states addState: GtPhlowToolDetailState detailed.
	aScripter pulseUntilReady.
	self
		assert: (aScripter element query // #'stored-session-navigation') all isEmpty.
	^ aScripter
]

{ #category : #examples }
GtLStoredSessionNavigationExamples >> theSearchFindsTheTimeTheSidebarShows [
	"The time a row of the sidebar shows, in local time, is the time the Sessions search matches."

	<gtExample>
	<return: #BlScripter>
	| aStore aScripter aTime |
	aStore := self conversationStore.
	aScripter := self detailedScripterOnToolOf: (aStore sessionWithId: 'look').
	aTime := (aStore sessionWithId: 'read') timeText.
	self
		assert: aTime
		equals: (aStore sessionWithId: 'read') updatedAt asLocal printToMinute.
	self
		assert: ((aScripter element navigationElement query // BrLabel) all
				anySatisfy: [ :each | each text asString = aTime ]).
	aScripter click
		// #'stored-session-navigation-search';
		play.
	self search: aTime in: aScripter.
	self assertCandidates: #('read') in: aScripter.
	^ aScripter
]

{ #category : #examples }
GtLStoredSessionNavigationExamples >> thisFolderFollowsTheToolToAnotherFolder [
	"With This folder on, a switch to a session of another project folder lists the sessions of that folder, with the session selected."

	<gtExample>
	<return: #BlScripter>
	| aStore aScripter aNavigationElement |
	aStore := self conversationStore.
	aScripter := self detailedScripterOnToolOf: (aStore sessionWithId: 'look').
	aNavigationElement := aScripter element navigationElement.
	aScripter click
		// #'stored-session-navigation-folder';
		play.
	self
		waitFor: [ (self sessionIdsIn: aNavigationElement) = #('look' 'read') ]
		in: aScripter.
	aScripter element switchToSession: (aStore sessionWithId: 'other').
	self waitForChatOf: aScripter element in: aScripter.
	self
		waitFor: [ (self sessionIdsIn: aNavigationElement) = #('other') ]
		in: aScripter.
	self assert: (self sessionIdsIn: aNavigationElement) equals: #('other').
	self assert: aNavigationElement list selectedIndices asArray equals: #(1).
	^ aScripter
]

{ #category : #examples }
GtLStoredSessionNavigationExamples >> thisFolderShowsTheSessionsOfTheShownSessionsFolder [
	"This folder shows only the sessions of the shown session's project folder, read from the store's sessions."

	<gtExample>
	<return: #BlScripter>
	| aScripter aNavigationElement |
	aScripter := self
			detailedScripterOnToolOf: (self conversationStore sessionWithId: 'look').
	aNavigationElement := aScripter element navigationElement.
	self assert: aNavigationElement list items size equals: 3.
	aScripter click
		// #'stored-session-navigation-folder';
		play.
	self
		waitFor: [ (self sessionIdsIn: aNavigationElement) = #('look' 'read') ]
		in: aScripter.
	self assert: aScripter element navigation folderOnly.
	self assert: (self sessionIdsIn: aNavigationElement) equals: #('look' 'read').
	^ aScripter
]
