"
I am the outputSettings of the pages of objects, such as those of an iterator made by code over a collection ({{gtClass:GtLPaginationPage}}, {{gtClass:GtLPaginationSummariesPage}}): itemStringLimit, the most characters of the printString of each item.

The items of these pages are the objects themselves, written as their printStrings only when the JSON is made, so I have no totalStringLimit ({{gtMethod:GtLPaginationObjectsOutputSettings>>#totalStringLimitDescription}} answers nil, and Magritte drops it).

A plain {{gtClass:GtLPaginationPageBuilder}} has me by default; getResultPage can change itemStringLimit for one page.
"
Class {
	#name : #GtLPaginationObjectsOutputSettings,
	#superclass : #GtLPaginationOutputSettings,
	#instVars : [
		'itemStringLimit'
	],
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #magritte }
GtLPaginationObjectsOutputSettings >> descriptionContainer [
	^ super descriptionContainer
		comment: 'How much text the items have, in characters of their printStrings. A value above the maximum is clamped, with a warning; unknown keys are refused. Every page shows the outputSettings it was made with.';
		yourself
]

{ #category : #accessing }
GtLPaginationObjectsOutputSettings >> itemStringLimit [
	^ itemStringLimit
]

{ #category : #accessing }
GtLPaginationObjectsOutputSettings >> itemStringLimit: aNumberOrNil [
	itemStringLimit := aNumberOrNil
]

{ #category : #magritte }
GtLPaginationObjectsOutputSettings >> itemStringLimitDescription [
	<magritteDescription>
	^ self class limitDescription
		label: 'Item string limit';
		accessor: #itemStringLimit;
		priority: 1;
		comment: 'The most characters of the printString of each item, the cut marker [..] included; 1 to 9 become 10. Defaults to '
				, GtLPaginationStringsDescription defaultStringLimit printString
				, '; at most 10000.';
		min: 1;
		default: GtLPaginationStringsDescription defaultStringLimit;
		propertyAt: #smallestLimit put: 10;
		propertyAt: #largestLimit put: 10000;
		yourself
]

{ #category : #magritte }
GtLPaginationObjectsOutputSettings >> totalStringLimitDescription [
	"My items are objects, written as their printStrings when the JSON is made: they have no total limit"

	<magritteDescription>
	^ nil
]
