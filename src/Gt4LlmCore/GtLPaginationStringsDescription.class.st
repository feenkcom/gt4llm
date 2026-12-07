"
I describe page items that are written as their printStrings, cut after stringLimit characters ({{gtMethod:GtLPaginationStringsDescription class>>#defaultStringLimit}} by default), with the cut marker [..]. The string '1' and the number 1 differ: ""'1'"" and ""1"".

{{gtMethod:GtLPaginationPage>>#itemsDescription}} answers me with the accessor items, so the strings go under that key, and with the itemStringLimit of the page ({{gtMethod:GtLPaginationPage>>#itemStringLimit}}, from its {{gtClass:GtLPaginationObjectsOutputSettings}}).

The page keeps the objects themselves; I write them only when the JSON is made ({{gtMethod:GtLPaginationStringsDescription>>#encodeValue:}}, through {{gtMethod:GtMagriteJSONDataCreationVisitor>>#visitPaginationStringsDescription:}}), as {{gtClass:GtLStringEncodedValuesDescription}} does for its values. Each printString is made as the objectValueString of a summary ({{gtMethod:GtLPaginationObjectSummary class>>#valueStringOf:limitedTo:}}), which asks the object with {{gtMethod:Object>>#gtLlmPaginationStringLimitedTo:}}, so a domain object can choose a shorter form.

Visitors that do not know me treat me as a to-many scalar relation. See {{gtMethod:GtLPaginationIteratorExamples>>#pageItemsAreWrittenAsPrintStrings}}.
"
Class {
	#name : #GtLPaginationStringsDescription,
	#superclass : #MAToManyScalarRelationDescription,
	#instVars : [
		'stringLimit'
	],
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #accessing }
GtLPaginationStringsDescription class >> defaultStringLimit [
	^ 200
]

{ #category : #visiting }
GtLPaginationStringsDescription >> acceptMagritte: aVisitor [
	aVisitor visitPaginationStringsDescription: self
]

{ #category : #encoding }
GtLPaginationStringsDescription >> encodeValue: aCollection [
	"The printStrings of the items, made when the page is written"

	^ (aCollection ifNil: [ #() ]) asArray collect: [ :each | self stringOf: each ]
]

{ #category : #initialization }
GtLPaginationStringsDescription >> initialize [
	super initialize.
	stringLimit := self class defaultStringLimit.
	self classes: {String}
]

{ #category : #accessing }
GtLPaginationStringsDescription >> stringLimit [
	^ stringLimit
]

{ #category : #accessing }
GtLPaginationStringsDescription >> stringLimit: aNumber [
	stringLimit := aNumber
]

{ #category : #encoding }
GtLPaginationStringsDescription >> stringOf: anObject [
	^ GtLPaginationObjectSummary valueStringOf: anObject limitedTo: stringLimit
]
