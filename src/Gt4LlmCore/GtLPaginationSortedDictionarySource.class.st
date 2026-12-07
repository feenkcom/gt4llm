"
I page a dictionary as key -> value associations sorted by key asString, the order of the Items view of a Dictionary ({{gtMethod:Dictionary>>#gtItemsFor:}}). Make me explicitly with {{gtMethod:GtLPaginationSortedDictionarySource class>>#on:}}; by default a dictionary is paged without a copy ({{gtClass:GtLPaginationDictionarySource}}).

The order needs all the keys, so I copy and sort them when I am made: about 2 seconds for a million keys. The values are read on each page. A key added later is not paged, and a key removed later has the value nil. Both change the size of the dictionary, so the pages warn ({{gtClass:GtLPaginationCollectionSource}}).
"
Class {
	#name : #GtLPaginationSortedDictionarySource,
	#superclass : #GtLPaginationCollectionSource,
	#instVars : [
		'keys'
	],
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #'instance creation' }
GtLPaginationSortedDictionarySource class >> on: aDictionary [
	"The keys sorted by asString, as in the Items view of a Dictionary"

	^ self new
		initializeOn: aDictionary
		keys: ((aDictionary associations sort: (#key collatedBy: #asString)) collect: #key)
]

{ #category : #initialization }
GtLPaginationSortedDictionarySource >> initializeOn: aDictionary keys: anArray [
	self initializeOn: aDictionary.
	keys := anArray
]

{ #category : #enumerating }
GtLPaginationSortedDictionarySource >> itemsFromOffset: anOffset count: aCount do: aBlock [
	"The keys are those of the first page; the values are read now, nil for a key removed since"

	anOffset + 1
		to: (anOffset + aCount min: keys size)
		do: [ :anIndex | 
			| key |
			key := keys at: anIndex.
			aBlock cull: key -> (collection at: key ifAbsent: [ nil ]) cull: anIndex - 1 ]
]

{ #category : #accessing }
GtLPaginationSortedDictionarySource >> keys [
	^ keys
]

{ #category : #accessing }
GtLPaginationSortedDictionarySource >> size [
	^ keys size
]
