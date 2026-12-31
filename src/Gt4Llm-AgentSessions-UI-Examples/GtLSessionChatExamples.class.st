"
I test how the chat of a stored session ({{gtClass:GtLSessionChat}}) is made from the entries of one read of its file, with the sessions of my superclass {{gtClass:GtLSessionChatFixtures}}. They cover:
- turns: a prompt, a prompt typed while the agent worked and a command start a turn; the answer is what the agent said after its last tool call or task notification ({{gtMethod:GtLSessionChatExamples>>#realShapeChatHasATurnPerPrompt}}); a turn says which answers the chat shows, which a retry left, and the line of its collapsed answer ({{gtMethod:GtLSessionChatExamples>>#aTurnSaysWhatItsAnswerSectionShows}})
- a task notification after a turn ended starts a turn of its own, and the turn before keeps its answer and its recorded duration, also as the chat grows ({{gtMethod:GtLSessionChatExamples>>#aTaskThatFinishesAfterATurnStartsATurn}})
- tool calls get their results, sub-agent links and task notifications by id, wherever these come ({{gtMethod:GtLSessionChatExamples>>#toolCallsGetTheirResultsAndNotifications}}); a call the user rejected is not a failure ({{gtMethod:GtLSessionChatExamples>>#aRejectedCallIsNotAFailure}})
- a command's local output and an interruption are events of their turn ({{gtMethod:GtLSessionChatExamples>>#commandsAndInterruptionsAreEvents}})
- the output tokens of a turn count each message once ({{gtMethod:GtLSessionChatExamples>>#outputTokensCountEachMessageOnce}})
- an answer Codex records twice shows once ({{gtMethod:GtLSessionChatExamples>>#codexAnswerShowsOnce}})
- what a rewind or a retry left shows only on request, in the chat's companion with the left branches ({{gtMethod:GtLSessionChatExamples>>#leftBranchesShowOnRequest}})
- sub-agents: an Agent call's sidecar and a Workflow call's agents are found from the entries read, the file not read again; a side chain kept inline is a chat of its own ({{gtMethod:GtLSessionChatExamples>>#subagentsOfCallsAreFoundWithoutReadingAgain}}, {{gtMethod:GtLSessionChatExamples>>#sideChainIsAChatOfItsOwn}}); a Workflow call links to each of its agents, and each entry says which sub-agent wrote it ({{gtMethod:GtLSessionChatExamples>>#aWorkflowCallSaysWhichSubagentWroteEachEntry}}); what Claude Code reports of an Agent call is that of its one sub-agent ({{gtMethod:GtLSessionChatExamples>>#anAgentCallsReportIsThatOfItsOneSubagent}})
- a large session is one read and one chat ({{gtMethod:GtLSessionChatExamples>>#largeSessionIsOneReadAndOneChat}})
- the end of a turn or a usage before the first prompt starts no turn ({{gtMethod:GtLSessionChatExamples>>#factsBeforeTheFirstPromptStartNoTurn}})
- the work summary names the other steps by kind ({{gtMethod:GtLSessionChatExamples>>#workSummaryNamesTheOtherSteps}})
- a tool call the user interrupted is interrupted, not failed ({{gtMethod:GtLSessionChatExamples>>#anInterruptedToolCallIsNoFailure}})
- a command run in bash mode is a turn of its own, as a local command ({{gtMethod:GtLSessionChatExamples>>#aBashModeCommandIsALocalCommand}})
- a chat without turns says why ({{gtMethod:GtLSessionChatExamples>>#anEmptyChatSaysWhy}}), also of a file that cannot be opened ({{gtMethod:GtLSessionChatExamples>>#aFileThatCannotBeOpenedSaysWhy}}); a chat without sub-agents has no Sub-agents view ({{gtMethod:GtLSessionChatExamples>>#aChatWithoutSubagentsHasNoSubagentsView}})
- a chat grown batch by batch is the chat of the whole file ({{gtMethod:GtLSessionChatExamples>>#aChatGrownBatchByBatchIsTheChatOfTheWholeFile}}), keeps the turns it had ({{gtMethod:GtLSessionChatExamples>>#growingKeepsTheTurnsItHad}}), finds the branches once over a file that grows line by line ({{gtMethod:GtLSessionChatExamples>>#growingByLinearBatchesFindsTheBranchesOnce}}), builds its turns again for a retry in a later batch ({{gtMethod:GtLSessionChatExamples>>#aRetryInALaterBatchBuildsTheTurnsAgainFromTheSameEntries}}) and starts again for a replaced file ({{gtMethod:GtLSessionChatExamples>>#aReplacedFileStartsAgain}}); a chat that grows from a stored session's file knows its session ({{gtMethod:GtLSessionChatExamples>>#aGrowingChatKnowsItsStoredSession}})
- a stored turn says what its answer is ({{gtMethod:GtLSessionChatExamples>>#storedTurnsSayWhatTheirAnswerIs}}); a turn without a recorded duration lasts from its prompt to its last step ({{gtMethod:GtLSessionChatExamples>>#aTurnWithoutARecordedDurationLastsFromItsPromptToItsLastStep}}); the turn of a prompt the file does not show yet comes after the file's turns ({{gtMethod:GtLSessionChatExamples>>#theTurnOfAPromptTheFileDoesNotShowYet}})
- the tools of an MCP server show their server ({{gtMethod:GtLSessionChatExamples>>#mcpToolNamesShowTheirServer}})
- a long summary ends with an ellipsis ({{gtMethod:GtLSessionChatExamples>>#aLongSummaryEndsWithAnEllipsis}}); the work's line says what the latest step's row says ({{gtMethod:GtLSessionChatExamples>>#theWorkLineSaysWhatTheLatestStepRowSays}}); a duration under a second is left out ({{gtMethod:GtLSessionChatExamples>>#aDurationUnderASecondIsLeftOut}})
- a sub-agent call says what its sub-agent used ({{gtMethod:GtLSessionChatExamples>>#aSubagentCallSaysWhatItsSubagentUsed}}), by the rules of the agent workbench ({{gtMethod:GtLSessionChatExamples>>#aSubagentUsageFollowsTheWorkbenchRules}})
- the views of a chat, a turn and a tool call render and say their questions ({{gtMethod:GtLSessionChatExamples>>#chatViewsRender}})

{{gtExample:GtLSessionChatExamples>>#realShapeChatHasATurnPerPrompt|codeExpanded=false|previewExpanded=true|previewShow=#gtTurnsFor:|previewHeight=150}}
"
Class {
	#name : #GtLSessionChatExamples,
	#superclass : #GtLSessionChatFixtures,
	#category : #'Gt4Llm-AgentSessions-UI-Examples-Chat'
}

{ #category : #examples }
GtLSessionChatExamples >> aBackgroundAgentsFileIsFoundWhenItIsWritten [
	"An Agent call run in the background has its result at once (async_launched) and its notification when it ends; meanwhile it runs, and its sub-agent writes its file and its meta. The stored session reads its sub-agents' files again when the names in their folders changed (GtLClaudeCodeStoredSession>>#refreshSubagentSessions), whichever call still runs, so the call finds its sidecar once it is there."

	<gtExample>
	<return: #GtLSessionChatToolCall>
	| aRoot aFolder aSession aChat aCall anElement aSubagents |
	aRoot := FileSystem memory root.
	aFolder := aRoot / 'projects' / '-tmp-b'.
	aFolder ensureCreateDirectory.
	aFolder / 's.jsonl'
		writeStreamDo: [ :aStream | 
			{(self
					record: 'user'
					uuid: 'u1'
					parent: nil
					message: 'Go.')
					at: 'cwd' put: '/tmp/b';
					yourself.
				(self
					record: 'assistant'
					uuid: 'a1'
					parent: 'u1'
					message: nil)
					at: 'message'
						put: (self
								assistantMessage: 'm1'
								blocks: {(self toolUse: 'c1' name: 'Agent')
											at: 'input'
												put: (Dictionary new
														at: 'description' put: 'Find';
														at: 'run_in_background' put: true;
														yourself);
											yourself});
					yourself.
				(self
					record: 'user'
					uuid: 'r1'
					parent: 'a1'
					message: {self toolResult: 'c1'})
					at: 'toolUseResult'
						put: (Dictionary new
								at: 'status' put: 'async_launched';
								at: 'agentId' put: 'agX';
								at: 'isAsync' put: true;
								yourself);
					yourself}
				do: [ :each | 
					aStream
						nextPutAll: (self lineOf: each);
						lf ] ].
	aSession := (GtLClaudeCodeSessionStore on: aRoot) read sessionWithId: 's'.
	aChat := GtLSessionChat on: aSession readEntries.
	aCall := aChat toolCalls first.
	anElement := GtLSessionChatWorkElement new.
	self assert: aCall isRunning.
	self
		assert: (anElement subagentButtonLabelOf: aCall)
		equals: 'Sub-agent: running'.
	aSubagents := aFolder / 's' / 'subagents'.
	aSubagents ensureCreateDirectory.
	aSubagents / 'agent-agX.jsonl'
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: (self
						lineOf: ((self
								record: 'user'
								uuid: 'v1'
								parent: nil
								message: 'Find it.')
								at: 'isSidechain' put: true;
								at: 'agentId' put: 'agX';
								yourself));
				lf ].
	aSubagents / 'agent-agX.meta.json'
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: '{"toolUseId":"c1","agentType":"general-purpose","description":"Find"}' ].
	self assert: aChat refreshSubagentSessions.
	self assert: (anElement subagentButtonLabelOf: aCall) equals: 'Sub-agent'.
	self assert: aChat refreshSubagentSessions not.
	^ aCall
]

{ #category : #examples }
GtLSessionChatExamples >> aBashModeCommandIsALocalCommand [
	"A command the user ran in bash mode starts a turn of its own, as a local command does: no agent works in it, its output is an event of it, and it shows as the user typed it."

	<gtExample>
	<return: #GtLSessionChat>
	| aChat aCommand |
	aChat := self chatOfRecords: self bashModeRecords.
	self assert: aChat turns size equals: 3.
	aCommand := aChat turns second.
	self assert: aCommand isLocalCommand.
	self assert: aCommand promptLine equals: '! git status'.
	self
		assert: (aCommand events collect: [ :each | each kind ]) asArray
		equals: #(#bashOutput).
	self assert: aChat turns third promptText equals: 'Fix what git status shows.'.
	^ aChat
]

{ #category : #examples }
GtLSessionChatExamples >> aCallOfAnEarlierTurnWithoutItsResultDoesNotRun [
	"A Workflow call that never got its result, in a turn before the last one, does not run: the conversation went on. Its button says so as every rule of running does (GtLSessionChatToolCall>>#isRunning): it does not take the agents of the run no link names, and with none found its file is gone."

	<gtExample>
	<return: #GtLSessionChat>
	| aSession theLines aChat aCall |
	aSession := self workflowSubagentStore sessionWithId: 's'.
	theLines := aSession file contents lines.
	aSession file
		ensureDelete;
		writeStreamDo: [ :aStream | 
			(theLines first: 2)
				do: [ :each | 
					aStream
						nextPutAll: each;
						lf ].
			aStream
				nextPutAll: (self
						lineOf: (self
								record: 'user'
								uuid: 'u2'
								parent: 'a1'
								message: 'Go on.'));
				lf ].
	aChat := GtLSessionChat on: aSession readEntries.
	aCall := aChat toolCalls first.
	self assert: aChat turns size equals: 2.
	self assert: aCall isRunning not.
	self assert: aCall subagents isEmpty.
	self
		assert: (GtLSessionChatWorkElement new subagentButtonLabelOf: aCall)
		equals: 'Sub-agent: file gone'.
	^ aChat
]

{ #category : #examples }
GtLSessionChatExamples >> aCallsSubagentsAreFoundAmongTheFilesLastRead [
	"A call's sub-agents are found among the files its stored session read last, so that a view that counts or names them reads no file: they stay while the files are gone, until a consumer that follows the file has them read again (refreshSubagentSessions). That reads only when they can have changed: a sub-agent call came, got its result, or runs."

	<gtExample>
	<return: #GtLSessionChat>
	| aSession aChat aCall |
	aSession := self workflowSubagentStore sessionWithId: 's'.
	aChat := GtLSessionChat on: aSession readEntries.
	aCall := aChat toolCalls first.
	self assert: aCall subagents size equals: 2.
	aSession subagentsFolder deleteAll.
	self assert: aCall subagents size equals: 2.
	self assert: aChat refreshSubagentSessions.
	self assert: aCall subagents size equals: 0.
	self assert: aChat refreshSubagentSessions not.
	^ aChat
]

{ #category : #examples }
GtLSessionChatExamples >> aChatGrownBatchByBatchIsTheChatOfTheWholeFile [
	"A chat fed the batches of a read that follows the file has the turns of the chat of the whole file, for every session of the fixtures, Claude Code and Codex, with rewinds, retries and parallel calls in later batches, read in batches of 150 bytes to the whole file."

	<gtExample>
	<return: #GtLSessionChat>
	| aLast |
	self readersOfAllSessions
		do: [ :each | 
			| aWhole |
			aWhole := GtLSessionChat on: each value value readAll.
			#(150 400 1000 1000000)
				do: [ :aSize | 
					| aReader aChat |
					aReader := each value value.
					aChat := self growingChatOf: aReader.
					self
						grow: aChat
						from: aReader
						inBatchesOf: aSize.
					self
						assert: (self shapeOf: aChat) = (self shapeOf: aWhole)
						description: [ each key , ' in batches of ' , aSize printString ].
					aLast := aChat ] ].
	^ aLast
]

{ #category : #examples }
GtLSessionChatExamples >> aChatMadeAgainFindsTheSubagentsAsTheyAre [
	"A chat made again of the same stored session, as the stored-session viewer's Refresh makes one (GtLStoredSessionToolElement>>#readChat), finds the sub-agents as their files are: the sidecars removed since the first chat was made are not found, while the first chat keeps those its session read (a view of it reads no file)."

	<gtExample>
	<return: #GtLSessionChat>
	| aSession theLines aChat |
	aSession := self nestedSubagentStore sessionWithId: 's'.
	theLines := aSession file contents lines.
	aChat := GtLSessionChat on: aSession readEntries.
	self
		assert: (aChat toolCalls collect: [ :each | each subagents size ]) asArray
		equals: #(1 1).
	aSession subagentsFolder deleteAll.
	self
		assert: (aChat toolCalls collect: [ :each | each subagents size ]) asArray
		equals: #(1 1).
	aChat := GtLSessionChat on: aSession readEntries.
	self
		assert: (aChat toolCalls collect: [ :each | each subagents size ]) asArray
		equals: #(0 0).
	^ aChat
]

{ #category : #'examples - growing' }
GtLSessionChatExamples >> aChatOnAReaderCatchesUpAndNamesItsAgent [
	"A chat of a file gt4llm has no stored session for grows on the file's entry reader (GtLSessionChat class>>#growingWith:): made after a consumer read the file, it catches up with what was read (GtLSessionChat>>#readUpTo:) and holds what the chat of the whole file holds; its consumer names its agent (agentName:), else it is Agent. A chat of a stored session is named by it."

	<gtExample>
	<return: #GtLSessionChat>
	| aFile aWhole aChat aRead |
	aFile := self fileWithRecords: self codexRecords.
	aWhole := GtLSessionChat on: (GtLSessionEntryReader codexOn: aFile) readAll.
	aChat := GtLSessionChat growingWith: (GtLSessionEntryReader codexOn: aFile).
	self assert: aChat turns isEmpty.
	self assert: aChat agentName equals: 'Agent'.
	aChat agentName: 'Codex'.
	aRead := aChat readUpTo: aFile size.
	self assert: aRead equals: aFile size.
	self assert: (aChat readUpTo: aFile size) equals: 0.
	self assert: aChat turns size equals: aWhole turns size.
	self
		assert: (aChat turns collect: [ :each | each answerText ])
		equals: (aWhole turns collect: [ :each | each answerText ]).
	self assert: aChat agentName equals: 'Codex'.
	self
		assert: (self chatOfRecords: self workOfManyToolsRecords) agentName
		equals: 'Claude Code'.
	^ aChat
]

{ #category : #examples }
GtLSessionChatExamples >> aChatWithoutSubagentsHasNoSubagentsView [
	"The Sub-agents view of a chat shows only when the session started sub-agents."

	<gtExample>
	<return: #GtLSessionChat>
	| aChat |
	aChat := self chatOfRecords: self claudeRecords.
	self assert: aChat subagents isEmpty.
	self
		assert: (aChat gtSubagentsFor: GtPhlowEmptyView new) class
		equals: GtPhlowEmptyView.
	self
		assert: ((GtLSessionChat on: (self nestedSubagentStore sessionWithId: 's') readEntries)
				gtSubagentsFor: GtPhlowEmptyView new) class ~= GtPhlowEmptyView.
	^ aChat
]

{ #category : #examples }
GtLSessionChatExamples >> aDurationUnderASecondIsLeftOut [
	"A caption and a step's status leave out a duration under a second, which would say 0 s."

	<gtExample>
	<return: #Array>
	| theTexts |
	theTexts := {300 milliSeconds.
			1 second.
			90 seconds.
			nil} collect: [ :each | GtLSessionChatTurn textOfDuration: each ].
	self assert: theTexts equals: #('' '1 s' '2 min' '').
	^ theTexts
]

{ #category : #examples }
GtLSessionChatExamples >> aFileThatCannotBeOpenedSaysWhy [
	"A chat of a file that cannot be opened has no turns and says why in one line: the read problem of its file."

	<gtExample>
	<return: #GtLSessionChat>
	| aChat |
	aChat := GtLSessionChat
			on: (GtLClaudeCodeStoredSession
					on: (self unopenableFileWithRecords: self claudeRecords)) readEntries.
	self assert: aChat turns isEmpty.
	self assert: aChat emptyReason equals: 'The file cannot be opened or read'.
	^ aChat
]

{ #category : #'examples - memory' }
GtLSessionChatExamples >> aGrowingChatKeepsNoPastedImage [
	"A prompt may hold a pasted image or document, in base64 in its record. A chat that follows a file lives for as long as its consumer follows it, so it keeps of an attachment its type, its media type and the size of its data, and not the data (GtLSessionPrompt>>#forgetAttachmentData); the turn still shows what the prompt holds. A chat of one read keeps the data, which a stored session's ACP replay sends."

	<gtExample>
	<return: #GtLSessionChat>
	| anImage theRecords aReader aChat anAttachment |
	anImage := Dictionary new
			at: 'type' put: 'image';
			at: 'source'
				put: (Dictionary new
						at: 'type' put: 'base64';
						at: 'media_type' put: 'image/png';
						at: 'data' put: (String new: 100000 withAll: $A);
						yourself);
			yourself.
	theRecords := {self
				record: 'user'
				uuid: 'u1'
				parent: nil
				message: {self text: 'Look at this chart.'.
						anImage}.
			self
				record: 'user'
				uuid: 'u2'
				parent: 'u1'
				message: {anImage}}.
	aReader := GtLSessionEntryReader
			claudeCodeOn: (self fileWithRecords: theRecords).
	aChat := self growingChatOf: aReader.
	self
		grow: aChat
		from: aReader
		inBatchesOf: 50000.
	self assert: aChat turns size equals: 2.
	anAttachment := aChat turns first prompt attachments first.
	self assert: (anAttachment at: 'type') equals: 'image'.
	self assert: ((anAttachment at: 'source') includesKey: 'data') not.
	self assert: ((anAttachment at: 'source') at: 'media_type') equals: 'image/png'.
	self assert: ((anAttachment at: 'source') at: 'dataSize') equals: 100000.
	self assert: aChat turns first shownPromptText equals: 'Look at this chart.'.
	self assert: aChat turns last shownPromptText equals: 'Image'.
	self
		assert: (((self chatOfRecords: theRecords) turns first prompt attachments first
				at: 'source') at: 'data') size
		equals: 100000.
	^ aChat
]

{ #category : #examples }
GtLSessionChatExamples >> aGrowingChatKnowsItsStoredSession [
	"A chat that grows from the start of a stored session's file (GtLSessionChat class>>#growingOn:), batch by batch as its entries' reader reads them, knows its session as a chat of one read does: it names its agent, finds the sidecar file of a sub-agent its Agent call started, and takes its title by the session's rule."

	<gtExample>
	<return: #GtLSessionChat>
	| aRoot aFolder aStore aSession aGrowing aWhole |
	aRoot := FileSystem memory root.
	aFolder := aRoot / 'projects' / '-tmp-p'.
	aFolder ensureCreateDirectory.
	aFolder / 's.jsonl'
		writeStreamDo: [ :aStream | 
			{(self
					record: 'user'
					uuid: 'u1'
					parent: nil
					message: 'Delegate.')
					at: 'cwd' put: '/tmp/p';
					yourself.
				(self
					record: 'assistant'
					uuid: 'a1'
					parent: 'u1'
					message: nil)
					at: 'message'
						put: (self assistantMessage: 'm1' blocks: {self toolUse: 'task1' name: 'Agent'});
					yourself}
				do: [ :each | 
					aStream
						nextPutAll: (self lineOf: each);
						lf ] ].
	(aFolder / 's' / 'subagents') ensureCreateDirectory.
	aFolder / 's' / 'subagents' / 'agent-ag1.jsonl'
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: (self
						lineOf: ((self
								record: 'user'
								uuid: 'v1'
								parent: nil
								message: 'Count.')
								at: 'isSidechain' put: true;
								at: 'agentId' put: 'ag1';
								yourself));
				lf ].
	aFolder / 's' / 'subagents' / 'agent-ag1.meta.json'
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: '{"toolUseId":"task1","agentType":"general-purpose","description":"Count"}' ].
	aStore := GtLClaudeCodeSessionStore on: aRoot.
	aStore read.
	aSession := aStore sessionWithId: 's'.
	aGrowing := GtLSessionChat growingOn: aSession.
	self assert: aGrowing turns isEmpty.
	self
		grow: aGrowing
		from: aGrowing entries reader
		inBatchesOf: 100.
	aWhole := GtLSessionChat on: aSession readEntries.
	self assert: aGrowing entries storedSession == aSession.
	self assert: aGrowing agentName equals: aWhole agentName.
	self assert: aGrowing agentName equals: 'Claude Code'.
	self assert: aGrowing title equals: aWhole title.
	self
		assert: ((aGrowing entries subagentEntriesOfCall: 'task1')
				collect: [ :each | each class ]) asArray
		equals: ((aWhole entries subagentEntriesOfCall: 'task1')
				collect: [ :each | each class ]) asArray.
	self assert: (aGrowing entries subagentEntriesOfCall: 'task1') notEmpty.
	^ aGrowing
]

{ #category : #examples }
GtLSessionChatExamples >> aLongSummaryEndsWithAnEllipsis [
	"A step whose summary is longer than a view's row shows its beginning and an ellipsis, in the stored-session views and on the work's line alike (GtLSessionEntry>>#viewSummary)."

	<gtExample>
	<return: #GtLSessionNote>
	| aNote |
	aNote := GtLSessionNote new
			kind: 'system';
			text: (String new: 300 withAll: $z);
			yourself.
	self assert: aNote viewSummary size equals: 160.
	self assert: aNote viewSummary last equals: $….
	self assert: ((GtLSessionChatStepLine lineOf: aNote) endsWith: '…').
	^ aNote
]

{ #category : #examples }
GtLSessionChatExamples >> aRejectedCallIsNotAFailure [
	"A tool call the user rejected ends with an error result, which says so: its status is rejected, not failed, and the work summary counts it apart. A prompt that is only an image says so."

	<gtExample>
	<return: #GtLSessionChatTurn>
	| aTurn aCall |
	aTurn := (self chatOfRecords: self oddTurnRecords) turns first.
	aCall := aTurn toolCalls first.
	self assert: aCall isRejected.
	self assert: aCall isError not.
	self assert: aCall status equals: 'rejected'.
	self assert: aTurn workSummary equals: '1 tool call · Bash 1 · 1 rejected'.
	self assert: aTurn promptText isEmpty.
	self assert: aTurn shownPromptText equals: 'Image'.
	^ aTurn
]

{ #category : #examples }
GtLSessionChatExamples >> aReplacedFileStartsAgain [
	"When the file is replaced, the read starts from its start again (GtLSessionEntryBatch>>#isRestart): the chat has only the turns of the new file."

	<gtExample>
	<return: #GtLSessionChat>
	| aFile aReader aChat |
	aFile := self
			fileWithRecords: (self largeClaudeRecordsOfTurns: 2 callsPerTurn: 1).
	aReader := GtLSessionEntryReader claudeCodeOn: aFile.
	aChat := self growingChatOf: aReader.
	self
		grow: aChat
		from: aReader
		inBatchesOf: 1000000.
	self assert: aChat turns size equals: 2.
	aFile ensureDelete.
	aFile
		writeStreamDo: [ :aStream | 
			(self largeClaudeRecordsOfTurns: 3 callsPerTurn: 0)
				do: [ :each | 
					aStream
						nextPutAll: (self lineOf: each);
						lf ] ].
	self
		grow: aChat
		from: aReader
		inBatchesOf: 1000000.
	self
		assert: (aChat turns collect: [ :each | each toolCalls size ]) asArray
		equals: #(0 0 0).
	^ aChat
]

{ #category : #examples }
GtLSessionChatExamples >> aRetryInALaterBatchBuildsTheTurnsAgainFromTheSameEntries [
	"A retry in a later batch leaves an answer a batch before showed: the chat builds its turns again from the same entries, so that each turn is a new object that starts with the same entry as before (its key), and addBatch: answers all of them. At the end the chat is that of the whole file, without the answer left."

	<gtExample>
	<return: #GtLSessionChat>
	| aReader aChat aBatch theRebuilds |
	aReader := GtLSessionEntryReader
			claudeCodeOn: (self fileWithRecords: self realShapeRecords).
	aChat := self growingChatOf: aReader.
	theRebuilds := OrderedCollection new.
	[ aBatch := aReader nextBatchMaxBytes: 150.
	aBatch isUnchanged ]
		whileFalse: [ | theBefore theChanged |
			theBefore := aChat turns copy.
			theChanged := aChat addBatch: aBatch.
			(theBefore notEmpty
				and: [ aChat turns notEmpty and: [ aChat turns first ~~ theBefore first ] ])
				ifTrue: [ theRebuilds add: theBefore.
					self assert: theChanged equals: aChat turns asArray.
					1
						to: (theBefore size min: aChat turns size)
						do: [ :anIndex | self assert: (aChat turns at: anIndex) key == (theBefore at: anIndex) key ] ] ].
	self assert: theRebuilds notEmpty.
	self
		assert: (self shapeOf: aChat)
		equals: (self shapeOf: (self chatOfRecords: self realShapeRecords)).
	self
		assert: (aChat turns second shownAnswers collect: [ :each | each text ]) asArray
		equals: #('The agent found 3 files.').
	^ aChat
]

{ #category : #examples }
GtLSessionChatExamples >> aRunningWorkflowCallHasTheAgentsFoundSoFar [
	"A Workflow call that has no result yet has the agents of the run that no link names yet, since its result names its run; its button says they are those found so far, or that it runs while none is found. An Agent call that runs says so too, not that its file is gone."

	<gtExample>
	<return: #GtLSessionChatToolCall>
	| aSession theLines aChat aCall anElement |
	aSession := self workflowSubagentStore sessionWithId: 's'.
	theLines := aSession file contents lines.
	aSession file
		ensureDelete;
		writeStreamDo: [ :aStream | 
			(theLines first: 2)
				do: [ :each | 
					aStream
						nextPutAll: each;
						lf ] ].
	aChat := GtLSessionChat on: aSession readEntries.
	aCall := aChat toolCalls first.
	self assert: aCall isRunningWorkflow.
	self
		assert: (aCall subagents collect: [ :each | each agentId ]) asSortedCollection asArray
		equals: #('wa' 'wb').
	self
		assert: (aCall subagents collect: [ :each | aCall taskLineOfSubagent: each ])
				asSortedCollection asArray
		equals: #('Check the docs.' 'Check the tests.').
	anElement := GtLSessionChatWorkElement new.
	self
		assert: (anElement subagentButtonLabelOf: aCall)
		equals: 'Sub-agents: 2 so far'.
	aSession subagentsFolder deleteAll.
	aChat refreshSubagentSessions.
	self assert: aCall subagents isEmpty.
	self
		assert: (anElement subagentButtonLabelOf: aCall)
		equals: 'Sub-agents: running'.
	self
		assert: (anElement
				subagentButtonLabelOf: (GtLSessionChat on: (self nestedSubagentStore sessionWithId: 's') readEntries)
						toolCalls first)
		equals: 'Sub-agent'.
	^ aCall
]

{ #category : #examples }
GtLSessionChatExamples >> aRunningWorkflowHasOnlyTheRunsThatStartedAfterIt [
	"A Workflow call that runs takes the agents of the runs that no link names only when they started after it: those of an earlier Workflow, interrupted before its result named its run, stay out."

	<gtExample>
	<return: #GtLSessionChatToolCall>
	| aRoot aFolder aRuns aSession aCall aRecordAt |
	aRoot := FileSystem memory root.
	aFolder := aRoot / 'projects' / '-tmp-w'.
	aFolder ensureCreateDirectory.
	aRecordAt := [ :aRecord :aSecond | 
		aRecord
			at: 'timestamp'
				put: '2026-12-02T08:00:' , (aSecond printPaddedWith: $0 to: 2) , 'Z';
			yourself ].
	aFolder / 's.jsonl'
		writeStreamDo: [ :aStream | 
			{aRecordAt
					value: ((self
							record: 'user'
							uuid: 'u1'
							parent: nil
							message: 'Check.')
							at: 'cwd' put: '/tmp/w';
							yourself)
					value: 1.
				aRecordAt
					value: ((self
							record: 'assistant'
							uuid: 'a1'
							parent: 'u1'
							message: nil)
							at: 'message'
								put: (self
										assistantMessage: 'm1'
										blocks: {(self toolUse: 'w1' name: 'Workflow')
													at: 'input'
														put: (Dictionary new
																at: 'description' put: 'First checks';
																yourself);
													yourself});
							yourself)
					value: 2.
				aRecordAt
					value: (self
							record: 'user'
							uuid: 'r1'
							parent: 'a1'
							message: {(self toolResult: 'w1')
										at: 'content' put: '[Request interrupted by user for tool use]';
										at: 'is_error' put: true;
										yourself})
					value: 10.
				aRecordAt
					value: (self
							record: 'user'
							uuid: 'u2'
							parent: 'r1'
							message: 'Other checks.')
					value: 20.
				aRecordAt
					value: ((self
							record: 'assistant'
							uuid: 'a2'
							parent: 'u2'
							message: nil)
							at: 'message'
								put: (self
										assistantMessage: 'm2'
										blocks: {(self toolUse: 'w2' name: 'Workflow')
													at: 'input'
														put: (Dictionary new
																at: 'description' put: 'Second checks';
																yourself);
													yourself});
							yourself)
					value: 21}
				do: [ :each | 
					aStream
						nextPutAll: (self lineOf: each);
						lf ] ].
	aRuns := aFolder / 's' / 'subagents' / 'workflows'.
	{'run1' -> #('wa' 'Old A.' 3).
		'run1' -> #('wb' 'Old B.' 4).
		'run2' -> #('wc' 'New C.' 22)}
		do: [ :aRun | 
			| aRunFolder |
			aRunFolder := (aRuns / aRun key) ensureCreateDirectory.
			aRunFolder / ('agent-' , aRun value first , '.jsonl')
				writeStreamDo: [ :aStream | 
					aStream
						nextPutAll: (self
								lineOf: (aRecordAt
										value: ((self
												record: 'user'
												uuid: aRun value first , '1'
												parent: nil
												message: aRun value second)
												at: 'isSidechain' put: true;
												at: 'agentId' put: aRun value first;
												yourself)
										value: aRun value third));
						lf ].
			aRunFolder / ('agent-' , aRun value first , '.meta.json')
				writeStreamDo: [ :aStream | aStream nextPutAll: '{"agentType":"workflow-step"}' ] ].
	aSession := (GtLClaudeCodeSessionStore on: aRoot) read sessionWithId: 's'.
	aCall := (GtLSessionChat on: aSession readEntries) toolCalls last.
	self assert: aCall isRunningWorkflow.
	self
		assert: (aCall subagents collect: [ :each | each agentId ]) asArray
		equals: #('wc').
	self
		assert: (GtLSessionChatWorkElement new subagentButtonLabelOf: aCall)
		equals: 'Sub-agents: 1 so far'.
	^ aCall
]

{ #category : #examples }
GtLSessionChatExamples >> aSubagentCallSaysWhatItsSubagentUsed [
	"An Agent call in the background says what Claude Code reports of its sub-agent in its task's notification: its tool uses, its tokens and its duration, as Claude Code's line; a call that started no sub-agent has no usage."

	<gtExample>
	<return: #GtLSessionChatSubagentUsage>
	| theCalls aUsage |
	theCalls := (self chatOfRecords: self realShapeRecords) toolCalls.
	aUsage := theCalls third subagentUsage.
	self assert: aUsage toolUses equals: 5.
	self assert: aUsage tokens equals: 1234.
	self assert: aUsage durationMs equals: 999.
	self assert: aUsage printString equals: '5 tool uses · 1.2k tokens · 1.0 s'.
	self assert: theCalls first subagentUsage isNil.
	^ aUsage
]

{ #category : #examples }
GtLSessionChatExamples >> aSubagentUsageFollowsTheWorkbenchRules [
	"A call's sub-agent usage follows the rules of the agent workbench: the task's notification when its tokens are a number, else the result's link when its tokens are a number, else nothing; a report without tokens, or one that knows only the tool uses, replaces nothing."

	<gtExample>
	<return: #Array>
	| aLink aNotification aCall theUsages |
	aLink := [ :aCount :theTokens :aDuration | 
		GtLSessionSubagentLink new
			toolUses: aCount;
			totalTokens: theTokens;
			durationMs: aDuration;
			yourself ].
	aNotification := [ :aCount :theTokens :aDuration | 
		GtLSessionTaskNotification new
			toolUses: aCount;
			subagentTokens: theTokens;
			durationMs: aDuration;
			yourself ].
	aCall := [ :aLinkOrNil :aNotificationOrNil | 
		| aToolCall |
		aToolCall := GtLSessionChatToolCall new.
		aLinkOrNil ifNotNil: [ aToolCall subagentLink: aLinkOrNil ].
		aNotificationOrNil ifNotNil: [ aToolCall notification: aNotificationOrNil ].
		aToolCall subagentUsage ].
	theUsages := {aCall
				value: (aLink
						value: nil
						value: nil
						value: nil)
				value: (aNotification
						value: nil
						value: nil
						value: nil).
			aCall
				value: (aLink
						value: 3
						value: 'many'
						value: 133000)
				value: nil.
			aCall
				value: (aLink
						value: 3
						value: 1200
						value: 1000)
				value: (aNotification
						value: 7
						value: nil
						value: nil).
			aCall
				value: (aLink
						value: 1
						value: 10
						value: 1000)
				value: (aNotification
						value: 2
						value: 20
						value: 2000).
			aCall value: nil value: nil}.
	self
		assert: (theUsages
				collect: [ :each | each ifNil: [ nil ] ifNotNil: [ :aUsage | aUsage printString ] ])
		equals: {nil.
				nil.
				'3 tool uses · 1.2k tokens · 1.0 s'.
				'2 tool uses · 20 tokens · 2.0 s'.
				nil}.
	^ theUsages
]

{ #category : #examples }
GtLSessionChatExamples >> aTaskThatFinishesAfterATurnStartsATurn [
	"A task notification that comes as a plain user record after a turn ended starts a turn of its own: the turn before keeps its answer and the duration its end records, and the new turn has the notification, which started it, in the place of a prompt and the agent's answer to it. The notification goes on from the record of the turn's end, as in the files of Claude Code: no branch is left, and a chat that grows record by record keeps its turns."

	<gtExample>
	<return: #GtLSessionChat>
	| aChat theTurns aReader aGrowing theFirstTurns |
	aChat := self chatOfRecords: self triggeredTurnRecords.
	theTurns := aChat turns.
	self assert: theTurns size equals: 2.
	self assert: theTurns first answerText equals: 'Started the tests.'.
	self assert: theTurns first isFinished.
	self assert: theTurns first duration equals: 2 seconds.
	self assert: theTurns second prompt isNil.
	self
		assert: theTurns second trigger taskSummary
		equals: 'Background command "make test" completed'.
	self assert: theTurns second answerText equals: 'The tests passed.'.
	self assert: aChat toolCalls first notification == theTurns second trigger.
	self assert: aChat leftBranchCount equals: 0.
	aReader := GtLSessionEntryReader
			claudeCodeOn: (self fileWithRecords: self triggeredTurnRecords).
	aGrowing := self growingChatOf: aReader.
	aGrowing
		addBatch: (aReader
				nextBatchMaxBytes: (self bytesOfRecords: (self triggeredTurnRecords first: 5))).
	theFirstTurns := aGrowing turns copy.
	self
		grow: aGrowing
		from: aReader
		inBatchesOf: 1.
	self assert: aGrowing turns size equals: 2.
	self assert: aGrowing turns first == theFirstTurns first.
	self assert: aGrowing leftBranchCount equals: 0.
	^ aChat
]

{ #category : #examples }
GtLSessionChatExamples >> aTurnSaysWhatItsAnswerSectionShows [
	"A turn says which of its answers the chat shows and which a retry left, and the line its answer collapses to: the answer, or what the chat says in its place (GtLSessionChatTurnState>>#noAnswerText). A turn that a rewind left shows its own answers."

	<gtExample>
	<return: #GtLSessionChat>
	| aChat aChatWithLeft aRewound |
	aChat := self chatOfRecords: self realShapeRecords.
	self assert: aChat turns first shownAnswers isEmpty.
	self assert: aChat turns first answerLine equals: ''.
	self
		assert: aChat turns first answerPreview
		equals: 'the agent went on after your next prompt'.
	self
		assert: aChat turns second answerPreview
		equals: 'The agent found 3 files.'.
	aChatWithLeft := (self chatOfRecords: self realShapeRecords)
			withLeftBranches: true.
	self assert: aChatWithLeft turns second answers size equals: 2.
	self
		assert: (aChatWithLeft turns second shownAnswers collect: [ :each | each text ]) asArray
		equals: #('The agent found 3 files.').
	self
		assert: (aChatWithLeft turns second leftAnswers collect: [ :each | each text ]) asArray
		equals: #('An answer that was retried.').
	self
		assert: aChatWithLeft turns second answerLine
		equals: 'The agent found 3 files.'.
	aRewound := ((self chatOfRecords: self rewoundRecords) withLeftBranches: true)
			turns first.
	self assert: aRewound isOnLatestBranch not.
	self
		assert: (aRewound shownAnswers collect: [ :each | each text ]) asArray
		equals: #('First answer.').
	self assert: aRewound leftAnswers isEmpty.
	^ aChatWithLeft
]

{ #category : #examples }
GtLSessionChatExamples >> aTurnWithoutARecordedDurationLastsFromItsPromptToItsLastStep [
	"A turn whose end the file does not record lasts from its prompt to the last thing it holds, here the result of its last call; a call lasts from its use to its result."

	<gtExample>
	<return: #GtLSessionChatTurn>
	| aTurn aCall |
	aTurn := (self
			chatOfRecords: (self largeClaudeRecordsOfTurns: 1 callsPerTurn: 3)) turns
			first.
	self assert: aTurn turnEnd isNil.
	self assert: aTurn promptTime equals: aTurn time.
	aCall := aTurn toolCalls last.
	self assert: aCall endTime equals: aCall result time.
	self assert: aCall duration equals: aCall result time - aCall time.
	self assert: aTurn lastTime equals: aCall endTime.
	self assert: aTurn duration equals: aTurn lastTime - aTurn time.
	self assert: aTurn duration > Duration zero.
	self assert: aTurn isBeforeFirstPrompt not.
	^ aTurn
]

{ #category : #'examples - work' }
GtLSessionChatExamples >> aWorkOfSixToolsCountsTheLeastCalledAsOtherTools [
	"Of six tools, the work's line names the four called most and counts the two others; of five, it names all five (GtLSessionChatElementExamples>>#workSummaryShowsBadgesOfToolsAndFailures), so that a badge of other tools stands for at least two."

	<gtExample>
	<return: #GtLSessionChatTurn>
	| theNames theRecords aParent aTurn |
	theNames := #('Bash' 'Bash' 'Bash' 'Read' 'Read' 'Write' 'Grep' 'Edit' 'Glob').
	theRecords := OrderedCollection new.
	theRecords
		add: (self
				record: 'user'
				uuid: 'u1'
				parent: nil
				message: 'Check every part.').
	aParent := 'u1'.
	theNames
		withIndexDo: [ :aName :anIndex | 
			| anId |
			anId := 't' , anIndex printString.
			theRecords
				add: ((self
						record: 'assistant'
						uuid: 'a' , anId
						parent: aParent
						message: nil)
						at: 'message'
							put: (self assistantMessage: 'm' , anId blocks: {self toolUse: anId name: aName});
						yourself);
				add: (self
						record: 'user'
						uuid: 'r' , anId
						parent: 'a' , anId
						message: {self toolResult: anId}).
			aParent := 'r' , anId ].
	aTurn := (self chatOfRecords: theRecords asArray) turns first.
	self
		assert: (aTurn workParts collect: [ :each | each key ]) asArray
		equals: #('9 tool calls' 'Bash 3' 'Read 2' 'Edit 1' 'Glob 1' '2 other tools').
	self assert: aTurn workParts last value equals: #otherTools.
	^ aTurn
]

{ #category : #examples }
GtLSessionChatExamples >> aWorkflowAgentWithoutATitleYetIsNamedByTheCallsTask [
	"A workflow's agent whose meta has no description and whose file says nothing yet is named, in the call's Sub-agents view, by the call's task (taskLineOfSubagent:), as the work session's card and Timeline name it."

	<gtExample>
	<return: #GtLSessionChatToolCall>
	| aSession aRun aCall aView theNames |
	aSession := self workflowSubagentStore sessionWithId: 's'.
	aRun := aSession subagentsFolder / 'workflows' / 'run1'.
	(aRun / 'agent-wb.jsonl')
		ensureDelete;
		ensureCreateFile.
	(aRun / 'agent-wb.meta.json') ensureDelete.
	aCall := (GtLSessionChat on: aSession readEntries) toolCalls first.
	aView := aCall gtSubagentsFor: GtPhlowEmptyView new.
	theNames := aCall subagentUsages
			collect: [ :each | (aView columns first formatComputation value: each) asString ].
	self assert: theNames asArray equals: #('Check the docs.' 'Checks').
	self assert: aCall taskLine equals: 'Checks'.
	^ aCall
]

{ #category : #examples }
GtLSessionChatExamples >> aWorkflowCallSaysWhichSubagentWroteEachEntry [
	"A Workflow call starts several sub-agents, each writing its own file in the run's folder: the call links to all of them, its Sub-agent entries say which sub-agent wrote each entry, and its Sub-agents view lists them with the tokens each used as its file records them; Claude Code reports no usage per agent of a workflow. The stored session's viewer lists them among the session's sub-agents."

	<gtExample>
	<return: #GtLSessionChatToolCall>
	| aChat aCall theRows aView |
	aChat := GtLSessionChat
			on: (self workflowSubagentStore sessionWithId: 's') readEntries.
	aCall := aChat toolCalls first.
	self assert: aCall name equals: 'Workflow'.
	self
		assert: (aCall subagents collect: [ :each | each agentId ]) asSortedCollection asArray
		equals: #('wa' 'wb').
	theRows := aCall subagentEntries.
	self
		assert: ((theRows select: [ :each | each value kindName = 'Answer' ])
				collect: [ :each | each key agentId -> each value summary ])
				asSortedCollection asArray
		equals: {'wa' -> 'Checked.'.
				'wb' -> 'Green.'}.
	self
		assert: ((theRows select: [ :each | each value isUserPrompt ])
				collect: [ :each | each key agentId ]) asSortedCollection asArray
		equals: #('wa' 'wb').
	self
		assert: (aCall subagentUsages collect: [ :each | each value ]) asArray
		equals: #(nil nil).
	self
		assert: (aCall subagentUsages collect: [ :each | aChat tokensUsedBy: each key ]) asArray
		equals: #(10 10).
	aView := aCall gtSubagentEntriesFor: GtPhlowEmptyView new.
	self
		assert: (aView columns collect: [ :each | each title asString ]) asArray
		equals: #('Sub-agent' 'Time' 'Kind' 'Entry').
	self
		assert: (aChat subagents collect: [ :each | each agentId ]) asSortedCollection asArray
		equals: #('wa' 'wb').
	^ aCall
]

{ #category : #examples }
GtLSessionChatExamples >> anAgentCallsReportIsThatOfItsOneSubagent [
	"An Agent or Task call starts one sub-agent: what Claude Code reports of the call (its tool uses, tokens and duration) is that sub-agent's, next to the tokens its file records; each entry of the sub-agent's file is attributed to it. A side chain kept inline is the sub-agent of its call too, whose entries are those of the side chain."

	<gtExample>
	<return: #GtLSessionChatToolCall>
	| aChat aCall anInlineCall |
	aChat := GtLSessionChat
			on: (self reportedSubagentStore sessionWithId: 's') readEntries.
	aCall := aChat toolCalls first.
	self
		assert: (aCall subagentUsages
				collect: [ :each | each key agentId -> each value printString ]) asArray
		equals: {'ag1' -> '2 tool uses · 260 tokens · 3.0 s'}.
	self assert: (aChat tokensUsedBy: aCall subagents first) equals: 10.
	self
		assert: (aCall subagentEntries collect: [ :each | each key agentId ]) asSet asArray
		equals: #('ag1').
	self
		assert: (aCall subagentEntries collect: [ :each | each value kindName ]) asArray
		equals: #('Prompt' 'Usage' 'Answer').
	anInlineCall := (self chatOfRecords: self sideChainRecords) toolCalls
			detect: [ :each | each startsSubagent ].
	self
		assert: (anInlineCall subagentEntries
				select: [ :each | each value kindName = 'Answer' ]
				thenCollect: [ :each | each key agentId -> each value summary ]) asArray
		equals: {'side-chain-1' -> 'Inline answer.'}.
	self
		assert: (anInlineCall turn chat tokensUsedBy: anInlineCall subagents first) isNil.
	^ aCall
]

{ #category : #examples }
GtLSessionChatExamples >> anEmptyChatSaysWhy [
	"A chat without turns says why in one line: the file is gone, the file is empty, its lines could not be read, or it holds no conversation; a chat with turns has no such reason."

	<gtExample>
	<return: #GtLSessionChat>
	| aSession anEmptyChat |
	aSession := self storedSessionWithRecords: #().
	anEmptyChat := GtLSessionChat on: aSession readEntries.
	self assert: anEmptyChat turns isEmpty.
	self assert: anEmptyChat emptyReason equals: 'The file is empty'.
	self
		assert: (self
				chatOfRecords: {Dictionary new
							at: 'type' put: 'ai-title';
							at: 'aiTitle' put: 'A title';
							yourself}) emptyReason
		equals: 'The file holds no conversation'.
	aSession file delete.
	self
		assert: (GtLSessionChat on: aSession readEntries) emptyReason
		equals: 'The file is gone'.
	aSession := self storedSessionWithRecords: #().
	aSession file
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: 'not JSON';
				lf;
				nextPutAll: 'nor this';
				lf ].
	self
		assert: (GtLSessionChat on: aSession readEntries) emptyReason
		equals: '2 problems while reading the file: see Read problems'.
	self assert: (self chatOfRecords: self claudeRecords) emptyReason isNil.
	^ anEmptyChat
]

{ #category : #examples }
GtLSessionChatExamples >> anInterruptedToolCallIsNoFailure [
	"A tool call the user interrupted while it ran is interrupted: not failed, and counted so in the work summary; its turn is interrupted."

	<gtExample>
	<return: #GtLSessionChatTurn>
	| aTurn aCall |
	aTurn := (self chatOfRecords: self interruptedToolRecords) turns first.
	aCall := aTurn toolCalls first.
	self assert: aCall status equals: 'interrupted'.
	self assert: aCall isInterrupted.
	self assert: aCall isError not.
	self assert: aTurn workSummary equals: '1 tool call · Bash 1 · 1 interrupted'.
	self assert: aTurn isInterrupted.
	^ aTurn
]

{ #category : #'examples - turns' }
GtLSessionChatExamples >> anInterruptedTurnWithATextIsInterrupted [
	"A turn the user interrupted after the agent wrote a text is interrupted, not answered: the text came before the interruption and is no answer (GtLSessionChatTurn>>#storedState)."

	<gtExample>
	<return: #GtLSessionChat>
	| aChat |
	aChat := self
			chatOfRecords: {self
						record: 'user'
						uuid: 'u1'
						parent: nil
						message: 'Build it.'.
					(self
						record: 'assistant'
						uuid: 'a1'
						parent: 'u1'
						message: nil)
						at: 'message'
							put: (self assistantMessage: 'm1' blocks: {self text: 'I start with the build.'});
						yourself.
					self
						record: 'user'
						uuid: 'i1'
						parent: 'a1'
						message: '[Request interrupted by user]'}.
	self assert: aChat turns size equals: 1.
	self assert: aChat turns first storedState kind equals: #interrupted.
	self
		assert: aChat turns first storedState noAnswerText
		equals: GtLSessionChatTurnState noAnswerText.
	self assert: GtLSessionChatTurnState answered noAnswerText isEmpty.
	^ aChat
]

{ #category : #examples }
GtLSessionChatExamples >> chatViewsRender [
	"The views of a chat, of its turns, of its tool calls and of what a turn says of its answer render, a click on a list's first item gives an object, and each view says the question it answers."

	<gtExample>
	<return: #GtLSessionChat>
	| aChat |
	aChat := self chatOfRecords: self realShapeRecords.
	GtLStoredSessionFixtures new
		assertViewsFor: {aChat.
				aChat turns first.
				aChat turns second.
				aChat toolCalls third.
				aChat toolCalls first.
				aChat stateOf: aChat turns first}.
	^ aChat
]

{ #category : #examples }
GtLSessionChatExamples >> codexAnswerShowsOnce [
	"Codex records an answer more than once (as an event, as a response item); the chat of a Codex session shows it once."

	<gtExample>
	<return: #GtLSessionChat>
	| anEntries aChat |
	anEntries := (GtLSessionEntryReader
			codexOn: (self fileWithRecords: self codexRecords)) readAll.
	self
		assert: ((anEntries entriesOfKind: GtLSessionAnswer) collect: [ :each | each text ])
				asSet asArray
		equals: #('Two files.').
	self
		assert: ((anEntries entriesOfKind: GtLSessionAnswer) count: [ :each | each isRepeat ])
				> 0.
	aChat := GtLSessionChat on: anEntries.
	self assert: aChat turns size equals: 1.
	self assert: aChat turns first answers size equals: 1.
	self assert: aChat turns first answerText equals: 'Two files.'.
	self assert: aChat turns first toolCalls first status equals: 'done'.
	^ aChat
]

{ #category : #examples }
GtLSessionChatExamples >> commandsAndInterruptionsAreEvents [
	"A slash command starts a turn; the output of a command Claude Code ran locally and the user's interruption are events of their turn, not the agent's work. A system reminder is not shown."

	<gtExample>
	<return: #GtLSessionChat>
	| aChat theTurns |
	aChat := self chatOfRecords: self claudeRecords.
	theTurns := aChat turns.
	self
		assert: (theTurns collect: [ :each | each prompt kind ]) asArray
		equals: #(#prompt #command #command #prompt).
	self assert: theTurns second events size equals: 1.
	self assert: theTurns second events first kind equals: #localCommandOutput.
	self assert: theTurns second answers isEmpty.
	self assert: theTurns third answerText equals: 'Reviewed.'.
	self assert: theTurns fourth isInterrupted.
	self
		assert: (theTurns first items
				noneSatisfy: [ :each | each viewSummary includesSubstring: 'be brief' ]).
	^ aChat
]

{ #category : #examples }
GtLSessionChatExamples >> factsBeforeTheFirstPromptStartNoTurn [
	"The end of a turn and a usage that come before the first prompt belong to no turn: they start none, and the first turn is the prompt's."

	<gtExample>
	<return: #GtLSessionChat>
	| aChat |
	aChat := self chatOfRecords: self factsBeforeThePromptRecords.
	self assert: aChat turns size equals: 1.
	self assert: aChat turns first promptText equals: 'Look around.'.
	self assert: aChat turns first answerText equals: 'Done.'.
	self assert: (aChat turns allSatisfy: [ :each | each isOnLatestBranch ]).
	^ aChat
]

{ #category : #examples }
GtLSessionChatExamples >> growingByLinearBatchesFindsTheBranchesOnce [
	"A chat that grows batch by batch finds the latest branch of its file once, at its first batch: then the branch grows with each batch that goes on from it, also with the results of parallel calls, and the chat asks it nothing more, since without the left branches its turns hold only entries on it. A retry in a later batch finds it again."

	<gtExample>
	<return: #GtLSessionChat>
	| aCount aChat |
	aCount := [ :theRecords :aSize | 
		| aReader anEntries |
		aReader := GtLSessionEntryReader
				claudeCodeOn: (self fileWithRecords: theRecords).
		anEntries := GtLCountingSessionEntries on: aReader.
		aChat := GtLSessionChat on: anEntries.
		self
			grow: aChat
			from: aReader
			inBatchesOf: aSize.
		aChat turns
			do: [ :each | 
				each shownAnswers.
				each isOnLatestBranch ].
		anEntries branches computeCount ].
	self
		assert: (aCount value: (self largeClaudeRecordsOfTurns: 20 callsPerTurn: 3) value: 200)
		equals: 1.
	self assert: (aCount value: self claudeRecords value: 150) equals: 1.
	self assert: (aCount value: self realShapeRecords value: 400) equals: 2.
	^ aChat
]

{ #category : #examples }
GtLSessionChatExamples >> growingKeepsTheTurnsItHad [
	"A chat that grows keeps its turns as objects: a batch changes only the last turn and the turns it starts, which addBatch: answers, and a call of an earlier turn gets its result in its place."

	<gtExample>
	<return: #GtLSessionChat>
	| aReader aChat aFirst theChanges |
	aReader := GtLSessionEntryReader
			claudeCodeOn: (self fileWithRecords: (self largeClaudeRecordsOfTurns: 3 callsPerTurn: 2)).
	aChat := self growingChatOf: aReader.
	aChat addBatch: (aReader nextBatchMaxBytes: 900).
	aFirst := aChat turns first.
	theChanges := self
			grow: aChat
			from: aReader
			inBatchesOf: 300.
	self assert: aChat turns size equals: 3.
	self assert: aChat turns first == aFirst.
	self assert: aFirst toolCalls size equals: 2.
	self assert: (aFirst toolCalls allSatisfy: [ :each | each status = 'done' ]).
	self
		assert: (theChanges
				allSatisfy: [ :theTurns | 
					theTurns size <= 2
						and: [ theTurns allSatisfy: [ :each | aChat turns identityIncludes: each ] ] ]).
	self assert: theChanges last equals: {aChat turns last}.
	^ aChat
]

{ #category : #'examples - tool calls' }
GtLSessionChatExamples >> inputSummariesSayWhatTheToolWasAsked [
	"A tool call's input in one line (GtLSessionToolUse>>#inputSummary): the command, path, code or the like of the input; else the only argument when it is a text; else every argument as a short key: value part, lists and dictionaries by what they hold; never the raw JSON."

	<gtExample>
	<return: #Array>
	| aSummaryOf theSummaries |
	aSummaryOf := [ :anInput | 
		(GtLSessionToolUse new
			name: 'tool';
			input: anInput;
			yourself) inputSummary ].
	theSummaries := {aSummaryOf
				value: {'command' -> 'ls -la'.
						'description' -> 'List the files'} asDictionary.
			aSummaryOf value: {'code' -> '3 + 4'} asDictionary.
			aSummaryOf value: {'className' -> 'Object'} asDictionary.
			aSummaryOf
				value: {'className' -> 'Object'.
						'selectors' -> #('printOn:' '=')} asDictionary.
			aSummaryOf
				value: {'name' -> 'only text'.
						'count' -> 3} asDictionary.
			aSummaryOf value: {'methods' -> #()} asDictionary.
			aSummaryOf
				value: {'options'
							-> {'depth' -> 2.
									'all' -> true} asDictionary} asDictionary}.
	self
		assert: theSummaries
		equals: #('ls -la' '3 + 4' 'Object' 'className: Object, selectors: [printOn:, =]' 'count: 3, name: only text' 'methods: []' 'options: {all: true, depth: 2}').
	self
		assert: (theSummaries
				noneSatisfy: [ :each | (each includesSubstring: 'keys}') or: [ each includesSubstring: 'items]' ] ]).
	^ theSummaries
]

{ #category : #examples }
GtLSessionChatExamples >> largeSessionIsOneReadAndOneChat [
	"A session of 300 turns with 20 tool calls each (more than 2 MB) is read once and made into one chat with all its turns and calls."

	<gtExample>
	<return: #GtLSessionChat>
	| aSession aChat |
	aSession := self
			storedSessionWithRecords: (self largeClaudeRecordsOfTurns: 300 callsPerTurn: 20).
	self assert: aSession file size > (2 * 1024 * 1024).
	aChat := GtLSessionChat on: aSession readEntries.
	self assert: aChat turns size equals: 300.
	self assert: aChat toolCallCount equals: 6000.
	self
		assert: (aChat turns
				allSatisfy: [ :each | each answers size = 1 and: [ each toolCalls size = 20 ] ]).
	self assert: aSession readCount equals: 1.
	^ aChat
]

{ #category : #examples }
GtLSessionChatExamples >> leftBranchesShowOnRequest [
	"A retry left an answer off the latest branch: the chat leaves it out; its companion with the left branches (GtLSessionChat>>#withLeftBranches:), of the same entries, shows it, which its Chat view marks. Asking does not change the chat, and asked again each answers the other."

	<gtExample>
	<return: #GtLSessionChat>
	| aChat aChatWithLeft |
	aChat := self chatOfRecords: self realShapeRecords.
	self assert: aChat leftBranchCount equals: 1.
	self assert: aChat includesLeftBranches not.
	self assert: (aChat withLeftBranches: false) == aChat.
	aChatWithLeft := aChat withLeftBranches: true.
	self assert: aChatWithLeft includesLeftBranches.
	self assert: aChatWithLeft entries == aChat entries.
	self assert: (aChat withLeftBranches: true) == aChatWithLeft.
	self assert: (aChatWithLeft withLeftBranches: false) == aChat.
	self
		assert: (aChatWithLeft turns second answers collect: [ :each | each text ]) asArray
		equals: #('The agent found 3 files.' 'An answer that was retried.').
	self
		assert: (aChatWithLeft isOnLatestBranch: aChatWithLeft turns second answers last) not.
	self assert: aChat includesLeftBranches not.
	self assert: aChat turns second answers size equals: 1.
	^ aChatWithLeft
]

{ #category : #examples }
GtLSessionChatExamples >> mcpToolNamesShowTheirServer [
	"A call of an MCP tool (mcp__<server>__<tool>, a server name may hold single underscores) shows as <server>: <tool>; a built-in tool shows its name."

	<gtExample>
	<return: #GtLSessionChat>
	| aChat theCalls |
	aChat := self chatOfRecords: self workOfManyToolsRecords.
	theCalls := aChat turns first toolCalls.
	self
		assert: (theCalls detect: [ :each | each serverName notNil ]) displayName
		equals: 'gt-image: smalltalkCodeEvaluation'.
	self
		assert: (theCalls detect: [ :each | each serverName notNil ]) toolName
		equals: 'smalltalkCodeEvaluation'.
	self assert: theCalls first displayName equals: 'Bash'.
	self assert: theCalls first serverName isNil.
	self
		assert: (GtLSessionChatToolCall new
				setTurn: nil
				use: (GtLSessionToolUse new
						name: 'mcp__claude_ai_Gmail__search';
						yourself)) displayName
		equals: 'claude_ai_Gmail: search'.
	^ aChat
]

{ #category : #examples }
GtLSessionChatExamples >> outputTokensCountEachMessageOnce [
	"Claude Code repeats a message's usage on each record of its blocks: the first turn's two Read calls are blocks of one message, so its output tokens are those of that message and of the answer, each once."

	<gtExample>
	<return: #GtLSessionChatTurn>
	| aTurn |
	aTurn := (self chatOfRecords: self claudeRecords) turns first.
	self assert: aTurn toolCalls size equals: 2.
	self assert: aTurn outputTokens equals: 7 + 7.
	^ aTurn
]

{ #category : #examples }
GtLSessionChatExamples >> realShapeChatHasATurnPerPrompt [
	"In a real-shaped Claude Code session, the prompt and the prompt the user typed while the agent worked (a queued command) each start a turn. The second turn ends with the agent's answer after the task notifications; what it said before them is interim, part of its work, and the answer a retry left is not shown."

	<gtExample>
	<return: #GtLSessionChat>
	| aChat theTurns |
	aChat := self chatOfRecords: self realShapeRecords.
	theTurns := aChat turns.
	self
		assert: (theTurns collect: [ :each | each prompt kind ]) asArray
		equals: #(#prompt #queued #prompt).
	self
		assert: (theTurns collect: [ :each | each promptText ]) asArray
		equals: #('Look around.' 'Also check the docs.' 'Go on.').
	self assert: theTurns first answers isEmpty.
	self assert: theTurns second answerText equals: 'The agent found 3 files.'.
	self
		assert: (theTurns second work
				anySatisfy: [ :each | each viewSummary = 'Waiting for the agent.' ]).
	self
		assert: (theTurns second items
				noneSatisfy: [ :each | each viewSummary = 'An answer that was retried.' ]).
	self assert: theTurns second duration equals: 5 seconds.
	self assert: theTurns third answerText equals: 'Done.'.
	self assert: aChat toolCallCount equals: 4.
	^ aChat
]

{ #category : #examples }
GtLSessionChatExamples >> sideChainIsAChatOfItsOwn [
	"A sub-agent that an older Claude Code kept inline, as a side chain of the session's file, is not part of the session's turns; the call that started it opens it as a chat of its own, on the same entries."

	<gtExample>
	<return: #GtLSessionChat>
	| aChat theSubagents aSideChain |
	aChat := self chatOfRecords: self sideChainRecords.
	self assert: aChat turns size equals: 1.
	self assert: aChat turns first answerText equals: 'The sub-agent answered.'.
	theSubagents := aChat toolCalls first subagents.
	self assert: theSubagents size equals: 1.
	aSideChain := theSubagents first.
	self assert: aSideChain entries == aChat entries.
	self assert: aSideChain turns first promptText equals: 'Inline.'.
	self assert: aSideChain turns first answerText equals: 'Inline answer.'.
	self
		assert: (aChat subagents collect: [ :each | each agentId ]) asArray
		equals: {aSideChain agentId}.
	^ aSideChain
]

{ #category : #examples }
GtLSessionChatExamples >> storedTurnsSayWhatTheirAnswerIs [
	"Without a run, a turn says of its answer what its file shows: answered, the agent went on after the next prompt, interrupted, no answer, or a local command, which has no answer to say anything of."

	<gtExample>
	<return: #GtLSessionChat>
	| aChat theKinds |
	aChat := self chatOfRecords: self realShapeRecords.
	self
		assert: (aChat turns collect: [ :each | (aChat stateOf: each) kind ]) asArray
		equals: #(#wentOnAfterNextPrompt #answered #answered).
	self
		assert: (aChat stateOf: aChat turns first) text
		equals: 'the agent went on after your next prompt'.
	self assert: (aChat stateOf: aChat turns second) isAnswer.
	theKinds := [ :theRecords | 
		| aChatOfRecords |
		aChatOfRecords := self chatOfRecords: theRecords.
		(aChatOfRecords turns collect: [ :each | (aChatOfRecords stateOf: each) kind ])
			asArray ].
	self
		assert: (theKinds value: self interruptedToolRecords)
		equals: #(#interrupted).
	self assert: (theKinds value: self claudeRecords) second equals: #localCommand.
	self
		assert: (theKinds value: (self largeClaudeRecordsOfTurns: 1 callsPerTurn: 1) allButLast)
				first
		equals: #noAnswer.
	self
		assert: (aChat turns allSatisfy: [ :each | (aChat stateOf: each) isLive not ]).
	^ aChat
]

{ #category : #examples }
GtLSessionChatExamples >> subagentsOfCallsAreFoundWithoutReadingAgain [
	"The chat finds what an Agent call started (its sidecar) and what a Workflow call started (its run's agents) from the entries it was made of: the session's file is read once, for the chat."

	<gtExample>
	<return: #GtLSessionChat>
	| aStore aSession aChat theCalls |
	aStore := GtLCountingClaudeCodeSessionStore
			on: self nestedSubagentStore rootDirectory.
	aStore read.
	aSession := aStore sessionWithId: 's'.
	aChat := GtLSessionChat on: aSession readEntries.
	theCalls := aChat toolCalls.
	self
		assert: (theCalls collect: [ :each | each name ]) asArray
		equals: #('Agent' 'Workflow').
	self
		assert: (theCalls first subagents collect: [ :each | each agentId ]) asArray
		equals: #('a1').
	self
		assert: (theCalls second subagents collect: [ :each | each agentId ]) asArray
		equals: #('w1').
	self assert: aSession readCount equals: 1.
	self
		assert: (aChat subagents collect: [ :each | each agentId ]) asSet
		equals: #('a1' 'a2' 'w1') asSet.
	^ aChat
]

{ #category : #examples }
GtLSessionChatExamples >> theTurnOfAPromptTheFileDoesNotShowYet [
	"A run can say that the agent was given a prompt the file does not show yet: the chat shows its turn after its own, without a record of the file, and the run says the agent works on it. The chat's turns stay those of the file."

	<gtExample>
	<return: #GtLSessionChat>
	| aChat aRun aPending aState |
	aChat := self chatOfRecords: self realShapeRecords.
	aRun := GtLSessionChatExampleRun new.
	aRun
		pendingPrompt: 'And now the tests.'
		at: aChat turns last lastTime + 1 second.
	aRun working: 4.
	aChat run: aRun.
	self assert: aChat turns size equals: 3.
	self assert: aChat shownTurns size equals: 4.
	aPending := aChat shownTurns last.
	self assert: aPending index equals: 4.
	self assert: aPending promptText equals: 'And now the tests.'.
	self assert: aPending prompt record uuid isNil.
	self assert: aPending isOnLatestBranch.
	self assert: aChat shownTurns last == aPending.
	aState := aChat stateOf: aPending.
	self assert: aState isWorking.
	self assert: aState isLive.
	self assert: (aState durationTextOf: aPending) equals: '5 s'.
	^ aChat
]

{ #category : #examples }
GtLSessionChatExamples >> theWorkLineSaysWhatTheLatestStepRowSays [
	"The work's line ends with the latest step as its row says it (GtLSessionChatStepLine): a task notification by its status and its result, not by its developer's summary with its call's id."

	<gtExample>
	<return: #GtLSessionChatTurn>
	| aTurn aKindAndText |
	aTurn := (self chatOfRecords: self realShapeRecords) turns second.
	aKindAndText := GtLSessionChatStepLine kindAndTextOf: aTurn work last.
	self assert: aKindAndText equals: 'Task failed' -> 'Background command failed'.
	self assert: aTurn latestStepKindAndText equals: aKindAndText.
	self
		assert: (self chatOfRecords: self realShapeRecords) turns first latestStepKindAndText
		equals: 'Bash' -> 'make'.
	^ aTurn
]

{ #category : #examples }
GtLSessionChatExamples >> toolCallsGetTheirResultsAndNotifications [
	"Each tool call gets its result by the call's id; the background Agent call also gets its sub-agent link and the task notification that came in the next turn, which is an item of that turn too. A failed background command is a failed call."

	<gtExample>
	<return: #GtLSessionChat>
	| aChat theCalls anAgentCall aBashCall |
	aChat := self chatOfRecords: self realShapeRecords.
	theCalls := aChat toolCalls.
	self
		assert: (theCalls collect: [ :each | each name ]) asArray
		equals: #('Read' 'Read' 'Agent' 'Bash').
	self
		assert: (theCalls first: 2) asArray
		equals: (theCalls select: [ :each | each status = 'done' ]) asArray.
	anAgentCall := theCalls third.
	self assert: anAgentCall subagentLink agentId equals: 'agX'.
	self assert: anAgentCall notification resultText equals: 'Found 3 files.'.
	self assert: anAgentCall status equals: 'completed'.
	self assert: anAgentCall startsSubagent.
	self assert: (aChat turns second items includes: anAgentCall notification).
	aBashCall := theCalls fourth.
	self assert: aBashCall isError.
	self assert: aBashCall status equals: 'failed'.
	self assert: aBashCall inputSummary equals: 'make'.
	self
		assert: aChat turns first workSummary
		equals: '4 tool calls · Read 2 · Agent 1 · Bash 1 · 1 failed'.
	^ aChat
]

{ #category : #'examples - tool calls' }
GtLSessionChatExamples >> toolNamesShowTheirServerByOneRule [
	"The name a call of a tool shows comes from one class-side rule (GtLSessionChatToolCall class>>#displayNameOf:, with serverNameOf: and toolNameOf:), so that every chat names a tool alike: an MCP tool as <server>: <tool>, a built-in tool by its name."

	<gtExample>
	<return: #GtLSessionChatToolCall>
	| aCall |
	self
		assert: (GtLSessionChatToolCall displayNameOf: 'mcp__gt-image__compileMethods')
		equals: 'gt-image: compileMethods'.
	self
		assert: (GtLSessionChatToolCall serverNameOf: 'mcp__claude_ai_Gmail__search')
		equals: 'claude_ai_Gmail'.
	self
		assert: (GtLSessionChatToolCall toolNameOf: 'mcp__claude_ai_Gmail__search')
		equals: 'search'.
	self assert: (GtLSessionChatToolCall displayNameOf: 'Bash') equals: 'Bash'.
	self assert: (GtLSessionChatToolCall serverNameOf: 'Bash') isNil.
	aCall := (self chatOfRecords: self workOfManyToolsRecords) turns first
			toolCalls detect: [ :each | each serverName notNil ].
	self
		assert: aCall displayName
		equals: (GtLSessionChatToolCall displayNameOf: aCall name).
	^ aCall
]

{ #category : #examples }
GtLSessionChatExamples >> workSummaryNamesTheOtherSteps [
	"The work summary names the steps that are neither tool calls nor thoughts by their kind: the second turn of the real-shaped session waited for two task notifications and said one interim answer."

	<gtExample>
	<return: #GtLSessionChatTurn>
	| aTurn |
	aTurn := (self chatOfRecords: self realShapeRecords) turns second.
	self
		assert: aTurn workSummary
		equals: '2 task notifications · 1 interim answer'.
	^ aTurn
]
