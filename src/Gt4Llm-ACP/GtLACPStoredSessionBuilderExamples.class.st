"
I show {{gtPackage:Gt4Llm-ACP}} on the reading layer: a {{gtClass:GtLACPSession}} built from entries as claude-agent-acp replays it, Continue through the registry (resume, else load; Codex resume only), the clients a stored session makes (its root, its title, no store of their own).
"
Class {
	#name : #GtLACPStoredSessionBuilderExamples,
	#superclass : #GtLSessionFixtures,
	#category : #'Gt4Llm-ACP-Examples'
}

{ #category : #examples }
GtLACPStoredSessionBuilderExamples >> aSessionBuiltWithoutAClientShowsItsChat [
	"A session built from a stored session's entries has no client until Continue gives it one: its answers are labelled 'Agent', and its Chat lays out every message."

	<gtExample>
	| aSession anAnswer aScripter |
	aSession := self realShapeAcpSession.
	self assert: aSession client isNil.
	anAnswer := (aSession turns collect: [ :each | each assistantMessage ]) detect: [ :each | each notNil ].
	self assert: anAnswer chatLabel equals: 'Agent'.
	aScripter := BlScripter new
			extent: 1000 @ 800;
			element: aSession asElement;
			yourself.
	aScripter pulseUntilReady.
	GtLACPSessionExamples new assertNoRenderingErrorsIn: aScripter.
	^ aScripter
]

{ #category : #examples }
GtLACPStoredSessionBuilderExamples >> bashModeIsReplayedAsUserText [
	"A command the user ran in bash mode and its output are replayed as the user's text, as claude-agent-acp replays them; the prompts around them too."

	<gtExample>
	<return: #GtLACPSession>
	| aContent aSession theTexts |
	aContent := (GtLSessionEntryReader
			claudeCodeOn: (self fileWithRecords: self bashModeRecords)) readAll.
	aSession := GtLACPStoredSessionBuilder
			sessionFromEntries: aContent
			subagentsWithFiles: #()
			compaction: false.
	theTexts := (aSession turns flatCollect: [ :each | each messages ])
			collect: [ :each | each text ifNil: [ '' ] ].
	self
		assert: (theTexts
				anySatisfy: [ :each | each includesSubstring: '<bash-input>git status</bash-input>' ]).
	self
		assert: (theTexts
				anySatisfy: [ :each | each includesSubstring: 'On branch main, 3 files changed' ]).
	self
		assert: (theTexts
				anySatisfy: [ :each | each includesSubstring: 'Fix what git status shows.' ]).
	^ aSession
]

{ #category : #examples }
GtLACPStoredSessionBuilderExamples >> buildingAStoredSessionLeavesTheImageClockAlone [
	"While a stored session is built, its updates get their records' times in the building process only: another process that reads the ACP clock meanwhile (a live session stamping its own update) gets the current time, and the image's clock is the same one after the build."

	<gtExample>
	<return: #GtLACPSession>
	| aRecorded aDefault aSession anInside anOther aDone |
	aRecorded := DateAndTime year: 2020 month: 1 day: 1 hour: 0 minute: 0 second: 0 offset: Duration zero.
	aDefault := GtLACPClock default.
	aSession := GtLACPSession new.
	aSession announcer
		when: GtLACPSessionChanged
		do: [ :anAnnouncement | 
			anInside
				ifNil: [ anInside := GtLACPClock now.
					aDone := Semaphore new.
					[ [ anOther := GtLACPClock now ] on: Error do: [ :anError | anOther := anError ].
					aDone signal ] forkAt: Processor activePriority + 1 named: 'GtL reads the ACP clock during a build'.
					aDone waitTimeoutMilliseconds: 1000 ] ]
		for: self.
	GtLACPStoredSessionBuilder
		replay: { Dictionary new
					at: 'sessionUpdate' put: 'user_message_chunk';
					at: 'messageId' put: 'u1';
					at: 'content' put: (Dictionary new at: 'type' put: 'text'; at: 'text' put: 'Hello.'; yourself);
					yourself }
		times: { aRecorded }
		into: aSession.
	self assert: anInside equals: aRecorded.
	self assert: (anOther isKindOf: DateAndTime).
	self assert: anOther > aRecorded.
	self assert: GtLACPClock default == aDefault.
	self assert: aSession updates first timestamp equals: aRecorded.
	^ aSession
]

{ #category : #examples }
GtLACPStoredSessionBuilderExamples >> codexAgentTextIsRenderedAsCodexAcp [
	"codex-acp's renderAgentMessageText: a trailing heartbeat block is left out (an answer that is only one gives no update), a file citation outside code becomes a link to the file under the session's folder, one in a code span stays. Expected written by hand from codex-acp 2.14.1 (stripHeartbeatBlock, renderFileCitations, markdownFileLink)."

	<gtExample>
	<return: #Array>
	| theDigest |
	theDigest := self
			replayDigestOf: (self
					codexUpdatesOfLines: (self
							codexLinesAround: {'{"type":"task_started","turn_id":"turn-1"}'.
									'{"type":"user_message","message":"Where?"}'.
									'{"type":"agent_message","message":"See ::codex-file-citation{path=\"src/a.st\" line_range=3} now."}'.
									'{"type":"agent_message","message":"Code `::codex-file-citation{path=x}` stays."}'.
									'{"type":"agent_message","message":"Odd :codex-file-citation{path=\"my dir/a[1].st\"}."}'.
									'{"type":"agent_message","message":"Done.\n<heartbeat><automation_id>job-1</automation_id><decision>DONT_NOTIFY</decision></heartbeat>\n"}'.
									'{"type":"agent_message","message":"<heartbeat><automation_id>job-2</automation_id><decision>NOTIFY</decision><message>Ping.</message></heartbeat>"}'.
									'{"type":"agent_message","message":"<heartbeat> is a tag."}'.
									'{"type":"task_complete","turn_id":"turn-1","last_agent_message":"<heartbeat> is a tag."}'})
					cwd: '/proj').
	self
		assert: theDigest
		equals: ({'user Where?'.
				'agent See [src/a.st](/proj/src/a.st) now.'.
				'agent Code `::codex-file-citation{path=x}` stays.'.
				'agent Odd [my dir/a\[1\].st](</proj/my dir/a[1].st>).'.
				'agent Done.{n}'.
				'agent <heartbeat> is a tag.'} collect: [ :each | self withMarks: each ]).
	^ theDigest
]

{ #category : #examples }
GtLACPStoredSessionBuilderExamples >> codexContinuedByResumeShowsItsRolloutsTurns [
	"A Codex session continued by resume (its adapter can resume) replays nothing, so the session built from the rollout is what the chat shows: its prompts, answers, thoughts and tool calls, though Codex records have no uuid."

	<gtExample>
	<return: #GtLACPSession>
	| aRoot aDay aStored aSession aClient theTexts |
	aRoot := FileSystem memory root.
	aDay := (aRoot / 'sessions' / '2026' / '12' / '02') ensureCreateDirectory.
	aDay / 'rollout-2026-12-02T08-00-00-t1.jsonl'
		writeStreamDo: [ :aStream | 
			self codexRealShapeRecords
				do: [ :each | 
					(each at: 'type') = 'session_meta'
						ifTrue: [ (each at: 'payload') at: 'cwd' put: FileLocator temp asFileReference fullName ].
					aStream
						nextPutAll: (self lineOf: each);
						lf ] ].
	aStored := (GtLCodexSessionStore on: aRoot)
			storedSessionWithId: 't1'
			ifAbsent: [ nil ].
	aSession := aStored newAcpSession.
	self assert: aSession turns notEmpty.
	theTexts := aSession turns
			flatCollect: [ :aTurn | aTurn userMessages collect: [ :each | each text ] ].
	self assert: theTexts notEmpty.
	self assert: (aSession turns anySatisfy: [ :aTurn | aTurn toolCalls notEmpty ]).
	aClient := GtLACPReopenExamples new client.
	[ aStored continueAcpSessionBuiltBy: [ aSession ] with: aClient.
	self assert: aSession isReady.
	self assert: aSession turns notEmpty.
	self
		assert: (aSession turns
				flatCollect: [ :aTurn | aTurn userMessages collect: [ :each | each text ] ])
				asArray
		equals: theTexts asArray ] ensure: [ aClient stop ].
	^ aSession
]

{ #category : #support }
GtLACPStoredSessionBuilderExamples >> codexLine: aPayloadJson type: aType [
	^ '{"timestamp":"2026-12-02T08:00:10.000Z","type":"' , aType , '","payload":' , aPayloadJson , '}' 
]

{ #category : #support }
GtLACPStoredSessionBuilderExamples >> codexLinesAround: thePayloads [
	"A session_meta in /proj, then one turn of these event payloads."
	^ { '{"timestamp":"2026-12-02T08:00:05.000Z","type":"session_meta","payload":{"id":"t9","timestamp":"2026-12-02T08:00:05.000Z","cwd":"/proj","originator":"codex_cli_rs","cli_version":"0.177.4","source":"cli"}}' } ,
		(thePayloads collect: [ :each | self codexLine: each type: ((each beginsWith: '{"type":"message"') ifTrue: [ 'response_item' ] ifFalse: [ 'event_msg' ]) ])
]

{ #category : #examples }
GtLACPStoredSessionBuilderExamples >> codexReviewReplaysAsCodexAcp [
	"A review exit is the app-server's rendered review (explanation, then the findings block; the fallback text without an output), and codex-acp's withoutDuplicateReviewText leaves 'Exited review mode.' when the answer right after it says the review again (or the review is the fallback). Expected written by hand from codex-acp 2.14.1 (createHistoryUpdates, createReviewModeUpdate, replacesReviewText) and codex-rs render_review_output_text."

	<gtExample>
	<return: #Array>
	| aReview aSecond theDigest |
	aReview := 'Two bugs.{n}{n}Full review comments:{n}{n}- [P1] Off by one {d} /proj/a.st:3-4{n}  The loop skips the last item.{n}{n}- [P2] Unused variable {d} /proj/b.st:7-7{n}  aTemp is never read.{n}  Remove it.'.
	aSecond := 'Review comment:{n}{n}- [P3] Typo {d} /proj/c.st:1-1{n}  teh'.
	theDigest := self
			replayDigestOf: (self
					codexUpdatesOfLines: (self
							codexLinesAround: {'{"type":"task_started","turn_id":"turn-1"}'.
									'{"type":"entered_review_mode","target":{"type":"uncommittedChanges"},"user_facing_hint":"current changes"}'.
									'{"type":"exited_review_mode","review_output":{"findings":[{"title":"[P1] Off by one","body":"The loop skips the last item.","confidence_score":0.8,"priority":1,"code_location":{"absolute_file_path":"/proj/a.st","line_range":{"start":3,"end":4}}},{"title":"[P2] Unused variable","body":"aTemp is never read.\nRemove it.","confidence_score":0.6,"priority":2,"code_location":{"absolute_file_path":"/proj/b.st","line_range":{"start":7,"end":7}}}],"overall_correctness":"patch is incorrect","overall_explanation":"Two bugs.","overall_confidence_score":0.8}}'.
									'{"type":"agent_message","message":"Two bugs.\n\nFull review comments:\n\n- [P1] Off by one — /proj/a.st:3-4\n  The loop skips the last item.\n\n- [P2] Unused variable — /proj/b.st:7-7\n  aTemp is never read.\n  Remove it."}'.
									'{"type":"message","role":"assistant","content":[{"type":"output_text","text":"Two bugs.\n\nFull review comments:\n\n- [P1] Off by one — /proj/a.st:3-4\n  The loop skips the last item.\n\n- [P2] Unused variable — /proj/b.st:7-7\n  aTemp is never read.\n  Remove it."}]}'.
									'{"type":"task_complete","turn_id":"turn-1","last_agent_message":null}'.
									'{"type":"task_started","turn_id":"turn-2"}'.
									'{"type":"entered_review_mode","target":{"type":"commit","sha":"abc"},"user_facing_hint":"commit abc"}'.
									'{"type":"exited_review_mode","review_output":{"findings":[{"title":"[P3] Typo","body":"teh","confidence_score":0.5,"priority":3,"code_location":{"absolute_file_path":"/proj/c.st","line_range":{"start":1,"end":1}}}],"overall_correctness":"patch is incorrect","overall_explanation":"","overall_confidence_score":0.5}}'.
									'{"type":"task_complete","turn_id":"turn-2","last_agent_message":null}'.
									'{"type":"task_started","turn_id":"turn-3"}'.
									'{"type":"entered_review_mode","target":{"type":"baseBranch","branch":"main"},"user_facing_hint":"the last commit"}'.
									'{"type":"exited_review_mode"}'.
									'{"type":"agent_message","message":"Looks fine."}'.
									'{"type":"task_complete","turn_id":"turn-3","last_agent_message":"Looks fine."}'})
					cwd: '/proj').
	self
		assert: theDigest
		equals: ({'agent Entered review mode: current changes{n}{n}'.
				'agent Exited review mode.{n}{n}'.
				'agent ' , aReview.
				'agent Entered review mode: commit abc{n}{n}'.
				'agent Exited review mode: ' , aSecond , '{n}{n}'.
				'agent Entered review mode: the last commit{n}{n}'.
				'agent Exited review mode.{n}{n}'.
				'agent Looks fine.'} collect: [ :each | self withMarks: each ]).
	^ theDigest
]

{ #category : #support }
GtLACPStoredSessionBuilderExamples >> codexUpdatesOfLines: theLines cwd: aPath [
	"The updates the Codex builder replays for a rollout of these JSON lines, in a session whose folder the agent wrote as aPath."

	| aFile |
	aFile := FileSystem memory root / 'rollout.jsonl'.
	aFile
		writeStreamDo: [ :aStream | 
			theLines
				do: [ :each | 
					aStream
						nextPutAll: (self withMarks: each);
						lf ] ].
	^ GtLACPStoredSessionBuilder
		updatesFrom: (GtLSessionEntryReader codexOn: aFile) readAll
		subagentsWithFiles: #()
		compaction: false
		cwd: aPath
]

{ #category : #examples }
GtLACPStoredSessionBuilderExamples >> codexWebSearchActionsReplayAsCodexAcp [
	"codex-acp's webSearchTitle for each action of a web search: open page, find in page, a search by its query, its queries or the item's query, other, none. Expected written by hand from codex-acp 2.14.1 (webSearchTitle, WebSearchReporter.history)."

	<gtExample>
	<return: #Array>
	| theDigest |
	theDigest := self
			replayDigestOf: (self
					codexUpdatesOfLines: (self
							codexLinesAround: {'{"type":"task_started","turn_id":"turn-1"}'.
									'{"type":"user_message","message":"Look it up."}'.
									'{"type":"web_search_end","call_id":"w1","query":"","action":{"type":"open_page","url":"https://example.org/x"}}'.
									'{"type":"web_search_end","call_id":"w2","query":"","action":{"type":"find_in_page","url":"https://example.org/y","pattern":"needle"}}'.
									'{"type":"web_search_end","call_id":"w3","query":"","action":{"type":"search","queries":["pharo","","traits"]}}'.
									'{"type":"web_search_end","call_id":"w4","query":"item query","action":{"type":"search"}}'.
									'{"type":"web_search_end","call_id":"w5","query":"","action":{"type":"other"}}'.
									'{"type":"web_search_end","call_id":"w6","query":"plain"}'.
									'{"type":"web_search_end","call_id":"w7","query":"","action":{"type":"open_page"}}'.
									'{"type":"agent_message","message":"Found."}'.
									'{"type":"task_complete","turn_id":"turn-1","last_agent_message":"Found."}'})
					cwd: '/proj').
	self
		assert: theDigest
		equals: {'user Look it up.'.
				'tool Open page: https://example.org/x | search | completed'.
				'tool Find in page for ''needle'' in https://example.org/y | search | completed'.
				'tool Web search: pharo, traits | search | completed'.
				'tool Web search: item query | search | completed'.
				'tool Web search | search | completed'.
				'tool Web search: plain | search | completed'.
				'tool Open page | search | completed'.
				'agent Found.'}.
	^ theDigest
]

{ #category : #examples }
GtLACPStoredSessionBuilderExamples >> codexWithoutResumeIsLoadedWithANote [
	"Codex continues by resume where the adapter offers it; an adapter without resume loads the session by a replay (session/load) on the same connection, as Load does, and the session's note says so."

	<gtExample>
	<return: #GtLACPSession>
	| aRoot aDay aStored aClient aSession theMethods |
	aRoot := FileSystem memory root.
	aDay := (aRoot / 'sessions' / '2026' / '12' / '02') ensureCreateDirectory.
	aDay / 'rollout-2026-12-02T08-00-00-t1.jsonl'
		writeStreamDo: [ :aStream | 
			| aMeta |
			aMeta := self codexRealShapeRecords first.
			(aMeta at: 'payload')
				at: 'cwd'
				put: FileLocator temp asFileReference fullName.
			aStream
				nextPutAll: (self lineOf: aMeta);
				lf ].
	aStored := (GtLCodexSessionStore on: aRoot)
			storedSessionWithId: 't1'
			ifAbsent: [ nil ].
	self assert: aStored noteOfLoadWithoutResume notNil.
	aClient := GtLACPCodexClient new
			transportFactory: [ :aConfiguration :aDirectory | GtLACPExamples new transport ];
			yourself.
	[ aSession := aStored
			continueAcpSessionBuiltBy: [ self error: 'no session is built without resume' ]
			with: aClient.
	theMethods := (aSession connection transport sentMessages
			collect: [ :each | each at: 'method' ifAbsent: [ '' ] ]) asArray.
	self assert: (theMethods includes: 'session/load').
	self assert: (theMethods includes: 'session/resume') not.
	self assert: aSession remoteSessionId equals: aStored sessionId.
	self assert: (aSession note includesSubstring: 'cannot resume').
	self assert: (aClient sessions includes: aSession) ] ensure: [ aClient stop ].
	^ aSession
]

{ #category : #accessing }
GtLACPStoredSessionBuilderExamples >> continueResumesTheSessionBuiltFromEntries [
	"Continue: with session/resume the session built from the file goes live without a replay and keeps its turns."

	<gtExample>
	<return: #GtLACPSession>
	| aStore aStored aSession theDiskTurns aClient aLiveTurn |
	aStore := GtLClaudeCodeSessionStore on: FileSystem memory root.
	(aStore rootDirectory / 'projects' / 'p') ensureCreateDirectory.
	aStore rootDirectory / 'projects' / 'p' / 's.jsonl'
		writeStreamDo: [ :aStream | 
			{(self
					record: 'user'
					uuid: 'u1'
					parent: nil
					message: 'Hello.')
					at: 'cwd' put: FileLocator temp asFileReference fullName;
					at: 'sessionId' put: 's';
					yourself.
				(self
					record: 'assistant'
					uuid: 'a1'
					parent: 'u1'
					message: nil)
					at: 'message'
						put: (self assistantMessage: 'm1' blocks: {self text: 'Hi.'});
					yourself}
				do: [ :each | 
					aStream
						nextPutAll: (self lineOf: each);
						lf ] ].
	aStored := aStore read sessionWithId: 's'.
	aSession := aStored newAcpSession.
	self assert: aSession turns size equals: 1.
	theDiskTurns := aSession turns copy.
	aClient := GtLACPReopenExamples new client.
	[ aStored continueAcpSessionBuiltBy: [ aSession ] with: aClient.
	self assert: aSession isReady.
	aLiveTurn := aSession prompt: 'Go on'.
	self assert: aLiveTurn isReplayed not.
	self
		assert: (aSession turns first: theDiskTurns size) asArray
		equals: theDiskTurns asArray ] ensure: [ aClient stop ].
	^ aSession
]

{ #category : #support }
GtLACPStoredSessionBuilderExamples >> isFromAFunctionCall: aToolCall [
	^ #('commandExecution' 'fileChange' 'functionCall') includes: (((aToolCall at: '_meta' ifAbsent: [ Dictionary new ]) at: 'gt4llm' ifAbsent: [ Dictionary new ]) at: 'codexItemType' ifAbsent: [ nil ])
]

{ #category : #accessing }
GtLACPStoredSessionBuilderExamples >> realShapeAcpSession [
	"ACP from entries: the latest branch, the queued prompt as user text, no task notification text; the Agent call keeps the notification in its _meta."
	<gtExample>
	<return: #GtLACPSession>
	| aContent aSession theCall |
	aContent := (GtLSessionEntryReader claudeCodeOn: (self fileWithRecords: self realShapeRecords)) readAll.
	aSession := GtLACPStoredSessionBuilder sessionFromEntries: aContent subagentsWithFiles: #() compaction: false.
	self assert: ((aSession turns flatCollect: [ :each | each messages ]) noneSatisfy: [ :each | (each text ifNil: [ '' ]) includesSubstring: 'task-notification' ]).
	self assert: ((aSession turns flatCollect: [ :each | each messages ]) anySatisfy: [ :each | each text = 'Also check the docs.' ]).
	self assert: ((aSession turns flatCollect: [ :each | each messages ]) noneSatisfy: [ :each | each text = 'An answer that was retried.' ]).
	theCall := (aSession turns flatCollect: [ :each | each toolCalls ]) detect: [ :each | each id = 'call-agent' ].
	self assert: ((((theCall data at: '_meta') at: 'gt4llm') at: 'taskNotification') at: 'result') equals: 'Found 3 files.'.
	self assert: (aSession turns first startedAt) notNil.
	^ aSession
]

{ #category : #support }
GtLACPStoredSessionBuilderExamples >> replayDigestOf: theUpdates [
	"What a replay shows, one string per update: 'user <text>', 'agent <text>', 'thought <text>', 'compaction', or 'tool <title> | <kind> | <last status>'. Tool calls from function_call items (commands, patches, sub-agent calls: _meta gt4llm codexItemType) are left out: the app-server's thread/read gives none of them for a legacy rollout, so codex-acp's replay has nothing to compare them with."
	| theDigest theCalls |
	theDigest := OrderedCollection new.
	theCalls := Dictionary new.
	theUpdates do: [ :each | | aKind |
		aKind := each at: 'sessionUpdate'.
		aKind = 'user_message_chunk' ifTrue: [ theDigest add: 'user ' , ((each at: 'content') at: 'text') ].
		aKind = 'agent_message_chunk' ifTrue: [ theDigest add: 'agent ' , ((each at: 'content') at: 'text') ].
		aKind = 'agent_thought_chunk' ifTrue: [ theDigest add: 'thought ' , ((each at: 'content') at: 'text') ].
		aKind = 'compaction_update' ifTrue: [ theDigest add: 'compaction' ].
		(aKind = 'tool_call' and: [ (self isFromAFunctionCall: each) not ]) ifTrue: [
			theDigest add: nil.
			theCalls at: (each at: 'toolCallId') put: theDigest size -> each copy ].
		aKind = 'tool_call_update' ifTrue: [
			(theCalls at: (each at: 'toolCallId') ifAbsent: [ nil ]) ifNotNil: [ :aCall | aCall value at: 'status' put: (each at: 'status') ] ] ].
	theCalls valuesDo: [ :aCall | theDigest at: aCall key put: 'tool ' , (aCall value at: 'title') , ' | ' , (aCall value at: 'kind') , ' | ' , (aCall value at: 'status') ].
	^ theDigest asArray
]

{ #category : #examples }
GtLACPStoredSessionBuilderExamples >> toolCallsAreTheAdaptersReplay [
	"A stored session's tool calls look as claude-agent-acp 0.114.0 replays them on session/load to gt4llm's client (v1, no terminal): its title, kind, locations, the content before and after the result, the tool name."

	<gtExample>
	<return: #GtLACPSession>
	| theRecords aContent aSession theCalls aCall |
	theRecords := {(self
				record: 'user'
				uuid: 'u1'
				parent: nil
				message: 'Look.')
				at: 'cwd' put: '/w';
				yourself.
			(self
				record: 'assistant'
				uuid: 'a1'
				parent: 'u1'
				message: nil)
				at: 'message'
					put: (self
							assistantMessage: 'm1'
							blocks: {(self toolUse: 'b' name: 'Bash')
										at: 'input'
											put: (Dictionary new
													at: 'command' put: 'ls';
													at: 'description' put: 'List files';
													yourself);
										yourself});
				yourself.
			self
				record: 'user'
				uuid: 'r1'
				parent: 'a1'
				message: {(self toolResult: 'b')
							at: 'content' put: 'README.md';
							yourself}.
			(self
				record: 'assistant'
				uuid: 'a2'
				parent: 'r1'
				message: nil)
				at: 'message'
					put: (self
							assistantMessage: 'm2'
							blocks: {(self toolUse: 'r' name: 'Read')
										at: 'input'
											put: (Dictionary new
													at: 'file_path' put: '/w/README.md';
													yourself);
										yourself});
				yourself.
			self
				record: 'user'
				uuid: 'r2'
				parent: 'a2'
				message: {(self toolResult: 'r')
							at: 'content' put: '     1	# Title';
							yourself}.
			(self
				record: 'assistant'
				uuid: 'a3'
				parent: 'r2'
				message: nil)
				at: 'message'
					put: (self
							assistantMessage: 'm3'
							blocks: {(self toolUse: 'e' name: 'Edit')
										at: 'input'
											put: (Dictionary new
													at: 'file_path' put: '/w/README.md';
													at: 'old_string' put: 'Title';
													at: 'new_string' put: 'Name';
													yourself);
										yourself});
				yourself.
			self
				record: 'user'
				uuid: 'r3'
				parent: 'a3'
				message: {self toolResult: 'e'}.
			(self
				record: 'assistant'
				uuid: 'a4'
				parent: 'r3'
				message: nil)
				at: 'message'
					put: (self
							assistantMessage: 'm4'
							blocks: {(self toolUse: 'm' name: 'mcp__gt-image__smalltalkCodeEvaluation')
										at: 'input'
											put: (Dictionary new
													at: 'code' put: '3 + 4';
													yourself);
										yourself});
				yourself.
			self
				record: 'user'
				uuid: 'r4'
				parent: 'a4'
				message: {(self toolResult: 'm')
							at: 'content' put: '7';
							at: 'is_error' put: true;
							yourself}}.
	aContent := (GtLSessionEntryReader
			claudeCodeOn: (self fileWithRecords: theRecords)) readAll.
	aSession := GtLACPStoredSessionBuilder
			sessionFromEntries: aContent
			subagentsWithFiles: #()
			compaction: false
			cwd: '/w'.
	theCalls := aSession turns first toolCalls.
	self
		assert: (theCalls collect: [ :each | each data at: 'title' ]) asArray
		equals: #('ls' 'Read README.md' 'Edit README.md' 'gt-image: smalltalkCodeEvaluation').
	self
		assert: (theCalls collect: [ :each | each data at: 'kind' ]) asArray
		equals: #('execute' 'read' 'edit' 'other').
	self
		assert: (theCalls collect: [ :each | each data at: 'name' ]) asArray
		equals: #('Bash' 'Read' 'Edit' 'mcp__gt-image__smalltalkCodeEvaluation').
	aCall := theCalls first.
	self
		assert: (((aCall data at: 'content') first at: 'content') at: 'text')
		equals: '```console' , String lf , 'README.md' , String lf , '```'.
	self
		assert: (((theCalls second data at: 'content') first at: 'content') at: 'text')
		equals: '```' , String lf , '     1	# Title' , String lf , '```'.
	self
		assert: ((theCalls second data at: 'locations') first at: 'line')
		equals: 1.
	self
		assert: ((theCalls third data at: 'content') first at: 'type')
		equals: 'diff'.
	self
		assert: (((theCalls fourth data at: 'content') first at: 'content') at: 'text')
		equals: '```' , String lf , '7' , String lf , '```'.
	self assert: theCalls fourth status equals: 'failed'.
	^ aSession
]

{ #category : #examples }
GtLACPStoredSessionBuilderExamples >> windowsPathsAreRelativizedWithTheirOwnSeparator [
	"A session recorded on Windows names its files with \: a tool title names a file under the session's folder by its relative path, and a Codex file citation links the file under the folder, both with \, as the adapters do there with the system's path rules."

	<gtExample>
	<return: #ByteString>
	| aBuilder aText |
	aBuilder := GtLACPClaudeCodeStoredSessionBuilder new cwd: 'C:\proj'.
	self assert: (aBuilder displayPath: 'C:\proj\src\a.st') equals: 'src\a.st'.
	self assert: (aBuilder displayPath: 'C:\other\a.st') equals: 'C:\other\a.st'.
	self assert: ((GtLACPClaudeCodeStoredSessionBuilder new cwd: '/proj') displayPath: '/proj/src/a.st') equals: 'src/a.st'.
	aText := GtLACPCodexAgentText render: 'See ::codex-file-citation{path="src/a.st"} now.' cwd: 'C:\proj'.
	self assert: aText equals: 'See [src/a.st](C:\proj\src\a.st) now.'.
	self
		assert: (GtLACPCodexAgentText render: 'See ::codex-file-citation{path="src/a.st"} now.' cwd: '/proj')
		equals: 'See [src/a.st](/proj/src/a.st) now.'.
	^ aText
]

{ #category : #support }
GtLACPStoredSessionBuilderExamples >> withMarks: aString [
	"{n} is a line end, {d} an em dash: expected texts and JSON lines are written as one literal each."
	^ (aString copyReplaceAll: '{n}' with: String lf) copyReplaceAll: '{d}' with: (String with: (Character value: 16r2014))
]
