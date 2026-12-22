Class {
	#name : #GtLSmaCCParserActivity,
	#superclass : #GtLFunctionToolCallGroup,
	#instVars : [
		'parserClass'
	],
	#category : #'Gt4Llm-SmaCC-Summaries'
}

{ #category : #private }
GtLSmaCCParserActivity >> diffElementFor: aCall [
	| change |
	change := self grammarDiffFor: aCall.
	change
		ifNil: [ ^ BrLabel new
				aptitude: BrGlamorousLabelAptitude;
				text: 'Grammar diff unavailable' ].
	^ (GtDiffElement onChange: change)
		aptitude: GtDiffFlatAptitude;
		hMatchParent;
		vFitContentLimited;
		fromLabel: 'Before';
		toLabel: 'After';
		moveButtonsToBottom
]

{ #category : #private }
GtLSmaCCParserActivity >> diffExpanderFor: aCall [
	| expander |
	expander := BrExpander new.
	expander
		vFitContentLimited;
		hMatchParent;
		margin: (BlInsets all: 5);
		collapse;
		aptitude: GtCoderExpanderAptitude new doNotReplaceHeader;
		header: [ BrHorizontalPane new
				id: #grammarDiffHeader;
				hMatchParent;
				vFitContent;
				when: BlClickEvent
					do: [ :event | 
						event consumed: true.
						expander toggleExpanded ];
				addChild: (BrLabel new
						aptitude: BrGlamorousLabelAptitude;
						text: (self diffHeaderFor: aCall)) ];
		content: [ self diffElementFor: aCall ].
	(expander childWithId: GtSourceCoderExpanderToggleId)
		addEventFilterOn: BlClickEvent
		do: [ :event | 
			event consumed: true.
			expander expand ].
	^ expander
]

{ #category : #private }
GtLSmaCCParserActivity >> diffExpanderStencil [
	| expandedCalls |
	expandedCalls := IdentitySet new.
	^ [ :call | 
	| expander |
	expander := self diffExpanderFor: call.
	expander
		expanded: (expandedCalls includes: call);
		whenExpandedDo: [ expandedCalls add: call ];
		whenCollapsedDo: [ expandedCalls remove: call ifAbsent: [  ] ].
	expander ]
]

{ #category : #private }
GtLSmaCCParserActivity >> diffHeaderFor: aCall [
	| summary |
	summary := self grammarChangeSummaryFor: aCall.
	self parserClass
		ifNil: [ summary := aCall result targetObject parserClass asString , '  ·  ' , summary ].
	^ aCall executionStartTime
		ifNil: [ summary ]
		ifNotNil: [ :time | summary , '  ·  ' , time asTime print24 ]
]

{ #category : #accessing }
GtLSmaCCParserActivity >> grammarChangeCalls [
	^ self items select: [ :call | (self successfulGrammarResultFor: call) notNil ]
]

{ #category : #private }
GtLSmaCCParserActivity >> grammarChangeSummaryFor: aCall [
	| result productions tokens request edits |
	result := self successfulGrammarResultFor: aCall.
	(result isKindOf: GtLSmaCCParserCreationResult)
		ifTrue: [ productions := tokens := 0.
			result createGrammar
				activeRulesDo: [ :rule | 
					rule isProductionRule ifTrue: [ productions := productions + 1 ].
					rule isTokenRule ifTrue: [ tokens := tokens + 1 ] ].
			^ 'Define grammar — ' , (productions pluralize: 'production rule') , ', '
				, (tokens pluralize: 'token rule') ].
	request := aCall arguments
			ifNotNil: [ :args | args at: 'parserUpdate' ifAbsent: [ nil ] ].
	edits := request isDictionary
			ifTrue: [ request at: 'edits' ifAbsent: [ nil ] ]
			ifFalse: [ request ifNotNil: [ request edits ] ].
	^ edits
		ifNil: [ 'Update grammar' ]
		ifNotNil: [ 'Update grammar — ' , (edits size pluralize: 'edit') ]
]

{ #category : #private }
GtLSmaCCParserActivity >> grammarDiffFor: aCall [
	| result splitter |
	splitter := GtSmaCCDiffSplitter new
			scannerClass: SmaCCDefinitionScanner;
			yourself.
	result := self successfulGrammarResultFor: aCall.
	(result isKindOf: GtLSmaCCParserCreationResult)
		ifTrue: [ ^ GtDiffBuilder
				computeDifferencesFrom: (result previousGrammar
						ifNil: [ '' ]
						ifNotNil: [ :grammar | grammar source ])
				to: result createGrammar source
				using: splitter ].
	(result isKindOf: GtLSmaCCParserUpdateResult) ifFalse: [ ^ nil ].
	^ GtDiffBuilder
		computeDifferencesFrom: result oldGrammar source
		to: result newGrammar source
		using: splitter
]

{ #category : #'gt - extensions' }
GtLSmaCCParserActivity >> gtDiffFor: aView [
	<gtView>
	self grammarChangeCalls ifEmpty: [ ^ aView empty ].
	^ aView explicit
		title: 'Diff';
		question: 'How did each definition or update change the grammar?';
		priority: 0;
		stencil: [ | list factory |
			factory := self diffExpanderStencil.
			list := BrSimpleList new.
			list
				matchParent;
				itemStencil: [ BrVerticalPane new
						hMatchParent;
						vFitContentLimited ];
				itemDataBinder: [ :row :call :index | 
					| expander |
					expander := factory value: call.
					expander whenExpandedDo: [ list scrollToIndex: index offset: 0 ].
					row
						removeChildren;
						addChild: expander ];
				items: self grammarChangeCalls.
			list ]
]

{ #category : #printing }
GtLSmaCCParserActivity >> gtDisplayOn: aStream [
	aStream nextPutAll: (parserClass ifNil: [ 'All parsers' ])
]

{ #category : #views }
GtLSmaCCParserActivity >> gtItemsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Activity';
		question: 'What happened to this parser during the conversation?';
		priority: 1;
		items: [ self items ];
		column: 'Operation'
			text: [ :each | (GtLSmaCCToolCallsSummarizer operationFor: each name) third ];
		column: 'Outcome' text: [ :each | self outcomeFor: each ];
		send: [ :each | each ]
]

{ #category : #private }
GtLSmaCCParserActivity >> outcomeFor: aToolCall [
	| result |
	result := aToolCall result.
	result ifNil: [ ^ 'Result unavailable' ].
	(result respondsTo: #isGtLlmErrorResult) ifFalse: [ ^ 'Recorded' ].
	^ result isGtLlmErrorResult ifTrue: [ 'Failed' ] ifFalse: [ 'Succeeded' ]
]

{ #category : #accessing }
GtLSmaCCParserActivity >> parserClass [
	^ parserClass
]

{ #category : #accessing }
GtLSmaCCParserActivity >> parserClass: aString [
	parserClass := aString
]

{ #category : #private }
GtLSmaCCParserActivity >> successfulGrammarResultFor: aCall [
	| result |
	(#('createSmaCCParserDefinition' 'updateSmaCCParserDefinition')
		includes: aCall name) ifFalse: [ ^ nil ].
	(aCall result respondsTo: #targetObject) ifFalse: [ ^ nil ].
	aCall result isGtLlmErrorResult ifTrue: [ ^ nil ].
	result := aCall result targetObject.
	((result isKindOf: GtLSmaCCParserCreationResult)
		or: [ result isKindOf: GtLSmaCCParserUpdateResult ]) ifTrue: [ ^ result ].
	^ nil
]
