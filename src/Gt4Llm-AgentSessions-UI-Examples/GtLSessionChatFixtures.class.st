"
I give the examples of the stored session's viewer their sessions: the records of my superclass {{gtClass:GtLSessionFixtures}} written as the file of a session in a Claude Code store in memory ({{gtMethod:GtLSessionChatFixtures>>#storedSessionWithRecords:}}, a {{gtClass:GtLCountingClaudeCodeStoredSession}}, which counts its reads), the chat of such a file ({{gtMethod:GtLSessionChatFixtures>>#chatOfRecords:}}), a deterministic large session ({{gtMethod:GtLSessionChatFixtures>>#largeClaudeRecordsOfTurns:callsPerTurn:}}), a session whose sub-agent ran inline, as a side chain ({{gtMethod:GtLSessionChatFixtures>>#sideChainRecords}}), and sessions of the cases a chat shows apart: a turn a background task started ({{gtMethod:GtLSessionChatFixtures>>#triggeredTurnRecords}}), a rewind ({{gtMethod:GtLSessionChatFixtures>>#rewoundRecords}}), an image prompt, a rejected call and a long command output ({{gtMethod:GtLSessionChatFixtures>>#oddTurnRecords}}), an answer in several messages ({{gtMethod:GtLSessionChatFixtures>>#severalAnswersRecords}}), facts before the first prompt ({{gtMethod:GtLSessionChatFixtures>>#factsBeforeThePromptRecords}}), and a turn of many tools whose work is longer than the steps a work shows at first ({{gtMethod:GtLSessionChatFixtures>>#workOfManyToolsRecords}}). A chat can also grow from a reader ({{gtMethod:GtLSessionChatFixtures>>#growingChatOf:}}, {{gtMethod:GtLSessionChatFixtures>>#grow:from:inBatchesOf:}}), to compare with the chat of the whole file ({{gtMethod:GtLSessionChatFixtures>>#shapeOf:}}).

I have no examples of my own; my subclasses here are {{gtClass:GtLSessionChatExamples}} and {{gtClass:GtLSessionChatElementExamples}}.
"
Class {
	#name : #GtLSessionChatFixtures,
	#superclass : #GtLSessionFixtures,
	#category : #'Gt4Llm-AgentSessions-UI-Examples-Support'
}

{ #category : #support }
GtLSessionChatFixtures >> bytesOfRecords: theRecords [
	"The bytes theRecords take in a file, one line each: what a reader reads to have read them."

	^ theRecords
		inject: 0
		into: [ :aSum :each | aSum + (self lineOf: each) utf8Encoded size + 1 ]
]

{ #category : #support }
GtLSessionChatFixtures >> chatOfRecords: theRecords [
	^ GtLSessionChat on: (self storedSessionWithRecords: theRecords) readEntries
]

{ #category : #fixtures }
GtLSessionChatFixtures >> factsBeforeThePromptRecords [
	"A session whose file has, before its first prompt, the end of a turn and an answer without content with its usage: facts of no turn."

	^ {Dictionary new
			at: 'type' put: 'system';
			at: 'subtype' put: 'turn_duration';
			at: 'uuid' put: 'd0';
			at: 'parentUuid' put: nil;
			at: 'durationMs' put: 1000;
			yourself.
		(self
			record: 'assistant'
			uuid: 'a0'
			parent: 'd0'
			message: nil)
			at: 'message' put: (self assistantMessage: 'm0' blocks: #());
			yourself.
		self
			record: 'user'
			uuid: 'u1'
			parent: 'a0'
			message: 'Look around.'.
		(self
			record: 'assistant'
			uuid: 'a1'
			parent: 'u1'
			message: nil)
			at: 'message'
				put: (self assistantMessage: 'm1' blocks: {self text: 'Done.'});
			yourself}
]

{ #category : #support }
GtLSessionChatFixtures >> grow: aChat from: aReader inBatchesOf: aSize [
	"Gives aChat the batches aReader reads, each of at most aSize bytes, to the end of the file; answers what each batch changed (GtLSessionChat>>#addBatch:)."

	| theChanges aBatch |
	theChanges := OrderedCollection new.
	[ aBatch := aReader nextBatchMaxBytes: aSize.
	aBatch isUnchanged ] whileFalse: [ theChanges add: (aChat addBatch: aBatch) ].
	^ theChanges
]

{ #category : #support }
GtLSessionChatFixtures >> growingChatOf: aReader [
	"An empty chat of aReader's file, to grow with the batches aReader reads."

	^ GtLSessionChat on: (GtLSessionEntries on: aReader)
]

{ #category : #support }
GtLSessionChatFixtures >> largeClaudeRecordsOfTurns: aTurnCount callsPerTurn: aCallCount [
	"A deterministic Claude Code session of aTurnCount turns, each a prompt, aCallCount Read calls with their results and an answer."

	| theRecords aParent |
	theRecords := OrderedCollection new.
	aParent := nil.
	1
		to: aTurnCount
		do: [ :aTurn | 
			| aPromptId |
			aPromptId := 'u' , aTurn printString.
			theRecords
				add: (self
						record: 'user'
						uuid: aPromptId
						parent: aParent
						message: 'Prompt ' , aTurn printString , ': read the files of part '
								, aTurn printString , '.').
			aParent := aPromptId.
			1
				to: aCallCount
				do: [ :aCall | 
					| aCallId aUseId aResultId |
					aCallId := 't' , aTurn printString , '-' , aCall printString.
					aUseId := 'a' , aCallId.
					aResultId := 'r' , aCallId.
					theRecords
						add: ((self
								record: 'assistant'
								uuid: aUseId
								parent: aParent
								message: nil)
								at: 'message'
									put: (self
											assistantMessage: 'm' , aCallId
											blocks: {(self toolUse: aCallId name: 'Read')
														at: 'input'
															put: (Dictionary new
																	at: 'file_path'
																		put: '/tmp/p/file-' , aCall printString , '.st';
																	yourself);
														yourself});
								yourself).
					theRecords
						add: (self
								record: 'user'
								uuid: aResultId
								parent: aUseId
								message: {self toolResult: aCallId}).
					aParent := aResultId ].
			theRecords
				add: ((self
						record: 'assistant'
						uuid: 'e' , aTurn printString
						parent: aParent
						message: nil)
						at: 'message'
							put: (self
									assistantMessage: 'n' , aTurn printString
									blocks: {self
												text: 'Part ' , aTurn printString , ' is read: ' , (String new: 200 withAll: $x) , '.'});
						yourself).
			aParent := 'e' , aTurn printString ].
	^ theRecords asArray
]

{ #category : #fixtures }
GtLSessionChatFixtures >> longCommandOutput [
	"A local command's output of 255 characters, longer than one line of a card."

	^ String
		streamContents: [ :aStream | 
			(1 to: 16)
				do: [ :each | aStream nextPutAll: 'Context line ' , (each printPaddedWith: $0 to: 2) ]
				separatedBy: [ aStream space ] ]
]

{ #category : #fixtures }
GtLSessionChatFixtures >> oddTurnRecords [
	"A prompt that is only an image, a tool call the user rejected, and a local command with a long output."

	^ {self
			record: 'user'
			uuid: 'u1'
			parent: nil
			message: {Dictionary new
						at: 'type' put: 'image';
						at: 'source'
							put: (Dictionary new
									at: 'type' put: 'base64';
									at: 'media_type' put: 'image/png';
									at: 'data' put: 'iVBORw0KGgo=';
									yourself);
						yourself}.
		(self
			record: 'assistant'
			uuid: 'a1'
			parent: 'u1'
			message: nil)
			at: 'message'
				put: (self
						assistantMessage: 'm1'
						blocks: {(self toolUse: 't1' name: 'Bash')
									at: 'input'
										put: (Dictionary new
												at: 'command' put: 'rm -r build';
												yourself);
									yourself});
			yourself.
		self
			record: 'user'
			uuid: 'r1'
			parent: 'a1'
			message: {(self toolResult: 't1')
						at: 'is_error' put: true;
						at: 'content'
							put: 'The user doesn''t want to proceed with this tool use. The tool use was rejected.';
						yourself}.
		(self
			record: 'assistant'
			uuid: 'a2'
			parent: 'r1'
			message: nil)
			at: 'message'
				put: (self assistantMessage: 'm2' blocks: {self text: 'I left the build folder.'});
			yourself.
		self
			record: 'user'
			uuid: 'c1'
			parent: 'a2'
			message: '<command-name>/context</command-name>'.
		self
			record: 'user'
			uuid: 'c2'
			parent: 'c1'
			message: '<local-command-stdout>' , self longCommandOutput
					, '</local-command-stdout>'}
]

{ #category : #support }
GtLSessionChatFixtures >> readersOfAllSessions [
	"A reader for the file of each session of my fixtures, by name: my superclass's record sets with the reader of their agent, and the sessions of a chat."

	| theReaders |
	theReaders := OrderedCollection new.
	GtLSessionFixtures recordSetReaders
		do: [ :each | 
			theReaders
				add: each key
						-> [ GtLSessionEntryReader
								perform: each value
								with: (self fileWithRecords: (self perform: each key)) ] ].
	#(#apiErrorRecords #bashModeRecords #interruptedToolRecords #factsBeforeThePromptRecords #oddTurnRecords #rewoundRecords #severalAnswersRecords #sideChainRecords #triggeredTurnRecords)
		do: [ :aSelector | 
			theReaders
				add: aSelector
						-> [ GtLSessionEntryReader
								claudeCodeOn: (self fileWithRecords: (self perform: aSelector)) ] ].
	^ theReaders
]

{ #category : #fixtures }
GtLSessionChatFixtures >> retriedStepRecords [
	"A turn whose second call, Read, is left by a retry from the result of the first, Bash: the agent called Grep instead and answered."

	^ {self
			record: 'user'
			uuid: 'u1'
			parent: nil
			message: 'P1'.
		(self
			record: 'assistant'
			uuid: 'a1'
			parent: 'u1'
			message: nil)
			at: 'message'
				put: (self assistantMessage: 'm1' blocks: {self toolUse: 't1' name: 'Bash'});
			yourself.
		self
			record: 'user'
			uuid: 'r1'
			parent: 'a1'
			message: {self toolResult: 't1'}.
		(self
			record: 'assistant'
			uuid: 'a2'
			parent: 'r1'
			message: nil)
			at: 'message'
				put: (self assistantMessage: 'm2' blocks: {self toolUse: 't2' name: 'Read'});
			yourself.
		self
			record: 'user'
			uuid: 'r2'
			parent: 'a2'
			message: {self toolResult: 't2'}.
		(self
			record: 'assistant'
			uuid: 'a3'
			parent: 'r1'
			message: nil)
			at: 'message'
				put: (self assistantMessage: 'm3' blocks: {self toolUse: 't3' name: 'Grep'});
			yourself.
		self
			record: 'user'
			uuid: 'r3'
			parent: 'a3'
			message: {self toolResult: 't3'}.
		(self
			record: 'assistant'
			uuid: 'a4'
			parent: 'r3'
			message: nil)
			at: 'message'
				put: (self assistantMessage: 'm4' blocks: {self text: 'Done.'});
			yourself}
]

{ #category : #fixtures }
GtLSessionChatFixtures >> rewoundRecords [
	"A session rewound to its start: the first prompt and its answer are left, and the prompt written again after the rewind has its own answer."

	^ {self
			record: 'user'
			uuid: 'u1'
			parent: nil
			message: 'First question.'.
		(self
			record: 'assistant'
			uuid: 'a1'
			parent: 'u1'
			message: nil)
			at: 'message'
				put: (self assistantMessage: 'm1' blocks: {self text: 'First answer.'});
			yourself.
		self
			record: 'user'
			uuid: 'u2'
			parent: nil
			message: 'Asked again.'.
		(self
			record: 'assistant'
			uuid: 'a2'
			parent: 'u2'
			message: nil)
			at: 'message'
				put: (self assistantMessage: 'm2' blocks: {self text: 'Second answer.'});
			yourself}
]

{ #category : #fixtures }
GtLSessionChatFixtures >> severalAnswersRecords [
	"A turn whose agent answers in two messages, the second longer than the text limit of a card."

	^ {self
			record: 'user'
			uuid: 'u1'
			parent: nil
			message: 'Write a lot.'.
		(self
			record: 'assistant'
			uuid: 'a1'
			parent: 'u1'
			message: nil)
			at: 'message'
				put: (self assistantMessage: 'm1' blocks: {self text: 'Here it is.'});
			yourself.
		(self
			record: 'assistant'
			uuid: 'a2'
			parent: 'a1'
			message: nil)
			at: 'message'
				put: (self assistantMessage: 'm2' blocks: {self text: (String new: 5000 withAll: $a)});
			yourself}
]

{ #category : #support }
GtLSessionChatFixtures >> shapeOf: aChat [
	"What the chat shows of each turn, without the identity of its objects, so that two chats of the same file compare."

	^ aChat turns asArray
		collect: [ :each | 
			{each prompt ifNotNil: [ :aPrompt | aPrompt kind -> aPrompt text ].
				each trigger notNil.
				(each toolCalls collect: [ :aCall | aCall name -> aCall status ]) asArray.
				(each shownAnswers collect: [ :anAnswer | anAnswer text ]) asArray.
				each work size.
				(each events collect: [ :anEvent | anEvent kindName ]) asArray.
				each isInterrupted.
				each outputTokens.
				each duration.
				each isOnLatestBranch.
				each storedState kind} ]
]

{ #category : #support }
GtLSessionChatFixtures >> sideChainRecords [
	"A session whose Task call ran its sub-agent inline, as a side chain of the session's file (older Claude Code)."

	^ {STONJSON
			fromString: '{"type":"user","uuid":"u1","sessionId":"s","message":{"role":"user","content":"Go."}}'.
		STONJSON
			fromString: '{"type":"assistant","uuid":"a1","parentUuid":"u1","sessionId":"s","message":{"id":"m1","model":"x","content":[{"type":"tool_use","id":"t1","name":"Task","input":{"prompt":"Inline."}}]}}'.
		STONJSON
			fromString: '{"type":"user","uuid":"c1","parentUuid":null,"isSidechain":true,"sessionId":"s","message":{"role":"user","content":"Inline."}}'.
		STONJSON
			fromString: '{"type":"assistant","uuid":"c2","parentUuid":"c1","isSidechain":true,"sessionId":"s","message":{"id":"mc","model":"x","content":[{"type":"text","text":"Inline answer."}]}}'.
		STONJSON
			fromString: '{"type":"user","uuid":"r1","parentUuid":"a1","sessionId":"s","message":{"role":"user","content":[{"type":"tool_result","tool_use_id":"t1","content":"Inline answer."}]}}'.
		STONJSON
			fromString: '{"type":"assistant","uuid":"a2","parentUuid":"r1","sessionId":"s","message":{"id":"m2","model":"x","content":[{"type":"text","text":"The sub-agent answered."}]}}'}
]

{ #category : #support }
GtLSessionChatFixtures >> storedSessionWithRecords: theRecords [
	"A stored session whose file, in the folder of a Claude Code store in memory, holds theRecords (of session s)."

	| aFile |
	aFile := FileSystem memory root / 'projects' / '-tmp-p' / 's.jsonl'.
	aFile parent ensureCreateDirectory.
	aFile
		writeStreamDo: [ :aStream | 
			theRecords
				do: [ :each | 
					aStream
						nextPutAll: (self lineOf: each);
						lf ] ].
	^ GtLCountingClaudeCodeStoredSession on: aFile
]

{ #category : #fixtures }
GtLSessionChatFixtures >> triggeredTurnRecords [
	"A session whose turn starts a background command and ends (its duration is recorded, in the record the next one goes on from, as in the files of Claude Code); the command's task notification then comes as a plain user record, and the agent answers it in a turn of its own."

	^ {self
			record: 'user'
			uuid: 'u1'
			parent: nil
			message: 'Run the tests in the background.'.
		(self
			record: 'assistant'
			uuid: 'a1'
			parent: 'u1'
			message: nil)
			at: 'message'
				put: (self
						assistantMessage: 'm1'
						blocks: {(self toolUse: 'call-bg' name: 'Bash')
									at: 'input'
										put: (Dictionary new
												at: 'command' put: 'make test';
												at: 'run_in_background' put: true;
												yourself);
									yourself});
			yourself.
		(self
			record: 'user'
			uuid: 'r1'
			parent: 'a1'
			message: {self toolResult: 'call-bg'})
			at: 'toolUseResult'
				put: (Dictionary new
						at: 'backgroundTaskId' put: 'bg1';
						yourself);
			yourself.
		(self
			record: 'assistant'
			uuid: 'a2'
			parent: 'r1'
			message: nil)
			at: 'message'
				put: (self assistantMessage: 'm2' blocks: {self text: 'Started the tests.'});
			yourself.
		Dictionary new
			at: 'type' put: 'system';
			at: 'subtype' put: 'turn_duration';
			at: 'uuid' put: 'd2';
			at: 'parentUuid' put: 'a2';
			at: 'durationMs' put: 2000;
			yourself.
		self
			record: 'user'
			uuid: 'n4'
			parent: 'd2'
			message: '<task-notification><task-id>bg1</task-id><status>completed</status><summary>Background command "make test" completed</summary></task-notification>'.
		(self
			record: 'assistant'
			uuid: 'a5'
			parent: 'n4'
			message: nil)
			at: 'message'
				put: (self assistantMessage: 'm5' blocks: {self text: 'The tests passed.'});
			yourself}
]

{ #category : #fixtures }
GtLSessionChatFixtures >> workOfManyToolsRecords [
	"A session of two turns: the first of 122 tool calls of five tools (102 Bash, of which 7 failed, 10 of the MCP server gt-image, 4 Monitor, 3 Read and 3 Write), the second of one Read call."

	| theRecords aParent theNames |
	theNames := (Array new: 102 withAll: 'Bash')
			, (Array new: 10 withAll: 'mcp__gt-image__smalltalkCodeEvaluation')
			, (Array new: 4 withAll: 'Monitor') , (Array new: 3 withAll: 'Read')
			, (Array new: 3 withAll: 'Write').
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
			| anId aResult |
			anId := 't' , anIndex printString.
			theRecords
				add: ((self
						record: 'assistant'
						uuid: 'a' , anId
						parent: aParent
						message: nil)
						at: 'message'
							put: (self
									assistantMessage: 'm' , anId
									blocks: {(self toolUse: anId name: aName)
												at: 'input'
													put: (Dictionary new
															at: 'command' put: 'bash check-' , anIndex printString , '.sh';
															yourself);
												yourself});
						yourself).
			aResult := self toolResult: anId.
			anIndex <= 7 ifTrue: [ aResult at: 'is_error' put: true ].
			theRecords
				add: (self
						record: 'user'
						uuid: 'r' , anId
						parent: 'a' , anId
						message: {aResult}).
			aParent := 'r' , anId ].
	theRecords
		add: ((self
				record: 'assistant'
				uuid: 'e1'
				parent: aParent
				message: nil)
				at: 'message'
					put: (self assistantMessage: 'n1' blocks: {self text: 'Every part is **checked**.'});
				yourself).
	theRecords
		add: (self
				record: 'user'
				uuid: 'u2'
				parent: 'e1'
				message: 'Read the notes.').
	theRecords
		add: ((self
				record: 'assistant'
				uuid: 'a2'
				parent: 'u2'
				message: nil)
				at: 'message'
					put: (self assistantMessage: 'm2' blocks: {self toolUse: 'x1' name: 'Read'});
				yourself).
	theRecords
		add: (self
				record: 'user'
				uuid: 'r2'
				parent: 'a2'
				message: {self toolResult: 'x1'}).
	theRecords
		add: ((self
				record: 'assistant'
				uuid: 'e2'
				parent: 'r2'
				message: nil)
				at: 'message'
					put: (self assistantMessage: 'n2' blocks: {self text: 'The notes are read.'});
				yourself).
	^ theRecords asArray
]
