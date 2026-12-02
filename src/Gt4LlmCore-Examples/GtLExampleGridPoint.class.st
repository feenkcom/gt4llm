"
I am an examples-only value class encoded as a string such as 3@4 (two integers). I show that {{gtClass:GtLStringEncodedValueDescription}} and {{gtClass:GtLStringEncodedValuesDescription}} work for any value class that implements #fromEncodedString:, #encodedStringFormDescription and #encodedString, without visitor code of its own. See {{gtClass:GtLStringEncodedValueExamples}}.
"
Class {
	#name : #GtLExampleGridPoint,
	#superclass : #Object,
	#instVars : [
		'x',
		'y'
	],
	#category : #'Gt4LlmCore-Examples-Magritte'
}

{ #category : #'string encoding' }
GtLExampleGridPoint class >> encodedStringFormDescription [
	^ 'A grid point: two integers separated by @, such as 3@4.'
]

{ #category : #'string encoding' }
GtLExampleGridPoint class >> encodedStringFormDetails [
	^ nil
]

{ #category : #'string encoding' }
GtLExampleGridPoint class >> encodedValueNoun [
	^ 'a grid point'
]

{ #category : #'string encoding' }
GtLExampleGridPoint class >> fromEncodedString: aString [
	| anIndex |
	anIndex := aString indexOf: $@.
	anIndex = 0
		ifTrue: [ ^ GtLStringEncodedValueParseError
				signalFor: self
				input: aString
				reason: '@ is missing' ].
	^ self
		x: (self integerFrom: (aString copyFrom: 1 to: anIndex - 1) in: aString)
		y: (self integerFrom: (aString copyFrom: anIndex + 1 to: aString size) in: aString)
]

{ #category : #private }
GtLExampleGridPoint class >> integerFrom: aString in: anInput [
	| aTrimmed |
	aTrimmed := aString trimBoth.
	(aTrimmed notEmpty
		and: [ (aTrimmed first = $- ifTrue: [ aTrimmed allButFirst ] ifFalse: [ aTrimmed ])
				in: [ :aDigits | aDigits notEmpty and: [ aDigits allSatisfy: [ :each | each isDigit ] ] ] ])
		ifFalse: [ ^ GtLStringEncodedValueParseError
				signalFor: self
				input: anInput
				reason: aTrimmed printString , ' is not an integer' ].
	^ aTrimmed asNumber
]

{ #category : #'instance creation' }
GtLExampleGridPoint class >> x: anX y: aY [
	^ self new setX: anX y: aY
]

{ #category : #comparing }
GtLExampleGridPoint >> = anObject [
	self == anObject ifTrue: [ ^ true ].
	self class = anObject class ifFalse: [ ^ false ].
	^ x = anObject x and: [ y = anObject y ]
]

{ #category : #converting }
GtLExampleGridPoint >> encodedString [
	^ x printString , '@' , y printString
]

{ #category : #comparing }
GtLExampleGridPoint >> hash [
	^ x hash bitXor: y hash
]

{ #category : #printing }
GtLExampleGridPoint >> printOn: aStream [
	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self encodedString;
		nextPut: $)
]

{ #category : #initialization }
GtLExampleGridPoint >> setX: anX y: aY [
	x := anX.
	y := aY
]

{ #category : #accessing }
GtLExampleGridPoint >> x [
	^ x
]

{ #category : #accessing }
GtLExampleGridPoint >> y [
	^ y
]
