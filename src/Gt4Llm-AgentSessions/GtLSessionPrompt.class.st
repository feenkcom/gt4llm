"
I am a text on the user's side of the conversation, with its kind.

My {{gtMethod:GtLSessionPrompt>>#kind}} says who wrote me and why:
- #prompt: the user typed it ({{gtMethod:GtLSessionPrompt>>#isUserPrompt}});
- #command: a slash command, its name and arguments;
- #localCommandOutput: the output of a command Claude Code ran locally (local-command-stdout, local-command-stderr);
- #bashCommand: a command the user ran in bash mode (bash-input), and #bashOutput: its output (bash-stdout, bash-stderr); {{gtMethod:GtLSessionPrompt>>#untaggedText}} is the command or its output without the tags;
- #interrupt: the user interrupted the agent;
- #injected: a text the agent program added to the conversation, such as a system reminder, a hook's output, Codex's AGENTS.md instructions or a developer message; for Claude Code, {{gtMethod:GtLSessionPrompt>>#tag}} names its tag, or the commandMode of a queued_command attachment;
- #meta: a record Claude Code marks as its own (isMeta);
- #compactSummary: the summary that continues a compacted conversation;
- #queued: a prompt the user typed while the agent worked (Claude Code's queued_command attachment, whose source_uuid is {{gtMethod:GtLSessionPrompt>>#sourceUuid}}).

{{gtMethod:GtLSessionPrompt>>#attachments}} are the image and document blocks of the record. A plain view of the conversation ({{gtMethod:GtLSessionEntries>>#conversationEntries}}) does not show #meta and #injected texts ({{gtMethod:GtLSessionPrompt>>#isConversationEntry}}).
"
Class {
	#name : #GtLSessionPrompt,
	#superclass : #GtLSessionEntry,
	#instVars : [
		'kind',
		'text',
		'tag',
		'attachments',
		'sourceUuid'
	],
	#category : #'Gt4Llm-AgentSessions-Entries'
}

{ #category : #visiting }
GtLSessionPrompt >> accept: aVisitor [
	^ self dispatchTo: aVisitor selector: #visitPrompt:
]

{ #category : #private }
GtLSessionPrompt >> attachmentWithoutData: anAttachment [
	| aSource aKeptSource |
	anAttachment isDictionary ifFalse: [ ^ anAttachment ].
	aSource := anAttachment at: 'source' ifAbsent: [ ^ anAttachment ].
	(aSource isDictionary and: [ aSource includesKey: 'data' ])
		ifFalse: [ ^ anAttachment ].
	aKeptSource := aSource copy.
	aKeptSource removeKey: 'data'.
	aKeptSource at: 'dataSize' put: (aSource at: 'data') size.
	^ anAttachment copy
		at: 'source' put: aKeptSource;
		yourself
]

{ #category : #accessing }
GtLSessionPrompt >> attachments [
	^ attachments
]

{ #category : #accessing }
GtLSessionPrompt >> attachments: anObject [
	attachments := anObject
]

{ #category : #accessing }
GtLSessionPrompt >> forgetAttachmentData [
	"Keeps of each of my attachments what a view shows, its type, its media type and the size of its data, and not the data itself: a chat that follows a file (GtLSessionChat>>#addBatch:) lives for as long as its consumer follows the file, and a pasted image is large. A chat of one read keeps the data, which a stored session's ACP replay sends (GtLACPClaudeCodeStoredSessionBuilder>>#visitPrompt:)."

	attachments ifNil: [ ^ self ].
	attachments := attachments
			collect: [ :each | self attachmentWithoutData: each ]
]

{ #category : #views }
GtLSessionPrompt >> gtTextFor: aView [
	<gtView>
	text isEmptyOrNil ifTrue: [ ^ aView empty ].
	^ aView textEditor
		title: 'Text';
		priority: 1;
		question: 'What is the text of this prompt: what the user wrote, the command they ran, or the text the agent''s interface added?';
		text: [ text ]
]

{ #category : #testing }
GtLSessionPrompt >> holdsConversation [
	^ true
]

{ #category : #testing }
GtLSessionPrompt >> isConversationEntry [
	^ (#(#meta #injected) includes: self kind) not
]

{ #category : #testing }
GtLSessionPrompt >> isUserPrompt [
	"A prompt the user gave (not a command, an interruption, a meta or injected text)."
	^ self kind = #prompt
]

{ #category : #accessing }
GtLSessionPrompt >> kind [
	^ kind
]

{ #category : #accessing }
GtLSessionPrompt >> kind: anObject [
	kind := anObject
]

{ #category : #accessing }
GtLSessionPrompt >> sourceUuid [
	^ sourceUuid
]

{ #category : #accessing }
GtLSessionPrompt >> sourceUuid: anObject [
	sourceUuid := anObject
]

{ #category : #accessing }
GtLSessionPrompt >> summary [
	^ kind , ': ' , (text ifNil: [ '' ])
]

{ #category : #accessing }
GtLSessionPrompt >> tag [
	^ tag
]

{ #category : #accessing }
GtLSessionPrompt >> tag: anObject [
	tag := anObject
]

{ #category : #accessing }
GtLSessionPrompt >> text [
	^ text
]

{ #category : #accessing }
GtLSessionPrompt >> text: anObject [
	text := anObject
]

{ #category : #accessing }
GtLSessionPrompt >> untaggedText [
	"My text without the tags Claude Code wraps a command the user ran in bash mode, or the output of a command, in (GtLClaudeCodeDecoder class>>#commandTagKinds)."

	| aText |
	aText := self text ifNil: [ '' ].
	GtLClaudeCodeDecoder commandTagKinds
		keysDo: [ :aTag | 
			aText := (aText copyReplaceAll: '<' , aTag , '>' with: '')
					copyReplaceAll: '</' , aTag , '>'
					with: '' ].
	^ aText trimBoth
]
