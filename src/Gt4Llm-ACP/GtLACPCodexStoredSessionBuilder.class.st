"
I build the ACP session of a Codex rollout as codex-acp 2.14.1 replays a thread's items to a v1 client like gt4llm's (createHistoryUpdates): a prompt is a user chunk, an answer (not its repeats) an agent chunk, a reasoning a thought chunk, an MCP call a tool call 'server: tool' of kind execute, a web search a search tool call, a plan and the review-mode changes agent text, a compaction a compaction update (or the 'Compact conversation' tool call without that capability). Codex records have no uuid and no branches: every entry of the main thread is history. Codex continues by resume where its adapter can resume, which replays nothing: then what I build is what the user sees; otherwise the adapter loads the session by its own replay (GtLCodexStoredSession>>#noteOfLoadWithoutResume). Commands, patches and sub-agent calls (function_call items) are kept, titled by their command or name, though thread/read gives none of them for a legacy rollout. Every tool call carries _meta.gt4llm.codexItemType, the app-server item type it stands for (mcpToolCall, webSearch, contextCompaction, commandExecution, fileChange, functionCall): codex-acp sends no such key; it lets a consumer tell an MCP call from a command without parsing titles.
"
Class {
	#name : #GtLACPCodexStoredSessionBuilder,
	#superclass : #GtLACPStoredSessionBuilder,
	#instVars : [
		'pendingReview'
	],
	#category : #'Gt4Llm-ACP-Building'
}

{ #category : #adding }
GtLACPCodexStoredSessionBuilder >> addAgentText: aString [
	self
		add: (Dictionary new
				at: 'sessionUpdate' put: 'agent_message_chunk';
				at: 'messageId' put: currentUuid;
				at: 'content' put: (Dictionary new at: 'type' put: 'text'; at: 'text' put: aString; yourself);
				yourself)
]

{ #category : #adding }
GtLACPCodexStoredSessionBuilder >> addToolCall: anId title: aTitle kind: aKind status: aStatus input: anInput item: anItemType [
	self
		add: (Dictionary new
				at: 'sessionUpdate' put: 'tool_call';
				at: 'toolCallId' put: anId;
				at: 'title' put: aTitle;
				at: 'kind' put: aKind;
				at: 'status' put: aStatus;
				at: 'rawInput' put: anInput;
				at: '_meta' put: (Dictionary new at: 'gt4llm' put: (Dictionary new at: 'codexItemType' put: anItemType; yourself); yourself);
				yourself)
]

{ #category : #'adapter mapping' }
GtLACPCodexStoredSessionBuilder >> answer: anAnswerText replacesReview: aReviewUpdateText [
	"replacesReviewText: the answer is not empty and is the review, or the review is the fallback text."
	| aReview aText |
	aReview := (aReviewUpdateText allButFirst: 'Exited review mode: ' size) trimBoth.
	aText := (anAnswerText ifNil: [ '' ]) trimBoth.
	^ aText notEmpty and: [ aText = aReview or: [ aReview = GtLCodexDecoder reviewFallbackText ] ]
]

{ #category : #'adapter mapping' }
GtLACPCodexStoredSessionBuilder >> commandTitleOf: anInput ifNone: aBlock [
	| aCommand |
	anInput isDictionary ifFalse: [ ^ aBlock value ].
	aCommand := anInput at: 'cmd' ifAbsent: [ anInput at: 'command' ifAbsent: [ nil ] ].
	aCommand ifNil: [ ^ aBlock value ].
	aCommand isString ifTrue: [ ^ aCommand ].
	^ (aCommand asArray collect: [ :each | each asString ]) inject: '' into: [ :a :b | a isEmpty ifTrue: [ b ] ifFalse: [ a , ' ' , b ] ]
]

{ #category : #building }
GtLACPCodexStoredSessionBuilder >> isHistory: anEntry [
	^ anEntry isSubagentContent not
]

{ #category : #building }
GtLACPCodexStoredSessionBuilder >> messageIdOf: anEntry [
	"Codex records have no uuid: the record's line names the item, as the app-server's item id does."
	^ anEntry record ifNotNil: [ :aRecord | 'line-' , aRecord line printString ]
]

{ #category : #visiting }
GtLACPCodexStoredSessionBuilder >> visitAnswer: anEntry [
	"An answer said again (agent_message, then the response item, then task_complete) is one agentMessage item. Its text as codex-acp's renderAgentMessageText gives it (no trailing heartbeat block, file citations as links); nothing when that is empty. The answer right after an exited review that says the same (replacesReviewText) leaves the review only 'Exited review mode.'."
	| aText |
	anEntry isRepeat == true ifTrue: [ ^ self ].
	pendingReview ifNotNil: [ :aPending |
		(self answer: anEntry text replacesReview: ((aPending value at: 'content') at: 'text'))
			ifTrue: [ (aPending value at: 'content') at: 'text' put: 'Exited review mode.' , String lf , String lf ].
		pendingReview := nil ].
	aText := GtLACPCodexAgentText render: (anEntry text ifNil: [ '' ]) cwd: (cwd ifNotNil: [ :aDirectory | aDirectory fullName ]).
	aText ifNotEmpty: [ self addAgentText: aText ]
]

{ #category : #visiting }
GtLACPCodexStoredSessionBuilder >> visitCompaction: anEntry [
	compactionCapability
		ifTrue: [ ^ self add: (Dictionary new at: 'sessionUpdate' put: 'compaction_update'; at: 'compactionId' put: currentUuid; at: 'status' put: 'completed'; yourself) ].
	self addToolCall: currentUuid title: 'Compact conversation' kind: 'think' status: 'completed' input: nil item: 'contextCompaction'
]

{ #category : #building }
GtLACPCodexStoredSessionBuilder >> visitHistoryEntry: anEntry [
	"codex-acp's withoutDuplicateReviewText: an exited review with text waits for the next item of its turn; the next entry that gives an update, or a new turn, ends the wait (the review keeps its text)."
	| aPending aCount |
	anEntry isTurnStart ifTrue: [ pendingReview := nil ].
	aPending := pendingReview.
	aCount := updates size.
	anEntry accept: self.
	(aPending notNil and: [ pendingReview == aPending and: [ updates size > aCount ] ]) ifTrue: [ pendingReview := nil ]
]

{ #category : #visiting }
GtLACPCodexStoredSessionBuilder >> visitNote: anEntry [
	"codex-acp, v1 without plan updates: a plan is agent text; a web search a search tool call (WebSearchReporter.history); a review-mode change agent text followed by an empty line (createReviewModeUpdate). An exited review with text waits for the answer that may say it again (visitHistoryEntry:)."
	| aKind |
	aKind := anEntry kind.
	aKind = #plan ifTrue: [ ^ anEntry text ifNotEmpty: [ :aText | self addAgentText: aText ] ].
	aKind = #webSearch ifTrue: [ ^ self addToolCall: anEntry itemId title: (self webSearchTitleOf: anEntry data) kind: 'search' status: 'completed' input: anEntry data item: 'webSearch' ].
	aKind = #reviewEntered ifTrue: [ ^ self addAgentText: 'Entered review mode: ' , anEntry text , String lf , String lf ].
	aKind = #reviewExited ifTrue: [
		anEntry text trimBoth isEmpty ifTrue: [ ^ self addAgentText: 'Exited review mode.' , String lf , String lf ].
		self addAgentText: 'Exited review mode: ' , anEntry text , String lf , String lf.
		pendingReview := updates size -> updates last ]
]

{ #category : #visiting }
GtLACPCodexStoredSessionBuilder >> visitPrompt: anEntry [
	"Only the user's prompts: injected context (AGENTS.md, environment context, a turn_aborted note) is no userMessage item."
	anEntry kind = #prompt ifFalse: [ ^ self ].
	anEntry text ifNotEmpty: [ self addUserText: anEntry text ]
]

{ #category : #visiting }
GtLACPCodexStoredSessionBuilder >> visitThought: anEntry [
	self
		add: (Dictionary new
				at: 'sessionUpdate' put: 'agent_thought_chunk';
				at: 'messageId' put: currentUuid;
				at: 'content' put: (Dictionary new at: 'type' put: 'text'; at: 'text' put: anEntry text; yourself);
				yourself)
]

{ #category : #visiting }
GtLACPCodexStoredSessionBuilder >> visitToolResult: anEntry [
	self
		add: (Dictionary new
				at: 'sessionUpdate' put: 'tool_call_update';
				at: 'toolCallId' put: anEntry toolUseId;
				at: 'status' put: (anEntry isError == true ifTrue: [ 'failed' ] ifFalse: [ 'completed' ]);
				at: 'rawOutput' put: anEntry content;
				yourself)
]

{ #category : #visiting }
GtLACPCodexStoredSessionBuilder >> visitToolUse: anEntry [
	"McpToolReporter: 'server: tool', kind execute. A command, a patch or a sub-agent call (function_call items): titled by its command or name; the app-server's thread/read does not give these from a legacy rollout, but the rollout has them, so they are kept."

	| aName anInput |
	aName := anEntry name ifNil: [ '' ].
	anInput := anEntry input.
	toolNames at: anEntry toolUseId put: aName.
	(aName beginsWith: 'mcp__')
		ifTrue: [ ^ self
				addToolCall: anEntry toolUseId
				title: (self mcpTitleOf: aName)
				kind: 'execute'
				status: 'in_progress'
				input: (Dictionary new
						at: 'arguments' put: anInput;
						yourself)
				item: 'mcpToolCall' ].
	(#('exec_command' 'shell' 'local_shell') includes: aName)
		ifTrue: [ ^ self
				addToolCall: anEntry toolUseId
				title: (self commandTitleOf: anInput ifNone: [ aName ])
				kind: 'execute'
				status: 'in_progress'
				input: anInput
				item: 'commandExecution' ].
	aName = 'apply_patch'
		ifTrue: [ ^ self
				addToolCall: anEntry toolUseId
				title: 'apply_patch'
				kind: 'edit'
				status: 'in_progress'
				input: anInput
				item: 'fileChange' ].
	self
		addToolCall: anEntry toolUseId
		title: aName
		kind: 'other'
		status: 'in_progress'
		input: anInput
		item: 'functionCall'
]

{ #category : #'adapter mapping' }
GtLACPCodexStoredSessionBuilder >> webSearchTitleOf: aData [
	"codex-acp's webSearchTitle on the app-server's item (the rollout's snake_case action types are the item's camelCase ones)."
	| anAction aType aQuery theQueries |
	anAction := aData at: 'action' ifAbsent: [ nil ].
	aQuery := aData at: 'query' ifAbsent: [ nil ].
	anAction isDictionary ifFalse: [ ^ (aQuery isNil or: [ aQuery isEmpty ]) ifTrue: [ 'Web search' ] ifFalse: [ 'Web search: ' , aQuery ] ].
	aType := anAction at: 'type' ifAbsent: [ nil ].
	aType = 'search' ifTrue: [
		theQueries := ((anAction at: 'queries' ifAbsent: [ nil ]) ifNil: [ #() ]) select: [ :each | each notNil and: [ each notEmpty ] ].
		aQuery := (anAction at: 'query' ifAbsent: [ nil ]) ifNil: [ theQueries ifEmpty: [ aQuery ] ifNotEmpty: [ ', ' join: theQueries ] ].
		^ (aQuery isNil or: [ aQuery isEmpty ]) ifTrue: [ 'Web search' ] ifFalse: [ 'Web search: ' , aQuery ] ].
	(#('openPage' 'open_page') includes: aType) ifTrue: [
		^ ((anAction at: 'url' ifAbsent: [ nil ]) ifNil: [ '' ]) ifEmpty: [ 'Open page' ] ifNotEmpty: [ :aUrl | 'Open page: ' , aUrl ] ].
	(#('findInPage' 'find_in_page') includes: aType) ifTrue: [ | aPattern aUrl |
		aPattern := ((anAction at: 'pattern' ifAbsent: [ nil ]) ifNil: [ '' ]) ifEmpty: [ '' ] ifNotEmpty: [ :aString | ' for ''' , aString , '''' ].
		aUrl := ((anAction at: 'url' ifAbsent: [ nil ]) ifNil: [ '' ]) ifEmpty: [ '' ] ifNotEmpty: [ :aString | ' in ' , aString ].
		^ ('Find in page' , aPattern , aUrl) trimBoth ].
	^ 'Web search'
]
