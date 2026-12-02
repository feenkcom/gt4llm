"
I am signalled when a string is not the encoding of a value of my valueClass (see {{gtClass:GtLStringEncodedValueDescription}}). I know the input, the reason and the value class, whose #encodedStringFormDescription tells the expected form.

I am an Error, not a NeoJSONParseError: value classes parse strings outside of JSON too (and on GemStone). The JSON readers turn me into a {{gtClass:GtLStringEncodedArgumentsError}} that names the location of the argument.

Signal me with {{gtMethod:GtLStringEncodedValueParseError class>>#signalFor:input:reason:}}.
"
Class {
	#name : #GtLStringEncodedValueParseError,
	#superclass : #Error,
	#instVars : [
		'input',
		'reason',
		'valueClass'
	],
	#category : #'Gt4LlmCore-Core'
}

{ #category : #accessing }
GtLStringEncodedValueParseError class >> expectedFormDescriptionOf: aValueClass [
	| aDetails |
	aDetails := aValueClass encodedStringFormDetails.
	^ (aDetails isNil or: [ aDetails isEmpty ])
		ifTrue: [ aValueClass encodedStringFormDescription ]
		ifFalse: [ aValueClass encodedStringFormDescription , ' ' , aDetails ]
]

{ #category : #'instance creation' }
GtLStringEncodedValueParseError class >> for: aValueClass input: anInput reason: aReason [
	^ self new
		valueClass: aValueClass;
		input: anInput;
		reason: aReason;
		yourself
]

{ #category : #signalling }
GtLStringEncodedValueParseError class >> signalFor: aValueClass input: anInput reason: aReason [
	^ (self
		for: aValueClass
		input: anInput
		reason: aReason) signal
]

{ #category : #accessing }
GtLStringEncodedValueParseError >> expectedFormDescription [
	^ self class expectedFormDescriptionOf: valueClass
]

{ #category : #accessing }
GtLStringEncodedValueParseError >> input [
	^ input
]

{ #category : #accessing }
GtLStringEncodedValueParseError >> input: anObject [
	input := anObject
]

{ #category : #accessing }
GtLStringEncodedValueParseError >> inputPrintString [
	"A string is quoted as in JSON, as the tool received it. Plain character tests: there is no NeoJSON writer on GemStone"

	| aStream |
	input ifNil: [ ^ 'null' ].
	input isString ifFalse: [ ^ input printString ].
	aStream := WriteStream on: String new.
	aStream nextPut: $".
	input
		do: [ :each | 
			each = Character lf
				ifTrue: [ aStream nextPutAll: '\n' ]
				ifFalse: [ each = Character cr
						ifTrue: [ aStream nextPutAll: '\r' ]
						ifFalse: [ each = Character tab
								ifTrue: [ aStream nextPutAll: '\t' ]
								ifFalse: [ (each = $" or: [ each = $\ ]) ifTrue: [ aStream nextPut: $\ ].
									aStream nextPut: each ] ] ] ].
	aStream nextPut: $".
	^ aStream contents
]

{ #category : #accessing }
GtLStringEncodedValueParseError >> messageText [
	^ messageText
		ifNil: [ self problemDescription , '. Expected: ' , self expectedFormDescription ]
]

{ #category : #accessing }
GtLStringEncodedValueParseError >> problemDescription [
	^ self inputPrintString , ' is not ' , self valueNoun , ': ' , reason asString
]

{ #category : #accessing }
GtLStringEncodedValueParseError >> reason [
	^ reason
]

{ #category : #accessing }
GtLStringEncodedValueParseError >> reason: aString [
	reason := aString
]

{ #category : #accessing }
GtLStringEncodedValueParseError >> valueClass [
	^ valueClass
]

{ #category : #accessing }
GtLStringEncodedValueParseError >> valueClass: aClass [
	valueClass := aClass
]

{ #category : #accessing }
GtLStringEncodedValueParseError >> valueNoun [
	^ valueClass encodedValueNoun
]
