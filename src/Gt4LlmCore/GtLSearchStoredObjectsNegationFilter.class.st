"
I am the not of a {{gtClass:GtLSearchStoredObjectsFilter}}: I match the stored objects that it can test and does not match. My not is that filter again.
"
Class {
	#name : #GtLSearchStoredObjectsNegationFilter,
	#superclass : #GtSearchNegationFilter,
	#traits : 'TGtLSearchStoredObjectsFilter',
	#classTraits : 'TGtLSearchStoredObjectsFilter classTrait',
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #comparing }
GtLSearchStoredObjectsNegationFilter >> = anObject [
	self == anObject ifTrue: [ ^ true ].
	^ self class = anObject class
		and: [ self originalFilter = anObject originalFilter ]
]

{ #category : #comparing }
GtLSearchStoredObjectsNegationFilter >> hash [
	^ self class hash bitXor: self originalFilter hash
]

{ #category : #testing }
GtLSearchStoredObjectsNegationFilter >> matches: aStoredObject ifUntestable: aBlock [
	^ (self
		filter: self originalFilter
		matches: aStoredObject
		ifUntestable: [ ^ aBlock value ]) not
]

{ #category : #'logical operations' }
GtLSearchStoredObjectsNegationFilter >> not [
	^ self originalFilter
]
