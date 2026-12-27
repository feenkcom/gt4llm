"
I am one step of the title rule of a Claude Code session ({{gtClass:GtLClaudeCodeTitleRule}}): a kind of title (a field of the session's records: `customTitle`, `aiTitle`, `summary`, `slug`, or the first prompt) and where the rule looks for it (the last 64 KB of the transcript, its first 64 KB, or `custom-title.json`).

My number is my place in the rule; a step with a lower number gives the title before me.
"
Class {
	#name : #GtLClaudeCodeTitleStep,
	#superclass : #Object,
	#instVars : [
		'field',
		'window',
		'number'
	],
	#category : #'Gt4Llm-AgentSessions-Claude Code'
}

{ #category : #'instance creation' }
GtLClaudeCodeTitleStep class >> field: aField in: aWindow [
	^ self new
		setField: aField window: aWindow;
		yourself
]

{ #category : #printing }
GtLClaudeCodeTitleStep >> description [
	"What I look for and where, as the Steps and Title evidence views show it."

	| aKind aPlace |
	aKind := {'customTitle' -> 'custom title'.
			'aiTitle' -> 'AI title'.
			'summary' -> 'summary'.
			'slug' -> 'slug'.
			'firstPrompt' -> 'first line of the first prompt'} asDictionary at: field.
	aPlace := {#last -> 'the last 64 KB'.
			#first -> 'the first 64 KB'.
			#sidecar -> 'custom-title.json'} asDictionary at: window.
	^ self isFirstPrompt
		ifTrue: [ aKind , ' (' , aPlace , ')' ]
		ifFalse: [ 'latest ' , aKind , ' in ' , aPlace ]
]

{ #category : #accessing }
GtLClaudeCodeTitleStep >> entryKind [
	"The kind of title entry (GtLSessionTitle>>#kind) that my field is decoded into."

	^ {'customTitle' -> #custom.
		'aiTitle' -> #ai.
		'summary' -> #summary} asDictionary at: field
]

{ #category : #accessing }
GtLClaudeCodeTitleStep >> field [
	"The record field I take a title from: customTitle, aiTitle, summary or slug; firstPrompt for the first prompt."

	^ field
]

{ #category : #testing }
GtLClaudeCodeTitleStep >> isFirstPrompt [
	^ field = 'firstPrompt'
]

{ #category : #testing }
GtLClaudeCodeTitleStep >> isSidecar [
	^ window = #sidecar
]

{ #category : #testing }
GtLClaudeCodeTitleStep >> isSlug [
	^ field = 'slug'
]

{ #category : #accessing }
GtLClaudeCodeTitleStep >> number [
	^ number
]

{ #category : #initialization }
GtLClaudeCodeTitleStep >> number: anInteger [
	number := anInteger
]

{ #category : #printing }
GtLClaudeCodeTitleStep >> printOn: aStream [
	number
		ifNotNil: [ aStream
				print: number;
				nextPutAll: '. ' ].
	aStream nextPutAll: self description
]

{ #category : #testing }
GtLClaudeCodeTitleStep >> reads: aRecord in: aRule [
	"Whether I read the title record: a record of my field, in my window (a line it holds whole, or custom-title.json)."

	field = aRecord titleField ifFalse: [ ^ false ].
	aRecord lineNumber ifNil: [ ^ self isSidecar ].
	self isSidecar ifTrue: [ ^ false ].
	^ aRule window: window holdsLine: aRecord lineNumber
]

{ #category : #initialization }
GtLClaudeCodeTitleStep >> setField: aField window: aWindow [
	field := aField.
	window := aWindow
]

{ #category : #accessing }
GtLClaudeCodeTitleStep >> window [
	"Where I look: #last or #first (the last or the first 64 KB of the transcript), or #sidecar (custom-title.json)."

	^ window
]
