"
I am the composition of the stored-object search filters: &, | and not answer stored-object filters again, which keep the rule that an object a test cannot test matches neither way. A filter answers #matches:ifUntestable:; #matches: is true only for a stored object that it can test and that meets it.
"
Trait {
	#name : #TGtLSearchStoredObjectsFilter,
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #'logical operations' }
TGtLSearchStoredObjectsFilter >> & aFilter [
	^ GtLSearchStoredObjectsIntersectionFilter forFilter: self filter: aFilter
]

{ #category : #testing }
TGtLSearchStoredObjectsFilter >> filter: aFilter matches: aStoredObject ifUntestable: aBlock [
	"The test of aFilter, one of my parts; a GtSearchFilter that is not a stored-object filter can test every object"

	^ (aFilter respondsTo: #matches:ifUntestable:)
		ifTrue: [ aFilter matches: aStoredObject ifUntestable: aBlock ]
		ifFalse: [ aFilter matches: aStoredObject ]
]

{ #category : #testing }
TGtLSearchStoredObjectsFilter >> matches: anObject [
	"Whether anObject is a stored object that I can test and that meets my test. Its class is read with a mirror primitive, so that a ProtoObject answers false too"

	^ ((thisContext objectClass: anObject) includesBehavior: GtLStoredObject)
		and: [ self matches: anObject ifUntestable: [ false ] ]
]

{ #category : #testing }
TGtLSearchStoredObjectsFilter >> matches: aStoredObject ifUntestable: aBlock [
	"Whether aStoredObject meets my test, or the value of aBlock when my test cannot test it"

	^ self explicitRequirement
]

{ #category : #'logical operations' }
TGtLSearchStoredObjectsFilter >> not [
	"A not that does not match what I cannot test"

	^ GtLSearchStoredObjectsNegationFilter new originalFilter: self
]

{ #category : #printing }
TGtLSearchStoredObjectsFilter >> printOn: aStream [
	"My creation code, which also keeps the parentheses of nested filters"

	self storeCreationCodeOn: aStream
]

{ #category : #'logical operations' }
TGtLSearchStoredObjectsFilter >> | aFilter [
	^ GtLSearchStoredObjectsUnionFilter forFilter: self filter: aFilter
]
