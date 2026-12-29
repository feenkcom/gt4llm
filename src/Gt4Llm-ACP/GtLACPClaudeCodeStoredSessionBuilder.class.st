"
I build a {{gtClass:GtLACPSession}} from the entries of a stored Claude Code session: I turn the entries into the session/update messages claude-agent-acp replays on session/load (as it replays them to a client with gt4llm's capabilities) and feed them to {{gtMethod:GtLACPSession>>#receiveUpdate:}} while the session is loading, so its turns are built by ACP's own rules. What the adapter replays: the latest branch only; no side-chain content; user texts (prompts, commands, interrupts, bash mode, the compaction summary as text or, with the session.compaction capability, a compaction_update), agent texts and thoughts, tool calls and their results (TodoWrite becomes a plan); a sub-agent with its own file is a child session, not a tool call of the root. What it leaves out: local commands, meta and injected records, titles, usage, times.
"
Class {
	#name : #GtLACPClaudeCodeStoredSessionBuilder,
	#superclass : #GtLACPStoredSessionBuilder,
	#instVars : [
		'skippedToolUseIds'
	],
	#category : #'Gt4Llm-ACP-Building'
}

{ #category : #'adapter mapping' }
GtLACPClaudeCodeStoredSessionBuilder >> compactionSummaryOf: aString [
	"compactionSummaryText (context-compaction.js): the summary without the model's analysis, its <summary> tags or the continuation framing Claude Code persists; nil when none is recognised."
	| aText anOpen aClose |
	aText := aString ifNil: [ ^ nil ].
	((aText trimLeft beginsWith: '<analysis>') and: [ (aText indexOfSubCollection: '</analysis>') > 0 ])
		ifTrue: [ aText := aText allButFirst: (aText indexOfSubCollection: '</analysis>') + 10 ].
	anOpen := aText indexOfSubCollection: '<summary>'.
	aClose := 0.
	[ (aText indexOfSubCollection: '</summary>' startingAt: aClose + 1) > 0 ] whileTrue: [ aClose := aText indexOfSubCollection: '</summary>' startingAt: aClose + 1 ].
	(anOpen > 0 and: [ aClose > anOpen ])
		ifTrue: [ aText := aText copyFrom: anOpen + 9 to: aClose - 1 ]
		ifFalse: [ (aText trimLeft beginsWith: 'This session is being continued from a previous conversation')
				ifTrue: [ | aStart |
					aStart := aText indexOfSubCollection: 'Summary:'.
					aStart = 0 ifTrue: [ ^ nil ].
					aText := aText allButFirst: aStart + 7.
					#('If you need specific details from before compaction' 'Please continue the conversation from where it left' 'Continue the conversation from where it left')
						do: [ :aTrailer | | i | i := aText indexOfSubCollection: aTrailer. i > 0 ifTrue: [ aText := aText first: i - 1 ] ] ] ].
	aText := aText trimBoth.
	^ aText ifEmpty: [ nil ]
]

{ #category : #'adapter mapping' }
GtLACPClaudeCodeStoredSessionBuilder >> contentBlockOf: aBlock isError: aBoolean [
	| aType aText |
	aType := aBlock isDictionary ifTrue: [ aBlock at: 'type' ifAbsent: [ nil ] ].
	aType = 'text' ifTrue: [ aText := aBlock at: 'text' ifAbsent: [ '' ]. ^ Dictionary new at: 'type' put: 'text'; at: 'text' put: (aBoolean ifTrue: [ self errorText: aText ] ifFalse: [ aText ]); yourself ].
	(aType = 'image' and: [ ((aBlock at: 'source' ifAbsent: [ Dictionary new ]) at: 'type' ifAbsent: [ nil ]) = 'base64' ])
		ifTrue: [ ^ Dictionary new at: 'type' put: 'image'; at: 'data' put: ((aBlock at: 'source') at: 'data'); at: 'mimeType' put: ((aBlock at: 'source') at: 'media_type' ifAbsent: [ nil ]); yourself ].
	aText := STONJSON toString: aBlock.
	^ Dictionary new at: 'type' put: 'text'; at: 'text' put: (aBoolean ifTrue: [ self errorText: aText ] ifFalse: [ aText ]); yourself
]

{ #category : #'adapter mapping' }
GtLACPClaudeCodeStoredSessionBuilder >> contentUpdateOf: aContent isError: aBoolean [
	"toAcpContentUpdate (tool-calls/content.js): nil when there is nothing to show."
	(aContent isString)
		ifTrue: [ ^ aContent isEmpty ifTrue: [ nil ] ifFalse: [ { self textContent: (aBoolean ifTrue: [ self errorText: aContent ] ifFalse: [ aContent ]) } ] ].
	(aContent isDictionary and: [ aContent includesKey: 'type' ])
		ifTrue: [ ^ { Dictionary new at: 'type' put: 'content'; at: 'content' put: (self contentBlockOf: aContent isError: aBoolean); yourself } ].
	(aContent isCollection and: [ aContent notEmpty ])
		ifTrue: [ ^ aContent asArray collect: [ :each | Dictionary new at: 'type' put: 'content'; at: 'content' put: (self contentBlockOf: each isError: aBoolean); yourself ] ].
	^ nil
]

{ #category : #'adapter mapping' }
GtLACPClaudeCodeStoredSessionBuilder >> errorText: aString [
	^ '```' , String lf , aString , String lf , '```'
]

{ #category : #'adapter mapping' }
GtLACPClaudeCodeStoredSessionBuilder >> grepTitleOf: anInput [
	| aLabel aMode |
	aLabel := 'grep'.
	(anInput at: '-i' ifAbsent: [ false ]) == true ifTrue: [ aLabel := aLabel , ' -i' ].
	(anInput at: '-n' ifAbsent: [ false ]) == true ifTrue: [ aLabel := aLabel , ' -n' ].
	#('-A' '-B' '-C') do: [ :aKey | anInput at: aKey ifPresent: [ :aValue | aLabel := aLabel , ' ' , aKey , ' ' , aValue asString ] ].
	aMode := (anInput at: 'output_mode' ifAbsent: [ nil ]) ifNil: [
		((anInput at: '-l' ifAbsent: [ nil ]) = true or: [ (anInput at: '-l' ifAbsent: [ nil ]) = 'true' ]) ifTrue: [ 'files_with_matches' ]
			ifFalse: [ ((anInput at: '-c' ifAbsent: [ nil ]) = true or: [ (anInput at: '-c' ifAbsent: [ nil ]) = 'true' ]) ifTrue: [ 'count' ] ] ].
	aMode = 'files_with_matches' ifTrue: [ aLabel := aLabel , ' -l' ].
	aMode = 'count' ifTrue: [ aLabel := aLabel , ' -c' ].
	anInput at: 'head_limit' ifPresent: [ :aValue | aLabel := aLabel , ' | head -' , aValue asString ].
	anInput at: 'glob' ifPresent: [ :aValue | aLabel := aLabel , ' --include="' , aValue asString , '"' ].
	anInput at: 'type' ifPresent: [ :aValue | aLabel := aLabel , ' --type=' , aValue asString ].
	(anInput at: 'multiline' ifAbsent: [ false ]) == true ifTrue: [ aLabel := aLabel , ' -P' ].
	anInput at: 'pattern' ifPresent: [ :aValue | aLabel := aLabel , ' "' , aValue asString , '"' ].
	((anInput at: 'path' ifAbsent: [ nil ]) ifNil: [ anInput at: 'file_path' ifAbsent: [ nil ] ]) ifNotNil: [ :aPath | aPath isString ifTrue: [ aLabel := aLabel , ' ' , aPath ] ].
	^ aLabel
]

{ #category : #building }
GtLACPClaudeCodeStoredSessionBuilder >> isHistory: anEntry [
	"What claude-agent-acp replays: the main conversation's records with a uuid, on the latest branch."
	^ anEntry isSubagentContent not and: [ anEntry uuid notNil and: [ content branches isOnLatestBranch: anEntry ] ]
]

{ #category : #'adapter mapping' }
GtLACPClaudeCodeStoredSessionBuilder >> markdownEscape: aString [
	"A code fence longer than any run of backticks at a line start of the text (content.js markdownEscape)."
	| aFence |
	aFence := '```'.
	aString lines do: [ :aLine | | aRun |
		aRun := (aLine findFirst: [ :c | c ~= $` ]) - 1.
		aRun < 0 ifTrue: [ aRun := aLine size ].
		(aRun >= 3 and: [ aRun >= aFence size ]) ifTrue: [ aFence := String new: aRun + 1 withAll: $` ] ].
	^ aFence , String lf , aString , ((aString endsWith: String lf) ifTrue: [ '' ] ifFalse: [ String lf ]) , aFence
]

{ #category : #building }
GtLACPClaudeCodeStoredSessionBuilder >> messageIdOf: anEntry [
	^ anEntry uuid
]

{ #category : #private }
GtLACPClaudeCodeStoredSessionBuilder >> prepareReplay [
	"A tool call that started a sub-agent with a file of its own is not replayed: that sub-agent is a child session."

	skippedToolUseIds := Set new.
	(content entriesOfKind: GtLSessionSubagentLink)
		do: [ :each | (subagentsWithFiles includes: each agentId) ifTrue: [ skippedToolUseIds add: each toolUseId ] ]
]

{ #category : #'adapter mapping' }
GtLACPClaudeCodeStoredSessionBuilder >> resultContentOf: anEntry name: aName [
	"nil when the update carries no content (the call keeps what it showed)."
	| aContent |
	aContent := anEntry content.
	(anEntry isError == true and: [ (aContent isString or: [ aContent isArray or: [ aContent isKindOf: OrderedCollection ] ]) and: [ aContent notEmpty ] ])
		ifTrue: [ ^ self contentUpdateOf: aContent isError: true ].
	(#('Bash' 'PowerShell') includes: aName) ifTrue: [ | anOutput |
		anOutput := aContent isString
			ifTrue: [ aContent ]
			ifFalse: [ (aContent isCollection and: [ aContent notEmpty and: [ aContent allSatisfy: [ :each | each isDictionary and: [ (each at: 'text' ifAbsent: [ nil ]) isString ] ] ] ])
				ifTrue: [ String lf join: (aContent collect: [ :each | each at: 'text' ]) ]
				ifFalse: [ (aContent isCollection and: [ aContent notEmpty ]) ifTrue: [ ^ self contentUpdateOf: aContent isError: false ]. '' ] ].
		^ anOutput trimBoth isEmpty
			ifTrue: [ nil ]
			ifFalse: [ { self textContent: '```console' , String lf , anOutput trimRight , String lf , '```' } ] ].
	aName = 'Read' ifTrue: [
		(aContent isCollection and: [ aContent isString not and: [ aContent notEmpty ] ])
			ifTrue: [ ^ aContent asArray collect: [ :each |
				(each isDictionary and: [ (each at: 'type' ifAbsent: [ nil ]) = 'text' ])
					ifTrue: [ self textContent: (self markdownEscape: (each at: 'text')) ]
					ifFalse: [ Dictionary new at: 'type' put: 'content'; at: 'content' put: (self contentBlockOf: each isError: false); yourself ] ] ].
		^ (aContent isString and: [ aContent notEmpty ]) ifTrue: [ { self textContent: (self markdownEscape: aContent) } ] ifFalse: [ nil ] ].
	(#('Edit' 'Write' 'NotebookEdit') includes: aName) ifTrue: [ ^ nil ].
	(#('Agent' 'Task') includes: aName) ifTrue: [ ^ self contentUpdateOf: (self withoutAgentTrailer: aContent) isError: false ].
	^ self contentUpdateOf: aContent isError: false
]

{ #category : #'adapter mapping' }
GtLACPClaudeCodeStoredSessionBuilder >> toolUseFactsOf: anEntry [
	| aName anInput aPath |
	aName := anEntry name ifNil: [ '' ].
	anInput := anEntry input isDictionary ifTrue: [ anEntry input ] ifFalse: [ Dictionary new ].
	(#('Bash' 'PowerShell') includes: aName) ifTrue: [
		^ Dictionary new
			at: 'title' put: ((self string: anInput at: 'command') ifNil: [ 'Terminal' ]);
			at: 'kind' put: 'execute';
			at: 'content' put: (((self string: anInput at: 'description') ifNil: [ self string: anInput at: 'command_description' ])
				ifNil: [ #() ] ifNotNil: [ :aText | { self textContent: aText } ]);
			yourself ].
	aName = 'Read' ifTrue: [ | anOffset aLimit aRange |
		aPath := self string: anInput at: 'file_path'.
		anOffset := anInput at: 'offset' ifAbsent: [ nil ].
		aLimit := anInput at: 'limit' ifAbsent: [ nil ].
		aRange := (aLimit isNumber and: [ aLimit > 0 ])
			ifTrue: [ ' (' , (anOffset ifNil: [ 1 ]) printString , ' - ' , ((anOffset ifNil: [ 1 ]) + aLimit - 1) printString , ')' ]
			ifFalse: [ (anOffset isNumber and: [ anOffset ~= 0 ]) ifTrue: [ ' (from line ' , anOffset printString , ')' ] ifFalse: [ '' ] ].
		^ Dictionary new
			at: 'title' put: 'Read ' , (aPath ifNil: [ 'File' ] ifNotNil: [ self displayPath: aPath ]) , aRange;
			at: 'kind' put: 'read';
			at: 'locations' put: (aPath ifNil: [ #() ] ifNotNil: [ { Dictionary new at: 'path' put: aPath; at: 'line' put: ((anOffset isNumber ifTrue: [ anOffset ] ifFalse: [ 1 ]) max: 1); yourself } ]);
			yourself ].
	aName = 'Edit' ifTrue: [ | aFacts |
		aPath := self string: anInput at: 'file_path'.
		aFacts := Dictionary new
			at: 'title' put: (aPath ifNil: [ 'Edit' ] ifNotNil: [ 'Edit ' , (self displayPath: aPath) ]);
			at: 'kind' put: 'edit';
			at: 'locations' put: (aPath ifNil: [ #() ] ifNotNil: [ { Dictionary new at: 'path' put: aPath; yourself } ]);
			yourself.
		(aPath notNil and: [ (self string: anInput at: 'old_string') notNil or: [ (self string: anInput at: 'new_string') notNil ] ])
			ifTrue: [ aFacts at: 'content' put: { Dictionary new at: 'type' put: 'diff'; at: 'path' put: aPath;
				at: 'oldText' put: (self string: anInput at: 'old_string'); at: 'newText' put: ((anInput at: 'new_string' ifAbsent: [ nil ]) ifNil: [ '' ]); yourself } ].
		^ aFacts ].
	aName = 'Write' ifTrue: [ | aFacts |
		aPath := (self string: anInput at: 'file_path') ifNil: [ self string: anInput at: 'path' ].
		aFacts := Dictionary new
			at: 'title' put: (aPath ifNil: [ 'Preparing file…' ] ifNotNil: [ 'Write ' , (self displayPath: aPath) ]);
			at: 'kind' put: 'edit';
			at: 'locations' put: (aPath ifNil: [ #() ] ifNotNil: [ { Dictionary new at: 'path' put: aPath; yourself } ]);
			yourself.
		aPath ifNotNil: [ aFacts at: 'content' put: { Dictionary new at: 'type' put: 'diff'; at: 'path' put: aPath; at: 'oldText' put: nil;
			at: 'newText' put: (#('content' 'file_text' 'file_content') detect: [ :each | (anInput at: each ifAbsent: [ nil ]) notNil ] ifFound: [ :aKey | anInput at: aKey ] ifNone: [ nil ]); yourself } ].
		^ aFacts ].
	aName = 'Glob' ifTrue: [ | aLabel |
		aPath := self string: anInput at: 'path'.
		aLabel := 'Find'.
		aPath ifNotNil: [ aLabel := aLabel , ' `' , aPath , '`' ].
		(self string: anInput at: 'pattern') ifNotNil: [ :aPattern | aLabel := aLabel , ' `' , aPattern , '`' ].
		^ Dictionary new at: 'title' put: aLabel; at: 'kind' put: 'search';
			at: 'locations' put: (aPath ifNil: [ #() ] ifNotNil: [ { Dictionary new at: 'path' put: aPath; yourself } ]); yourself ].
	aName = 'Grep' ifTrue: [ ^ Dictionary new at: 'title' put: (self grepTitleOf: anInput); at: 'kind' put: 'search'; yourself ].
	(#('Agent' 'Task') includes: aName) ifTrue: [ | anEffort |
		anEffort := ((anInput at: 'effort' ifAbsent: [ nil ]) notNil and: [ (anInput at: 'subagent_type' ifAbsent: [ nil ]) ~= 'fork' ])
			ifTrue: [ ' (' , (anInput at: 'effort') asString , ' effort)' ] ifFalse: [ '' ].
		^ Dictionary new
			at: 'title' put: ((self string: anInput at: 'description') ifNil: [ 'Task' ]) , anEffort;
			at: 'kind' put: 'think';
			at: 'content' put: ((anInput at: 'prompt' ifAbsent: [ nil ]) isString ifTrue: [ { self textContent: (anInput at: 'prompt') } ] ifFalse: [ #() ]);
			yourself ].
	^ Dictionary new
		at: 'title' put: ((self mcpTitleOf: aName) ifNil: [ aName ifEmpty: [ 'Unknown Tool' ] ]);
		at: 'kind' put: 'other';
		yourself
]

{ #category : #visiting }
GtLACPClaudeCodeStoredSessionBuilder >> visitAnswer: anEntry [
	self flushCommand.
	self
		add: (Dictionary new
				at: 'sessionUpdate' put: 'agent_message_chunk';
				at: 'messageId' put: anEntry messageId;
				at: 'content' put: (Dictionary new at: 'type' put: 'text'; at: 'text' put: anEntry text; yourself);
				yourself)
]

{ #category : #visiting }
GtLACPClaudeCodeStoredSessionBuilder >> visitCompaction: anEntry [

]

{ #category : #visiting }
GtLACPClaudeCodeStoredSessionBuilder >> visitPrompt: anEntry [
	| aKind |
	aKind := anEntry kind.
	aKind = #command ifTrue: [ self flushCommand. ^ pendingCommand := anEntry text -> anEntry uuid ].
	aKind = #localCommandOutput ifTrue: [ ^ pendingCommand := nil ].
	(#(#prompt #interrupt #queued) includes: aKind)
		ifTrue: [ anEntry text ifNotEmpty: [ self addUserText: anEntry text ].
			^ (anEntry attachments ifNil: [ #() ])
				do: [ :each | 
					(each at: 'type' ifAbsent: [ nil ]) = 'image'
						ifTrue: [ self
								add: (Dictionary new
										at: 'sessionUpdate' put: 'user_message_chunk';
										at: 'messageId' put: currentUuid;
										at: 'content'
											put: (Dictionary new
													at: 'type' put: 'image';
													at: 'data' put: ((each at: 'source' ifAbsent: [ Dictionary new ]) at: 'data' ifAbsent: [ nil ]);
													at: 'mimeType' put: ((each at: 'source' ifAbsent: [ Dictionary new ]) at: 'media_type' ifAbsent: [ nil ]);
													yourself);
										yourself) ] ] ].
	(aKind = #injected and: [ #('bash-input' 'bash-stdout' 'bash-stderr') includes: anEntry tag ])
		ifTrue: [ ^ self addUserText: anEntry text ].
	aKind = #compactSummary
		ifTrue: [ compactionCapability
				ifFalse: [ ^ self addUserText: anEntry text ].
			self flushCommand.
			^ self
				add: (Dictionary new
						at: 'sessionUpdate' put: 'compaction_update';
						at: 'compactionId' put: anEntry uuid;
						at: 'status' put: 'completed';
						in: [ :anUpdate | (self compactionSummaryOf: anEntry text) ifNotNil: [ :aText | anUpdate at: 'summary' put: { Dictionary new at: 'type' put: 'text'; at: 'text' put: aText; yourself } ] ];
						yourself) ]
]

{ #category : #visiting }
GtLACPClaudeCodeStoredSessionBuilder >> visitThought: anEntry [
	self flushCommand.
	self
		add: (Dictionary new
				at: 'sessionUpdate' put: 'agent_thought_chunk';
				at: 'messageId' put: anEntry messageId;
				at: 'content' put: (Dictionary new at: 'type' put: 'text'; at: 'text' put: anEntry text; yourself);
				yourself)
]

{ #category : #visiting }
GtLACPClaudeCodeStoredSessionBuilder >> visitToolResult: anEntry [
	"The result as the adapter replays it: the status, rawOutput, and the content its reporter gives (an error text in a code block; a command's output as a console block; a read in a code block; an edit keeps its diff; an agent's report without its trailer; else the result's blocks)."
	| anUpdate |
	(skippedToolUseIds includes: anEntry toolUseId) ifTrue: [ ^ self ].
	self flushCommand.
	anUpdate := Dictionary new
		at: 'sessionUpdate' put: 'tool_call_update';
		at: 'toolCallId' put: anEntry toolUseId;
		at: 'status' put: (anEntry isError == true ifTrue: [ 'failed' ] ifFalse: [ 'completed' ]);
		at: 'rawOutput' put: anEntry content;
		yourself.
	(toolNames at: anEntry toolUseId ifAbsent: [ nil ]) ifNotNil: [ :aName |
		anUpdate at: '_meta' put: (Dictionary new at: 'claudeCode' put: (Dictionary new at: 'toolName' put: aName; yourself); yourself) ].
	(self resultContentOf: anEntry name: (toolNames at: anEntry toolUseId ifAbsent: [ '' ])) ifNotNil: [ :theContent | anUpdate at: 'content' put: theContent ].
	self add: anUpdate
]

{ #category : #visiting }
GtLACPClaudeCodeStoredSessionBuilder >> visitToolUse: anEntry [
	"The tool call as claude-agent-acp 0.114.0 replays it to a client like gt4llm's (ACP v1, no terminal): its reporter's title, kind, locations and the content shown before the result (tool-calls/reporters/*.js, renderer.js)."
	| aFacts anUpdate |
	self flushCommand.
	anEntry name = 'TodoWrite'
		ifTrue: [ skippedToolUseIds add: anEntry toolUseId.
			^ self
				add: (Dictionary new
						at: 'sessionUpdate' put: 'plan';
						at: 'entries' put: (((anEntry input ifNil: [ Dictionary new ]) at: 'todos' ifAbsent: [ #() ]) asArray collect: [ :aTodo |
							"planEntries (tools.js): the active form of the step in progress, priority medium."
							Dictionary new
								at: 'content' put: (((aTodo at: 'status' ifAbsent: [ nil ]) = 'in_progress' and: [ (aTodo at: 'activeForm' ifAbsent: [ nil ]) notNil ]) ifTrue: [ aTodo at: 'activeForm' ] ifFalse: [ aTodo at: 'content' ifAbsent: [ nil ] ]);
								at: 'status' put: (aTodo at: 'status' ifAbsent: [ nil ]);
								at: 'priority' put: 'medium';
								yourself ]);
						yourself) ].
	(skippedToolUseIds includes: anEntry toolUseId) ifTrue: [ ^ self ].
	toolNames at: anEntry toolUseId put: anEntry name.
	aFacts := self toolUseFactsOf: anEntry.
	anUpdate := Dictionary new
		at: 'sessionUpdate' put: 'tool_call';
		at: 'toolCallId' put: anEntry toolUseId;
		at: 'name' put: anEntry name;
		at: 'status' put: 'pending';
		at: 'title' put: (aFacts at: 'title');
		at: 'kind' put: (aFacts at: 'kind');
		at: 'content' put: (aFacts at: 'content' ifAbsent: [ #() ]);
		at: 'rawInput' put: anEntry input;
		at: '_meta' put: (Dictionary new at: 'claudeCode' put: (Dictionary new at: 'toolName' put: anEntry name; yourself); yourself);
		yourself.
	aFacts at: 'locations' ifPresent: [ :theLocations | anUpdate at: 'locations' put: theLocations ].
	self add: anUpdate
]

{ #category : #'adapter mapping' }
GtLACPClaudeCodeStoredSessionBuilder >> withoutAgentTrailer: aContent [
	"An Agent result's text ends with a model-directed trailer: a <usage>…</usage> block and an agentId: … line (reporters/agent.js)."
	| aStrip |
	aStrip := [ :aText | | aBody |
		aBody := aText trimRight.
		(aBody endsWith: '</usage>') ifTrue: [ | anOpen |
			anOpen := aBody indexOfSubCollection: '<usage>' startingAt: 1.
			[ (aBody indexOfSubCollection: '<usage>' startingAt: anOpen + 1) > 0 ] whileTrue: [ anOpen := aBody indexOfSubCollection: '<usage>' startingAt: anOpen + 1 ].
			anOpen > 0 ifTrue: [ aBody := (aBody first: anOpen - 1) trimRight ] ].
		(aBody lines ifNotEmpty: [ :theLines | (theLines last beginsWith: 'agentId: ') ]) == true
			ifTrue: [ aBody := (String lf join: aBody lines allButLast) trimRight ].
		aBody ].
	aContent isString ifTrue: [ ^ aStrip value: aContent ].
	(aContent isCollection and: [ aContent notEmpty ]) ifFalse: [ ^ aContent ].
	^ (aContent asArray collect: [ :each |
			(each isDictionary and: [ (each at: 'type' ifAbsent: [ nil ]) = 'text' ])
				ifTrue: [ each copy at: 'text' put: (aStrip value: (each at: 'text' ifAbsent: [ '' ])); yourself ]
				ifFalse: [ each ] ])
		reject: [ :each | each isDictionary and: [ (each at: 'type' ifAbsent: [ nil ]) = 'text' and: [ (each at: 'text') isEmpty ] ] ]
]
