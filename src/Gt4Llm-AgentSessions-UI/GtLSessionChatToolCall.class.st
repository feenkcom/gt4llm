"
I am a tool call of a {{gtClass:GtLSessionChatTurn}}: the tool use with its result, the link to the sub-agent it started and the notification of the background task it ran, each found by the call's id ({{gtMethod:GtLSessionToolUse>>#toolUseId}}) wherever it comes in the file.

{{gtMethod:GtLSessionChatToolCall>>#status}} says how the call ended, {{gtMethod:GtLSessionChatToolCall>>#duration}} how long it ran, {{gtMethod:GtLSessionChatToolCall>>#subagentUsage}} what Claude Code reports of the sub-agent it started ({{gtClass:GtLSessionChatSubagentUsage}}), {{gtMethod:GtLSessionChatToolCall>>#subagents}} what it started, to open as its own chat ({{gtMethod:GtLSessionChat>>#subagentsOfCall:}}), one for an Agent or Task call and several for a Workflow call, {{gtMethod:GtLSessionChatToolCall>>#subagentEntries}} what they wrote, each entry with the sub-agent that wrote it, and {{gtMethod:GtLSessionChatToolCall>>#subagentUsages}} what Claude Code reports of each. {{gtMethod:GtLSessionChatToolCall>>#displayName}} is the tool's name as the chat shows it: the tool of an MCP server with its server ({{gtMethod:GtLSessionChatToolCall>>#serverName}}). My Input and Result views show the call in full.

{{gtExample:GtLSessionChatExamples>>#toolCallsGetTheirResultsAndNotifications|codeExpanded=false|previewExpanded=true|previewShow=#gtToolCallsFor:|previewHeight=150}}
"
Class {
	#name : #GtLSessionChatToolCall,
	#superclass : #Object,
	#instVars : [
		'turn',
		'use',
		'result',
		'subagentLink',
		'notification'
	],
	#category : #'Gt4Llm-AgentSessions-UI-Chat'
}

{ #category : #naming }
GtLSessionChatToolCall class >> displayNameOf: aToolName [
	"The name a chat shows for a tool: <server>: <tool> for an MCP tool, else the tool's name. One rule for the chat and for those who show tool names beside it."

	^ (self serverNameOf: aToolName)
		ifNil: [ aToolName ]
		ifNotNil: [ :aServerName | aServerName , ': ' , (self toolNameOf: aToolName) ]
]

{ #category : #naming }
GtLSessionChatToolCall class >> serverNameOf: aToolName [
	"The MCP server of an MCP tool's name (mcp__<server>__<tool>, a server name may hold single underscores), else nil."

	| aRest anEnd |
	(aToolName isString and: [ aToolName beginsWith: 'mcp__' ]) ifFalse: [ ^ nil ].
	aRest := aToolName allButFirst: 5.
	anEnd := aRest indexOfSubCollection: '__'.
	^ anEnd < 2 ifTrue: [ nil ] ifFalse: [ aRest first: anEnd - 1 ]
]

{ #category : #naming }
GtLSessionChatToolCall class >> toolNameOf: aToolName [
	"A tool's own name: without the mcp__<server>__ of an MCP tool."

	^ (self serverNameOf: aToolName)
		ifNil: [ aToolName ]
		ifNotNil: [ :aServerName | aToolName allButFirst: aServerName size + 7 ]
]

{ #category : #visiting }
GtLSessionChatToolCall >> accept: aVisitor [
	^ aVisitor visitToolCall: self
]

{ #category : #accessing }
GtLSessionChatToolCall >> displayName [
	"The name the chat shows (GtLSessionChatToolCall class>>#displayNameOf:)."

	^ self class displayNameOf: self name
]

{ #category : #accessing }
GtLSessionChatToolCall >> duration [
	"How long the call took, from its use to its end; nil before it ended."

	(self time isNil or: [ self endTime isNil ]) ifTrue: [ ^ nil ].
	^ self endTime - self time max: Duration zero
]

{ #category : #accessing }
GtLSessionChatToolCall >> endTime [
	"When the call ended: its background task's notification came, else its result; nil while neither came."

	notification
		ifNotNil: [ :aNotification | aNotification time ifNotNil: [ :aTime | ^ aTime ] ].
	^ result ifNotNil: [ :aResult | aResult time ]
]

{ #category : #views }
GtLSessionChatToolCall >> gtInputFor: aView [
	<gtView>
	^ aView forward
		title: 'Input';
		priority: 1;
		question: 'What was the tool asked, with which input?';
		object: [ use ];
		view: #gtInputFor:
]

{ #category : #views }
GtLSessionChatToolCall >> gtResultFor: aView [
	<gtView>
	result ifNil: [ ^ aView empty ].
	^ aView forward
		title: 'Result';
		priority: 2;
		question: 'What did the tool answer?';
		object: [ result ];
		view: #gtContentFor:
]

{ #category : #views }
GtLSessionChatToolCall >> gtSubagentEntriesFor: aView [
	<gtView>
	self startsSubagent ifFalse: [ ^ aView empty ].
	^ aView columnedList
		title: 'Sub-agent entries';
		priority: 4;
		question: 'What did the sub-agents of this call write, and which sub-agent wrote each entry?';
		items: [ self subagentEntries ];
		column: 'Sub-agent'
			text: [ :each | each key agentId ifNil: [ '' ] ]
			width: 90;
		column: 'Time'
			text: [ :each | 
				each value time
					ifNil: [ '' ]
					ifNotNil: [ :aTime | aTime asLocal asTime print24 ] ]
			width: 65;
		column: 'Kind'
			text: [ :each | each value kindName ]
			width: 110;
		column: 'Entry'
			text: [ :each | 
				(each value summary ifNil: [ '' ]) asString lines
					ifEmpty: [ '' ]
					ifNotEmpty: [ :theLines | theLines first ] ];
		send: [ :each | each value ]
]

{ #category : #views }
GtLSessionChatToolCall >> gtSubagentUsageFor: aView [
	<gtView>
	self subagentUsage ifNil: [ ^ aView empty ].
	^ aView forward
		title: 'Sub-agent usage';
		priority: 25;
		question: 'What did the sub-agent this call started use, as Claude Code reports it: its tool uses, tokens and duration?';
		object: [ self subagentUsage ];
		view: #gtUsageFor:
]

{ #category : #views }
GtLSessionChatToolCall >> gtSubagentsFor: aView [
	<gtView>
	self startsSubagent ifFalse: [ ^ aView empty ].
	^ aView columnedList
		title: 'Sub-agents';
		priority: 3;
		question: 'Which sub-agents did this call start (an Agent or Task call one, a Workflow call several), and what did each use?';
		items: [ self subagentUsages ];
		column: 'Sub-agent' text: [ :each | self taskLineOfSubagent: each key ];
		column: 'Agent id'
			text: [ :each | each key agentId ifNil: [ '' ] ]
			width: 90;
		column: 'Reported by Claude Code'
			text: [ :each | each value ifNil: [ '' ] ifNotNil: [ :aUsage | aUsage printString ] ]
			width: 190;
		column: 'Tokens it used'
			text: [ :each | 
				(turn chat tokensUsedBy: each key)
					ifNil: [ '' ]
					ifNotNil: [ :aCount | GtLSessionChatSubagentUsage compactCountOf: aCount ] ]
			width: 100;
		send: [ :each | turn chat prepared: each key ]
]

{ #category : #accessing }
GtLSessionChatToolCall >> input [
	^ use input
]

{ #category : #accessing }
GtLSessionChatToolCall >> inputSummary [
	"What the call was asked, in one line: the gist of its input without the tool's name (GtLSessionToolUse>>#inputSummary)."

	^ GtLSessionChat lineOf: use inputSummary
]

{ #category : #testing }
GtLSessionChatToolCall >> isError [
	"Whether the call failed: its background task failed, or its result is an error that is not the user's refusal or interruption."

	(notification notNil and: [ notification isFailed ]) ifTrue: [ ^ true ].
	^ result notNil
		and: [ result isError == true
				and: [ self isRejected not and: [ result isInterrupted not ] ] ]
]

{ #category : #accessing }
GtLSessionChatToolCall >> isInLastTurn [
	"Whether my turn is the last of its chat (a call of no chat is)."

	(turn isNil or: [ turn chat isNil ]) ifTrue: [ ^ true ].
	^ turn chat turns
		ifEmpty: [ true ]
		ifNotEmpty: [ :theTurns | theTurns last == turn ]
]

{ #category : #testing }
GtLSessionChatToolCall >> isInterrupted [
	"Whether the user interrupted the tool while it ran (GtLSessionToolResult>>#isInterrupted)."

	^ result notNil and: [ result isInterrupted ]
]

{ #category : #testing }
GtLSessionChatToolCall >> isRejected [
	"Whether the user refused the call when the agent asked to run it."

	^ result notNil
		and: [ result isError == true
				and: [ result content isString
						and: [ result content beginsWith: 'The user doesn''t want to proceed' ] ] ]
]

{ #category : #accessing }
GtLSessionChatToolCall >> isRunning [
	"Whether the call still runs, as far as its chat's file says: it has no result yet and is in its chat's last turn (a call of an earlier turn that never got its result does not run: the conversation went on); or its result says it launched a background task (async_launched, as for an Agent call run in the background) whose notification has not come; or its notification came without a status. The Sub-agent button says so (GtLSessionChatWorkElement>>#subagentButtonLabelOf:)."

	result ifNil: [ ^ self isInLastTurn ].
	notification ifNotNil: [ :aNotification | ^ aNotification status isNil ].
	^ subagentLink notNil and: [ subagentLink isAsync == true ]
]

{ #category : #accessing }
GtLSessionChatToolCall >> isRunningWorkflow [
	"Whether I am a Workflow call that runs and has no result yet (isRunning): its result names its run, so until then its agents are those of a run that no link names (GtLSessionChat>>#subagentsOfCall:)."

	^ self name = 'Workflow' and: [ result isNil and: [ self isRunning ] ]
]

{ #category : #accessing }
GtLSessionChatToolCall >> kindName [
	^ 'ToolCall'
]

{ #category : #accessing }
GtLSessionChatToolCall >> line [
	^ use line
]

{ #category : #accessing }
GtLSessionChatToolCall >> name [
	^ use name ifNil: [ '?' ] ifNotNil: [ :aName | aName asString ]
]

{ #category : #accessing }
GtLSessionChatToolCall >> notification [
	^ notification
]

{ #category : #accessing }
GtLSessionChatToolCall >> notification: aTaskNotification [
	notification := aTaskNotification
]

{ #category : #private }
GtLSessionChatToolCall >> oneLineOf: aString [
	"The first line of aString, trimmed and cut after 100 characters: how a sub-agent's task is named on one line."

	| aLine |
	aLine := (aString asString lines ifEmpty: [ #('') ]) first trimBoth.
	^ aLine size > 100 ifTrue: [ (aLine first: 100) , '…' ] ifFalse: [ aLine ]
]

{ #category : #printing }
GtLSessionChatToolCall >> printOn: aStream [
	aStream
		nextPutAll: self displayName;
		nextPutAll: ' ';
		nextPutAll: (GtLSessionChat cut: self inputSummary to: 60)
]

{ #category : #accessing }
GtLSessionChatToolCall >> record [
	"The record of my tool use, so that a chat tells whether I am on the latest branch as it tells it of an entry."

	^ use record
]

{ #category : #accessing }
GtLSessionChatToolCall >> result [
	^ result
]

{ #category : #accessing }
GtLSessionChatToolCall >> result: aToolResult [
	result := aToolResult
]

{ #category : #accessing }
GtLSessionChatToolCall >> serverName [
	"The MCP server of an MCP tool, else nil (GtLSessionChatToolCall class>>#serverNameOf:)."

	^ self class serverNameOf: self name
]

{ #category : #initialization }
GtLSessionChatToolCall >> setTurn: aTurn use: aToolUse [
	turn := aTurn.
	use := aToolUse
]

{ #category : #testing }
GtLSessionChatToolCall >> startsSubagent [
	"Whether the call started a sub-agent, as its link says or as its tool does (Agent, Task, Workflow)."

	^ subagentLink notNil or: [ #('Agent' 'Task' 'Workflow') includes: self name ]
]

{ #category : #accessing }
GtLSessionChatToolCall >> status [
	"How the call ended: its background task's status when it ran one, else done, failed, rejected or interrupted (by the user), or no result."

	notification
		ifNotNil: [ :aNotification | ^ aNotification status ifNil: [ 'running' ] ].
	result ifNil: [ ^ 'no result' ].
	self isRejected ifTrue: [ ^ 'rejected' ].
	self isInterrupted ifTrue: [ ^ 'interrupted' ].
	^ result isError == true ifTrue: [ 'failed' ] ifFalse: [ 'done' ]
]

{ #category : #accessing }
GtLSessionChatToolCall >> subagentEntries [
	"What the sub-agents I started wrote, each entry with the sub-agent that wrote it (sub-agent -> entry), one sub-agent after the other: an Agent or Task call's one, a Workflow call's several; read when asked, empty when I started none or their files are gone."

	^ self subagents asArray
		flatCollect: [ :aSubagent | (turn chat entriesOfSubagent: aSubagent) collect: [ :each | aSubagent -> each ] ]
]

{ #category : #accessing }
GtLSessionChatToolCall >> subagentLink [
	^ subagentLink
]

{ #category : #accessing }
GtLSessionChatToolCall >> subagentLink: aSubagentLink [
	subagentLink := aSubagentLink
]

{ #category : #accessing }
GtLSessionChatToolCall >> subagentUsage [
	"What Claude Code reports of the sub-agent I started: my task's notification when its tokens are a number (a call in the background), else my result's link when its tokens are a number (a call in the foreground); nil when neither reports tokens, so that a report without tokens, or one that knows only the tool uses, replaces nothing."

	(notification notNil and: [ notification subagentTokens isNumber ])
		ifTrue: [ ^ GtLSessionChatSubagentUsage
				toolUses: notification toolUses
				tokens: notification subagentTokens
				durationMs: notification durationMs ].
	(subagentLink notNil and: [ subagentLink totalTokens isNumber ])
		ifTrue: [ ^ GtLSessionChatSubagentUsage
				toolUses: subagentLink toolUses
				tokens: subagentLink totalTokens
				durationMs: subagentLink durationMs ].
	^ nil
]

{ #category : #accessing }
GtLSessionChatToolCall >> subagentUsages [
	"Each sub-agent I started with what Claude Code reports of it (sub-agent -> a GtLSessionChatSubagentUsage, or nil): the report of an Agent or Task call (subagentUsage) is that of its one sub-agent; the result of a Workflow call names only its run, so its agents have no report, only the tokens their files record (GtLSessionChat>>#tokensUsedBy:)."

	| theSubagents |
	theSubagents := self subagents asArray.
	^ theSubagents
		collect: [ :each | 
			each
				-> ((theSubagents size = 1 and: [ self name ~= 'Workflow' ])
						ifTrue: [ self subagentUsage ]) ]
]

{ #category : #accessing }
GtLSessionChatToolCall >> subagents [
	^ turn chat subagentsOfCall: self
]

{ #category : #accessing }
GtLSessionChatToolCall >> taskLine [
	"What a sub-agent call gave its sub-agent to do, in one line: the description of its input, else the first line of its prompt, else its tool's name."

	| anInput |
	anInput := self input ifNil: [ Dictionary new ].
	#('description' 'prompt')
		do: [ :aKey | 
			(anInput at: aKey ifAbsent: [ nil ])
				ifNotNil: [ :aValue | (self oneLineOf: aValue) ifNotEmpty: [ :aLine | ^ aLine ] ] ].
	^ self name
]

{ #category : #accessing }
GtLSessionChatToolCall >> taskLineOfSubagent: aSubagent [
	"What aSubagent of mine was given to do, in one line, as the Sub-agents view, the work session's card and its Timeline name it: its title (the description of its meta, else its first prompt), else my task (taskLine), while its file says nothing yet."

	^ (self oneLineOf: aSubagent title) ifEmpty: [ self taskLine ]
]

{ #category : #accessing }
GtLSessionChatToolCall >> time [
	^ use time
]

{ #category : #accessing }
GtLSessionChatToolCall >> toolName [
	^ self class toolNameOf: self name
]

{ #category : #accessing }
GtLSessionChatToolCall >> toolUseId [
	^ use toolUseId
]

{ #category : #accessing }
GtLSessionChatToolCall >> turn [
	^ turn
]

{ #category : #accessing }
GtLSessionChatToolCall >> use [
	^ use
]

{ #category : #accessing }
GtLSessionChatToolCall >> viewSummary [
	^ self name , ' ' , self inputSummary , ' · ' , self status
]
