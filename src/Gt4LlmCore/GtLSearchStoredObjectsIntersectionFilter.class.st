"
I am the & of stored-object search filters. With three-valued logic: I do not match when one of my filters does not; I cannot test an object when none says no but one cannot test it.
"
Class {
	#name : #GtLSearchStoredObjectsIntersectionFilter,
	#superclass : #GtSearchIntersectionFilter,
	#traits : 'TGtLSearchStoredObjectsFilter',
	#classTraits : 'TGtLSearchStoredObjectsFilter classTrait',
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #comparing }
GtLSearchStoredObjectsIntersectionFilter >> = anObject [
	"GT binary filters compare by class only; I compare my filters too"

	self == anObject ifTrue: [ ^ true ].
	^ self class = anObject class and: [ self children = anObject children ]
]

{ #category : #comparing }
GtLSearchStoredObjectsIntersectionFilter >> hash [
	^ self class hash bitXor: self children hash
]

{ #category : #testing }
GtLSearchStoredObjectsIntersectionFilter >> matches: aStoredObject ifUntestable: aBlock [
	| untestable |
	untestable := false.
	self children
		do: [ :each | 
			(self
				filter: each
				matches: aStoredObject
				ifUntestable: [ untestable := true.
					true ]) ifFalse: [ ^ false ] ].
	^ untestable ifTrue: [ aBlock value ] ifFalse: [ true ]
]
