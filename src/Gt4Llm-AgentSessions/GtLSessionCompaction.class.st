"
I am a compaction: the agent replaced the conversation so far with a summary, to free its context.

Claude Code's compact_boundary gives the trigger (manual or auto) and the tokens before it (preTokens); its record has no parent but a logicalParentUuid, which the branches follow ({{gtClass:GtLClaudeCodeBranches}}). Codex's compacted record gives the summary ({{gtMethod:GtLSessionCompaction>>#summaryText}}).
"
Class {
	#name : #GtLSessionCompaction,
	#superclass : #GtLSessionEntry,
	#instVars : [
		'trigger',
		'preTokens',
		'summaryText'
	],
	#category : #'Gt4Llm-AgentSessions-Entries'
}

{ #category : #visiting }
GtLSessionCompaction >> accept: aVisitor [
	^ self dispatchTo: aVisitor selector: #visitCompaction:
]

{ #category : #views }
GtLSessionCompaction >> gtSummaryTextFor: aView [
	<gtView>
	summaryText isEmptyOrNil ifTrue: [ ^ aView empty ].
	^ aView textEditor
		title: 'Summary';
		priority: 1;
		question: 'Which summary of the conversation did the compaction leave in place of what it removed?';
		text: [ summaryText ]
]

{ #category : #accessing }
GtLSessionCompaction >> preTokens [
	^ preTokens
]

{ #category : #accessing }
GtLSessionCompaction >> preTokens: anObject [
	preTokens := anObject
]

{ #category : #accessing }
GtLSessionCompaction >> summary [
	^ trigger printString , ' ' , preTokens printString
]

{ #category : #accessing }
GtLSessionCompaction >> summaryText [
	"The summary of what was compacted, when the file has it (Codex)."
	^ summaryText
]

{ #category : #accessing }
GtLSessionCompaction >> summaryText: aString [
	summaryText := aString
]

{ #category : #accessing }
GtLSessionCompaction >> trigger [
	^ trigger
]

{ #category : #accessing }
GtLSessionCompaction >> trigger: anObject [
	trigger := anObject
]
