"
I match the stored objects whose reason has the reason kind kind. Every object can be tested: a reason that fails has the kind other.
"
Class {
	#name : #GtLSearchStoredObjectReasonKindFilter,
	#superclass : #GtLSearchStoredObjectsFilter,
	#instVars : [
		'kind'
	],
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #accessing }
GtLSearchStoredObjectReasonKindFilter class >> iteratorKind [
	"The reason kind of the iterators of paged results"

	^ 'pagination'
]

{ #category : #'instance creation' }
GtLSearchStoredObjectReasonKindFilter class >> iterators [
	"The iterators of paged results, which listObjectStorage leaves out unless asked"

	^ self kind: self iteratorKind
]

{ #category : #'instance creation' }
GtLSearchStoredObjectReasonKindFilter class >> kind: aString [
	^ self new
		kind: aString;
		yourself
]

{ #category : #'agent filter descriptors' }
GtLSearchStoredObjectReasonKindFilter class >> llmSearchFilterDescriptor [
	<gtLlmSearchFilterDescriptor>
	^ GtLMagritteSearchFilterDescriptor
		type: 'reasonKindIs'
		comment: 'The reasonKind is kind: evaluation (a smalltalkCodeEvaluation result), example (an example result), refactoring (a refactoring preview or result), pagination (an iterator of paged results, listed only with includeIterators: true) or other (any other reason, such as a getObjectStorageSlotValue result).'
		searchFilterClass: self
]

{ #category : #accessing }
GtLSearchStoredObjectReasonKindFilter class >> reasonKinds [
	"The kinds that the reasons answer (GtLStoredObjectReason>>#reasonKind)"

	^ #('evaluation' 'example' 'refactoring' 'pagination' 'other')
]

{ #category : #comparing }
GtLSearchStoredObjectReasonKindFilter >> = anObject [
	self == anObject ifTrue: [ ^ true ].
	^ self class = anObject class and: [ self kind = anObject kind ]
]

{ #category : #comparing }
GtLSearchStoredObjectReasonKindFilter >> hash [
	^ self class hash bitXor: kind hash
]

{ #category : #accessing }
GtLSearchStoredObjectReasonKindFilter >> kind [
	^ kind
]

{ #category : #accessing }
GtLSearchStoredObjectReasonKindFilter >> kind: aString [
	kind := aString
]

{ #category : #magritte }
GtLSearchStoredObjectReasonKindFilter >> kindDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Kind';
		accessor: #kind;
		priority: 1;
		comment: 'One of: ' , (', ' join: self class reasonKinds) , '.';
		beRequired
]

{ #category : #testing }
GtLSearchStoredObjectReasonKindFilter >> matches: aStoredObject ifUntestable: aBlock [
	"Every object can be tested: a reason that fails has the kind other"

	^ aStoredObject reasonKind = kind
]

{ #category : #testing }
GtLSearchStoredObjectReasonKindFilter >> problem [
	(self class reasonKinds includes: kind)
		ifFalse: [ ^ 'kind must be one of ' , (', ' join: self class reasonKinds) , ', not '
				, (NeoJSONWriter toString: kind) , '.' ].
	^ nil
]

{ #category : #printing }
GtLSearchStoredObjectReasonKindFilter >> storeCreationCodeOn: aStream [
	aStream
		nextPutAll: '(';
		nextPutAll: self class name;
		nextPutAll: ' kind: ';
		print: kind;
		nextPutAll: ')'
]
