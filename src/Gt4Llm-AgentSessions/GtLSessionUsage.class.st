"
I am the tokens of one model request: the model and its counts.

{{gtMethod:GtLSessionUsage>>#counts}} are keyed input, output, cacheCreation and cacheRead: for Claude Code those of one message ({{gtClass:GtLClaudeCodeDecoder}}), for Codex what a report added since the one before, with the running {{gtMethod:GtLSessionUsage>>#totals}} ({{gtClass:GtLCodexDecoder}}). {{gtMethod:GtLSessionUsage>>#contextSize}} is how large the request's context was (Claude Code: its input and cache tokens; Codex: the last request's total); contextWindow the model's window, when the file says it.

{{gtMethod:GtLSessionEntries>>#tokenCountsByModel}} sums us per model.
"
Class {
	#name : #GtLSessionUsage,
	#superclass : #GtLSessionEntry,
	#instVars : [
		'model',
		'counts',
		'contextSize',
		'contextWindow',
		'messageId',
		'totals'
	],
	#category : #'Gt4Llm-AgentSessions-Entries'
}

{ #category : #visiting }
GtLSessionUsage >> accept: aVisitor [
	^ self dispatchTo: aVisitor selector: #visitUsage:
]

{ #category : #accessing }
GtLSessionUsage >> contextSize [
	^ contextSize
]

{ #category : #accessing }
GtLSessionUsage >> contextSize: anObject [
	contextSize := anObject
]

{ #category : #accessing }
GtLSessionUsage >> contextWindow [
	^ contextWindow
]

{ #category : #accessing }
GtLSessionUsage >> contextWindow: anObject [
	contextWindow := anObject
]

{ #category : #accessing }
GtLSessionUsage >> counts [
	^ counts
]

{ #category : #accessing }
GtLSessionUsage >> counts: anObject [
	counts := anObject
]

{ #category : #views }
GtLSessionUsage >> gtTokensFor: aView [
	<gtView>
	| aList |
	counts isEmptyOrNil ifTrue: [ ^ aView empty ].
	aList := aView columnedList
			title: 'Tokens';
			priority: 1;
			question: 'How many tokens of each count did this request use (input, output, cacheCreation, cacheRead, as the agent names them), what were its context size and context window, which model answered, and (Codex) what are the session''s running totals?';
			items: [ self viewTokenRows ];
			column: 'Tokens' text: [ :aRow | aRow first ] width: 160;
			column: 'This request' text: [ :aRow | aRow second ifNil: [ '' ] ] width: 110.
	totals ifNotNil: [ aList column: 'Session total' text: [ :aRow | aRow third ifNil: [ '' ] ] ].
	^ aList
]

{ #category : #accessing }
GtLSessionUsage >> messageId [
	^ messageId
]

{ #category : #accessing }
GtLSessionUsage >> messageId: anObject [
	messageId := anObject
]

{ #category : #accessing }
GtLSessionUsage >> model [
	^ model
]

{ #category : #accessing }
GtLSessionUsage >> model: anObject [
	model := anObject
]

{ #category : #accessing }
GtLSessionUsage >> summary [
	"The model and its counts as Claude Code names them: input, output, cache write, cache read; then the context size."

	^ String
		streamContents: [ :aStream | 
			aStream
				nextPutAll: (model ifNil: [ '?' ] ifNotNil: [ :aModel | aModel asString ]);
				nextPutAll: ': '.
			{'input' -> 'in'.
				'output' -> 'out'.
				'cacheCreation' -> 'cache write'.
				'cacheRead' -> 'cache read'}
				do: [ :each | 
					aStream
						nextPutAll: each value;
						space;
						print: ((counts ifNil: [ Dictionary new ]) at: each key ifAbsent: [ 0 ]) ]
				separatedBy: [ aStream nextPutAll: ', ' ].
			contextSize
				ifNotNil: [ :aSize | 
					aStream
						nextPutAll: ' · context ';
						print: aSize ] ]
]

{ #category : #accessing }
GtLSessionUsage >> totals [
	^ totals
]

{ #category : #accessing }
GtLSessionUsage >> totals: anObject [
	totals := anObject
]

{ #category : #views }
GtLSessionUsage >> viewTokenRows [
	^ (counts keys collect: [ :aKey | {aKey. counts at: aKey. totals ifNotNil: [ totals at: aKey ifAbsent: [ nil ] ]} ]) asArray
		, {{'context size'. contextSize. nil}.
				{'context window'. contextWindow. nil}.
				{'model'. model. nil}}
]
