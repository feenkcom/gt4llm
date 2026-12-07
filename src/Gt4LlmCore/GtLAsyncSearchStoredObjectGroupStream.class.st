"
I am the result of a {{gtClass:GtLSearchStoredObjectsFilter}} in a stream of stored objects: the stored objects it matches, in the order of the stream.
"
Class {
	#name : #GtLAsyncSearchStoredObjectGroupStream,
	#superclass : #GtAsyncSearchTypedGroupStream,
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #views }
GtLAsyncSearchStoredObjectGroupStream >> gtItemsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Stored objects';
		priority: 10;
		items: [ self asyncSimilarCopy ];
		column: 'Id' text: [ :each | each idString36 ];
		column: 'Class' text: [ :each | each storedValueClass name ];
		column: 'Value' text: [ :each | each storedValuePrintStringLimitedTo: 100 ];
		send: [ :each | each storedValue ]
]
