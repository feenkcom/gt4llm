"
I show the code changes of a conversation per turn as a list of GtLTurnCodeChangesElement, one for each turn with code changes, in the order of the turns.
"
Class {
	#name : #GtLCodeChangesPerTurnElement,
	#superclass : #BrVerticalPane,
	#instVars : [
		'listElement'
	],
	#category : #'Gt4LlmCore-Summaries'
}

{ #category : #initialization }
GtLCodeChangesPerTurnElement >> initialize [
	super initialize.
	self matchParent.
	listElement := BrSimpleList new
			matchParent;
			padding: (BlInsets all: 5);
			itemStencil: [ GtLTurnCodeChangesElement new ];
			itemDataBinder: [ :anElement :aViewModel | anElement viewModel: aViewModel ];
			yourself.
	self addChild: listElement as: #'turn-code-changes-list'
]

{ #category : #accessing }
GtLCodeChangesPerTurnElement >> turnCodeChanges: aCollectionOfTurnCodeChanges [
	listElement
		items: (aCollectionOfTurnCodeChanges
				collect: [ :each | GtLTurnCodeChangesViewModel forTurnCodeChanges: each ])
]
