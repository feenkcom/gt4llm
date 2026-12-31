"
I am what Claude Code reports of the sub-agent a tool call started: its tool uses, its tokens (its final context, the tokens of its last request) and its duration. A call's task notification gives me for a call in the background, its result's link for one in the foreground, each only when its tokens are a number ({{gtMethod:GtLSessionChatToolCall>>#subagentUsage}}). Another part that is no number is not known. I print as Claude Code's line: 5 tool uses · 1.2k tokens · 1.0 s.
{{gtExample:GtLSessionChatExamples>>#aSubagentCallSaysWhatItsSubagentUsed|codeExpanded=false|previewExpanded=true|previewHeight=150}}
"
Class {
	#name : #GtLSessionChatSubagentUsage,
	#superclass : #Object,
	#instVars : [
		'toolUses',
		'tokens',
		'durationMs'
	],
	#category : #'Gt4Llm-AgentSessions-UI-Chat'
}

{ #category : #printing }
GtLSessionChatSubagentUsage class >> compactCountOf: aNumber [
	"A count as Claude Code shows tokens: 999, 1.2k, 34.5k, 1.2M, rounded to one decimal before its unit is chosen."

	| aTenths |
	aNumber rounded < 1000 ifTrue: [ ^ aNumber rounded printString ].
	aTenths := (aNumber / 100) rounded.
	aTenths < 10000 ifTrue: [ ^ (aTenths / 10 printShowingDecimalPlaces: 1) , 'k' ].
	^ ((aNumber / 100000) rounded / 10 printShowingDecimalPlaces: 1) , 'M'
]

{ #category : #printing }
GtLSessionChatSubagentUsage class >> durationTextOf: aMilliseconds [
	"A duration in seconds with one decimal under a minute (12.3 s), else in minutes and whole seconds (1 min, 2 min 13 s)."

	| aTenths aSeconds |
	aTenths := (aMilliseconds / 100) rounded.
	aTenths < 600 ifTrue: [ ^ (aTenths / 10 printShowingDecimalPlaces: 1) , ' s' ].
	aSeconds := (aMilliseconds / 1000) rounded.
	^ aSeconds \\ 60 = 0
		ifTrue: [ (aSeconds // 60) printString , ' min' ]
		ifFalse: [ (aSeconds // 60) printString , ' min ' , (aSeconds \\ 60) printString , ' s' ]
]

{ #category : #'instance creation' }
GtLSessionChatSubagentUsage class >> toolUses: aCount tokens: aTokenCount durationMs: aDuration [
	^ self new
		setToolUses: aCount
		tokens: aTokenCount
		durationMs: aDuration
]

{ #category : #accessing }
GtLSessionChatSubagentUsage >> durationMs [
	^ durationMs
]

{ #category : #'gt-extensions' }
GtLSessionChatSubagentUsage >> gtUsageFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Usage';
		priority: 10;
		items: [ {'Tool uses' -> toolUses.
				'Tokens (its final context)' -> tokens.
				'Duration (ms)' -> durationMs} ];
		column: 'Part' text: [ :each | each key ];
		column: 'Value' text: [ :each | each value ifNil: [ 'not known' ] ]
]

{ #category : #printing }
GtLSessionChatSubagentUsage >> printOn: aStream [
	"Claude Code's line: 5 tool uses · 1.2k tokens · 1.0 s, each part only when it is known."

	| theParts |
	theParts := OrderedCollection new.
	toolUses
		ifNotNil: [ theParts
				add: toolUses printString
						, (toolUses = 1 ifTrue: [ ' tool use' ] ifFalse: [ ' tool uses' ]) ].
	tokens
		ifNotNil: [ theParts add: (self class compactCountOf: tokens) , ' tokens' ].
	durationMs ifNotNil: [ theParts add: (self class durationTextOf: durationMs) ].
	aStream nextPutAll: (' · ' join: theParts)
]

{ #category : #initialization }
GtLSessionChatSubagentUsage >> setToolUses: aCount tokens: aTokenCount durationMs: aDuration [
	toolUses := aCount isNumber ifTrue: [ aCount ].
	tokens := aTokenCount isNumber ifTrue: [ aTokenCount ].
	durationMs := aDuration isNumber ifTrue: [ aDuration ]
]

{ #category : #accessing }
GtLSessionChatSubagentUsage >> tokens [
	"The sub-agent's final context: the tokens of its last request."

	^ tokens
]

{ #category : #accessing }
GtLSessionChatSubagentUsage >> toolUses [
	^ toolUses
]
