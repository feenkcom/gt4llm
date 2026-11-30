"
I am signalled while tool arguments are read, when one or more strings of a {{gtClass:GtLStringEncodedValueDescription}} or {{gtClass:GtLStringEncodedValuesDescription}} do not parse. My problems are pairs of a location and a {{gtClass:GtLStringEncodedValueParseError}}. A location is written as the schema validator writes it, 0-based: @[methods/1].

The relation readers of {{gtClass:GtMagriteJSONSchemaNEOJsonMapperVisitor}} put their part of the path in front of the locations (the argument name and the 0-based index for a list, the relation name for a nested object, the transformation name for an explicit container) and pass me on. {{gtMethod:GtLStringEncodedArgumentsError class>>#signalProblemsDuring:}}, around the whole reading, collects the problems of every value and resumes me, then signals them all at once.

As a NeoJSONParseError I stop the tool call in {{gtMethod:GtLAbstractMagritteFunctionTool>>#performToolCall:inContext:}}, which answers my #gtLlmArgumentsErrorDomainObject: one problem per location, then the expected form once.
"
Class {
	#name : #GtLStringEncodedArgumentsError,
	#superclass : #NeoJSONParseError,
	#instVars : [
		'problems'
	],
	#category : #'Gt4LlmCore-Core'
}

{ #category : #signalling }
GtLStringEncodedArgumentsError class >> prefixing: aLocation during: aBlock [
	"Evaluate aBlock, which reads the value at aLocation in its container. An arguments error signalled inside gets aLocation in front of its locations and is passed on to #signalProblemsDuring:"

	^ aBlock
		on: self
		do: [ :anError | 
			anError prefixLocationsWith: aLocation.
			anError pass ]
]

{ #category : #signalling }
GtLStringEncodedArgumentsError class >> signalProblemsDuring: aBlock [
	"Evaluate aBlock, which reads tool arguments. Every arguments error signalled inside, with the full locations its relation readers gave it, is collected and resumed with nil, so that all the values are read; then the problems are signalled at once. Answer the value of aBlock when there were none"

	| aCollector aValue |
	aCollector := self new.
	aValue := aBlock
			on: self
			do: [ :anError | 
				aCollector addProblemsOf: anError.
				anError resume: nil ].
	aCollector hasProblems ifTrue: [ aCollector signal ].
	^ aValue
]

{ #category : #adding }
GtLStringEncodedArgumentsError >> addProblem: aParseError at: aLocation [
	"aLocation is a path from the arguments, as the schema validator writes it: names and 0-based indexes"

	self problems add: aLocation asArray -> aParseError
]

{ #category : #adding }
GtLStringEncodedArgumentsError >> addProblemsOf: anArgumentsError [
	anArgumentsError problems do: [ :each | self addProblem: each value at: each key ]
]

{ #category : #accessing }
GtLStringEncodedArgumentsError >> expectedFormDescriptions [
	| aForms |
	aForms := OrderedCollection new.
	self problems
		do: [ :each | 
			(aForms includes: each value expectedFormDescription)
				ifFalse: [ aForms add: each value expectedFormDescription ] ].
	^ aForms
]

{ #category : #converting }
GtLStringEncodedArgumentsError >> gtLlmArgumentsErrorDomainObject [
	^ GtLProblemDomainObject new errorMessage: self messageText
]

{ #category : #testing }
GtLStringEncodedArgumentsError >> hasProblems [
	^ self problems notEmpty
]

{ #category : #testing }
GtLStringEncodedArgumentsError >> isResumable [
	"GtLStringEncodedArgumentsError class>>#signalProblemsDuring: resumes me with nil, so that the other values are read too: unwinding would leave the JSON reader inside an entry"

	^ true
]

{ #category : #accessing }
GtLStringEncodedArgumentsError >> locationStringOf: aLocation [
	| aStream |
	aStream := WriteStream on: String new.
	aStream nextPutAll: '@['.
	aLocation
		do: [ :each | aStream nextPutAll: each asString ]
		separatedBy: [ aStream nextPut: $/ ].
	aStream nextPut: $].
	^ aStream contents
]

{ #category : #accessing }
GtLStringEncodedArgumentsError >> messageText [
	^ messageText
		ifNil: [ | aStream |
			aStream := WriteStream on: String new.
			self problems
				do: [ :each | 
					aStream
						nextPutAll: (self locationStringOf: each key);
						space;
						nextPutAll: each value problemDescription;
						nextPut: $. ]
				separatedBy: [ aStream space ].
			self expectedFormDescriptions
				do: [ :each | 
					aStream
						nextPutAll: ' Expected: ';
						nextPutAll: each ].
			aStream contents ]
]

{ #category : #adding }
GtLStringEncodedArgumentsError >> prefixLocationsWith: aLocation [
	problems := self problems
			collect: [ :each | (aLocation asArray , each key) -> each value ]
]

{ #category : #accessing }
GtLStringEncodedArgumentsError >> problems [
	^ problems ifNil: [ problems := OrderedCollection new ]
]
