"
I am one thing a session file says, in a form that is the same for every agent.

A decoder ({{gtClass:GtLSessionDecoder}}) makes me from one record of the file. All entries of one record share its {{gtClass:GtLSessionRecord}}, which gives my line, time, uuid, parentUuid and sub-agent. My subclasses are the kinds of entries:
- the user's side: {{gtClass:GtLSessionPrompt}}, of a kind (the user's prompt, a command, an interrupt, a text the agent added...);
- the agent's side: {{gtClass:GtLSessionAnswer}}, {{gtClass:GtLSessionThought}}, {{gtClass:GtLSessionToolUse}} and {{gtClass:GtLSessionToolResult}};
- sub-agents and background tasks: {{gtClass:GtLSessionSubagentLink}}, {{gtClass:GtLSessionTaskNotification}};
- the course of the session: {{gtClass:GtLSessionTurnStart}}, {{gtClass:GtLSessionTurnEnd}}, {{gtClass:GtLSessionCompaction}}, {{gtClass:GtLSessionUsage}};
- about the session: {{gtClass:GtLSessionTitle}}, {{gtClass:GtLSessionInfo}}, and {{gtClass:GtLSessionNote}} for what the agent's own interface shows besides messages;
- {{gtClass:GtLSessionOther}}: content no decoder knows, kept so that nothing is lost silently.

A consumer builds its own model from entries with a visitor: each kind's `accept:` calls its visit method on a {{gtClass:GtLSessionEntryVisitor}}, or on any object that has it ({{gtMethod:GtLSessionEntry>>#dispatchTo:selector:}}). {{gtMethod:GtLSessionEntry>>#isConversationEntry}} says whether a plain view of the conversation shows me ({{gtMethod:GtLSessionEntries>>#conversationEntries}}), {{gtMethod:GtLSessionEntry>>#isSubagentContent}} whether I belong to a sub-agent's side chain rather than to the main conversation.

My Entry view shows my fields, my Record view the record I was decoded from. A kind with content has a view of it too: the text of a prompt, an answer, a thought or a note, the input of a tool use ({{gtMethod:GtLSessionToolUse>>#gtInputFor:}}), the content of a tool result, the tokens of a usage, the result of a task, the summary of a compaction. {{gtMethod:GtLSessionEntry class>>#entriesView:items:}} is the list of entries that a read's batches and a file's entries share.

{{gtExample:GtLSessionReadingExamples>>#claudeRecordsAsEntries|codeExpanded=false|previewExpanded=true|previewShow=#gtEntriesFor:|previewHeight=200}}
"
Class {
	#name : #GtLSessionEntry,
	#superclass : #Object,
	#instVars : [
		'record'
	],
	#category : #'Gt4Llm-AgentSessions-Entries'
}

{ #category : #accessing }
GtLSessionEntry class >> cut: aString to: aNumber [
	"aString, at most aNumber characters: a longer one is cut and ends with an ellipsis, so that a reader sees that it goes on."

	^ aString size > aNumber
		ifTrue: [ (aString first: aNumber - 1) , '…' ]
		ifFalse: [ aString ]
]

{ #category : #views }
GtLSessionEntry class >> entriesView: aView items: aBlock [
	"The list of entries that the batches of a read and the entries of a file share; each caller gives it its title, priority and question."

	^ aView columnedList
		items: aBlock;
		column: 'Line' text: [ :anEntry | anEntry line ] width: 50;
		column: 'Kind' text: [ :anEntry | anEntry kindName ] width: 90;
		column: 'Sub-agent' text: [ :anEntry | anEntry agentId ifNil: [ '' ] ] width: 120;
		column: 'What' text: [ :anEntry | anEntry viewSummary ]
]

{ #category : #visiting }
GtLSessionEntry >> accept: aVisitor [
	^ self subclassResponsibility
]

{ #category : #accessing }
GtLSessionEntry >> agentId [
	^ record agentId
]

{ #category : #visiting }
GtLSessionEntry >> dispatchTo: aVisitor selector: aSelector [
	"Double dispatch to any object: a consumer that does not know my kind (one written before it was added) gets visitEntry:, so it needs no superclass of the layer to load or to keep working."
	^ (aVisitor respondsTo: aSelector)
		ifTrue: [ aVisitor perform: aSelector with: self ]
		ifFalse: [ aVisitor visitEntry: self ]
]

{ #category : #accessing }
GtLSessionEntry >> forgetAttachmentData [
	"Keeps of my content what a view shows and not the data of a pasted image or document (GtLSessionPrompt>>#forgetAttachmentData). Only a prompt has attachments."

	
]

{ #category : #views }
GtLSessionEntry >> gtEntryFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Entry';
		priority: 5;
		question: 'What does this entry hold, from which line of the file, and when?';
		items: [ self viewRows ];
		column: 'Property' text: [ :aRow | aRow key ] width: 160;
		column: 'Value' text: [ :aRow | aRow value gtDisplayString ];
		send: [ :aRow | aRow value ]
]

{ #category : #views }
GtLSessionEntry >> gtRecordFor: aView [
	<gtView>
	^ aView forward
		title: 'Record';
		priority: 10;
		question: 'From which record of the file was this entry decoded, and which record does that one follow?';
		object: [ record ];
		view: #gtRecordFor:
]

{ #category : #testing }
GtLSessionEntry >> holdsConversation [
	"Whether I make a branch a conversation (a prompt, an answer, a thought, a tool use or result), not only attachments or system records."
	^ false
]

{ #category : #testing }
GtLSessionEntry >> isConversationEntry [
	"Whether a plain view of a conversation shows me, of the main conversation or of a sub-agent's: not a session fact, undecoded content, a text the agent wrote for itself, or the link that marks where an inline side chain starts."
	^ true
]

{ #category : #testing }
GtLSessionEntry >> isInfoNamed: aSymbol [
	^ false
]

{ #category : #testing }
GtLSessionEntry >> isSubagentContent [
	"Whether I belong to a sub-agent's side chain (a sub-agent kept inline in a Claude Code file), not to the main conversation; the entries of a sub-agent's own file are the main conversation of that file."
	^ record isSubagentRecord
]

{ #category : #testing }
GtLSessionEntry >> isSubagentLink [
	^ false
]

{ #category : #testing }
GtLSessionEntry >> isTitleOfKind: aSymbol [
	^ false
]

{ #category : #testing }
GtLSessionEntry >> isToolResult [
	^ false
]

{ #category : #testing }
GtLSessionEntry >> isToolUse [
	^ false
]

{ #category : #testing }
GtLSessionEntry >> isTurnStart [
	^ false
]

{ #category : #testing }
GtLSessionEntry >> isUserPrompt [
	^ false
]

{ #category : #accessing }
GtLSessionEntry >> kindName [
	^ self class name allButFirst: 'GtLSession' size
]

{ #category : #accessing }
GtLSessionEntry >> line [
	^ record line
]

{ #category : #accessing }
GtLSessionEntry >> offset [
	^ record offset
]

{ #category : #accessing }
GtLSessionEntry >> parentUuid [
	^ record parentUuid
]

{ #category : #printing }
GtLSessionEntry >> printOn: aStream [
	aStream nextPutAll: self kindName; nextPutAll: ' '; nextPutAll: (self summary truncateTo: 80)
]

{ #category : #accessing }
GtLSessionEntry >> record [
	^ record
]

{ #category : #accessing }
GtLSessionEntry >> record: anObject [
	record := anObject
]

{ #category : #accessing }
GtLSessionEntry >> summary [
	^ ''
]

{ #category : #accessing }
GtLSessionEntry >> time [
	^ record time
]

{ #category : #accessing }
GtLSessionEntry >> uuid [
	^ record uuid
]

{ #category : #views }
GtLSessionEntry >> viewRows [
	^ ((self class allInstVarNames copyWithout: #record)
		collect: [ :aName | aName -> (self instVarNamed: aName) ])
		, {'line' -> self line.
				'time' -> self time}
]

{ #category : #accessing }
GtLSessionEntry >> viewSummary [
	"My summary on one line for a view's row, at most 160 characters, with an ellipsis when it is cut."

	^ GtLSessionEntry
		cut: (self summary copyReplaceAll: String lf with: ' ')
		to: 160
]

{ #category : #views }
GtLSessionEntry >> viewTextOf: anObject [
	"A text as it is; any other content (a dictionary, an array of content blocks) as JSON."

	anObject isString ifTrue: [ ^ anObject ].
	^ [ STONJSON toStringPretty: anObject ] on: Error do: [ :anError | anObject printString ]
]
