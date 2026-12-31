"
I am the result of a tool call: the call's id, the content, whether it failed, and whether the user interrupted the tool while it ran ({{gtMethod:GtLSessionToolResult>>#isInterrupted}}): Claude Code then writes an error result that says so, which is no failure of the tool.

The content is, for Claude Code, as the file has it (a text or content blocks), and for Codex its text.

Find my call by {{gtMethod:GtLSessionToolResult>>#toolUseId}}. The Codex decoder also gives me the call's entry ({{gtMethod:GtLSessionToolResult>>#toolUse}}): Codex records some calls and their end in one item, possibly without an id.
"
Class {
	#name : #GtLSessionToolResult,
	#superclass : #GtLSessionEntry,
	#instVars : [
		'toolUseId',
		'content',
		'isError',
		'toolUse',
		'isInterrupted'
	],
	#category : #'Gt4Llm-AgentSessions-Entries'
}

{ #category : #visiting }
GtLSessionToolResult >> accept: aVisitor [
	^ self dispatchTo: aVisitor selector: #visitToolResult:
]

{ #category : #accessing }
GtLSessionToolResult >> content [
	^ content
]

{ #category : #accessing }
GtLSessionToolResult >> content: anObject [
	content := anObject
]

{ #category : #views }
GtLSessionToolResult >> gtContentFor: aView [
	<gtView>
	| anEditor |
	content isEmptyOrNil ifTrue: [ ^ aView empty ].
	anEditor := aView textEditor
			title: 'Content';
			priority: 1;
			question: 'What did the tool give back to the agent?';
			aptitude: BrGlamorousCodeEditorAptitude;
			text: [ self viewTextOf: content ].
	content isString ifFalse: [ anEditor styler: JSONParser gtStyler ].
	^ anEditor
]

{ #category : #testing }
GtLSessionToolResult >> holdsConversation [
	^ true
]

{ #category : #accessing }
GtLSessionToolResult >> isError [
	^ isError
]

{ #category : #accessing }
GtLSessionToolResult >> isError: anObject [
	isError := anObject
]

{ #category : #testing }
GtLSessionToolResult >> isInterrupted [
	"Whether the user interrupted the tool while it ran (Claude Code's [Request interrupted by user for tool use])."

	^ isInterrupted == true
]

{ #category : #accessing }
GtLSessionToolResult >> isInterrupted: aBoolean [
	isInterrupted := aBoolean
]

{ #category : #testing }
GtLSessionToolResult >> isToolResult [
	^ true
]

{ #category : #accessing }
GtLSessionToolResult >> summary [
	^ toolUseId printString
		, (self isInterrupted
				ifTrue: [ ' interrupted' ]
				ifFalse: [ isError == true ifTrue: [ ' failed' ] ifFalse: [ '' ] ])
]

{ #category : #accessing }
GtLSessionToolResult >> toolUse [
	^ toolUse
]

{ #category : #accessing }
GtLSessionToolResult >> toolUse: anObject [
	toolUse := anObject
]

{ #category : #accessing }
GtLSessionToolResult >> toolUseId [
	^ toolUseId
]

{ #category : #accessing }
GtLSessionToolResult >> toolUseId: anObject [
	toolUseId := anObject
]
