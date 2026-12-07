"
I fail when printed. I show that one such stored object does not break a listing or a filter ({{gtMethod:GtLPaginationIteratorExamples>>#failingPrintStringDoesNotBreakTheListing}}).
"
Class {
	#name : #GtLPaginationFailingPrintFixture,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples-Pagination'
}

{ #category : #printing }
GtLPaginationFailingPrintFixture >> printOn: aStream [
	self error: 'This fixture cannot be printed'
]
