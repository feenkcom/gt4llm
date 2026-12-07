"
I am a source that keeps no items: the numbers 1 to count are made when a page asks for them. I show that a source chooses how it keeps its items ({{gtMethod:GtLPaginationIteratorExamples>>#sourceChoosesHowItKeepsItsItems}}).
"
Class {
	#name : #GtLPaginationRangeSourceFixture,
	#superclass : #GtLPaginationSource,
	#instVars : [
		'count'
	],
	#category : #'Gt4LlmCore-Examples-Pagination'
}

{ #category : #accessing }
GtLPaginationRangeSourceFixture >> count: aNumber [
	count := aNumber
]

{ #category : #enumerating }
GtLPaginationRangeSourceFixture >> itemsFromOffset: anOffset count: aCount do: aBlock [
	anOffset + 1
		to: (anOffset + aCount min: count)
		do: [ :each | aBlock cull: each cull: each - 1 ]
]

{ #category : #accessing }
GtLPaginationRangeSourceFixture >> size [
	^ count
]
