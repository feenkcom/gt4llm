"
I am a search filter of the stored objects of an object storage ({{gtClass:GtLStoredObject}}); I match them all, my subclasses test something. We compose with &, | and not like the other GtSearchFilters ({{gtClass:TGtLSearchStoredObjectsFilter}}). My default scope is empty, as a storage belongs to its server: in a stream of stored objects, such as `storage storedObjectsMostRecentFirst asAsyncStream`, applyInScope: answers a {{gtClass:GtLAsyncSearchStoredObjectGroupStream}}.

A test that cannot test an object, such as a printString that fails, matches it neither way, also inside & and | and under not: we answer {{gtMethod:GtLSearchStoredObjectsFilter>>#matches:ifUntestable:}}, and our &, | and not ({{gtClass:GtLSearchStoredObjectsIntersectionFilter}}, {{gtClass:GtLSearchStoredObjectsUnionFilter}}, {{gtClass:GtLSearchStoredObjectsNegationFilter}}) use three-valued logic, so that De Morgan holds. This needs one of us on the left: a plain GtSearchFilter that we are combined with tests every object, but a plain GtSearchFilter on the left of & or | answers GT's own composite, which counts an object we cannot test as not matching.

The subclasses that agents can use in listObjectStorage describe their parameters with Magritte descriptions of their instances and say why they cannot be used (#problem). Each declares its {{gtClass:GtLMagritteSearchFilterDescriptor}} in a class-side method with the pragma <gtLlmSearchFilterDescriptor>, such as {{gtMethod:GtLSearchStoredObjectClassFilter class>>#llmSearchFilterDescriptor}}.
"
Class {
	#name : #GtLSearchStoredObjectsFilter,
	#superclass : #GtSearchTypedEntitiesFilter,
	#traits : 'TGtLSearchStoredObjectsFilter',
	#classTraits : 'TGtLSearchStoredObjectsFilter classTrait',
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #accessing }
GtLSearchStoredObjectsFilter class >> resultType [
	^ GtLAsyncSearchStoredObjectGroupStream
]

{ #category : #testing }
GtLSearchStoredObjectsFilter >> matches: aStoredObject ifUntestable: aBlock [
	"Whether aStoredObject meets my test, or the value of aBlock when my test cannot test it. I match every stored object; my subclasses test something"

	^ true
]

{ #category : #testing }
GtLSearchStoredObjectsFilter >> problem [
	"Why I cannot be used, such as an unknown class name, or nil"

	^ nil
]

{ #category : #printing }
GtLSearchStoredObjectsFilter >> storeCreationCodeOn: aStream [
	aStream
		nextPutAll: self class name;
		nextPutAll: ' new'
]
