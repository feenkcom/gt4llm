Class {
	#name : #GtLToolCallsSummarizerGroup,
	#superclass : #GtLGroup,
	#category : #'Gt4LlmCore-Summaries'
}

{ #category : #views }
GtLToolCallsSummarizerGroup >> gItemsFor: aView [
	<gtView>
	
	^ aView columnedList
		title: 'Tool summarizers';
		priority: 30;
		items: [ self items ];
		column: 'Summary' 
			text: [ :each | each title ];
		column: 'Details' text: [ :each | 
			each summaryText ];
		column: 'Has data' 
			text: [ :each | 
				each hasSummaryData ifTrue: [ 'yes' ] ifFalse: [ 'no' ] ]
			width: 100
]

{ #category : #accessing }
GtLToolCallsSummarizerGroup >> summarizerKindOf: aSummarizerClass [
	"The summarizer that is an instance of aSummarizerClass or of a subclass replacing it"

	^ self
		detect: [ :each | each isKindOf: aSummarizerClass ]
		ifNone: [ NotFound signalFor: aSummarizerClass in: self ]
]
