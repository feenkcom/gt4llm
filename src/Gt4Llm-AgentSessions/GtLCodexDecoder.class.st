"
I decode the records of a Codex rollout into entries.

A rollout (`sessions/YYYY/MM/DD/rollout-<time>-<id>.jsonl` under Codex's root) records most things more than once: as a response item, as an event, and in some files also as a completed item. I give each once: a prompt once per turn, a tool call once per call id, and an answer equal to the last answer of its turn is marked a repeat ({{gtMethod:GtLSessionAnswer>>#isRepeat}}).

My rules:
- session_meta gives the #cwd and #version facts, turn_context the #model;
- task_started is a turn start, task_complete and turn_aborted a turn end (#completed, #interrupted); task_complete also gives its last message as an answer, usually a repeat;
- user messages are prompts, except the AGENTS.md instructions, texts that start with a tag and developer messages, which are #injected prompts; a prompt recorded as both a user response item and a completed UserMessage item is given once, from the record that comes first, and once a UserMessage item was read, user response items give nothing;
- function and custom tool calls with their outputs, command executions (as the tool shell) and MCP tool calls (named `mcp__<server>__<tool>`, as Claude Code names them) are tool uses and their results;
- a reasoning event or item is a thought, thread_name_updated a #threadName title, compacted a compaction with its summary;
- token_count reports running totals: each becomes the usage added since the report before ({{gtClass:GtLSessionUsage}});
- a plan, a web search and entering or leaving review mode are notes ({{gtClass:GtLSessionNote}}), the review's text as Codex shows it.
"
Class {
	#name : #GtLCodexDecoder,
	#superclass : #GtLSessionDecoder,
	#instVars : [
		'model',
		'promptsOfTurn',
		'toolUses',
		'totals',
		'hasUserMessageItems',
		'lastTextOfTurn'
	],
	#category : #'Gt4Llm-AgentSessions-Codex'
}

{ #category : #decoding }
GtLCodexDecoder class >> reviewFallbackText [
	"codex-rs REVIEW_FALLBACK_MESSAGE: the text of a review whose output is missing or has no sections."
	^ 'Reviewer failed to output a response.'
]

{ #category : #adding }
GtLCodexDecoder >> addAnswerText: aString [
	| isRepeat |
	aString ifNil: [ ^ self ].
	isRepeat := lastTextOfTurn notNil and: [ lastTextOfTurn = aString ].
	(isRepeat not and: [ aString trimBoth notEmpty ])
		ifTrue: [ self change: #lastTextOfTurn to: aString ].
	self
		add: (GtLSessionAnswer new
				text: aString;
				isRepeat: isRepeat;
				yourself)
]

{ #category : #adding }
GtLCodexDecoder >> addInjected: aString [
	self
		add: (GtLSessionPrompt new
				kind: #injected;
				text: aString;
				yourself)
]

{ #category : #adding }
GtLCodexDecoder >> addPrompt: aString [
	(aString isEmptyOrNil or: [ promptsOfTurn includes: aString ])
		ifTrue: [ ^ self ].
	self note: aString in: promptsOfTurn.
	self change: #lastTextOfTurn to: nil.
	self
		add: (GtLSessionPrompt new
				kind: #prompt;
				text: aString;
				yourself)
]

{ #category : #adding }
GtLCodexDecoder >> addResultOf: aToolUse text: aString failed: aBoolean [
	self
		add: (GtLSessionToolResult new
				toolUseId: aToolUse toolUseId;
				toolUse: aToolUse;
				content: aString;
				isError: aBoolean;
				yourself)
]

{ #category : #decoding }
GtLCodexDecoder >> countsOf: aUsage [
	| anInput aCached |
	anInput := self countIn: aUsage at: 'input_tokens'.
	aCached := self countIn: aUsage at: 'cached_input_tokens'.
	^ OrderedDictionary new
		at: 'input' put: anInput - aCached;
		at: 'output' put: (self countIn: aUsage at: 'output_tokens');
		at: 'cacheCreation' put: 0;
		at: 'cacheRead' put: aCached;
		yourself
]

{ #category : #decoding }
GtLCodexDecoder >> decodeCommand: anItem [
	| aUse |
	aUse := self
			toolUseWithId: (anItem at: 'id' ifAbsent: [ nil ])
			name: 'shell'
			input: (OrderedDictionary new
					at: 'command' put: (anItem at: 'command' ifAbsent: [ '' ]);
					at: 'cwd' put: (anItem at: 'cwd' ifAbsent: [ nil ]);
					yourself).
	self
		addResultOf: aUse
		text: ((anItem at: 'aggregated_output' ifAbsent: [ nil ]) ifNil: [ '' ])
		failed: ((anItem at: 'exit_code' ifAbsent: [ 0 ]) ~= 0
				or: [ self isFailedStatus: (anItem at: 'status' ifAbsent: [ nil ]) ])
]

{ #category : #decoding }
GtLCodexDecoder >> decodeEvent: aPayload [
	| aType |
	aType := aPayload at: 'type' ifAbsent: [ nil ].
	aType = 'task_started'
		ifTrue: [ ^ self
				add: (GtLSessionTurnStart new
						turnId: (aPayload at: 'turn_id' ifAbsent: [ nil ]);
						contextWindow: (self windowOf: aPayload);
						yourself) ].
	aType = 'task_complete'
		ifTrue: [ self addAnswerText: (self textOf: (aPayload at: 'last_agent_message' ifAbsent: [ nil ])).
			self
				add: (GtLSessionTurnEnd new
						reason: #completed;
						turnId: (aPayload at: 'turn_id' ifAbsent: [ nil ]);
						lastMessage: (aPayload at: 'last_agent_message' ifAbsent: [ nil ]);
						yourself).
			^ self endTurn ].
	aType = 'turn_aborted'
		ifTrue: [ self
				add: (GtLSessionTurnEnd new
						reason: #interrupted;
						turnId: (aPayload at: 'turn_id' ifAbsent: [ nil ]);
						yourself).
			^ self endTurn ].
	aType = 'item_completed' ifTrue: [ ^ self decodeItem: (aPayload at: 'item' ifAbsent: [ nil ]) ].
	aType = 'user_message'
		ifTrue: [ ^ self addPrompt: (self textOf: (aPayload at: 'message' ifAbsent: [ nil ])) ].
	aType = 'agent_message'
		ifTrue: [ ^ self addAnswerText: (self textOf: (aPayload at: 'message' ifAbsent: [ nil ])) ].
	aType = 'agent_reasoning'
		ifTrue: [ ^ self
				add: (GtLSessionThought new
						text: (self textOf: (aPayload at: 'text' ifAbsent: [ nil ]));
						yourself) ].
	aType = 'thread_name_updated'
		ifTrue: [ ^ self
				add: (GtLSessionTitle new
						kind: #threadName;
						text: (aPayload at: 'thread_name' ifAbsent: [ nil ]);
						yourself) ].
	aType = 'web_search_end'
		ifTrue: [ ^ self add: (GtLSessionNote new kind: #webSearch; itemId: (aPayload at: 'call_id' ifAbsent: [ nil ]);
					data: (Dictionary new at: 'query' put: (aPayload at: 'query' ifAbsent: [ nil ]); at: 'action' put: (aPayload at: 'action' ifAbsent: [ nil ]); yourself); yourself) ].
	aType = 'entered_review_mode'
		ifTrue: [ ^ self add: (GtLSessionNote new kind: #reviewEntered; text: ((aPayload at: 'user_facing_hint' ifAbsent: [ nil ]) ifNil: [ '' ]); yourself) ].
	aType = 'exited_review_mode'
		ifTrue: [ ^ self add: (GtLSessionNote new kind: #reviewExited;
					text: (self reviewTextOf: (aPayload at: 'review_output' ifAbsent: [ nil ]));
					data: (aPayload at: 'review_output' ifAbsent: [ nil ]);
					yourself) ].
	aType = 'token_count'
		ifTrue: [ ^ self decodeTokenCount: (aPayload at: 'info' ifAbsent: [ nil ]) ]
]

{ #category : #decoding }
GtLCodexDecoder >> decodeItem: anItem [
	| aType |
	anItem isDictionary ifFalse: [ ^ self ].
	aType := anItem at: 'type' ifAbsent: [ nil ].
	aType = 'UserMessage'
		ifTrue: [ self change: #hasUserMessageItems to: true.
			^ self addPrompt: (self textOf: (anItem at: 'content' ifAbsent: [ nil ])) ].
	aType = 'AgentMessage'
		ifTrue: [ ^ self addAnswerText: (self textOf: (anItem at: 'content' ifAbsent: [ nil ])) ].
	aType = 'Reasoning'
		ifTrue: [ ^ self
				add: (GtLSessionThought new
						text: ((self textOf: (anItem at: 'summary_text' ifAbsent: [ nil ]))
								ifNil: [ (self textOf: (anItem at: 'raw_content' ifAbsent: [ nil ])) ifNil: [ '' ] ]);
						yourself) ].
	aType = 'CommandExecution' ifTrue: [ ^ self decodeCommand: anItem ].
	aType = 'McpToolCall' ifTrue: [ ^ self decodeMcpToolCall: anItem ].
	aType = 'Plan'
		ifTrue: [ ^ self
				add: (GtLSessionNote new
						kind: #plan;
						itemId: (anItem at: 'id' ifAbsent: [ nil ]);
						text: ((anItem at: 'text' ifAbsent: [ nil ]) ifNil: [ '' ]);
						yourself) ]
]

{ #category : #decoding }
GtLCodexDecoder >> decodeMcpToolCall: anItem [
	"Named as Claude Code names an MCP tool, mcp__<server>__<tool>."
	| aUse aResult |
	aUse := self
			toolUseWithId: (anItem at: 'id' ifAbsent: [ nil ])
			name: 'mcp__' , (self toolPrefixFor: (anItem at: 'server' ifAbsent: [ '?' ]) asString) , '__'
					, (anItem at: 'tool' ifAbsent: [ '?' ]) asString
			input: (self inputOf: (anItem at: 'arguments' ifAbsent: [ nil ])).
	aResult := anItem at: 'result' ifAbsent: [ nil ].
	self
		addResultOf: aUse
		text: (aResult isDictionary
				ifTrue: [ (self textOf: (aResult at: 'content' ifAbsent: [ nil ])) ifNil: [ '' ] ]
				ifFalse: [ (self textOf: aResult) ifNil: [ '' ] ])
		failed: ((self isFailedStatus: (anItem at: 'status' ifAbsent: [ nil ]))
				or: [ aResult isDictionary and: [ (aResult at: 'is_error' ifAbsent: [ false ]) = true ] ])
]

{ #category : #decoding }
GtLCodexDecoder >> decodeMessage: aPayload [
	| aRole theTexts |
	aRole := aPayload at: 'role' ifAbsent: [ nil ].
	theTexts := ((aPayload at: 'content' ifAbsent: [ #() ]) ifNil: [ #() ])
			select: [ :each | each isDictionary ]
			thenCollect: [ :each | each at: 'text' ifAbsent: [ nil ] ].
	aRole = 'user'
		ifTrue: [ hasUserMessageItems == true ifTrue: [ ^ self ].
			(self isInjectedContext: theTexts)
				ifTrue: [ ^ theTexts do: [ :each | each ifNotNil: [ self addInjected: each ] ] ].
			^ theTexts
				do: [ :each | 
					(each notNil and: [ each beginsWith: '<' ])
						ifTrue: [ self addInjected: each ]
						ifFalse: [ self addPrompt: each ] ] ].
	aRole = 'assistant' ifTrue: [ ^ theTexts do: [ :each | self addAnswerText: each ] ].
	aRole = 'developer' ifTrue: [ ^ theTexts do: [ :each | each ifNotNil: [ self addInjected: each ] ] ]
]

{ #category : #decoding }
GtLCodexDecoder >> decodeRecord: aDictionary [
	| aType aPayload |
	aType := record type.
	aPayload := aDictionary at: 'payload' ifAbsent: [ nil ].
	aPayload isDictionary ifFalse: [ ^ self ].
	aType = 'session_meta'
		ifTrue: [ self noteInfo: #cwd value: (aPayload at: 'cwd' ifAbsent: [ nil ]).
			^ self
				noteInfo: #version
				value: (aPayload at: 'cli_version' ifAbsent: [ nil ]) ].
	aType = 'turn_context'
		ifTrue: [ self change: #model to: (aPayload at: 'model' ifAbsent: [ model ]).
			^ self noteInfo: #model value: model ].
	aType = 'event_msg' ifTrue: [ ^ self decodeEvent: aPayload ].
	aType = 'response_item' ifTrue: [ ^ self decodeResponseItem: aPayload ].
	aType = 'compacted'
		ifTrue: [ ^ self
				add: (GtLSessionCompaction new
						summaryText: (aPayload at: 'message' ifAbsent: [ nil ]);
						yourself) ]
]

{ #category : #decoding }
GtLCodexDecoder >> decodeResponseItem: aPayload [
	| aType |
	aType := aPayload at: 'type' ifAbsent: [ nil ].
	aType = 'message' ifTrue: [ ^ self decodeMessage: aPayload ].
	(#('function_call' 'custom_tool_call') includes: aType)
		ifTrue: [ ^ self
				toolUseWithId: (aPayload at: 'call_id' ifAbsent: [ nil ])
				name: (aPayload at: 'name' ifAbsent: [ '?' ])
				input: (self inputOf: (aPayload at: 'arguments' ifAbsent: [ aPayload at: 'input' ifAbsent: [ nil ] ])) ].
	(#('function_call_output' 'custom_tool_call_output') includes: aType)
		ifTrue: [ ^ self decodeToolOutput: aPayload ]
]

{ #category : #decoding }
GtLCodexDecoder >> decodeTokenCount: anInfo [
	| aTotal theCounts theAdded aLast |
	anInfo isDictionary ifFalse: [ ^ self ].
	aTotal := anInfo at: 'total_token_usage' ifAbsent: [ nil ].
	aTotal isDictionary ifFalse: [ ^ self ].
	theCounts := self countsOf: aTotal.
	theAdded := OrderedDictionary new.
	theCounts
		keysAndValuesDo: [ :aKey :aCount | 
			theAdded
				at: aKey
				put: (aCount - (totals ifNil: [ 0 ] ifNotNil: [ :theTotals | theTotals at: aKey ])
						max: 0) ].
	self change: #totals to: theCounts.
	aLast := anInfo at: 'last_token_usage' ifAbsent: [ aTotal ].
	aLast isDictionary ifFalse: [ aLast := aTotal ].
	self
		add: (GtLSessionUsage new
				model: (model ifNil: [ 'unknown' ]);
				counts: theAdded;
				totals: theCounts;
				contextWindow: (self windowOf: anInfo);
				contextSize: ((aLast includesKey: 'total_tokens')
						ifTrue: [ self countIn: aLast at: 'total_tokens' ]
						ifFalse: [ (self countIn: aLast at: 'input_tokens')
								+ (self countIn: aLast at: 'output_tokens') ]);
				yourself)
]

{ #category : #decoding }
GtLCodexDecoder >> decodeToolOutput: aPayload [
	| anOutput |
	anOutput := aPayload at: 'output' ifAbsent: [ nil ].
	toolUses
		at: (aPayload at: 'call_id' ifAbsent: [ nil ])
		ifPresent: [ :aUse | 
			self
				addResultOf: aUse
				text: ((anOutput isDictionary
						ifTrue: [ self textOf: (anOutput at: 'content' ifAbsent: [ nil ]) ]
						ifFalse: [ self textOf: anOutput ]) ifNil: [ '' ])
				failed: (anOutput isDictionary and: [ (anOutput at: 'success' ifAbsent: [ true ]) = false ]) ]
]

{ #category : #decoding }
GtLCodexDecoder >> endTurn [
	self change: #promptsOfTurn to: Set new
]

{ #category : #decoding }
GtLCodexDecoder >> findingsBlockOf: theFindings [
	"format_review_findings_block without a selection: an empty line, 'Review comment:' (one finding) or 'Full review comments:', then per finding an empty line, '- <title> — <path>:<start>-<end>' and its body lines indented by two spaces."
	| theLines |
	theLines := OrderedCollection new.
	theLines add: ''.
	theLines add: (theFindings size > 1 ifTrue: [ 'Full review comments:' ] ifFalse: [ 'Review comment:' ]).
	theFindings do: [ :aFinding | | aLocation aRange |
		aLocation := (aFinding at: 'code_location' ifAbsent: [ nil ]) ifNil: [ Dictionary new ].
		aRange := (aLocation at: 'line_range' ifAbsent: [ nil ]) ifNil: [ Dictionary new ].
		theLines add: ''.
		theLines add: '- ' , ((aFinding at: 'title' ifAbsent: [ nil ]) ifNil: [ '' ]) , ' ' , (String with: (Character value: 16r2014)) , ' '
			, ((aLocation at: 'absolute_file_path' ifAbsent: [ nil ]) ifNil: [ '' ]) , ':'
			, (aRange at: 'start' ifAbsent: [ 0 ]) printString , '-' , (aRange at: 'end' ifAbsent: [ 0 ]) printString.
		((aFinding at: 'body' ifAbsent: [ nil ]) ifNil: [ '' ]) lines do: [ :aLine | theLines add: '  ' , aLine ] ].
	^ String lf join: theLines
]

{ #category : #accessing }
GtLCodexDecoder >> formatName [
	^ #codex
]

{ #category : #decoding }
GtLCodexDecoder >> inputOf: anArguments [
	| aValue |
	anArguments isDictionary ifTrue: [ ^ anArguments ].
	anArguments isString ifFalse: [ ^ Dictionary new ].
	aValue := [ (NeoJSONReader on: anArguments readStream) mapClass: OrderedDictionary; next ]
			on: Error
			do: [ :anError | nil ].
	^ aValue isDictionary
		ifTrue: [ aValue ]
		ifFalse: [ Dictionary new
				at: 'input' put: anArguments;
				yourself ]
]

{ #category : #decoding }
GtLCodexDecoder >> isFailedStatus: aString [
	^ #('failed' 'declined' 'error') includes: aString
]

{ #category : #decoding }
GtLCodexDecoder >> isInjectedContext: theTexts [
	^ theTexts notEmpty
		and: [ theTexts first notNil and: [ theTexts first beginsWith: '# AGENTS.md instructions for ' ] ]
]

{ #category : #initialization }
GtLCodexDecoder >> reset [
	super reset.
	model := nil.
	promptsOfTurn := Set new.
	toolUses := Dictionary new.
	totals := nil.
	hasUserMessageItems := false.
	lastTextOfTurn := nil
]

{ #category : #decoding }
GtLCodexDecoder >> reviewTextOf: anOutput [
	"The review as the app-server's thread/read gives it (codex-rs review_format.rs render_review_output_text): the overall explanation, then the findings block, separated by an empty line; the fallback text when there is neither, or no output."
	| theSections anExplanation theFindings |
	anOutput isDictionary ifFalse: [ ^ self class reviewFallbackText ].
	theSections := OrderedCollection new.
	anExplanation := ((anOutput at: 'overall_explanation' ifAbsent: [ nil ]) ifNil: [ '' ]) trimBoth.
	anExplanation ifNotEmpty: [ theSections add: anExplanation ].
	theFindings := (anOutput at: 'findings' ifAbsent: [ nil ]) ifNil: [ #() ].
	theFindings ifNotEmpty: [ (self findingsBlockOf: theFindings) trimBoth ifNotEmpty: [ :aBlock | theSections add: aBlock ] ].
	theSections isEmpty ifTrue: [ ^ self class reviewFallbackText ].
	^ (String lf , String lf) join: theSections
]

{ #category : #decoding }
GtLCodexDecoder >> textOf: aContent [
	aContent isString ifTrue: [ ^ aContent ].
	aContent isDictionary ifTrue: [ ^ self textOf: (aContent at: 'text' ifAbsent: [ nil ]) ].
	(aContent isNil or: [ aContent isCollection not ]) ifTrue: [ ^ nil ].
	^ String
		streamContents: [ :aStream | 
			aContent
				do: [ :each | 
					(self textOf: each)
						ifNotNil: [ :aText | 
							aStream position = 0 ifFalse: [ aStream lf ].
							aStream nextPutAll: aText ] ] ]
]

{ #category : #decoding }
GtLCodexDecoder >> toolPrefixFor: aServerName [
	"A server name as Claude Code puts it in mcp__<server>__<tool>: every character other than a letter, a digit, _ or - replaced by _ (Claude Code keeps ASCII letters and digits only; a letter of another script is kept here)."
	^ aServerName collect: [ :each | (each isAlphaNumeric or: [ '_-' includes: each ]) ifTrue: [ each ] ifFalse: [ $_ ] ]
]

{ #category : #decoding }
GtLCodexDecoder >> toolUseWithId: anId name: aName input: anInput [
	| aUse |
	anId ifNotNil: [ toolUses at: anId ifPresent: [ :aKnownUse | ^ aKnownUse ] ].
	aUse := self
			add: (GtLSessionToolUse new
					toolUseId: anId;
					name: aName;
					input: anInput;
					yourself).
	anId
		ifNotNil: [ self
				note: aUse
				at: anId
				in: toolUses ].
	^ aUse
]

{ #category : #decoding }
GtLCodexDecoder >> windowOf: aDictionary [
	^ (aDictionary at: 'model_context_window' ifAbsent: [ nil ])
		ifNotNil: [ :aWindow | aWindow isInteger ifTrue: [ aWindow ] ]
]
