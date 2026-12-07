"
I am the | of stored-object search filters. With three-valued logic: I match when one of my filters matches; I cannot test an object when none matches but one cannot test it.
"
Class {
	#name : #GtLSearchStoredObjectsUnionFilter,
	#superclass : #GtSearchUnionFilter,
	#traits : 'TGtLSearchStoredObjectsFilter',
	#classTraits : 'TGtLSearchStoredObjectsFilter classTrait',
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #comparing }
GtLSearchStoredObjectsUnionFilter >> = anObject [
	"GT binary filters compare by class only; I compare my filters too"

	self == anObject ifTrue: [ ^ true ].
	^ self class = anObject class and: [ self children = anObject children ]
]

{ #category : #comparing }
GtLSearchStoredObjectsUnionFilter >> hash [
	^ self class hash bitXor: self children hash
]

{ #category : #testing }
GtLSearchStoredObjectsUnionFilter >> matches: aStoredObject ifUntestable: aBlock [
	| untestable |
	untestable := false.
	self children
		do: [ :each | 
			(self
				filter: each
				matches: aStoredObject
				ifUntestable: [ untestable := true.
					false ]) ifTrue: [ ^ true ] ].
	^ untestable ifTrue: [ aBlock value ] ifFalse: [ false ]
]
