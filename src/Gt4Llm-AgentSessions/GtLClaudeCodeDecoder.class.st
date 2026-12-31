"
I decode the records of a Claude Code transcript into entries.

I read a session's transcript (`projects/<project folder>/<session id>.jsonl`) and, after {{gtMethod:GtLClaudeCodeDecoder>>#beSubagentFile}}, a sub-agent's own file (`<session id>/subagents/**/agent-<agent id>.jsonl`), which holds that sub-agent's conversation. I dispatch on a record's type, never on its message's role (records of other types hold user messages too); a type I do not know gives no entries.

What a record gives:
- a user record: prompts of their kind ({{gtClass:GtLSessionPrompt}}), tool results, task notifications ({{gtClass:GtLSessionTaskNotification}}), and, for a tool result that names its sub-agent (an Agent or Task call) or the result of a Workflow call, the link to the sub-agent ({{gtClass:GtLSessionSubagentLink}});
- an assistant record: answers, thoughts, tool uses and blocks of other types ({{gtClass:GtLSessionOther}}), with the usage once per message, since Claude Code writes one record per content block and repeats the message's usage on each;
- a system record: a compaction (compact_boundary) or the end of a turn (turn_duration);
- a queued_command attachment: what Claude Code delivered into a running turn, such as a prompt the user typed meanwhile or a task notification;
- any record: its titles and session facts ({{gtClass:GtLSessionTitle}}, {{gtClass:GtLSessionInfo}}).

A file may also hold a sub-agent's records inline, as a side chain (records marked isSidechain). Their entries are sub-agent content ({{gtMethod:GtLSessionEntry>>#isSubagentContent}}), so that a consumer keeps them out of the main conversation, and I link the chain to the call that started it (status #inline). The file does not say which call that is: of the open calls (the Agent or Task calls of the main conversation whose result has not come yet), I take the one whose prompt is the chain's first text, else the latest, else none.
"
Class {
	#name : #GtLClaudeCodeDecoder,
	#superclass : #GtLSessionDecoder,
	#instVars : [
		'seenMessageIds',
		'isSubagentFile',
		'callsByTaskId',
		'openAgentCalls',
		'chainKeys',
		'chainCount',
		'linkedChains',
		'toolNamesById',
		'agentDescriptionsById'
	],
	#category : #'Gt4Llm-AgentSessions-Claude Code'
}

{ #category : #accessing }
GtLClaudeCodeDecoder class >> commandTagKinds [
	"The kind of a user text by its leading tag: the output of a command Claude Code ran itself (local-command-stdout, local-command-stderr), and a command the user ran in bash mode (! git status, bash-input) with its output (bash-stdout, bash-stderr)."

	^ Dictionary new
		at: 'local-command-stdout' put: #localCommandOutput;
		at: 'local-command-stderr' put: #localCommandOutput;
		at: 'bash-input' put: #bashCommand;
		at: 'bash-stdout' put: #bashOutput;
		at: 'bash-stderr' put: #bashOutput;
		yourself
]

{ #category : #accessing }
GtLClaudeCodeDecoder class >> commandTagNames [
	^ #('command-name' 'command-message')
]

{ #category : #accessing }
GtLClaudeCodeDecoder class >> injectedTagNames [
	^ #('local-command-caveat' 'command-message' 'command-name' 'command-args' 'system-reminder' 'user-prompt-submit-hook' 'task-notification')
]

{ #category : #decoding }
GtLClaudeCodeDecoder >> addLeadingTaskNotificationsIn: aString source: aSymbol [
	"Each notification at the start of the text (one after another); answers the text after them."
	| aText anEnd |
	aText := aString trimLeft.
	[ (aText beginsWith: '<task-notification>') and: [ (anEnd := aText indexOfSubCollection: '</task-notification>') > 0 ] ]
		whileTrue: [ self addTaskNotification: (aText copyFrom: 20 to: anEnd - 1) source: aSymbol.
			aText := (aText allButFirst: anEnd + 19) trimLeft ].
	^ aText trimRight
]

{ #category : #adding }
GtLClaudeCodeDecoder >> addPrompt: aString kind: aKind [
	^ self
		add: (GtLSessionPrompt new
				kind: aKind;
				text: aString;
				yourself)
]

{ #category : #decoding }
GtLClaudeCodeDecoder >> addTaskNotification: aBody source: aSymbol [
	| aHead aResultStart aResultEnd aTaskId aTaggedId aUsage |
	aHead := aBody.
	aResultStart := aBody indexOfSubCollection: '<result>'.
	aResultStart > 0
		ifTrue: [ aResultEnd := aBody indexOfSubCollection: '</result>' startingAt: aResultStart.
			aHead := (aBody copyFrom: 1 to: aResultStart - 1)
					, (aResultEnd = 0 ifTrue: [ '' ] ifFalse: [ aBody copyFrom: aResultEnd + 9 to: aBody size ]) ].
	aTaskId := self textOf: 'task-id' in: aHead.
	aTaggedId := self textOf: 'tool-use-id' in: aHead.
	aUsage := (self textOf: 'usage' in: aHead) ifNil: [ '' ].
	^ self
		add: (GtLSessionTaskNotification new
				taskId: aTaskId;
				toolUseId: (aTaggedId ifNil: [ aTaskId ifNotNil: [ callsByTaskId at: aTaskId ifAbsent: [ nil ] ] ]);
				isLinkedByTag: aTaggedId notNil;
				status: (self textOf: 'status' in: aHead);
				taskSummary: (self textOf: 'summary' in: aHead);
				outputFile: (self textOf: 'output-file' in: aHead);
				result: (aResultStart > 0 ifTrue: [ self textOf: 'result' in: aBody ]);
				subagentTokens: (self integerOf: 'subagent_tokens' in: aUsage);
				toolUses: (self integerOf: 'tool_uses' in: aUsage);
				durationMs: (self integerOf: 'duration_ms' in: aUsage);
				source: aSymbol;
				yourself)
]

{ #category : #decoding }
GtLClaudeCodeDecoder >> addToolResultOf: aBlock [
	"The result of a tool_result block, and, when the user interrupted the tool while it ran, that interruption too."

	| isInterrupted |
	isInterrupted := self
			isInterruptContent: (aBlock at: 'content' ifAbsent: [ nil ]).
	self
		add: (GtLSessionToolResult new
				toolUseId: (aBlock at: 'tool_use_id' ifAbsent: [ nil ]);
				content: (aBlock at: 'content' ifAbsent: [ '' ]);
				isError: (aBlock at: 'is_error' ifAbsent: [ false ]);
				isInterrupted: isInterrupted;
				yourself).
	isInterrupted
		ifTrue: [ self addPrompt: (self textOfContent: (aBlock at: 'content')) kind: #interrupt ]
]

{ #category : #decoding }
GtLClaudeCodeDecoder >> addUserText: aString [
	"A text that starts with a task notification is Claude Code's delivery of it: its leading notifications become entries and the rest stays an injected text; a prompt that only quotes a notification is a prompt."

	| aTag aText |
	(self startsWithTaskNotification: aString)
		ifTrue: [ aText := self addLeadingTaskNotificationsIn: aString source: #user.
			aText isEmpty ifTrue: [ ^ nil ].
			^ (self addPrompt: aText kind: #injected)
				tag: 'task-notification';
				yourself ].
	aText := aString.
	(self isInterruptText: aText)
		ifTrue: [ ^ self addPrompt: aText kind: #interrupt ].
	(self commandOf: aText)
		ifNotNil: [ :aCommand | ^ self addPrompt: aCommand kind: #command ].
	aTag := self leadingTagNameOf: aText.
	(self class commandTagKinds
		at: aTag
		ifAbsent: [ (self class injectedTagNames includes: aTag) ifTrue: [ #injected ] ])
		ifNotNil: [ :aKind | 
			^ (self addPrompt: aText kind: aKind)
				tag: aTag;
				yourself ].
	^ self addPrompt: aText kind: #prompt
]

{ #category : #private }
GtLClaudeCodeDecoder >> agentDescriptionsById [
	^ agentDescriptionsById ifNil: [ agentDescriptionsById := Dictionary new ]
]

{ #category : #accessing }
GtLClaudeCodeDecoder >> beSubagentFile [
	"I read a sub-agent's own file: its records are its main conversation, not side content of another."
	isSubagentFile := true
]

{ #category : #private }
GtLClaudeCodeDecoder >> commandOf: aString [
	| aName theArguments |
	(self class commandTagNames includes: (self leadingTagNameOf: aString)) ifFalse: [ ^ nil ].
	aName := (self textOf: 'command-name' in: aString) ifNil: [ ^ nil ].
	theArguments := (self textOf: 'command-args' in: aString) ifNil: [ '' ].
	^ theArguments isEmpty ifTrue: [ aName ] ifFalse: [ aName , ' ' , theArguments ]
]

{ #category : #decoding }
GtLClaudeCodeDecoder >> decodeAssistant: aDictionary [
	| aMessage anId aCount theBlocks |
	aMessage := aDictionary at: 'message' ifAbsent: [ ^ self ].
	aMessage isDictionary ifFalse: [ ^ self ].
	anId := aMessage at: 'id' ifAbsent: [ nil ].
	(anId notNil and: [ seenMessageIds includes: anId ])
		ifFalse: [ anId ifNotNil: [ self note: anId in: seenMessageIds ].
			aMessage
				at: 'usage'
				ifPresent: [ :aUsage | self decodeUsage: aUsage of: aMessage ] ].
	aCount := batch entries size.
	theBlocks := (aMessage at: 'content' ifAbsent: [ #() ]) ifNil: [ #() ].
	theBlocks isString ifTrue: [ theBlocks := #() ].
	theBlocks
		do: [ :each | 
			each isDictionary
				ifTrue: [ | aType |
					aType := each at: 'type' ifAbsent: [ nil ].
					aType = 'tool_use'
						ifTrue: [ | anInput isAgentCall |
							anInput := each at: 'input' ifAbsent: [ nil ].
							isAgentCall := #('Agent' 'Task')
									includes: (each at: 'name' ifAbsent: [ nil ]).
							self
								note: (each at: 'name' ifAbsent: [ nil ])
								at: (each at: 'id' ifAbsent: [ nil ])
								in: toolNamesById.
							(isAgentCall and: [ anInput isDictionary ])
								ifTrue: [ self
										note: (anInput at: 'description' ifAbsent: [ nil ])
										at: (each at: 'id' ifAbsent: [ nil ])
										in: self agentDescriptionsById ].
							(record isSubagentRecord not and: [ isAgentCall ])
								ifTrue: [ self
										note: (anInput isDictionary
												ifTrue: [ anInput at: 'prompt' ifAbsent: [ nil ] ])
										at: (each at: 'id' ifAbsent: [ nil ])
										in: openAgentCalls ].
							self
								add: (GtLSessionToolUse new
										toolUseId: (each at: 'id' ifAbsent: [ nil ]);
										name: (each at: 'name' ifAbsent: [ '?' ]);
										input: anInput;
										messageId: anId;
										yourself) ]
						ifFalse: [ aType = 'text'
								ifTrue: [ self
										add: (GtLSessionAnswer new
												text: (each at: 'text' ifAbsent: [ '' ]);
												messageId: anId;
												isRepeat: false;
												isError: (aDictionary at: 'isApiErrorMessage' ifAbsent: [ false ]) == true;
												yourself) ]
								ifFalse: [ aType = 'thinking'
										ifTrue: [ self
												add: (GtLSessionThought new
														text: (each at: 'thinking' ifAbsent: [ '' ]);
														messageId: anId;
														yourself) ]
										ifFalse: [ self
												add: (GtLSessionOther new
														recordType: 'assistant';
														blockType: aType;
														yourself) ] ] ] ] ].
	batch entries size = aCount
		ifTrue: [ self
				add: (GtLSessionOther new
						recordType: 'assistant';
						blockType: #empty;
						yourself) ]
]

{ #category : #decoding }
GtLClaudeCodeDecoder >> decodeAttachment: aDictionary [
	"A queued_command attachment is what Claude Code delivered into a running turn: a prompt the user typed meanwhile (commandMode prompt), a task notification (commandMode task-notification: a task stopped), or a meta prompt (isMeta). It is no copy of a user record: its source_uuid names a queue-operation, never a record. The other attachment kinds are only counted."
	| anAttachment aMode aKind aText |
	anAttachment := aDictionary at: 'attachment' ifAbsent: [ ^ self ].
	anAttachment isDictionary ifFalse: [ ^ self ].
	(anAttachment at: 'type' ifAbsent: [ nil ]) = 'queued_command' ifFalse: [ ^ self ].
	aMode := anAttachment at: 'commandMode' ifAbsent: [ nil ].
	aText := self textOfContent: (anAttachment at: 'prompt' ifAbsent: [ nil ]).
	(self startsWithTaskNotification: aText)
		ifTrue: [ ^ self addLeadingTaskNotificationsIn: aText source: #queued ].
	aKind := (anAttachment at: 'isMeta' ifAbsent: [ false ]) = true
			ifTrue: [ #meta ]
			ifFalse: [ (aMode isNil or: [ aMode = 'prompt' ]) ifTrue: [ #queued ] ifFalse: [ #injected ] ].
	self
		add: (GtLSessionPrompt new
				kind: aKind;
				tag: aMode;
				text: aText;
				sourceUuid: (anAttachment at: 'source_uuid' ifAbsent: [ nil ]);
				yourself)
]

{ #category : #decoding }
GtLClaudeCodeDecoder >> decodeRecord: aDictionary [
	| aType |
	aType := record type.
	record isSidechain ifTrue: [ self noteSideChainOf: aDictionary ].
	self noteInfo: #version value: (aDictionary at: 'version' ifAbsent: [ nil ]).
	self noteInfo: #agentColor value: (aDictionary at: 'agentColor' ifAbsent: [ nil ]).
	self noteInfo: #slug value: (aDictionary at: 'slug' ifAbsent: [ nil ]).
	aDictionary at: 'customTitle' ifPresent: [ :aString | self noteTitle: aString kind: #custom ].
	aDictionary at: 'aiTitle' ifPresent: [ :aString | self noteTitle: aString kind: #ai ].
	aDictionary at: 'agentName' ifPresent: [ :aString | self noteTitle: aString kind: #agentName ].
	aType = 'summary' ifFalse: [ aDictionary at: 'summary' ifPresent: [ :aString | self noteTitle: aString kind: #summary ] ].
	aType = 'user' ifTrue: [ ^ self decodeUser: aDictionary ].
	aType = 'assistant' ifTrue: [ ^ self decodeAssistant: aDictionary ].
	aType = 'system' ifTrue: [ ^ self decodeSystem: aDictionary ].
	aType = 'attachment' ifTrue: [ ^ self decodeAttachment: aDictionary ].
	aType = 'summary'
		ifTrue: [ ^ (self noteTitle: (aDictionary at: 'summary' ifAbsent: [ nil ]) kind: #summary)
				leafUuid: (aDictionary at: 'leafUuid' ifAbsent: [ nil ]) ].
	aType = 'last-prompt'
		ifTrue: [ ^ (self noteTitle: (aDictionary at: 'lastPrompt' ifAbsent: [ nil ]) kind: #lastPrompt)
				leafUuid: (aDictionary at: 'leafUuid' ifAbsent: [ nil ]) ]
	"Every other type (api-request*, atis-latch, mode, queue-operation, tools-used, pr-link, cost-state, permission-mode, file-history-snapshot, and any new one) is only counted: dispatch is on the type, never on message.role (api-request-blob has a user message)." 
]

{ #category : #decoding }
GtLClaudeCodeDecoder >> decodeSystem: aDictionary [
	| aSubtype aMetadata |
	aSubtype := aDictionary at: 'subtype' ifAbsent: [ nil ].
	aSubtype = 'compact_boundary'
		ifTrue: [ aMetadata := (aDictionary at: 'compactMetadata' ifAbsent: [ nil ]) ifNil: [ Dictionary new ].
			^ self
				add: (GtLSessionCompaction new
						trigger: (aMetadata at: 'trigger' ifAbsent: [ nil ]);
						preTokens: (aMetadata at: 'preTokens' ifAbsent: [ nil ]);
						yourself) ].
	aSubtype = 'turn_duration'
		ifTrue: [ ^ self
				add: (GtLSessionTurnEnd new
						reason: #completed;
						durationMs: (aDictionary at: 'durationMs' ifAbsent: [ nil ]);
						yourself) ]
]

{ #category : #decoding }
GtLClaudeCodeDecoder >> decodeUsage: aUsage of: aMessage [
	| theCounts |
	aUsage isDictionary ifFalse: [ ^ self ].
	theCounts := OrderedDictionary new.
	{'input' -> 'input_tokens'.
		'output' -> 'output_tokens'.
		'cacheCreation' -> 'cache_creation_input_tokens'.
		'cacheRead' -> 'cache_read_input_tokens'}
		do: [ :each | theCounts at: each key put: (self countIn: aUsage at: each value) ].
	self
		add: (GtLSessionUsage new
				model: (aMessage at: 'model' ifAbsent: [ 'unknown' ]);
				counts: theCounts;
				contextSize: (theCounts at: 'input') + (theCounts at: 'cacheCreation') + (theCounts at: 'cacheRead');
				messageId: (aMessage at: 'id' ifAbsent: [ nil ]);
				yourself)
]

{ #category : #decoding }
GtLClaudeCodeDecoder >> decodeUser: aDictionary [
	| aContent theAttachments aFirstPrompt aResultId aText |
	aContent := (aDictionary at: 'message' ifAbsent: [ Dictionary new ])
			ifNotNil: [ :aMessage | aMessage isDictionary ifTrue: [ aMessage at: 'content' ifAbsent: [ nil ] ] ].
	aText := self textOfContent: aContent.
	((self startsWithTaskNotification: aText)
		and: [ aContent isString
				or: [ aContent
						allSatisfy: [ :each | each isDictionary and: [ (each at: 'type' ifAbsent: [ nil ]) = 'text' ] ] ] ])
		ifTrue: [ ^ self addUserText: aText ].
	(aDictionary at: 'isMeta' ifAbsent: [ false ]) = true
		ifTrue: [ ^ self addPrompt: aText kind: #meta ].
	(aDictionary at: 'isCompactSummary' ifAbsent: [ false ]) = true
		ifTrue: [ ^ self addPrompt: aText kind: #compactSummary ].
	aContent isString ifTrue: [ ^ self addUserText: aContent ].
	theAttachments := OrderedCollection new.
	(aContent ifNil: [ #() ])
		do: [ :each | 
			| aType |
			aType := each isDictionary ifTrue: [ each at: 'type' ifAbsent: [ nil ] ].
			aType = 'tool_result'
				ifTrue: [ aResultId ifNil: [ aResultId := each at: 'tool_use_id' ifAbsent: [ nil ] ].
					record isSubagentRecord
						ifFalse: [ self forget: (each at: 'tool_use_id' ifAbsent: [ nil ]) in: openAgentCalls ].
					self addToolResultOf: each ].
			aType = 'text'
				ifTrue: [ | anEntry |
					anEntry := self addUserText: (each at: 'text' ifAbsent: [ '' ]).
					aFirstPrompt ifNil: [ aFirstPrompt := anEntry ] ].
			(#('image' 'document') includes: aType) ifTrue: [ theAttachments add: each ] ].
	theAttachments
		ifNotEmpty: [ aFirstPrompt ifNil: [ aFirstPrompt := self addPrompt: '' kind: #prompt ].
			aFirstPrompt attachments: theAttachments asArray ].
	(aDictionary at: 'toolUseResult' ifAbsent: [ nil ])
		ifNotNil: [ :aResult | 
			aResult isDictionary
				ifTrue: [ (aResult at: 'backgroundTaskId' ifAbsent: [ nil ])
						ifNotNil: [ :aTaskId | 
							aResultId
								ifNotNil: [ self
										note: aResultId
										at: aTaskId
										in: callsByTaskId ] ].
					((aResult at: 'taskId' ifAbsent: [ nil ])
						ifNil: [ aResult at: 'task_id' ifAbsent: [ nil ] ])
						ifNotNil: [ :aTaskId | 
							aTaskId isString
								ifTrue: [ aResultId
										ifNotNil: [ self
												note: aResultId
												at: aTaskId
												in: callsByTaskId ].
									(toolNamesById at: aResultId ifAbsent: [ nil ]) = 'Workflow'
										ifTrue: [ self
												add: (GtLSessionSubagentLink new
														toolUseId: aResultId;
														agentId: aTaskId;
														status: #workflowRun;
														isAsync: true;
														yourself) ] ] ].
					(aResult includesKey: 'agentId')
						ifTrue: [ aResultId
								ifNotNil: [ self
										note: aResultId
										at: (aResult at: 'agentId')
										in: callsByTaskId ].
							self
								add: (GtLSessionSubagentLink new
										toolUseId: aResultId;
										agentId: (aResult at: 'agentId');
										description: ((aResult at: 'description' ifAbsent: [ nil ])
												ifNil: [ self descriptionOfCall: aResultId ]);
										status: (aResult at: 'status' ifAbsent: [ nil ]);
										isAsync: ((aResult at: 'isAsync' ifAbsent: [ false ]) = true
												or: [ (aResult at: 'status' ifAbsent: [ nil ]) = 'async_launched' ]);
										totalTokens: (aResult at: 'totalTokens' ifAbsent: [ nil ]);
										toolUses: (aResult at: 'totalToolUseCount' ifAbsent: [ nil ]);
										durationMs: (aResult at: 'totalDurationMs' ifAbsent: [ nil ]);
										yourself) ] ] ]
]

{ #category : #private }
GtLClaudeCodeDecoder >> descriptionOfCall: aToolUseId [
	"The description given to the Agent or Task call aToolUseId, for a link whose result does not repeat it (newer Claude Code versions leave it out of the result)."

	^ aToolUseId
		ifNotNil: [ self agentDescriptionsById at: aToolUseId ifAbsent: [ nil ] ]
]

{ #category : #accessing }
GtLClaudeCodeDecoder >> formatName [
	^ #claudeCode
]

{ #category : #private }
GtLClaudeCodeDecoder >> integerOf: aTagName in: aString [
	^ (self textOf: aTagName in: aString) ifNotNil: [ :aText | aText asInteger ]
]

{ #category : #private }
GtLClaudeCodeDecoder >> isInterruptContent: aContent [
	aContent isString ifTrue: [ ^ self isInterruptText: aContent ].
	^ aContent isArray
		and: [ aContent
				anySatisfy: [ :each | 
					each isDictionary
						and: [ (each at: 'type' ifAbsent: [ nil ]) = 'text'
								and: [ self isInterruptText: (each at: 'text' ifAbsent: [ nil ]) ] ] ] ]
]

{ #category : #private }
GtLClaudeCodeDecoder >> isInterruptText: aString [
	^ aString isString and: [ aString beginsWith: '[Request interrupted by user' ]
]

{ #category : #testing }
GtLClaudeCodeDecoder >> isSubagentFile [
	^ isSubagentFile == true
]

{ #category : #private }
GtLClaudeCodeDecoder >> leadingTagNameOf: aString [
	| aText |
	aText := aString trimLeft.
	(aText notEmpty and: [ aText first = $< ]) ifFalse: [ ^ nil ].
	^ (aText allButFirst copyUpTo: $>) copyUpTo: Character space
]

{ #category : #decoding }
GtLClaudeCodeDecoder >> linkRecord: aRecord from: aDictionary [
	aRecord
		uuid: (aDictionary at: 'uuid' ifAbsent: [ nil ]);
		parentUuid: (aDictionary at: 'parentUuid' ifAbsent: [ nil ]);
		logicalParentUuid: (aDictionary at: 'logicalParentUuid' ifAbsent: [ nil ]);
		agentId: (self isSubagentFile ifFalse: [ aDictionary at: 'agentId' ifAbsent: [ nil ] ]);
		isSidechain: (self isSubagentFile not and: [ (aDictionary at: 'isSidechain' ifAbsent: [ false ]) = true ]);
		isAgentRecord: aRecord type = 'assistant'
]

{ #category : #private }
GtLClaudeCodeDecoder >> linkedChains [
	^ linkedChains ifNil: [ linkedChains := Set new ]
]

{ #category : #decoding }
GtLClaudeCodeDecoder >> noteSideChainOf: aDictionary [
	"An inline side chain (older files: isSidechain records in the main file) is a sub-agent's conversation: its records get the chain's agent id (their own agentId, else the chain they follow by parentUuid, else a new chain), and a new chain is linked to the Agent/Task call that started it: the open call whose prompt is the chain's first text, else the latest open call."

	| aKey aText aCall |
	aKey := record agentId
			ifNil: [ (record parentUuid
					ifNotNil: [ :aParent | chainKeys at: aParent ifAbsent: [ nil ] ])
					ifNil: [ self change: #chainCount to: chainCount + 1.
						'side-chain-' , chainCount printString ] ].
	record agentId: aKey.
	record uuid
		ifNotNil: [ :aUuid | 
			self
				note: aKey
				at: aUuid
				in: chainKeys ].

	(self linkedChains includes: aKey) ifTrue: [ ^ self ].
	self note: aKey in: self linkedChains.
	aText := self
			textOfContent: ((aDictionary at: 'message' ifAbsent: [ nil ])
					ifNotNil: [ :aMessage | aMessage isDictionary ifTrue: [ aMessage at: 'content' ifAbsent: [ nil ] ] ]).
	aCall := openAgentCalls keys
			detect: [ :anId | (openAgentCalls at: anId) = aText ]
			ifNone: [ openAgentCalls keys ifEmpty: [ nil ] ifNotEmpty: [ :theIds | theIds last ] ].
	self
		add: (GtLSessionSubagentLink new
				toolUseId: aCall;
				agentId: aKey;
				description: (self descriptionOfCall: aCall);
				status: #inline;
				isAsync: false;
				yourself)
]

{ #category : #adding }
GtLClaudeCodeDecoder >> noteTitle: aString kind: aKind [
	^ self
		add: (GtLSessionTitle new
				kind: aKind;
				text: aString;
				yourself)
]

{ #category : #initialization }
GtLClaudeCodeDecoder >> reset [
	super reset.
	seenMessageIds := Set new.
	callsByTaskId := Dictionary new.
	openAgentCalls := OrderedDictionary new.
	chainKeys := Dictionary new.
	toolNamesById := Dictionary new.
	agentDescriptionsById := Dictionary new.
	linkedChains := Set new.
	chainCount := 0
]

{ #category : #private }
GtLClaudeCodeDecoder >> startsWithTaskNotification: aString [
	^ aString isString and: [ aString trimLeft beginsWith: '<task-notification>' ]
]

{ #category : #private }
GtLClaudeCodeDecoder >> textOf: aTagName in: aString [
	| aStart anEnd |
	aStart := aString indexOfSubCollection: '<' , aTagName , '>'.
	aStart = 0 ifTrue: [ ^ nil ].
	aStart := aStart + aTagName size + 2.
	anEnd := aString indexOfSubCollection: '</' , aTagName , '>' startingAt: aStart.
	anEnd = 0 ifTrue: [ ^ nil ].
	^ (aString copyFrom: aStart to: anEnd - 1) trimBoth
]

{ #category : #private }
GtLClaudeCodeDecoder >> textOfContent: aContent [
	"A content as text: a string, or its text blocks one per line."
	aContent isString ifTrue: [ ^ aContent ].
	aContent isCollection ifFalse: [ ^ '' ].
	^ String
		streamContents: [ :aStream | 
			aContent
				do: [ :each | 
					(each isDictionary and: [ (each at: 'type' ifAbsent: [ nil ]) = 'text' ])
						ifTrue: [ aStream position = 0 ifFalse: [ aStream lf ].
							aStream nextPutAll: ((each at: 'text' ifAbsent: [ '' ]) ifNil: [ '' ]) ] ] ]
]
