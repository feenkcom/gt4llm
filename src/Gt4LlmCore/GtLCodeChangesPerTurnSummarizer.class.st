"
I summarize the code changes of a conversation per turn: one entry for each turn that changed code.

I only summarize a conversation, as I need its turns: I am not built for a group of tool calls or for the messages of a single reply.
"
Class {
	#name : #GtLCodeChangesPerTurnSummarizer,
	#superclass : #GtLAbstractInteractionSummarizer,
	#instVars : [
		'turnCodeChanges'
	],
	#category : #'Gt4LlmCore-Summaries'
}

{ #category : #testing }
GtLCodeChangesPerTurnSummarizer class >> isActive [
	^ true
]

{ #category : #accessing }
GtLCodeChangesPerTurnSummarizer >> codeChangesCount [
	^ self turnCodeChanges sumNumbers: [ :each | each codeChangesCount ]
]

{ #category : #views }
GtLCodeChangesPerTurnSummarizer >> gtCodeChangesPerTurnFor: aView [
	<gtView>
	<gtLlmView>
	^ aView explicit
		title: 'Changes per turn';
		priority: 11;
		stencil: [ GtLCodeChangesPerTurnElement new turnCodeChanges: self turnCodeChanges ];
		actionButtonIcon: BrGlamorousVectorIcons inspect
			tooltip: 'Inspect summarizer'
			action: [ :aButton | aButton phlow spawnObject: self ]
]

{ #category : #views }
GtLCodeChangesPerTurnSummarizer >> gtCodeChangesPerTurnTreeFor: aView [
	<gtView>
	^ aView columnedTree
		title: 'Changes per turn tree';
		priority: 12;
		items: [ self turnCodeChanges ];
		children: [ :each | each gtViewChangeHistoryChildren ];
		expandUpTo: 2;
		column: 'Change'
			do: [ :aColumn | 
				aColumn
					cellStencil: [ GtLCodeChangesDetailsElement new ];
					dataBinder: [ :anElement :aChange | anElement codeChange: aChange ] ]
]

{ #category : #testing }
GtLCodeChangesPerTurnSummarizer >> hasSummaryData [
	^ self turnCodeChanges notEmpty
]

{ #category : #initialization }
GtLCodeChangesPerTurnSummarizer >> initialize [
	super initialize.
	turnCodeChanges := #()
]

{ #category : #initialization }
GtLCodeChangesPerTurnSummarizer >> initializeWithConversation: aSummarizedConversation [
	turnCodeChanges := (aSummarizedConversation turns
			collect: [ :each | 
				GtLTurnCodeChanges
					forTurn: each
					objectStorage: aSummarizedConversation objectStorage ])
			select: [ :each | each hasCodeChanges ]
]

{ #category : #accessing }
GtLCodeChangesPerTurnSummarizer >> summaryText [
	| changesCount turnsCount |
	self hasSummaryData ifFalse: [ ^ 'No code changes' ].
	changesCount := self codeChangesCount.
	turnsCount := self turnCodeChanges size.
	^ '{1} {2} in {3} {4}'
		format: {changesCount.
				'code change' asPluralBasedOn: changesCount.
				turnsCount.
				'turn' asPluralBasedOn: turnsCount}
]

{ #category : #accessing }
GtLCodeChangesPerTurnSummarizer >> title [
	^ 'Code changes per turn'
]

{ #category : #accessing }
GtLCodeChangesPerTurnSummarizer >> turnCodeChanges [
	^ turnCodeChanges
]
