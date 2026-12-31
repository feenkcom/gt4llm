"
I test how a session file is read into entries, the conversation's prompts, answers, tool calls and usage, on small files in a memory file system.

An entry reader ({{gtClass:GtLSessionEntryReader}}) reads a file in batches as it grows ({{gtMethod:GtLSessionEntryReader>>#nextBatchMaxBytes:}}) or all at once into a {{gtClass:GtLSessionEntries}} ({{gtMethod:GtLSessionEntryReader>>#readAll}}), and its decoder turns each record into entries. My examples write small files from the records of my superclass {{gtClass:GtLSessionFixtures}} or from JSON lines of their own, and cover:
- reading a growing file: a last line without its newline waits for it, and a character or a CRLF split over two chunks is read whole ({{gtMethod:GtLSessionReadingExamples>>#tornLastLineWaitsForItsNewline}})
- a file that cannot be opened is one problem of the file ({{gtMethod:GtLSessionReadingExamples>>#aFileThatCannotBeOpenedIsOneProblem}})
- a file that was replaced or got shorter is read again from its start ({{gtMethod:GtLSessionReadingExamples>>#replacedFileIsReadFromItsStart}})
- bad lines: a line that is not UTF-8, not JSON, not an object, or has a field of an unexpected type is a problem of its line only, and the records around it are read ({{gtMethod:GtLSessionReadingExamples>>#aRecordThatFailsToDecodeChangesNothingForTheRecordsAfterIt}})
- Claude Code entries: its records give entries with user texts of several kinds, as a prompt, a system reminder, a slash command, a local command's output and an interrupt ({{gtMethod:GtLSessionReadingExamples>>#claudeRecordsAsEntries}})
- a command run in bash mode and its output are prompts of their own kinds ({{gtMethod:GtLSessionReadingExamples>>#bashModeIsACommandAndItsOutput}}), and a tool result that says the user interrupted the tool is an interrupted result ({{gtMethod:GtLSessionReadingExamples>>#anInterruptedToolResultSaysSo}})
- Codex entries: a rollout gives entries, and an answer given again is marked as a repeat ({{gtMethod:GtLSessionReadingExamples>>#codexRolloutEntries}})
- a Codex shell call's summary is the command line it ran, its command's words joined by spaces ({{gtMethod:GtLSessionReadingExamples>>#codexShellCallSummaryIsItsCommandLine}})
- what the objects of a read print: their counts, in the singular for one ({{gtMethod:GtLSessionReadingExamples>>#printStringsCountInTheSingularAndThePlural}})
- branches: the latest branch is the chain of parents back from the last main record, so an answer off it (a rewind or a retry) is left, and a compaction joins the branch over its logical parent ({{gtMethod:GtLSessionReadingExamples>>#rewoundBranchIsLeft}}); the branches of a file read in batches of any size are those of one read, also when a record brings back a branch a rewind left, found again only when a batch makes them ({{gtMethod:GtLSessionReadingExamples>>#branchesOfAGrowingFileEqualThoseOfOneRead}})
- sub-agents: a side chain (the records of a sub-agent inline in the file) is linked to its call again when the file is read anew, and a sub-agent's own file (a sidecar) is matched to its call by its .meta.json and read as a conversation of its own

{{gtExample:GtLSessionReadingExamples>>#claudeRecordsAsEntries|codeExpanded=false|previewExpanded=true|previewShow=#gtConversationFor:|previewHeight=250}}

{{gtExample:GtLSessionReadingExamples>>#aRecordThatFailsToDecodeChangesNothingForTheRecordsAfterIt|codeExpanded=false|previewExpanded=true|previewShow=#gtEntriesFor:|previewHeight=180}}
"
Class {
	#name : #GtLSessionReadingExamples,
	#superclass : #GtLSessionFixtures,
	#category : #'Gt4Llm-AgentSessions-Examples-Reading'
}

{ #category : #examples }
GtLSessionReadingExamples >> aFileThatCannotBeOpenedIsOneProblem [
	"A file that cannot be opened for reading gives no entries and one #unreadable problem of the file, not an error of the read."

	<gtExample>
	<return: #GtLSessionEntries>
	| anEntries |
	anEntries := (GtLSessionEntryReader
			claudeCodeOn: (self unopenableFileWithRecords: self claudeRecords)) readAll.
	self assert: anEntries entries isEmpty.
	self assert: anEntries problems size equals: 1.
	self assert: anEntries problems first isUnreadableFile.
	self
		assert: anEntries problems first printString
		equals: 'file: The file cannot be opened or read'.
	^ anEntries
]

{ #category : #examples }
GtLSessionReadingExamples >> aRecordThatCannotBeDecodedKeepsTheRestOfItsBatch [
	"An incremental read keeps the batch of a record that cannot be decoded: the valid record after it is in the same batch, and the next read finds nothing left."

	<gtExample>
	<return: #GtLSessionEntryBatch>
	| aFile aReader aBatch |
	aFile := self memoryFile.
	aFile writeStreamDo: [ :aStream | 
		{ '{"type":"user","uuid":"u1","sessionId":"s","message":{"role":"user","content":5}}'.
		'{"type":"user","uuid":"u2","parentUuid":"u1","sessionId":"s","message":{"role":"user","content":"after"}}' }
			do: [ :each | aStream nextPutAll: each; lf ] ].
	aReader := GtLSessionEntryReader claudeCodeOn: aFile.
	aBatch := aReader nextBatchMaxBytes: 1000000.
	self assert: aBatch recordCount equals: 2.
	self assert: (aBatch problems collect: [ :each | each kind -> each line ]) asArray equals: { #decode -> 1 }.
	self
		assert: ((aBatch entries select: [ :each | (each isKindOf: GtLSessionPrompt) and: [ each kind = #prompt ] ]) collect: [ :each | each text ]) asArray
		equals: #('after').
	self assert: (aReader nextBatchMaxBytes: 1000000) entries isEmpty.
	^ aBatch
]

{ #category : #examples }
GtLSessionReadingExamples >> aRecordThatFailsToDecodeChangesNothingForTheRecordsAfterIt [
	"A record that fails to decode is a problem of its line, and what it noted before it failed is forgotten: a session fact it named is still given by the next record that names it, and the usage of a message whose first record failed is counted from its next record."

	<gtExample>
	<return: #GtLSessionEntries>
	| aFile aContent |
	aFile := self memoryFile.
	aFile
		writeStreamDo: [ :aStream | 
			{'{"type":"user","uuid":"u1","sessionId":"s","version":"2.1.0","slug":"happy-slug","message":{"role":"user","content":5}}'.
				'{"type":"user","uuid":"u2","parentUuid":"u1","sessionId":"s","version":"2.1.0","slug":"happy-slug","message":{"role":"user","content":"hello"}}'.
				'{"type":"assistant","uuid":"a1","parentUuid":"u2","sessionId":"s","message":{"id":"m1","model":"x","content":5,"usage":{"input_tokens":10,"output_tokens":3}}}'.
				'{"type":"assistant","uuid":"a2","parentUuid":"a1","sessionId":"s","message":{"id":"m1","model":"x","content":[{"type":"text","text":"hi"}],"usage":{"input_tokens":10,"output_tokens":3}}}'}
				do: [ :each | 
					aStream
						nextPutAll: each;
						lf ] ].
	aContent := (GtLSessionEntryReader claudeCodeOn: aFile) readAll.
	self
		assert: (aContent problems collect: [ :each | each kind -> each line ]) asArray
		equals: {#decode -> 1.
				#decode -> 3}.
	self
		assert: ((aContent entriesOfKind: GtLSessionInfo)
				collect: [ :each | each name -> each value ]) asArray
		equals: {#version -> '2.1.0'.
				#slug -> 'happy-slug'}.
	self
		assert: ((aContent entriesOfKind: GtLSessionUsage)
				collect: [ :each | each messageId -> (each counts at: 'input') ]) asArray
		equals: {'m1' -> 10}.
	^ aContent
]

{ #category : #examples }
GtLSessionReadingExamples >> aRecordWithAFieldOfAnUnexpectedTypeIsAProblemOfItsLine [
	"A record whose fields do not have the types the format gives them is a #decode problem of its line only: the records before and after it are read. A token count that is null or a string counts 0."

	<gtExample>
	<return: #GtLSessionEntries>
	| aFile aContent aCodex theUsages |
	aFile := self memoryFile.
	aFile writeStreamDo: [ :aStream | 
		{ '{"type":"user","uuid":"u1","sessionId":"s","message":{"role":"user","content":"hello"}}'.
		'{"type":"assistant","uuid":"u2","parentUuid":"u1","sessionId":"s","message":{"id":"m1","model":"x","content":[{"type":"text","text":"hi"}],"usage":{"input_tokens":null,"output_tokens":3}}}'.
		'{"type":"user","uuid":"u3","parentUuid":"u2","sessionId":"s","message":{"role":"user","content":5}}'.
		'{"type":"assistant","uuid":"u4","parentUuid":"u3","sessionId":"s","message":{"id":"m2","model":"x","content":[],"usage":{"input_tokens":"7","output_tokens":2}}}'.
		'{"type":"user","uuid":"u5","parentUuid":"u4","sessionId":"s","message":{"role":"user","content":"after"}}' }
			do: [ :each | aStream nextPutAll: each; lf ] ].
	aContent := (GtLSessionEntryReader claudeCodeOn: aFile) readAll.
	self assert: (aContent problems collect: [ :each | each kind -> each line ]) asArray equals: { #decode -> 3 }.
	self
		assert: (((aContent entriesOfKind: GtLSessionPrompt) select: [ :each | each kind = #prompt ]) collect: [ :each | each text ]) asArray
		equals: #('hello' 'after').
	theUsages := aContent entriesOfKind: GtLSessionUsage.
	self assert: (theUsages collect: [ :each | (each counts at: 'input') -> (each counts at: 'output') ]) asArray equals: { 0 -> 3. 0 -> 2 }.
	aCodex := FileSystem memory root / 'rollout.jsonl'.
	aCodex writeStreamDo: [ :aStream | 
		{ '{"timestamp":"2026-01-01T00:00:00Z","type":"event_msg","payload":{"type":"user_message","message":"hello"}}'.
		'{"timestamp":"2026-01-01T00:00:01Z","type":"event_msg","payload":{"type":"token_count","info":{"total_token_usage":{"input_tokens":null,"output_tokens":1,"total_tokens":null}}}}'.
		'{"timestamp":"2026-01-01T00:00:02Z","type":"event_msg","payload":{"type":"agent_message","message":"after"}}' }
			do: [ :each | aStream nextPutAll: each; lf ] ].
	theUsages := (GtLSessionEntryReader codexOn: aCodex) readAll.
	self assert: theUsages problems isEmpty.
	self assert: ((theUsages entriesOfKind: GtLSessionUsage) collect: [ :each | (each counts at: 'input') -> each contextSize ]) asArray equals: { 0 -> 0 }.
	self assert: ((theUsages entriesOfKind: GtLSessionAnswer) collect: [ :each | each text ]) asArray equals: #('after').
	^ aContent
]

{ #category : #examples }
GtLSessionReadingExamples >> aRewrittenFileLinksItsInlineSideChainAgain [
	"A file read again from its start (it got shorter, or its first bytes changed) is decoded as a fresh file: its inline side chain is linked to its Task call again."

	<gtExample>
	<return: #GtLSessionEntryBatch>
	| aFile theLines aReader aFirst aSecond theLinks |
	theLines := {'{"type":"user","uuid":"u1","sessionId":"s","message":{"role":"user","content":"Go."}}'.
			'{"type":"assistant","uuid":"a1","parentUuid":"u1","sessionId":"s","message":{"id":"m1","model":"x","content":[{"type":"tool_use","id":"t1","name":"Task","input":{"prompt":"Inline."}}]}}'.
			'{"type":"user","uuid":"c1","parentUuid":null,"isSidechain":true,"sessionId":"s","message":{"role":"user","content":"Inline."}}'.
			'{"type":"assistant","uuid":"c2","parentUuid":"c1","isSidechain":true,"sessionId":"s","message":{"id":"mc","model":"x","content":[{"type":"text","text":"Inline answer."}]}}'}.
	theLinks := [ :aBatch | 
		((aBatch entries select: [ :each | each isSubagentLink ])
			collect: [ :each | each toolUseId -> each agentId ]) asArray ].
	aFile := self memoryFile.
	aFile
		writeStreamDo: [ :aStream | 
			theLines
				do: [ :each | 
					aStream
						nextPutAll: each;
						lf ] ].
	aReader := GtLSessionEntryReader claudeCodeOn: aFile.
	aFirst := aReader nextBatchMaxBytes: 1000000.
	aFile ensureDelete.
	aFile
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: '{"type":"queue-operation","sessionId":"s"}';
				lf.
			theLines
				do: [ :each | 
					aStream
						nextPutAll: each;
						lf ] ].
	aSecond := aReader nextBatchMaxBytes: 1000000.
	self assert: aSecond isRestart.
	self assert: (theLinks value: aFirst) equals: {'t1' -> 'side-chain-1'}.
	self assert: (theLinks value: aSecond) equals: {'t1' -> 'side-chain-1'}.
	^ aSecond
]

{ #category : #examples }
GtLSessionReadingExamples >> anInterruptedToolResultSaysSo [
	"A tool result that says the user interrupted the tool while it ran is an interrupted result, still an error result as Claude Code writes it; the interruption is an entry of its own too."

	<gtExample>
	<return: #GtLSessionEntries>
	| anEntries aResult |
	anEntries := (GtLSessionEntryReader
			claudeCodeOn: (self fileWithRecords: self interruptedToolRecords)) readAll.
	aResult := (anEntries entriesOfKind: GtLSessionToolResult) first.
	self assert: aResult isInterrupted.
	self assert: aResult isError.
	self assert: aResult summary equals: '''t1'' interrupted'.
	self
		assert: ((anEntries entriesOfKind: GtLSessionPrompt)
				count: [ :each | each kind = #interrupt ]) >= 1.
	^ anEntries
]

{ #category : #examples }
GtLSessionReadingExamples >> badLinesAreProblemsOfTheirLine [
	<gtExample>
	<return: #GtLSessionEntries>
	| aFile aContent |
	aFile := self memoryFile.
	aFile binaryWriteStreamDo: [ :aStream | 
		aStream nextPutAll: (self lineOf: self promptRecord) utf8Encoded; nextPut: 10.
		aStream nextPutAll: #[123 34 97 34 58 34 255 34 125]; nextPut: 10.
		aStream nextPutAll: '{"type":' utf8Encoded; nextPut: 10.
		aStream nextPutAll: '[1,2]' utf8Encoded; nextPut: 10 ].
	aContent := (GtLSessionEntryReader claudeCodeOn: aFile) readAll.
	self assert: aContent recordCount equals: 1.
	self assert: (aContent problems collect: [ :each | each kind ]) asArray equals: #(#utf8 #json #notObject).
	self assert: (aContent problems collect: [ :each | each line ]) asArray equals: #(2 3 4).
	^ aContent
]

{ #category : #examples }
GtLSessionReadingExamples >> bashModeIsACommandAndItsOutput [
	"A command the user ran in bash mode is a prompt of its own kind (#bashCommand), and its output too (#bashOutput); both are conversation, not texts the agent program injected."

	<gtExample>
	<return: #GtLSessionEntries>
	| anEntries theBash |
	anEntries := (GtLSessionEntryReader
			claudeCodeOn: (self fileWithRecords: self bashModeRecords)) readAll.
	theBash := (anEntries entriesOfKind: GtLSessionPrompt)
			select: [ :each | each tag notNil ].
	self
		assert: (theBash collect: [ :each | each kind ]) asArray
		equals: #(#bashCommand #bashOutput).
	self assert: (theBash allSatisfy: [ :each | each isConversationEntry ]).
	self
		assert: (theBash collect: [ :each | each untaggedText ]) asArray
		equals: #('git status' 'On branch main, 3 files changed').
	self assert: (theBash noneSatisfy: [ :each | each isUserPrompt ]).
	^ anEntries
]

{ #category : #examples }
GtLSessionReadingExamples >> branchesOfAGrowingFileEqualThoseOfOneRead [
	"The branches of a file read batch by batch, asked after each batch, grow with each batch that goes on from the latest branch and are found again over all records after a rewind or a retry: at the end they are those of one read of the whole file, for the Claude Code record sets (parallel calls, a retry, a compaction), a rewind, and a record that goes on from the branch a rewind left, which brings that branch back, read in batches of 150 bytes to the whole file. The entries keep one branches object, and a file whose batches all go on from the branch has it found once."

	<gtExample>
	<return: #GtLCountingSessionEntries>
	| theRecordSets aLast |
	theRecordSets := {self claudeRecords.
			self realShapeRecords.
			self bashModeRecords.
			self interruptedToolRecords.
			{self
					record: 'user'
					uuid: 'u1'
					parent: nil
					message: 'Write a poem.'.
				(self
					record: 'assistant'
					uuid: 'a1'
					parent: 'u1'
					message: nil)
					at: 'message'
						put: (self assistantMessage: 'm1' blocks: {self text: 'Roses.'});
					yourself.
				(self
					record: 'assistant'
					uuid: 'a2'
					parent: 'u1'
					message: nil)
					at: 'message'
						put: (self assistantMessage: 'm2' blocks: {self text: 'Violets.'});
					yourself}.
			self backOntoALeftBranchRecords}.
	theRecordSets
		do: [ :theRecords | 
			| aFile aWhole |
			aFile := self fileWithRecords: theRecords.
			aWhole := (GtLSessionEntryReader claudeCodeOn: aFile) readAll branches.
			#(150 400 1000000)
				do: [ :aSize | 
					| aReader anEntries aBatch aBranches |
					aReader := GtLSessionEntryReader claudeCodeOn: aFile.
					anEntries := GtLCountingSessionEntries on: aReader.
					[ aBatch := aReader nextBatchMaxBytes: aSize.
					aBatch isUnchanged ]
						whileFalse: [ anEntries addBatch: aBatch.
							aBranches ifNil: [ aBranches := anEntries branches ].
							self assert: anEntries branches == aBranches.
							anEntries branches leftRecords ].
					self
						assert: (anEntries branches leftRecords collect: [ :each | each uuid ]) asArray
						equals: (aWhole leftRecords collect: [ :each | each uuid ]) asArray.
					self
						assert: (anEntries entries
								allSatisfy: [ :each | (anEntries isOnLatestBranch: each) = (aWhole isOnLatestBranch: each) ]).
					self
						assert: anEntries branches leftBranchCount
						equals: aWhole leftBranchCount.
					theRecords == theRecordSets first
						ifTrue: [ self assert: anEntries branches computeCount equals: 1 ].
					aLast := anEntries ] ].
	^ aLast
]

{ #category : #examples }
GtLSessionReadingExamples >> claudeRecordsAsEntries [
	<gtExample>
	<return: #GtLSessionEntries>
	| aContent theKinds |
	aContent := (GtLSessionEntryReader claudeCodeOn: (self fileWithRecords: self claudeRecords)) readAll.
	theKinds := (aContent entriesOfKind: GtLSessionPrompt) collect: [ :each | each kind ].
	self assert: theKinds asArray equals: #(#prompt #meta #command #localCommandOutput #command #prompt #interrupt).
	self assert: (aContent entriesOfKind: GtLSessionUsage) size equals: 3.
	self assert: (aContent entriesOfKind: GtLSessionToolResult) size equals: 2.
	self assert: aContent title equals: 'Reading files'.
	self assert: aContent branches leftBranchCount equals: 0.
	self assert: (aContent entries allSatisfy: [ :each | aContent branches isOnLatestBranch: each ]).
	^ aContent
]

{ #category : #examples }
GtLSessionReadingExamples >> codexRolloutEntries [
	<gtExample>
	<return: #GtLSessionEntries>
	| aContent theTexts theUsage |
	aContent := (GtLSessionEntryReader codexOn: (self fileWithRecords: self codexRecords)) readAll.
	self assert: ((aContent entriesOfKind: GtLSessionPrompt) select: [ :each | each kind = #prompt ]) size equals: 1.
	theTexts := aContent entriesOfKind: GtLSessionAnswer.
	self assert: (theTexts collect: [ :each | each isRepeat ]) asArray equals: #(false true true).
	self assert: (aContent entriesOfKind: GtLSessionToolUse) size equals: 1.
	self assert: (aContent entriesOfKind: GtLSessionToolResult) first toolUse == (aContent entriesOfKind: GtLSessionToolUse) first.
	theUsage := aContent entriesOfKind: GtLSessionUsage.
	self assert: (theUsage collect: [ :each | each counts at: 'output' ]) asArray equals: #(10 5).
	self assert: (aContent entriesOfKind: GtLSessionTurnEnd) first reason equals: #completed.
	^ aContent
]

{ #category : #examples }
GtLSessionReadingExamples >> codexShellCallSummaryIsItsCommandLine [
	"Codex gives the command of a shell call as a list of words: the call's summary is the command line they make."

	<gtExample>
	<return: #GtLSessionToolUse>
	| aCall |
	aCall := ((GtLSessionEntryReader
			codexOn: (self fileWithRecords: self codexRecords)) readAll
			entriesOfKind: GtLSessionToolUse) first.
	self assert: aCall summary equals: 'shell ls'.
	^ aCall
]

{ #category : #examples }
GtLSessionReadingExamples >> compactionLinksTheBranchOverItsLogicalParent [
	<gtExample>
	<return: #GtLSessionEntries>
	| aContent |
	aContent := (GtLSessionEntryReader claudeCodeOn: (self fileWithRecords: {
		self record: 'user' uuid: 'u1' parent: nil message: 'First.'.
		Dictionary new at: 'type' put: 'system'; at: 'subtype' put: 'compact_boundary'; at: 'uuid' put: 'b1'; at: 'parentUuid' put: nil; at: 'logicalParentUuid' put: 'u1';
			at: 'compactMetadata' put: (Dictionary new at: 'trigger' put: 'manual'; at: 'preTokens' put: 900; yourself); yourself.
		(self record: 'user' uuid: 's1' parent: 'b1' message: 'Summary of before.') at: 'isCompactSummary' put: true; yourself.
		self record: 'user' uuid: 'u2' parent: 's1' message: 'Second.'})) readAll.
	self assert: (aContent entriesOfKind: GtLSessionCompaction) first preTokens equals: 900.
	self assert: ((aContent entriesOfKind: GtLSessionPrompt) collect: [ :each | each kind ]) asArray equals: #(#prompt #compactSummary #prompt).
	self assert: (aContent entries allSatisfy: [ :each | aContent branches isOnLatestBranch: each ]).
	^ aContent
]

{ #category : #examples }
GtLSessionReadingExamples >> printStringsCountInTheSingularAndThePlural [
	"The objects of a read print how much they hold, the first thing an agent reads of them: one of a thing in the singular, other counts in the plural."

	<gtExample>
	<return: #GtLSessionEntries>
	| aFile anEntries aBatch |
	aFile := self fileWithRecords: {self promptRecord}.
	anEntries := (GtLSessionEntryReader claudeCodeOn: aFile) readAll.
	self assert: anEntries printString equals: '1 entry from 1 record of ' , aFile fullName.
	self assert: anEntries branches printString equals: 'branches of 1 record, 0 left'.
	aBatch := (GtLSessionEntryReader claudeCodeOn: aFile) nextBatchMaxBytes: aFile size.
	self assert: aBatch printString equals: '1 entry from 1 record, ' , aFile size printString , ' bytes'.
	self
		assert: (GtLJsonLinesReader batchOfLine: '[' asByteArray) printString
		equals: '0 records, 1 problem, 0 bytes'.
	self assert: (GtLByteLines onBytes: 'a') printString equals: 'lines of 1 byte in memory'.
	self
		assert: (GtLLineSplitter new
				addBytes: 'a' do: [ :aLine :anOffset | ];
				yourself) printString
		equals: 'line splitter, 1 byte taken, a torn line of 1 byte waiting'.
	^ anEntries
]

{ #category : #examples }
GtLSessionReadingExamples >> replacedFileIsReadFromItsStart [
	<gtExample>
	<return: #GtLSessionEntryBatch>
	| aFile aReader aBatch |
	aFile := self fileWithRecords: {self promptRecord}.
	aReader := GtLSessionEntryReader claudeCodeOn: aFile.
	aReader readAll.
	aFile ensureDelete.
	aFile writeStreamDo: [ :aStream | 
		{self record: 'user' uuid: 'w1' parent: nil message: 'Another conversation, longer than the first.'.
			self record: 'user' uuid: 'w2' parent: 'w1' message: 'And more.'} do: [ :each | aStream nextPutAll: (self lineOf: each); lf ] ].
	aBatch := aReader nextBatchMaxBytes: 1000000.
	self assert: aBatch isRestart.
	self assert: aBatch recordCount equals: 2.
	^ aBatch
]

{ #category : #examples }
GtLSessionReadingExamples >> rewoundBranchIsLeft [
	<gtExample>
	<return: #GtLSessionEntries>
	| aContent theLeft |
	aContent := (GtLSessionEntryReader claudeCodeOn: (self fileWithRecords: {
		self record: 'user' uuid: 'u1' parent: nil message: 'Write a poem.'.
		(self record: 'assistant' uuid: 'a1' parent: 'u1' message: nil) at: 'message' put: (self assistantMessage: 'm1' blocks: {self text: 'Roses.'}); yourself.
		(self record: 'assistant' uuid: 'a2' parent: 'u1' message: nil) at: 'message' put: (self assistantMessage: 'm2' blocks: {self text: 'Violets.'}); yourself})) readAll.
	theLeft := (aContent entriesOfKind: GtLSessionAnswer) reject: [ :each | aContent branches isOnLatestBranch: each ].
	self assert: (theLeft collect: [ :each | each text ]) asArray equals: #('Roses.').
	self assert: aContent branches leftBranchCount equals: 1.
	^ aContent
]

{ #category : #examples }
GtLSessionReadingExamples >> shorterFileIsReadFromItsStart [
	<gtExample>
	<return: #GtLSessionEntryBatch>
	| aFile aReader aBatch |
	aFile := self fileWithRecords: (self claudeRecords first: 4).
	aReader := GtLSessionEntryReader claudeCodeOn: aFile.
	aReader readAll.
	aFile ensureDelete.
	aFile writeStreamDo: [ :aStream | aStream nextPutAll: (self lineOf: self promptRecord); lf ].
	aBatch := aReader nextBatchMaxBytes: 1000000.
	self assert: aBatch isRestart.
	self assert: aBatch recordCount equals: 1.
	^ aBatch
]

{ #category : #examples }
GtLSessionReadingExamples >> sidecarSubagentIsReadWithItsCall [
	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
	| aRoot aFolder aStore aSession theSubagents aContent |
	aRoot := FileSystem memory root.
	aFolder := aRoot / 'projects' / '-tmp-p'.
	aFolder ensureCreateDirectory.
	(aFolder / 's.jsonl') writeStreamDo: [ :aStream | 
		{(self record: 'user' uuid: 'u1' parent: nil message: 'Delegate.') at: 'cwd' put: '/tmp/p'; yourself.
			(self record: 'assistant' uuid: 'a1' parent: 'u1' message: nil) at: 'message' put: (self assistantMessage: 'm1' blocks: {self toolUse: 'task1' name: 'Agent'}); yourself}
			do: [ :each | aStream nextPutAll: (self lineOf: each); lf ] ].
	(aFolder / 's' / 'subagents') ensureCreateDirectory.
	(aFolder / 's' / 'subagents' / 'agent-ag1.jsonl') writeStreamDo: [ :aStream | 
		aStream nextPutAll: (self lineOf: ((self record: 'user' uuid: 'v1' parent: nil message: 'Count.') at: 'isSidechain' put: true; at: 'agentId' put: 'ag1'; yourself)); lf ].
	(aFolder / 's' / 'subagents' / 'agent-ag1.meta.json') writeStreamDo: [ :aStream | aStream nextPutAll: '{"toolUseId":"task1","agentType":"general-purpose","description":"Count"}' ].
	aStore := GtLClaudeCodeSessionStore on: aRoot.
	aStore read.
	aSession := aStore sessionWithId: 's'.
	theSubagents := aSession subagentSessions.
	self assert: theSubagents size equals: 1.
	self assert: theSubagents first toolUseId equals: 'task1'.
	aContent := theSubagents first readEntries.
	self assert: (aContent entries noneSatisfy: [ :each | each isSubagentContent ]).
	self assert: (aContent entriesOfKind: GtLSessionPrompt) first text equals: 'Count.'.
	^ aSession
]

{ #category : #examples }
GtLSessionReadingExamples >> splitCharacterAndCrlfOverSevenByteChunks [
	<gtExample>
	<return: #GtLSessionEntries>
	| aFile aReader aContent |
	aFile := self memoryFile.
	aFile binaryWriteStreamDo: [ :aStream | 
		aStream nextPutAll: (self lineOf: (self record: 'user' uuid: 'u1' parent: nil message: 'Grüße, ünïcödé ✓')) utf8Encoded; nextPut: 13; nextPut: 10 ].
	aReader := (GtLSessionEntryReader claudeCodeOn: aFile) chunkSize: 7; yourself.
	aContent := GtLSessionEntries on: aReader.
	[ | aBatch | aBatch := aReader nextBatchMaxBytes: 7. aContent addBatch: aBatch. aBatch bytes > 0 ] whileTrue.
	self assert: aContent problems isEmpty.
	self assert: (aContent entriesOfKind: GtLSessionPrompt) first text equals: 'Grüße, ünïcödé ✓'.
	^ aContent
]

{ #category : #examples }
GtLSessionReadingExamples >> storedSessionPlainView [
	<gtExample>
	<return: #GtPhlowColumnedListView>
	| aContent aView |
	aContent := self claudeRecordsAsEntries.
	aView := aContent gtConversationFor: GtPhlowEmptyView new.
	self assert: aView title equals: 'Conversation'.
	self assert: (aContent conversationEntries collect: [ :each | each kindName ]) asArray equals: #('Prompt' 'Usage' 'ToolUse' 'ToolUse' 'ToolResult' 'ToolResult' 'Usage' 'Answer' 'Prompt' 'Prompt' 'Prompt' 'Usage' 'Answer' 'Prompt' 'Prompt' 'Title').
	^ aView
]

{ #category : #examples }
GtLSessionReadingExamples >> subagentLinkTakesTheDescriptionOfItsCall [
	"A sub-agent's result in newer Claude Code versions leaves out the description given to the Agent call; the link takes it from the call, and keeps the result's own when it has one."

	<gtExample>
	<return: #GtLSessionEntries>
	| aRoot aFolder aFile theEntries theLinks anAgentCall |
	anAgentCall := [ :anId :aDescription | 
		(self toolUse: anId name: 'Agent')
			at: 'input'
				put: (Dictionary new
						at: 'description' put: aDescription;
						at: 'prompt' put: 'Count the words.';
						yourself);
			yourself ].
	aRoot := FileSystem memory root.
	aFolder := (aRoot / 'projects' / '-tmp-p') ensureCreateDirectory.
	aFile := aFolder / 's.jsonl'.
	aFile
		writeStreamDo: [ :aStream | 
			{self
					record: 'user'
					uuid: 'u1'
					parent: nil
					message: 'Delegate.'.
				(self
					record: 'assistant'
					uuid: 'a1'
					parent: 'u1'
					message: nil)
					at: 'message'
						put: (self
								assistantMessage: 'm1'
								blocks: {anAgentCall value: 't1' value: 'Count words'.
										anAgentCall value: 't2' value: 'Count lines'});
					yourself.
				(self
					record: 'user'
					uuid: 'r1'
					parent: 'a1'
					message: {self toolResult: 't1'})
					at: 'toolUseResult'
						put: (Dictionary new
								at: 'agentId' put: 'ag1';
								at: 'status' put: 'completed';
								yourself);
					yourself.
				(self
					record: 'user'
					uuid: 'r2'
					parent: 'r1'
					message: {self toolResult: 't2'})
					at: 'toolUseResult'
						put: (Dictionary new
								at: 'agentId' put: 'ag2';
								at: 'description' put: 'Lines';
								at: 'status' put: 'completed';
								yourself);
					yourself}
				do: [ :each | 
					aStream
						nextPutAll: (self lineOf: each);
						lf ] ].
	theEntries := (GtLClaudeCodeStoredSession on: aFile) readEntries.
	theLinks := theEntries entriesOfKind: GtLSessionSubagentLink.
	self
		assert: (theLinks collect: [ :each | each agentId -> each description ]) asArray
		equals: {'ag1' -> 'Count words'.
				'ag2' -> 'Lines'}.
	^ theEntries
]

{ #category : #examples }
GtLSessionReadingExamples >> tornLastLineWaitsForItsNewline [
	<gtExample>
	<return: #GtLSessionEntryReader>
	| aFile aReader aLine aBatch |
	aFile := self memoryFile.
	aLine := (self lineOf: self promptRecord) utf8Encoded.
	aFile binaryWriteStreamDo: [ :aStream | aStream nextPutAll: (aLine first: 20) ].
	aReader := GtLSessionEntryReader claudeCodeOn: aFile.
	aBatch := aReader nextBatchMaxBytes: 1000000.
	self assert: aBatch recordCount equals: 0.
	self assert: aReader lines pendingBytes equals: 20.
	aFile binaryWriteStreamDo: [ :aStream | aStream setToEnd; nextPutAll: (aLine allButFirst: 20); nextPut: 10 ].
	aBatch := aReader nextBatchMaxBytes: 1000000.
	self assert: aBatch recordCount equals: 1.
	self assert: aBatch entries first record offset equals: 0.
	self assert: aReader lines pendingBytes equals: 0.
	self assert: (aReader nextBatchMaxBytes: 1000000) isUnchanged.
	^ aReader
]
