"
I am a page whose items are {{gtClass:GtLPaginationObjectSummary}} objects: the class name and the printString of each item of the source, written under the key items with the summary's own descriptions ({{gtMethod:GtLPaginationSummariesPage>>#itemsDescription}}).

I make the summaries when I am built, with my itemStringLimit ({{gtMethod:GtLPaginationSummariesPage>>#itemFor:}}); a page builder whose paginationPageClass is my class asks me for them. See {{gtMethod:GtLPaginationIteratorExamples>>#pageItemsWithTheirClassNames}}.
"
Class {
	#name : #GtLPaginationSummariesPage,
	#superclass : #GtLPaginationPage,
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #serializing }
GtLPaginationSummariesPage >> itemFor: anObject [
	"I keep a summary of anObject, made now with my itemStringLimit"

	^ GtLPaginationObjectSummary
		targetObject: anObject
		stringLimit: self itemStringLimit
]

{ #category : #magritte }
GtLPaginationSummariesPage >> itemsDescription [
	"My items are GtLPaginationObjectSummary objects, written with their own descriptions under the key items"

	<magritteDescription>
	^ MAToManyRelationDescription new
		label: 'Items';
		accessor: #items;
		priority: 11;
		classes: {GtLPaginationObjectSummary};
		beRequired;
		yourself
]
