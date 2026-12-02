"
Checks a list of variable names given to the class tools, before the class builder, which accepts names such as """" or self: each name, trimmed, must be an identifier that is not a reserved word, and appear once in its list.
"
Class {
	#name : #GtLVariableNamesValidator,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #private }
GtLVariableNamesValidator >> isIdentifier: aName [
	(aName first isLetter or: [ aName first = $_ ]) ifFalse: [ ^ false ].
	(self reservedWords includes: aName) ifTrue: [ ^ false ].
	^ (aName
		detect: [ :each | (each isAlphaNumeric or: [ each = $_ ]) not ]
		ifNone: [ nil ]) isNil
]

{ #category : #validating }
GtLVariableNamesValidator >> namesIn: aCollectionOrNil field: aFieldName ifError: errorBlock [
	"Answers the trimmed names, or nil for an omitted list"

	| names |
	aCollectionOrNil ifNil: [ ^ nil ].
	names := (aCollectionOrNil collect: [ :each | each asString trimBoth ]) asArray.
	names
		do: [ :aName | 
			aName isEmpty
				ifTrue: [ ^ errorBlock value: (self problem: aFieldName , ' has an empty name') ].
			(self isIdentifier: aName)
				ifFalse: [ ^ errorBlock
						value: (self problem: aName , ' in ' , aFieldName , ' is not a valid variable name') ].
			(names occurrencesOf: aName) > 1
				ifTrue: [ ^ errorBlock
						value: (self problem: aName , ' is given more than once in ' , aFieldName) ] ].
	^ names
]

{ #category : #private }
GtLVariableNamesValidator >> problem: aString [
	^ GtLProblemDomainObject new errorMessage: aString
]

{ #category : #private }
GtLVariableNamesValidator >> reservedWords [
	^ #('self' 'super' 'thisContext' 'true' 'false' 'nil')
]
