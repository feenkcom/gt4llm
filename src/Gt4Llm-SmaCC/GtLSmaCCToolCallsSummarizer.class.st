Class {
	#name : #GtLSmaCCToolCallsSummarizer,
	#superclass : #GtLToolCallsSummarizer,
	#instVars : [
		'relevantToolCalls',
		'parserActivities'
	],
	#category : #'Gt4Llm-SmaCC-Summaries'
}

{ #category : #testing }
GtLSmaCCToolCallsSummarizer class >> isActive [
	^ true
]

{ #category : #accessing }
GtLSmaCCToolCallsSummarizer class >> operationFor: aToolName [
	^ #(#('createSmaCCParserDefinition' 'parserCreation' 'Define grammar') #('updateSmaCCParserDefinition' 'parserUpdate' 'Update grammar') #('compileSmaCCParserDefinition' 'compileParser' 'Compile parser') #('testSmaCCParser' 'testParse' 'Test parser') #('getSmaCCParserDefinition' 'parserDefinition' 'Read definition'))
		detect: [ :operation | operation first = aToolName ]
		ifNone: [ nil ]
]

{ #category : #private }
GtLSmaCCToolCallsSummarizer >> addSmaCCToolCall: aToolCall [
	| operation parserName activity |
	operation := self class operationFor: aToolCall name.
	operation ifNil: [ ^ self ].
	parserName := self parserNameFor: aToolCall argumentKey: operation second.
	parserName ifNil: [ ^ self ].
	relevantToolCalls add: aToolCall.
	activity := parserActivities
			at: parserName
			ifAbsentPut: [ GtLSmaCCParserActivity new
					parserClass: parserName;
					yourself ].
	activity add: aToolCall
]

{ #category : #private }
GtLSmaCCToolCallsSummarizer >> combinedParserActivity [
	^ GtLSmaCCParserActivity new
		addAll: self relevantToolCalls;
		yourself
]

{ #category : #'gt - extensions' }
GtLSmaCCToolCallsSummarizer >> gtDiffFor: aView [
	<gtView>
	^ self combinedParserActivity gtDiffFor: aView
]

{ #category : #views }
GtLSmaCCToolCallsSummarizer >> gtParsersFor: aView [
	<gtView>
	<gtLlmView>
	^ aView columnedList
		title: 'Parsers';
		question: 'Which parsers did the SmaCC tools use?';
		priority: 10;
		items: [ self parserActivities ];
		column: 'Parser' text: [ :each | each parserClass ];
		column: 'Calls'
			text: [ :each | each size ]
			width: 80;
		send: [ :each | each ]
]

{ #category : #initialization }
GtLSmaCCToolCallsSummarizer >> initialize [
	super initialize.
	relevantToolCalls := GtLFunctionToolCallGroup new.
	parserActivities := Dictionary new
]

{ #category : #initialization }
GtLSmaCCToolCallsSummarizer >> initializeWithToolCalls: aToolCallGroup [
	super initializeWithToolCalls: aToolCallGroup.
	relevantToolCalls := GtLFunctionToolCallGroup new.
	parserActivities := Dictionary new.
	self toolCallsDo: [ :call | self addSmaCCToolCall: call ]
]

{ #category : #accessing }
GtLSmaCCToolCallsSummarizer >> parserActivities [
	^ parserActivities values sorted: [ :each | each parserClass ] ascending
]

{ #category : #private }
GtLSmaCCToolCallsSummarizer >> parserNameFor: aToolCall argumentKey: anArgumentKey [
	| arguments |
	arguments := [ aToolCall arguments ]
			on: STONReaderError
			do: [ :error | error return: nil ].
	^ self parserNameIn: arguments argumentKey: anArgumentKey
]

{ #category : #private }
GtLSmaCCToolCallsSummarizer >> parserNameIn: anArgumentMap argumentKey: anArgumentKey [
	| request name |
	anArgumentMap isDictionary ifFalse: [ ^ nil ].
	request := anArgumentMap at: anArgumentKey ifAbsent: [ ^ nil ].
	name := request isDictionary
			ifTrue: [ request at: 'parserClass' ifAbsent: [ nil ] ]
			ifFalse: [ (request respondsTo: #parserClass) ifTrue: [ request parserClass ] ].
	(name isString and: [ name isNotEmpty ]) ifFalse: [ ^ nil ].
	^ name asString
]

{ #category : #accessing }
GtLSmaCCToolCallsSummarizer >> relevantToolCalls [
	^ relevantToolCalls
]

{ #category : #accessing }
GtLSmaCCToolCallsSummarizer >> summaryText [
	^ '{1} {2}, {3} {4}'
		format: {parserActivities size.
				parserActivities size = 1 ifTrue: [ 'parser' ] ifFalse: [ 'parsers' ].
				relevantToolCalls size.
				relevantToolCalls size = 1 ifTrue: [ 'tool call' ] ifFalse: [ 'tool calls' ]}
]

{ #category : #accessing }
GtLSmaCCToolCallsSummarizer >> title [
	^ 'SmaCC'
]
