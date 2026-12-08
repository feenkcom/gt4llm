"
I am the outputSettings of listObjectStorage: objectValueStringLimit and reasonStringLimit, the most characters of the objectValueString and the reasonString of each item (0 leaves the string out), and totalStringLimit, the most characters of both strings of all the items of a page.

{{gtClass:GtLObjectStorageListPageBuilder}} cuts the strings with me ({{gtMethod:GtLObjectStorageListPageBuilder>>#itemOf:id:}}).
"
Class {
	#name : #GtLObjectStorageOutputSettings,
	#superclass : #GtLPaginationOutputSettings,
	#instVars : [
		'objectValueStringLimit',
		'reasonStringLimit'
	],
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #magritte }
GtLObjectStorageOutputSettings >> descriptionContainer [
	^ super descriptionContainer
		comment: 'How much text the items have, in characters of their strings (not of the JSON). A value above the maximum of its key is clamped, with a warning; unknown keys are refused. Every page shows the outputSettings it was made with.';
		yourself
]

{ #category : #accessing }
GtLObjectStorageOutputSettings >> objectValueStringLimit [
	^ objectValueStringLimit
]

{ #category : #accessing }
GtLObjectStorageOutputSettings >> objectValueStringLimit: aNumberOrNil [
	objectValueStringLimit := aNumberOrNil
]

{ #category : #magritte }
GtLObjectStorageOutputSettings >> objectValueStringLimitDescription [
	<magritteDescription>
	^ self class limitDescription
		label: 'Object value string limit';
		accessor: #objectValueStringLimit;
		priority: 1;
		comment: 'The most characters of the objectValueString of each item, the cut marker [..] included; 0 leaves it out, and 1 to 9 become 10. Defaults to 200; at most 10000.';
		min: 0;
		default: 200;
		propertyAt: #smallestLimit put: 10;
		propertyAt: #largestLimit put: 10000;
		yourself
]

{ #category : #accessing }
GtLObjectStorageOutputSettings >> reasonStringLimit [
	^ reasonStringLimit
]

{ #category : #accessing }
GtLObjectStorageOutputSettings >> reasonStringLimit: aNumberOrNil [
	reasonStringLimit := aNumberOrNil
]

{ #category : #magritte }
GtLObjectStorageOutputSettings >> reasonStringLimitDescription [
	<magritteDescription>
	^ self class limitDescription
		label: 'Reason string limit';
		accessor: #reasonStringLimit;
		priority: 2;
		comment: 'The most characters of the reasonString of each item, the cut marker [..] included; 0 leaves it out, and 1 to 9 become 10. Defaults to 600; at most 10000.';
		min: 0;
		default: 600;
		propertyAt: #smallestLimit put: 10;
		propertyAt: #largestLimit put: 10000;
		yourself
]
