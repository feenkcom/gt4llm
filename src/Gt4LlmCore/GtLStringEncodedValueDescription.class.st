"
I describe a single value that is encoded in JSON (and in Magritte string forms) as a plain string, like a String or a Number. My kind is the value class.

A value class implements:
- class side #fromEncodedString: aString, answering the value or signalling a {{gtClass:GtLStringEncodedValueParseError}};
- class side #encodedStringFormDescription, a short text that explains the form, for schemas and descriptions;
- class side #encodedStringFormDetails, the tolerated variants, shown only in parse errors, or nil;
- class side #encodedValueNoun, such as 'a method reference', for parse errors;
- instance side #encodedString.

The JSON visitors and MAStringReader / MAStringWriter use this protocol through #visitStringEncodedValueDescription:; visitors that do not know me treat me as a string description. {{gtClass:GtLMethodReference}} is such a value class.

Example: GtLStringEncodedValueDescription new valueClass: GtLMethodReference; accessor: #methodReference; beRequired
"
Class {
	#name : #GtLStringEncodedValueDescription,
	#superclass : #MAStringDescription,
	#traits : 'TGtLStringEncodedValueDescription',
	#classTraits : 'TGtLStringEncodedValueDescription classTrait',
	#category : #'Gt4LlmCore-Core'
}

{ #category : #visiting }
GtLStringEncodedValueDescription >> acceptMagritte: aVisitor [
	aVisitor visitStringEncodedValueDescription: self
]

{ #category : #converting }
GtLStringEncodedValueDescription >> decodeArgument: aJsonValue [
	| anError aValue |
	aJsonValue ifNil: [ ^ nil ].
	anError := GtLStringEncodedArgumentsError new.
	aValue := self
			decodeEntry: aJsonValue
			at: {self argumentName}
			into: anError.
	anError hasProblems ifTrue: [ anError signal ].
	^ aValue
]

{ #category : #converting }
GtLStringEncodedValueDescription >> encodeValue: aValue [
	^ aValue ifNotNil: [ aValue encodedString ]
]

{ #category : #accessing }
GtLStringEncodedValueDescription >> valueClass [
	^ self kind
]

{ #category : #accessing }
GtLStringEncodedValueDescription >> valueClass: aClass [
	self kind: aClass
]
