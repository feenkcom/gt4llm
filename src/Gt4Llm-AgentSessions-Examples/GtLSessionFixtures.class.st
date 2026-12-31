"
I provide synthetic records of Claude Code and Codex sessions, and the helpers that write them as files, for the examples of reading.

A record is a dictionary in the shape the agent writes as one JSON line; the shapes follow what real files hold. My main records:
- {{gtMethod:GtLSessionFixtures>>#claudeRecords}}: a short Claude Code conversation with several kinds of user text (a prompt, a system reminder, slash commands, a local command's output, an interrupt), two parallel tool calls of one answer, a message's usage repeated on each of its records, and a title.
- {{gtMethod:GtLSessionFixtures>>#realShapeRecords}}: the shapes seen in real Claude Code files: an Agent call run in the background whose result comes later as a task notification, a background command, a prompt typed while the agent worked (a queued command), a compaction whose logical parent is not in the file, a retried answer, record types without uuid and a type the decoder does not know.
- {{gtMethod:GtLSessionFixtures>>#codexRecords}}: a short Codex rollout (a thread's file): a prompt, a shell call and its output, token counts, the answer, the end of the turn.
- {{gtMethod:GtLSessionFixtures>>#codexRealShapeRecords}}: a Codex rollout in the shapes seen in real files: item_completed events, custom tool calls, token_usage_record and world_state.
- {{gtMethod:GtLSessionFixtures>>#nestedSubagentStore}}: a Claude Code store in memory whose session has sub-agents in sidecar files (a sub-agent's own file in the folder named after the session), one nested in another and one of a workflow.
- {{gtMethod:GtLSessionFixtures>>#workflowSubagentStore}}: a Claude Code store in memory whose session has a Workflow call whose two agents wrote their own files in the run's folder.
- {{gtMethod:GtLSessionFixtures>>#reportedSubagentStore}}: a Claude Code store in memory whose Agent call's result reports its sub-agent's tool uses, tokens and duration, next to the sub-agent's own file.
- {{gtMethod:GtLSessionFixtures>>#apiErrorRecords}}: a Claude Code conversation whose first answer is an error of the API.

Smaller records of one shape each: {{gtMethod:GtLSessionFixtures>>#bashModeRecords}} (a command run in bash mode and its output), {{gtMethod:GtLSessionFixtures>>#interruptedToolRecords}} (a tool the user interrupted while it ran) and {{gtMethod:GtLSessionFixtures>>#backOntoALeftBranchRecords}} (a record that goes on from the branch a rewind left).

To build other records and files: record:uuid:parent:message:, assistantMessage:blocks:, toolUse:name:, toolResult:, and {{gtMethod:GtLSessionFixtures>>#fileWithRecords:}}, which writes records to a new file in a memory file system, and {{gtMethod:GtLSessionFixtures>>#unopenableFileWithRecords:}}, a file that cannot be opened for reading.

I have no examples of my own; my subclasses here are {{gtClass:GtLSessionReadingExamples}}, {{gtClass:GtLSessionRealShapeExamples}} and {{gtClass:GtLSessionRuleExamples}}. In Gt4Llm-ACP, GtLACPStoredSessionBuilderExamples subclasses me and GtLACPStoredSessionExamples uses my sub-agent store; examples of consumers outside gt4llm read my records too. A change to a record can change what all of them find.

{{gtExample:GtLSessionRealShapeExamples>>#realShapeEntries|codeExpanded=false|previewExpanded=true|previewShow=#gtConversationFor:|previewHeight=250}}
"
Class {
	#name : #GtLSessionFixtures,
	#superclass : #Object,
	#category : #'Gt4Llm-AgentSessions-Examples-Support'
}

{ #category : #'gt - views' }
GtLSessionFixtures class >> gtFixtureEntriesFor: aView [
	<gtView>
	<gtClassView>
	^ aView columnedList
		title: 'Read entries';
		priority: 6;
		question: 'What does the reading layer make of each record set, read from a file as a session file is: how many entries and problems, and which conversation?';
		items: [ self readRecordSets ];
		column: 'Record set'
			text: [ :each | each key ]
			width: 220;
		column: 'Entries'
			text: [ :each | each value entries size printString ]
			width: 70;
		column: 'Problems'
			text: [ :each | each value problems size printString ]
			width: 70;
		column: 'Read' text: [ :each | each value printString ];
		send: [ :each | each value ]
]

{ #category : #'gt - views' }
GtLSessionFixtures class >> gtFixtureRecordsFor: aView [
	<gtView>
	<gtClassView>
	^ aView columnedTree
		title: 'Fixture records';
		priority: 5;
		question: 'Which records do the fixtures give, set by set, with the type of each record?';
		items: [ self recordSets ];
		children: [ :each | each isAssociation ifTrue: [ each value ] ifFalse: [ #() ] ];
		column: 'Record'
			text: [ :each | 
				each isAssociation
					ifTrue: [ each key ]
					ifFalse: [ each at: 'type' ifAbsent: [ '(no type)' ] ] ]
			width: 220;
		column: 'Content'
			text: [ :each | 
				each isAssociation
					ifTrue: [ each value size printString , ' records' ]
					ifFalse: [ (STONJSON toString: each) truncateTo: 200 ] ];
		send: [ :each | each isAssociation ifTrue: [ each value ] ifFalse: [ each ] ]
]

{ #category : #'gt - views' }
GtLSessionFixtures class >> gtFixtureSubagentStoreFor: aView [
	<gtView>
	<gtClassView>
	^ aView forward
		title: 'Sub-agent store';
		priority: 7;
		question: 'Which sessions does the fixture store with nested sub-agents list?';
		object: [ self new nestedSubagentStore ];
		view: #gtSessionsFor:
]

{ #category : #private }
GtLSessionFixtures class >> readRecordSets [
	"My record sets, each written to a file and read by the reader of its agent, as the reading layer reads a session file"

	| aFixtures |
	aFixtures := self new.
	^ self recordSetReaders
		collect: [ :each | 
			each key asString
				-> (GtLSessionEntryReader
						perform: each value
						with: (aFixtures fileWithRecords: (aFixtures perform: each key))) readAll ]
]

{ #category : #private }
GtLSessionFixtures class >> recordSetReaders [
	"My record sets, each with the GtLSessionEntryReader class method that reads its agent's session files"

	^ {#claudeRecords -> #claudeCodeOn:.
		#realShapeRecords -> #claudeCodeOn:.
		#codexRecords -> #codexOn:.
		#codexRealShapeRecords -> #codexOn:}
]

{ #category : #private }
GtLSessionFixtures class >> recordSets [
	"My record sets, each named by the method that answers it"

	| aFixtures |
	aFixtures := self new.
	^ self recordSetReaders
		collect: [ :each | each key asString -> (aFixtures perform: each key) ]
]

{ #category : #fixtures }
GtLSessionFixtures >> apiErrorRecords [
	"A Claude Code conversation whose first answer is an error of the API, which Claude Code writes as an assistant record with isApiErrorMessage set, and whose second prompt gets an answer."

	^ {self
			record: 'user'
			uuid: 'u1'
			parent: nil
			message: 'Look around.'.
		(self
			record: 'assistant'
			uuid: 'a2'
			parent: 'u1'
			message: nil)
			at: 'message'
				put: (self
						assistantMessage: 'm2'
						blocks: {self text: 'API Error: Request timed out.'});
			at: 'isApiErrorMessage' put: true;
			yourself.
		self
			record: 'user'
			uuid: 'u3'
			parent: 'a2'
			message: 'Try again.'.
		(self
			record: 'assistant'
			uuid: 'a4'
			parent: 'u3'
			message: nil)
			at: 'message'
				put: (self assistantMessage: 'm4' blocks: {self text: 'Done.'});
			yourself}
]

{ #category : #fixtures }
GtLSessionFixtures >> assistantMessage: anId blocks: theBlocks [
	^ Dictionary new
		at: 'id' put: anId;
		at: 'model' put: 'claude-test';
		at: 'content' put: theBlocks;
		at: 'usage' put: (Dictionary new at: 'input_tokens' put: 3; at: 'output_tokens' put: 7; yourself);
		yourself
]

{ #category : #fixtures }
GtLSessionFixtures >> backOntoALeftBranchRecords [
	"A rewind to the first answer leaves the second prompt and its answer, and then the agent goes on from that answer: its branch is the latest again, and the prompt of the rewind is left."

	^ {self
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
		self
			record: 'user'
			uuid: 'u2'
			parent: 'a1'
			message: 'Go on.'.
		(self
			record: 'assistant'
			uuid: 'a2'
			parent: 'u2'
			message: nil)
			at: 'message'
				put: (self assistantMessage: 'm2' blocks: {self text: 'Violets.'});
			yourself.
		self
			record: 'user'
			uuid: 'u3'
			parent: 'a1'
			message: 'Write another.'.
		(self
			record: 'assistant'
			uuid: 'a3'
			parent: 'a2'
			message: nil)
			at: 'message'
				put: (self assistantMessage: 'm3' blocks: {self text: 'Are blue.'});
			yourself}
]

{ #category : #records }
GtLSessionFixtures >> bashModeRecords [
	"A command the user ran in bash mode (! git status) and its output, between a turn and the prompt that refers to that output."

	^ {self
			record: 'user'
			uuid: 'u1'
			parent: nil
			message: 'Look around.'.
		(self
			record: 'assistant'
			uuid: 'a1'
			parent: 'u1'
			message: nil)
			at: 'message'
				put: (self assistantMessage: 'm1' blocks: {self text: 'Done.'});
			yourself.
		self
			record: 'user'
			uuid: 'b1'
			parent: 'a1'
			message: '<bash-input>git status</bash-input>'.
		self
			record: 'user'
			uuid: 'b2'
			parent: 'b1'
			message: '<bash-stdout>On branch main, 3 files changed</bash-stdout><bash-stderr></bash-stderr>'.
		self
			record: 'user'
			uuid: 'u2'
			parent: 'b2'
			message: 'Fix what git status shows.'.
		(self
			record: 'assistant'
			uuid: 'a2'
			parent: 'u2'
			message: nil)
			at: 'message'
				put: (self assistantMessage: 'm2' blocks: {self text: 'Fixed.'});
			yourself}
]

{ #category : #fixtures }
GtLSessionFixtures >> claudeRecords [
	"A session with several kinds of user text, a parallel tool call, usage repeated per message id, a local command, a slash command, titles."
	^ {self record: 'user' uuid: 'u1' parent: nil message: 'Read the file.'.
		(self record: 'assistant' uuid: 'a1' parent: 'u1' message: nil)
			at: 'message' put: (self assistantMessage: 'm1' blocks: {self toolUse: 't1' name: 'Read'}); yourself.
		(self record: 'assistant' uuid: 'a2' parent: 'a1' message: nil)
			at: 'message' put: (self assistantMessage: 'm1' blocks: {self toolUse: 't2' name: 'Read'}); yourself.
		self record: 'user' uuid: 'r1' parent: 'a1' message: {self toolResult: 't1'}.
		self record: 'user' uuid: 'r2' parent: 'a2' message: {self toolResult: 't2'}.
		(self record: 'user' uuid: 'x1' parent: 'r2' message: '<system-reminder>be brief</system-reminder>') at: 'isMeta' put: true; yourself.
		(self record: 'assistant' uuid: 'a3' parent: 'x1' message: nil)
			at: 'message' put: (self assistantMessage: 'm2' blocks: {self text: 'Both read.'}); yourself.
		self record: 'user' uuid: 'c1' parent: 'a3' message: '<command-name>/model</command-name>'.
		self record: 'user' uuid: 'c2' parent: 'c1' message: '<local-command-stdout>Set model</local-command-stdout>'.
		self record: 'user' uuid: 'c3' parent: 'c2' message: '<command-name>/review</command-name><command-args>src</command-args>'.
		(self record: 'assistant' uuid: 'a4' parent: 'c3' message: nil)
			at: 'message' put: (self assistantMessage: 'm3' blocks: {self text: 'Reviewed.'}); yourself.
		self record: 'user' uuid: 'u2' parent: 'a4' message: 'Thanks.'.
		self record: 'user' uuid: 'i1' parent: 'u2' message: '[Request interrupted by user]'.
		Dictionary new at: 'type' put: 'ai-title'; at: 'aiTitle' put: 'Reading files'; at: 'sessionId' put: 's'; yourself}
]

{ #category : #fixtures }
GtLSessionFixtures >> codexRealShapeRecords [
	| aMeta |
	aMeta := Dictionary new at: 'history_sequence' put: 1; yourself.
	^ {Dictionary new at: 'type' put: 'session_meta'; at: 'ordinal' put: 1; at: 'timestamp' put: '2026-12-01T10:00:00Z';
			at: 'payload' put: (Dictionary new at: 'id' put: 'th1'; at: 'cwd' put: '/tmp/p'; at: 'cli_version' put: '0.99'; at: 'source' put: 'cli'; yourself); yourself.
		Dictionary new at: 'type' put: 'world_state'; at: 'ordinal' put: 2; at: 'payload' put: (Dictionary new at: 'full' put: true; yourself); yourself.
		Dictionary new at: 'type' put: 'turn_context'; at: 'ordinal' put: 3; at: 'payload' put: (Dictionary new at: 'turn_id' put: 't1'; at: 'model' put: 'm'; yourself); yourself.
		Dictionary new at: 'type' put: 'event_msg'; at: 'ordinal' put: 4; at: 'timestamp' put: '2026-12-01T10:00:01Z'; at: 'payload' put: (Dictionary new at: 'type' put: 'task_started'; at: 'turn_id' put: 't1'; at: 'model_context_window' put: 200000; yourself); yourself.
		Dictionary new at: 'type' put: 'response_item'; at: 'ordinal' put: 5; at: 'metadata' put: aMeta; at: 'payload' put: (Dictionary new at: 'type' put: 'message'; at: 'role' put: 'developer'; at: 'content' put: {Dictionary new at: 'type' put: 'input_text'; at: 'text' put: 'rules'; yourself}; yourself); yourself.
		Dictionary new at: 'type' put: 'response_item'; at: 'ordinal' put: 6; at: 'payload' put: (Dictionary new at: 'type' put: 'message'; at: 'role' put: 'user'; at: 'content' put: {Dictionary new at: 'type' put: 'input_text'; at: 'text' put: 'List the files.'; yourself}; yourself); yourself.
		Dictionary new at: 'type' put: 'event_msg'; at: 'ordinal' put: 7; at: 'payload' put: (Dictionary new at: 'type' put: 'item_completed'; at: 'turn_id' put: 't1'; at: 'item' put: (Dictionary new at: 'type' put: 'UserMessage'; at: 'id' put: 'i1'; at: 'content' put: {Dictionary new at: 'type' put: 'text'; at: 'text' put: 'List the files.'; yourself}; yourself); yourself); yourself.
		Dictionary new at: 'type' put: 'event_msg'; at: 'ordinal' put: 8; at: 'payload' put: (Dictionary new at: 'type' put: 'thread_settings_applied'; yourself); yourself.
		Dictionary new at: 'type' put: 'event_msg'; at: 'ordinal' put: 9; at: 'payload' put: (Dictionary new at: 'type' put: 'item_completed'; at: 'item' put: (Dictionary new at: 'type' put: 'Reasoning'; at: 'id' put: 'i2'; at: 'summary_text' put: #('Thinking about files'); at: 'raw_content' put: #(); yourself); yourself); yourself.
		Dictionary new at: 'type' put: 'response_item'; at: 'ordinal' put: 10; at: 'payload' put: (Dictionary new at: 'type' put: 'custom_tool_call'; at: 'name' put: 'exec'; at: 'call_id' put: 'c1'; at: 'input' put: 'ls'; yourself); yourself.
		Dictionary new at: 'type' put: 'event_msg'; at: 'ordinal' put: 11; at: 'payload' put: (Dictionary new at: 'type' put: 'item_completed'; at: 'item' put: (Dictionary new at: 'type' put: 'McpToolCall'; at: 'id' put: 'i3'; at: 'server' put: 'gt'; at: 'tool' put: 'eval'; at: 'arguments' put: (Dictionary new at: 'code' put: '1'; yourself); at: 'status' put: 'completed'; at: 'result' put: (Dictionary new at: 'content' put: {Dictionary new at: 'type' put: 'text'; at: 'text' put: '1'; yourself}; yourself); yourself); yourself); yourself.
		Dictionary new at: 'type' put: 'response_item'; at: 'ordinal' put: 12; at: 'payload' put: (Dictionary new at: 'type' put: 'custom_tool_call_output'; at: 'call_id' put: 'c1'; at: 'output' put: 'a b'; yourself); yourself.
		Dictionary new at: 'type' put: 'token_usage_record'; at: 'ordinal' put: 13; at: 'payload' put: (Dictionary new at: 'turn_id' put: 't1'; yourself); yourself.
		Dictionary new at: 'type' put: 'event_msg'; at: 'ordinal' put: 14; at: 'payload' put: (Dictionary new at: 'type' put: 'token_count'; at: 'info' put: (Dictionary new
			at: 'total_token_usage' put: (Dictionary new at: 'input_tokens' put: 100; at: 'cached_input_tokens' put: 40; at: 'output_tokens' put: 10; at: 'total_tokens' put: 110; yourself);
			at: 'last_token_usage' put: (Dictionary new at: 'input_tokens' put: 100; at: 'cached_input_tokens' put: 40; at: 'output_tokens' put: 10; at: 'total_tokens' put: 110; yourself);
			at: 'model_context_window' put: 200000; yourself); yourself); yourself.
		Dictionary new at: 'type' put: 'event_msg'; at: 'ordinal' put: 15; at: 'payload' put: (Dictionary new at: 'type' put: 'item_completed'; at: 'item' put: (Dictionary new at: 'type' put: 'AgentMessage'; at: 'id' put: 'i4'; at: 'phase' put: 'final'; at: 'content' put: {Dictionary new at: 'type' put: 'text'; at: 'text' put: 'Two files.'; yourself}; yourself); yourself); yourself.
		Dictionary new at: 'type' put: 'event_msg'; at: 'ordinal' put: 16; at: 'timestamp' put: '2026-12-01T10:00:09Z'; at: 'payload' put: (Dictionary new at: 'type' put: 'task_complete'; at: 'turn_id' put: 't1'; at: 'last_agent_message' put: 'Two files.'; yourself); yourself}
]

{ #category : #fixtures }
GtLSessionFixtures >> codexRecords [
	| anEvent anItem |
	anEvent := [ :aPayload | Dictionary new at: 'type' put: 'event_msg'; at: 'timestamp' put: '2026-12-02T08:00:01Z'; at: 'payload' put: aPayload; yourself ].
	anItem := [ :aPayload | Dictionary new at: 'type' put: 'response_item'; at: 'timestamp' put: '2026-12-02T08:00:01Z'; at: 'payload' put: aPayload; yourself ].
	^ {Dictionary new at: 'type' put: 'session_meta'; at: 'timestamp' put: '2026-12-02T08:00:00Z'; at: 'payload' put: (Dictionary new at: 'cli_version' put: '0.1'; yourself); yourself.
		Dictionary new at: 'type' put: 'turn_context'; at: 'payload' put: (Dictionary new at: 'model' put: 'gpt'; yourself); yourself.
		anEvent value: (Dictionary new at: 'type' put: 'task_started'; at: 'model_context_window' put: 1000; yourself).
		anItem value: (Dictionary new at: 'type' put: 'message'; at: 'role' put: 'user'; at: 'content' put: {Dictionary new at: 'type' put: 'input_text'; at: 'text' put: 'List the files.'; yourself}; yourself).
		anEvent value: (Dictionary new at: 'type' put: 'user_message'; at: 'message' put: 'List the files.'; yourself).
		anItem value: (Dictionary new at: 'type' put: 'function_call'; at: 'call_id' put: 'c1'; at: 'name' put: 'shell'; at: 'arguments' put: '{"command":["ls"]}'; yourself).
		anItem value: (Dictionary new at: 'type' put: 'function_call_output'; at: 'call_id' put: 'c1'; at: 'output' put: 'a b'; yourself).
		anEvent value: (Dictionary new at: 'type' put: 'token_count'; at: 'info' put: (Dictionary new at: 'total_token_usage' put: (Dictionary new at: 'input_tokens' put: 100; at: 'output_tokens' put: 10; yourself); yourself); yourself).
		anEvent value: (Dictionary new at: 'type' put: 'agent_message'; at: 'message' put: 'Two files.'; yourself).
		anItem value: (Dictionary new at: 'type' put: 'message'; at: 'role' put: 'assistant'; at: 'content' put: {Dictionary new at: 'type' put: 'output_text'; at: 'text' put: 'Two files.'; yourself}; yourself).
		anEvent value: (Dictionary new at: 'type' put: 'token_count'; at: 'info' put: (Dictionary new at: 'total_token_usage' put: (Dictionary new at: 'input_tokens' put: 150; at: 'output_tokens' put: 15; yourself); yourself); yourself).
		anEvent value: (Dictionary new at: 'type' put: 'task_complete'; at: 'last_agent_message' put: 'Two files.'; yourself)}
]

{ #category : #support }
GtLSessionFixtures >> fileWithRecords: theRecords [
	| aFile |
	aFile := self memoryFile.
	aFile writeStreamDo: [ :aStream | theRecords do: [ :each | aStream nextPutAll: (self lineOf: each); lf ] ].
	^ aFile
]

{ #category : #records }
GtLSessionFixtures >> interruptedToolRecords [
	"A Bash call that the user interrupted while it ran: Claude Code writes an error result and a user text that say so."

	^ {self
			record: 'user'
			uuid: 'u1'
			parent: nil
			message: 'Run the build.'.
		(self
			record: 'assistant'
			uuid: 'a1'
			parent: 'u1'
			message: nil)
			at: 'message'
				put: (self
						assistantMessage: 'm1'
						blocks: {(self toolUse: 't1' name: 'Bash')
									at: 'input' put: {'command' -> 'make all'} asDictionary;
									yourself});
			yourself.
		self
			record: 'user'
			uuid: 'r1'
			parent: 'a1'
			message: {(self toolResult: 't1')
						at: 'content' put: '[Request interrupted by user for tool use]';
						at: 'is_error' put: true;
						yourself}.
		self
			record: 'user'
			uuid: 'i1'
			parent: 'r1'
			message: {self text: '[Request interrupted by user for tool use]'}}
]

{ #category : #support }
GtLSessionFixtures >> lineOf: aDictionary [
	^ STONJSON toString: aDictionary
]

{ #category : #support }
GtLSessionFixtures >> memoryFile [
	^ FileSystem memory root / 'session.jsonl'
]

{ #category : #fixtures }
GtLSessionFixtures >> nestedSubagentStore [
	| aRoot aFolder aSubagents |
	aRoot := FileSystem memory root.
	aFolder := aRoot / 'projects' / '-tmp-p'.
	aFolder ensureCreateDirectory.
	(aFolder / 's.jsonl') writeStreamDo: [ :aStream |
		{(self record: 'user' uuid: 'u1' parent: nil message: 'Delegate.') at: 'cwd' put: '/tmp/p'; yourself.
			(self record: 'assistant' uuid: 'a1' parent: 'u1' message: nil) at: 'message' put: (self assistantMessage: 'm1' blocks: {self toolUse: 'call-a' name: 'Agent'}); yourself.
			(self record: 'assistant' uuid: 'a2' parent: 'a1' message: nil) at: 'message' put: (self assistantMessage: 'm1' blocks: {self toolUse: 'call-w' name: 'Workflow'}); yourself.
			(self record: 'user' uuid: 'r2' parent: 'a2' message: {self toolResult: 'call-w'}) at: 'toolUseResult' put: (Dictionary new at: 'taskId' put: 'run1'; yourself); yourself}
			do: [ :each | aStream nextPutAll: (self lineOf: each); lf ] ].
	aSubagents := aFolder / 's' / 'subagents'.
	(aSubagents / 'workflows' / 'run1') ensureCreateDirectory.
	(aSubagents / 'agent-a1.jsonl') writeStreamDo: [ :aStream |
		{(self record: 'user' uuid: 'v1' parent: nil message: 'Plan.') at: 'isSidechain' put: true; at: 'agentId' put: 'a1'; yourself.
			((self record: 'assistant' uuid: 'v2' parent: 'v1' message: nil) at: 'message' put: (self assistantMessage: 'n1' blocks: {self toolUse: 'call-b' name: 'Agent'}); yourself) at: 'isSidechain' put: true; at: 'agentId' put: 'a1'; yourself}
			do: [ :each | aStream nextPutAll: (self lineOf: each); lf ] ].
	(aSubagents / 'agent-a1.meta.json') writeStreamDo: [ :aStream | aStream nextPutAll: '{"toolUseId":"call-a","agentType":"general-purpose","description":"Plan","spawnDepth":1}' ].
	(aSubagents / 'agent-a2.jsonl') writeStreamDo: [ :aStream |
		aStream nextPutAll: (self lineOf: ((self record: 'user' uuid: 'w1' parent: nil message: 'Count.') at: 'isSidechain' put: true; at: 'agentId' put: 'a2'; yourself)); lf ].
	(aSubagents / 'agent-a2.meta.json') writeStreamDo: [ :aStream | aStream nextPutAll: '{"toolUseId":"call-b","parentAgentId":"a1","agentType":"Explore","description":"Count","spawnDepth":2}' ].
	(aSubagents / 'workflows' / 'run1' / 'agent-w1.jsonl') writeStreamDo: [ :aStream |
		aStream nextPutAll: (self lineOf: ((self record: 'user' uuid: 'k1' parent: nil message: 'Step.') at: 'isSidechain' put: true; at: 'agentId' put: 'w1'; at: 'sessionId' put: 's'; yourself)); lf ].
	(aSubagents / 'workflows' / 'run1' / 'agent-w1.meta.json') writeStreamDo: [ :aStream | aStream nextPutAll: '{"agentType":"workflow-step","inWorkflowRun":true,"workflowPhase":"one"}' ].
	^ (GtLClaudeCodeSessionStore on: aRoot) read
]

{ #category : #fixtures }
GtLSessionFixtures >> promptRecord [
	^ self record: 'user' uuid: 'u1' parent: nil message: 'Hello.'
]

{ #category : #fixtures }
GtLSessionFixtures >> realShapeRecords [
	| aNotification |
	aNotification := '<task-notification>' , String lf , '<task-id>agX</task-id>' , String lf , '<tool-use-id>call-agent</tool-use-id>' , String lf
			, '<output-file>/tmp/out</output-file>' , String lf , '<status>completed</status>' , String lf , '<summary>Agent "Find" completed</summary>' , String lf
			, '<result>Found 3 files.</result>' , String lf , '<usage><subagent_tokens>1234</subagent_tokens><tool_uses>5</tool_uses><duration_ms>999</duration_ms></usage>' , String lf
			, '</task-notification>'.
	^ {(self record: 'user' uuid: 'u1' parent: nil message: 'Look around.') at: 'cwd' put: '/tmp/p'; yourself.
		Dictionary new at: 'type' put: 'api-request'; at: 'params' put: Dictionary new; yourself.
		Dictionary new at: 'type' put: 'api-request-blob'; at: 'message' put: (Dictionary new at: 'role' put: 'user'; at: 'content' put: 'not a prompt'; yourself); yourself.
		Dictionary new at: 'type' put: 'atis-latch'; yourself.
		Dictionary new at: 'type' put: 'mode'; at: 'mode' put: 'normal'; yourself.
		Dictionary new at: 'type' put: 'a-type-not-known-yet'; at: 'uuid' put: 'z1'; yourself.
		(self record: 'assistant' uuid: 'a1' parent: 'u1' message: nil) at: 'message' put: (self assistantMessage: 'm1' blocks: {self toolUse: 't1' name: 'Read'}); yourself.
		(self record: 'assistant' uuid: 'a2' parent: 'a1' message: nil) at: 'message' put: (self assistantMessage: 'm1' blocks: {self toolUse: 't2' name: 'Read'}); yourself.
		(self record: 'assistant' uuid: 'a3' parent: 'a2' message: nil) at: 'message' put: (self assistantMessage: 'm1' blocks: {(self toolUse: 'call-agent' name: 'Agent') at: 'input' put: (Dictionary new at: 'prompt' put: 'Find'; at: 'run_in_background' put: true; yourself); yourself}); yourself.
		self record: 'user' uuid: 'r1' parent: 'a1' message: {self toolResult: 't1'}.
		self record: 'user' uuid: 'r2' parent: 'a2' message: {self toolResult: 't2'}.
		(self record: 'user' uuid: 'r3' parent: 'a3' message: {self toolResult: 'call-agent'})
			at: 'toolUseResult' put: (Dictionary new at: 'status' put: 'async_launched'; at: 'agentId' put: 'agX'; at: 'isAsync' put: true; yourself); yourself.
		(self record: 'assistant' uuid: 'a4' parent: 'r3' message: nil) at: 'message' put: (self assistantMessage: 'm2' blocks: {(self toolUse: 'call-bash' name: 'Bash') at: 'input' put: (Dictionary new at: 'command' put: 'make'; at: 'run_in_background' put: true; yourself); yourself}); yourself.
		(self record: 'user' uuid: 'r4' parent: 'a4' message: {self toolResult: 'call-bash'})
			at: 'toolUseResult' put: (Dictionary new at: 'backgroundTaskId' put: 'bg7'; yourself); yourself.
		Dictionary new at: 'type' put: 'queue-operation'; at: 'operation' put: 'enqueue'; yourself.
		(self record: 'attachment' uuid: 'q1' parent: 'r4' message: nil)
			at: 'attachment' put: (Dictionary new at: 'type' put: 'queued_command'; at: 'commandMode' put: 'prompt'; at: 'prompt' put: 'Also check the docs.'; at: 'source_uuid' put: 'op1'; yourself); yourself.
		(self record: 'assistant' uuid: 'a5' parent: 'q1' message: nil) at: 'message' put: (self assistantMessage: 'm3' blocks: {self text: 'Waiting for the agent.'}); yourself.
		(self record: 'attachment' uuid: 'q2' parent: 'a5' message: nil)
			at: 'attachment' put: (Dictionary new at: 'type' put: 'queued_command'; at: 'commandMode' put: 'task-notification'; at: 'prompt' put: aNotification; at: 'source_uuid' put: 'op2'; yourself); yourself.
		self record: 'user' uuid: 'n2' parent: 'q2' message: '<task-notification><task-id>bg7</task-id><status>failed</status><summary>Background command failed</summary></task-notification>'.
		(self record: 'assistant' uuid: 'a6' parent: 'n2' message: nil) at: 'message' put: (self assistantMessage: 'm4' blocks: {self text: 'The agent found 3 files.'}); yourself.
		(self record: 'assistant' uuid: 'x1' parent: 'n2' message: nil) at: 'message' put: (self assistantMessage: 'm5' blocks: {self text: 'An answer that was retried.'}); yourself.
		Dictionary new at: 'type' put: 'system'; at: 'subtype' put: 'turn_duration'; at: 'uuid' put: 'd1'; at: 'parentUuid' put: 'a6'; at: 'durationMs' put: 5000; yourself.
		Dictionary new at: 'type' put: 'system'; at: 'subtype' put: 'compact_boundary'; at: 'uuid' put: 'b1'; at: 'parentUuid' put: nil; at: 'logicalParentUuid' put: 'not-in-this-file';
			at: 'compactMetadata' put: (Dictionary new at: 'trigger' put: 'auto'; at: 'preTokens' put: 150000; yourself); yourself.
		(self record: 'user' uuid: 's1' parent: 'b1' message: 'Summary of before.') at: 'isCompactSummary' put: true; yourself.
		self record: 'user' uuid: 'u2' parent: 's1' message: 'Go on.'.
		(self record: 'assistant' uuid: 'a7' parent: 'u2' message: nil) at: 'message' put: (self assistantMessage: 'm6' blocks: {self text: 'Done.'}); yourself.
		Dictionary new at: 'type' put: 'last-prompt'; at: 'lastPrompt' put: 'Go on.'; at: 'leafUuid' put: 'a7'; yourself.
		Dictionary new at: 'type' put: 'ai-title'; at: 'aiTitle' put: 'Looking around'; yourself}
]

{ #category : #fixtures }
GtLSessionFixtures >> record: aType uuid: aUuid parent: aParent message: aContent [
	| aRecord |
	aRecord := Dictionary new.
	aRecord at: 'type' put: aType; at: 'uuid' put: aUuid; at: 'parentUuid' put: aParent; at: 'sessionId' put: 's';
		at: 'timestamp' put: '2026-12-02T08:00:0' , (aUuid last digitValue \\ 10) printString , 'Z'.
	aContent ifNotNil: [ aRecord at: 'message' put: (Dictionary new at: 'role' put: aType; at: 'content' put: aContent; yourself) ].
	^ aRecord
]

{ #category : #fixtures }
GtLSessionFixtures >> reportedSubagentStore [
	"A Claude Code store in memory whose session has an Agent call in the foreground: its result reports the sub-agent's tool uses, tokens and duration (toolUseResult agentId, totalToolUseCount, totalTokens, totalDurationMs), and the sub-agent wrote its own file, whose meta names the call."

	| aRoot aFolder aSubagents |
	aRoot := FileSystem memory root.
	aFolder := aRoot / 'projects' / '-tmp-r'.
	aFolder ensureCreateDirectory.
	aFolder / 's.jsonl'
		writeStreamDo: [ :aStream | 
			{(self
					record: 'user'
					uuid: 'u1'
					parent: nil
					message: 'Find the files.')
					at: 'cwd' put: '/tmp/r';
					yourself.
				(self
					record: 'assistant'
					uuid: 'a1'
					parent: 'u1'
					message: nil)
					at: 'message'
						put: (self
								assistantMessage: 'm1'
								blocks: {(self toolUse: 'call-a' name: 'Agent')
											at: 'input'
												put: (Dictionary new
														at: 'description' put: 'Find';
														at: 'prompt' put: 'Find the files.';
														yourself);
											yourself});
					yourself.
				(self
					record: 'user'
					uuid: 'r1'
					parent: 'a1'
					message: {self toolResult: 'call-a'})
					at: 'toolUseResult'
						put: (Dictionary new
								at: 'agentId' put: 'ag1';
								at: 'status' put: 'completed';
								at: 'totalTokens' put: 260;
								at: 'totalToolUseCount' put: 2;
								at: 'totalDurationMs' put: 3000;
								yourself);
					yourself}
				do: [ :each | 
					aStream
						nextPutAll: (self lineOf: each);
						lf ] ].
	aSubagents := aFolder / 's' / 'subagents'.
	aSubagents ensureCreateDirectory.
	aSubagents / 'agent-ag1.jsonl'
		writeStreamDo: [ :aStream | 
			{self
					record: 'user'
					uuid: 'g1'
					parent: nil
					message: 'Find the files.'.
				(self
					record: 'assistant'
					uuid: 'g2'
					parent: 'g1'
					message: nil)
					at: 'message'
						put: (self assistantMessage: 'n1' blocks: {self text: 'Found 3 files.'});
					yourself}
				do: [ :each | 
					each
						at: 'isSidechain' put: true;
						at: 'agentId' put: 'ag1';
						at: 'sessionId' put: 's'.
					aStream
						nextPutAll: (self lineOf: each);
						lf ] ].
	aSubagents / 'agent-ag1.meta.json'
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: '{"toolUseId":"call-a","agentType":"general-purpose","description":"Find"}' ].
	^ (GtLClaudeCodeSessionStore on: aRoot) read
]

{ #category : #fixtures }
GtLSessionFixtures >> text: aString [
	^ Dictionary new at: 'type' put: 'text'; at: 'text' put: aString; yourself
]

{ #category : #fixtures }
GtLSessionFixtures >> toolResult: anId [
	^ Dictionary new at: 'type' put: 'tool_result'; at: 'tool_use_id' put: anId; at: 'content' put: 'done'; yourself
]

{ #category : #fixtures }
GtLSessionFixtures >> toolUse: anId name: aName [
	^ Dictionary new at: 'type' put: 'tool_use'; at: 'id' put: anId; at: 'name' put: aName; at: 'input' put: (Dictionary new at: 'path' put: 'a'; yourself); yourself
]

{ #category : #support }
GtLSessionFixtures >> unopenableFileWithRecords: theRecords [
	"A file that holds theRecords but cannot be opened for reading ({{gtClass:GtLUnopenableMemoryStore}}), as a file the user may not read."

	| aFile |
	aFile := (FileSystem store: GtLUnopenableMemoryStore new) root / 'projects'
			/ '-tmp-p' / 's.jsonl'.
	aFile parent ensureCreateDirectory.
	aFile
		writeStreamDo: [ :aStream | 
			theRecords
				do: [ :each | 
					aStream
						nextPutAll: (self lineOf: each);
						lf ] ].
	^ aFile
]

{ #category : #fixtures }
GtLSessionFixtures >> workflowSubagentStore [
	"A Claude Code store in memory whose session has a Workflow call: its result names the workflow's run (toolUseResult taskId), and the run's two agents wrote their own files in the run's folder (subagents/workflows/run1/), each with a meta that names no call; each agent asked once and answered."

	| aRoot aFolder aRun |
	aRoot := FileSystem memory root.
	aFolder := aRoot / 'projects' / '-tmp-w'.
	aFolder ensureCreateDirectory.
	aFolder / 's.jsonl'
		writeStreamDo: [ :aStream | 
			{(self
					record: 'user'
					uuid: 'u1'
					parent: nil
					message: 'Run the checks.')
					at: 'cwd' put: '/tmp/w';
					yourself.
				(self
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
														at: 'description' put: 'Checks';
														yourself);
											yourself});
					yourself.
				(self
					record: 'user'
					uuid: 'r1'
					parent: 'a1'
					message: {self toolResult: 'w1'})
					at: 'toolUseResult'
						put: (Dictionary new
								at: 'taskId' put: 'run1';
								at: 'status' put: 'completed';
								yourself);
					yourself}
				do: [ :each | 
					aStream
						nextPutAll: (self lineOf: each);
						lf ] ].
	aRun := aFolder / 's' / 'subagents' / 'workflows' / 'run1'.
	aRun ensureCreateDirectory.
	{'wa' -> #('Check the docs.' 'Checked.').
		'wb' -> #('Check the tests.' 'Green.')}
		do: [ :anAgent | 
			aRun / ('agent-' , anAgent key , '.jsonl')
				writeStreamDo: [ :aStream | 
					{self
							record: 'user'
							uuid: anAgent key , '1'
							parent: nil
							message: anAgent value first.
						(self
							record: 'assistant'
							uuid: anAgent key , '2'
							parent: anAgent key , '1'
							message: nil)
							at: 'message'
								put: (self
										assistantMessage: anAgent key , 'm'
										blocks: {self text: anAgent value second});
							yourself}
						do: [ :each | 
							each
								at: 'isSidechain' put: true;
								at: 'agentId' put: anAgent key;
								at: 'sessionId' put: 's'.
							aStream
								nextPutAll: (self lineOf: each);
								lf ] ].
			aRun / ('agent-' , anAgent key , '.meta.json')
				writeStreamDo: [ :aStream | 
					aStream
						nextPutAll: '{"agentType":"workflow-step","inWorkflowRun":true,"workflowPhase":"checks"}' ] ].
	^ (GtLClaudeCodeSessionStore on: aRoot) read
]
