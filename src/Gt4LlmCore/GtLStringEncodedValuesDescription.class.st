"
I describe a list of values of one value class, each encoded as a plain string in JSON: an array of strings. See {{gtClass:GtLStringEncodedValueDescription}} for the protocol of the value class.

Visitors that do not know me treat me as a to-many scalar relation.

Example: GtLStringEncodedValuesDescription new valueClass: GtLMethodReference; accessor: #methodReferences; beRequired
"
Class {
	#name : #GtLStringEncodedValuesDescription,
	#superclass : #MAToManyScalarRelationDescription,
	#traits : 'TGtLStringEncodedValueDescription',
	#classTraits : 'TGtLStringEncodedValueDescription classTrait',
	#category : #'Gt4LlmCore-Core'
}

{ #category : #visiting }
GtLStringEncodedValuesDescription >> acceptMagritte: aVisitor [
	aVisitor visitStringEncodedValuesDescription: self
]

{ #category : #converting }
GtLStringEncodedValuesDescription >> decodeArgument: aJsonValue [
	"Every invalid entry is reported, with its 0-based index, as the schema validator reports it"

	| anError aValues |
	aJsonValue ifNil: [ ^ nil ].
	anError := GtLStringEncodedArgumentsError new.
	((aJsonValue isKindOf: SequenceableCollection) and: [ aJsonValue isString not ])
		ifFalse: [ anError
				addProblem: (GtLStringEncodedValueParseError
						for: self valueClass
						input: aJsonValue
						reason: 'an array of strings is expected')
				at: {self argumentName}.
			^ anError signal ].
	aValues := (1 to: aJsonValue size)
			collect: [ :anIndex | 
				self
					decodeEntry: (aJsonValue at: anIndex)
					at: {self argumentName.
							anIndex - 1}
					into: anError ].
	anError hasProblems ifTrue: [ anError signal ].
	^ aValues asArray
]

{ #category : #converting }
GtLStringEncodedValuesDescription >> encodeValue: aCollection [
	^ aCollection
		ifNotNil: [ aCollection asArray collect: [ :each | each encodedString ] ]
]

{ #category : #accessing }
GtLStringEncodedValuesDescription >> valueClass [
	^ self classes anyOne
]

{ #category : #accessing }
GtLStringEncodedValuesDescription >> valueClass: aClass [
	self classes: {aClass}
]
