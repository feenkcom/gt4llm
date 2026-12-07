"
I am the filter of listObjectStorage, made by a {{gtClass:GtLObjectStorageFilterSpecification}} from the filter and includeIterators arguments. My condition types are described by the stored-object search filters ({{gtMethod:GtLObjectStorageAgentFilter class>>#searchFilterDescriptors}}), the subclasses of {{gtClass:GtLSearchStoredObjectsFilter}}.

The iterators of paged results are left out unless includeIterators is true: {{gtMethod:GtLObjectStorageAgentFilter>>#appliedSearchFilter}} adds that to my search filter.
"
Class {
	#name : #GtLObjectStorageAgentFilter,
	#superclass : #GtLAgentFilter,
	#instVars : [
		'includeIterators'
	],
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #'instance creation' }
GtLObjectStorageAgentFilter class >> operator: aString conditions: aCollection includeIterators: includeIterators [
	"A filter of conditions read, each a GtLAgentFilterCondition, that also lists the iterators of paged results when includeIterators is true"

	^ (self operator: aString conditions: aCollection)
		includeIterators: includeIterators;
		yourself
]

{ #category : #accessing }
GtLObjectStorageAgentFilter class >> searchFilterDescriptors [
	"The descriptors declared on the class side of the stored-object search filters"

	^ GtLSearchFilterDescriptors forFamily: GtLSearchStoredObjectsFilter
]

{ #category : #searching }
GtLObjectStorageAgentFilter >> appliedSearchFilter [
	"The search filter of the stored objects that I list: my conditions, and not the iterators unless I include them"

	| notIterators |
	notIterators := GtLSearchStoredObjectReasonKindFilter iterators not.
	self hasConditions
		ifFalse: [ ^ self includeIterators
				ifTrue: [ GtLSearchStoredObjectsFilter new ]
				ifFalse: [ notIterators ] ].
	^ self includeIterators
		ifTrue: [ self searchFilter ]
		ifFalse: [ notIterators & self searchFilter ]
]

{ #category : #accessing }
GtLObjectStorageAgentFilter >> includeIterators [
	"Whether the iterators of paged results, which listObjectStorage stores, are listed: the includeIterators argument of the tool, not a key of the filter"

	^ includeIterators ifNil: [ false ]
]

{ #category : #private }
GtLObjectStorageAgentFilter >> includeIterators: aBoolean [
	includeIterators := aBoolean
]

{ #category : #searching }
GtLObjectStorageAgentFilter >> matchingIdsIn: someStoredObjects [
	"The ids of the stored objects that I list, in their order"

	| aFilter |
	aFilter := self appliedSearchFilter.
	^ (someStoredObjects select: [ :each | aFilter matches: each ])
		collect: [ :each | each idString36 ]
]
