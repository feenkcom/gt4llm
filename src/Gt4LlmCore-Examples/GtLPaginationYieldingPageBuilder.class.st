"
I am a page builder for an example: I yield the processor after each item and log it, so that pages asked for in parallel really interleave. The log shows that each page is still built in one piece ({{gtMethod:GtLPaginationIteratorExamples>>#parallelPagesAreBuiltOneAtATime}}).
"
Class {
	#name : #GtLPaginationYieldingPageBuilder,
	#superclass : #GtLPaginationPageBuilder,
	#instVars : [
		'log',
		'building',
		'gate'
	],
	#category : #'Gt4LlmCore-Examples-Pagination'
}

{ #category : #accessing }
GtLPaginationYieldingPageBuilder >> building [
	"Signalled when the first item of the first page is being serialized"

	^ building ifNil: [ building := Semaphore new ]
]

{ #category : #accessing }
GtLPaginationYieldingPageBuilder >> gate [
	"The first page waits on me after its first item, until the other pages were asked for"

	^ gate ifNil: [ gate := Semaphore new ]
]

{ #category : #accessing }
GtLPaginationYieldingPageBuilder >> log [
	^ log ifNil: [ log := OrderedCollection new ]
]

{ #category : #pages }
GtLPaginationYieldingPageBuilder >> serializeItem: anItem on: aPage [
	self log add: Processor activeProcess name -> anItem.
	self log size = 1
		ifTrue: [ self building signal.
			self gate wait ].
	Processor yield.
	^ anItem
]
