"
I hold what {{gtClass:GtLStringEncodedValueDescription}} and {{gtClass:GtLStringEncodedValuesDescription}} share: the form texts of the value class and the decoding of one JSON entry (a non-string or null entry is a parse error, as an unparsable string is).
"
Trait {
	#name : #TGtLStringEncodedValueDescription,
	#category : #'Gt4LlmCore-Core'
}

{ #category : #accessing }
TGtLStringEncodedValueDescription >> argumentName [
	^ self accessor readSelector asString
]

{ #category : #converting }
TGtLStringEncodedValueDescription >> decodeEntry: aJsonValue at: aLocation into: anArgumentsError [
	"Answer the value, or nil after adding the problem to anArgumentsError"

	^ [ aJsonValue isString
		ifFalse: [ GtLStringEncodedValueParseError
				signalFor: self valueClass
				input: aJsonValue
				reason: 'a string is expected' ].
	self valueClass fromEncodedString: aJsonValue ]
		on: GtLStringEncodedValueParseError
		do: [ :anError | 
			anArgumentsError addProblem: anError at: aLocation.
			nil ]
]

{ #category : #accessing }
TGtLStringEncodedValueDescription >> encodedStringFormDescription [
	^ self valueClass encodedStringFormDescription
]

{ #category : #accessing }
TGtLStringEncodedValueDescription >> gtJsonSchemaTypeName [
	"The name of the NeoJSON mapping that reads the argument; it names the accessor, so that an error can name the argument"

	^ (self class name , ' ' , self valueClass name , ' ' , self argumentName)
		asSymbol
]
