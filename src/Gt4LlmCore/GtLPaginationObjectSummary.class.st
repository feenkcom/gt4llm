"
I summarize one item of a {{gtClass:GtLPaginationSummariesPage}} for an agent: objectClassName and objectValueString, its printString cut after the itemStringLimit of the page. Both are computed when I am made, while the page is built ({{gtMethod:GtLPaginationObjectSummary class>>#targetObject:stringLimit:}}).

I am written with my own Magritte descriptions, which are only these two fields. I keep the targetObject too, for GT, but it has no description, so it is not written.

The class name is read with a mirror primitive. The objectValueString of an object is made on my class side ({{gtMethod:GtLPaginationObjectSummary class>>#valueStringOf:limitedTo:}}), also for a page of printStrings: an object that is not an Object, such as a ProtoObject, is not sent a message, and printing errors are answered as a text. Later an agent may ask for more properties; they would be more fields of a summary. See {{gtMethod:GtLPaginationIteratorExamples>>#pageItemsWithTheirClassNames}}.
"
Class {
	#name : #GtLPaginationObjectSummary,
	#superclass : #Object,
	#instVars : [
		'targetObject',
		'objectClassName',
		'objectValueString'
	],
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #'instance creation' }
GtLPaginationObjectSummary class >> targetObject: anObject stringLimit: aNumberOrNil [
	"The class name is read with a mirror primitive, so that an object that is not an Object has one too"

	^ self new
		initializeTargetObject: anObject
		objectClassName: (thisContext objectClass: anObject) name asString
		objectValueString: (self
				valueStringOf: anObject
				limitedTo: (aNumberOrNil ifNil: [ GtLPaginationStringsDescription defaultStringLimit ]))
]

{ #category : #printing }
GtLPaginationObjectSummary class >> valueStringOf: anObject limitedTo: aNumber [
	"The objectValueString of anObject: its printString, cut after aNumber characters. An object that is not an Object, such as a ProtoObject, is not sent a message; printing errors are answered as a text"

	((thisContext objectClass: anObject) includesBehavior: Object)
		ifFalse: [ ^ 'an instance of ' , (thisContext objectClass: anObject) name ].
	^ [ anObject gtLlmPaginationStringLimitedTo: aNumber ]
		on: Error
		do: [ :anError | 'Error printing object' ]
]

{ #category : #initialization }
GtLPaginationObjectSummary >> initializeTargetObject: anObject objectClassName: aClassName objectValueString: aString [
	targetObject := anObject.
	objectClassName := aClassName.
	objectValueString := aString
]

{ #category : #accessing }
GtLPaginationObjectSummary >> objectClassName [
	^ objectClassName
]

{ #category : #magritte }
GtLPaginationObjectSummary >> objectClassNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Object class name';
		accessor: #objectClassName;
		priority: 1;
		beReadOnly;
		beRequired
]

{ #category : #accessing }
GtLPaginationObjectSummary >> objectValueString [
	^ objectValueString
]

{ #category : #magritte }
GtLPaginationObjectSummary >> objectValueStringDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Object value string';
		accessor: #objectValueString;
		priority: 2;
		beReadOnly;
		beRequired
]

{ #category : #printing }
GtLPaginationObjectSummary >> printOn: aStream [
	aStream
		nextPutAll: objectClassName;
		nextPutAll: ': ';
		nextPutAll: objectValueString
]

{ #category : #accessing }
GtLPaginationObjectSummary >> targetObject [
	^ targetObject
]
