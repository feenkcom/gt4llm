"
I say that a page exceeded the totalStringLimit of its outputSettings, under the key totalStringLimitReport of the page; a page within its limit has no report.

- limit: the totalStringLimit;
- neededCharacters: the characters of the strings of all the items of the page, each string already cut by its own limit;
- returnedCharacters: the characters of the strings the page has;
- omittedCount: the items without their strings, the last ones of the page. nextOffset points to the first of them, so following nextOffset gets the strings of every item. Only the first item of a page can have its strings cut to fit, when they alone exceed the limit; then omittedCount can be 0.

See {{gtMethod:GtLPaginationPageBuilder>>#applyTotalStringLimitTo:on:}}.
"
Class {
	#name : #GtLPaginationStringLimitReport,
	#superclass : #Object,
	#instVars : [
		'limit',
		'neededCharacters',
		'returnedCharacters',
		'omittedCount'
	],
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #accessing }
GtLPaginationStringLimitReport >> limit [
	^ limit
]

{ #category : #accessing }
GtLPaginationStringLimitReport >> limit: aNumber [
	limit := aNumber
]

{ #category : #magritte }
GtLPaginationStringLimitReport >> limitDescription [
	<magritteDescription>
	^ MANumberDescription new
		label: 'Limit';
		accessor: #limit;
		priority: 1;
		comment: 'The totalStringLimit of the page.';
		beIntegerInJsonSchema;
		beRequired
]

{ #category : #accessing }
GtLPaginationStringLimitReport >> neededCharacters [
	^ neededCharacters
]

{ #category : #accessing }
GtLPaginationStringLimitReport >> neededCharacters: aNumber [
	neededCharacters := aNumber
]

{ #category : #magritte }
GtLPaginationStringLimitReport >> neededCharactersDescription [
	<magritteDescription>
	^ MANumberDescription new
		label: 'Needed characters';
		accessor: #neededCharacters;
		priority: 2;
		comment: 'The characters of the strings of all the items of the page, each string cut by its own limit.';
		beIntegerInJsonSchema;
		beRequired
]

{ #category : #accessing }
GtLPaginationStringLimitReport >> omittedCount [
	^ omittedCount
]

{ #category : #accessing }
GtLPaginationStringLimitReport >> omittedCount: aNumber [
	omittedCount := aNumber
]

{ #category : #magritte }
GtLPaginationStringLimitReport >> omittedCountDescription [
	<magritteDescription>
	^ MANumberDescription new
		label: 'Omitted count';
		accessor: #omittedCount;
		priority: 4;
		comment: 'The last items of the page, from nextOffset on, which have no strings.';
		beIntegerInJsonSchema;
		beRequired
]

{ #category : #printing }
GtLPaginationStringLimitReport >> printOn: aStream [
	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		print: returnedCharacters;
		nextPutAll: ' of ';
		print: neededCharacters;
		nextPutAll: ' characters, limit ';
		print: limit;
		nextPutAll: ', ';
		print: omittedCount;
		nextPutAll: ' omitted)'
]

{ #category : #accessing }
GtLPaginationStringLimitReport >> returnedCharacters [
	^ returnedCharacters
]

{ #category : #accessing }
GtLPaginationStringLimitReport >> returnedCharacters: aNumber [
	returnedCharacters := aNumber
]

{ #category : #magritte }
GtLPaginationStringLimitReport >> returnedCharactersDescription [
	<magritteDescription>
	^ MANumberDescription new
		label: 'Returned characters';
		accessor: #returnedCharacters;
		priority: 3;
		comment: 'The characters of the strings the page has.';
		beIntegerInJsonSchema;
		beRequired
]
