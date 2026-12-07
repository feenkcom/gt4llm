"
I match the stored objects whose whole reason includes substring, ignoring case. A reason that fails to print cannot be tested.
"
Class {
	#name : #GtLSearchStoredObjectReasonFilter,
	#superclass : #GtLSearchStoredObjectSubstringFilter,
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #'agent filter descriptors' }
GtLSearchStoredObjectReasonFilter class >> llmSearchFilterDescriptor [
	<gtLlmSearchFilterDescriptor>
	^ GtLMagritteSearchFilterDescriptor
		type: 'reasonContains'
		comment: 'The whole reason why the object was stored (the evaluated code, the example method, or the tool and its arguments) includes substring, ignoring case; a reason that fails to print matches neither way. For the objects of a class, use objectClassIs.'
		searchFilterClass: self
]

{ #category : #testing }
GtLSearchStoredObjectReasonFilter >> matches: aStoredObject ifUntestable: aBlock [
	"A reason that fails to print cannot be tested"

	^ (aStoredObject reasonStringIfFails: [ ^ aBlock value ])
		includesSubstring: substring
		caseSensitive: false
]
