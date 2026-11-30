"
Reasoning values are split into none (no reasoning) and other values to allow for some automatic translation at a later time.
"
Class {
	#name : #GtLModelReasoningValidator,
	#superclass : #Object,
	#instVars : [
		'noneValues',
		'reasoningValues'
	],
	#category : #'Gt4LlmModel-Model'
}

{ #category : #accessing }
GtLModelReasoningValidator >> noneValues [
	^ noneValues
]

{ #category : #accessing }
GtLModelReasoningValidator >> noneValues: anObject [
	noneValues := anObject
]

{ #category : #accessing }
GtLModelReasoningValidator >> reasoningValues [
	^ reasoningValues
]

{ #category : #accessing }
GtLModelReasoningValidator >> reasoningValues: anObject [
	reasoningValues := anObject
]

{ #category : #validation }
GtLModelReasoningValidator >> validate: aValue [

	(aValue isNil or:
	[ (self values: noneValues include: aValue) or:
	[ self values: reasoningValues include: aValue ] ])
		ifTrue: [ ^ self ].
		
	self error: 'Invalid reasoning value: ', aValue printString.
]

{ #category : #private }
GtLModelReasoningValidator >> values: someValues include: aValue [
	"The values are Symbols and Booleans; a value given as a String (typed, or read from JSON) is the Symbol of the same characters.
	This method also runs in GemStone, which has no sameContentAs:"

	someValues
		do: [ :each | 
			(each = aValue
				or: [ each isString and: [ aValue isString and: [ each asString = aValue asString ] ] ])
				ifTrue: [ ^ true ] ].
	^ false
]
