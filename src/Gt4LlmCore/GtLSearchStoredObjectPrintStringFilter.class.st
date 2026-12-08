"
I match the stored objects whose printString includes substring, ignoring case; the first #printStringLimit characters are searched. A value that fails to print, or a ProtoObject, cannot be tested.
"
Class {
	#name : #GtLSearchStoredObjectPrintStringFilter,
	#superclass : #GtLSearchStoredObjectSubstringFilter,
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #'agent filter descriptors' }
GtLSearchStoredObjectPrintStringFilter class >> llmSearchFilterDescriptor [
	<gtLlmSearchFilterDescriptor>
	^ GtLMagritteSearchFilterDescriptor
		type: 'printStringContains'
		comment: 'The printString of the object includes substring, ignoring case; its first '
				, self printStringLimit printString
				, ' characters are searched, not the cut objectValueString. An object that fails to print matches neither this condition nor its negation.'
		searchFilterClass: self
]

{ #category : #accessing }
GtLSearchStoredObjectPrintStringFilter class >> printStringLimit [
	"The characters of a printString that are searched, so that one huge printString does not make a listing slow"

	^ 1000
]

{ #category : #testing }
GtLSearchStoredObjectPrintStringFilter >> matches: aStoredObject ifUntestable: aBlock [
	"The printString is cut at #printStringLimit characters, without a cut marker. A value that fails to print, or a ProtoObject, cannot be tested"

	| string |
	(aStoredObject storedValueClass includesBehavior: Object)
		ifFalse: [ ^ aBlock value ].
	string := [ String
			streamContents: [ :aStream | aStoredObject storedValue printOn: aStream ]
			limitedTo: self class printStringLimit ]
			on: Error
			do: [ :anError | ^ aBlock value ].
	^ string includesSubstring: substring caseSensitive: false
]
