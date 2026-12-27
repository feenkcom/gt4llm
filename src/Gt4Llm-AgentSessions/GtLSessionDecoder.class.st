"
I turn the records of one agent's session file into entries, one record after another.

I am the format half of reading. A {{gtClass:GtLSessionEntryReader}} gives me each record of the file in order, a JSON object, with {{gtMethod:GtLSessionDecoder>>#decode:line:offset:into:}}; I make the record's {{gtClass:GtLSessionRecord}} (its line, offset, time and links) and then its entries into the batch, each a {{gtClass:GtLSessionEntry}}, the same for every format. My subclasses know a format: {{gtClass:GtLClaudeCodeDecoder}} and {{gtClass:GtLCodexDecoder}}.

I keep what a format needs across records (the time carried to a record without one, the message ids whose usage was counted, Codex's running token totals), so a file can be decoded in batches as it grows; {{gtMethod:GtLSessionDecoder>>#reset}} starts again, for a file read again from its start. Facts about the session ({{gtClass:GtLSessionInfo}}) are given once, and again only when they change.

A subclass changes that state only through {{gtMethod:GtLSessionDecoder>>#change:to:}}, {{gtMethod:GtLSessionDecoder>>#note:at:in:}}, {{gtMethod:GtLSessionDecoder>>#note:in:}} and {{gtMethod:GtLSessionDecoder>>#forget:in:}}. So when a record fails to decode (a field of an unexpected type), {{gtMethod:GtLSessionDecoder>>#forgetRecord}} undoes what it changed, and the records after it decode as if it had not been read.
"
Class {
	#name : #GtLSessionDecoder,
	#superclass : #Object,
	#instVars : [
		'lastTime',
		'batch',
		'record',
		'infos',
		'undoLog'
	],
	#category : #'Gt4Llm-AgentSessions-Reading'
}

{ #category : #adding }
GtLSessionDecoder >> add: anEntry [
	anEntry record: record.
	batch add: anEntry.
	^ anEntry
]

{ #category : #state }
GtLSessionDecoder >> change: aSlotName to: aValue [
	"My slot aSlotName set to aValue, undone when the record being decoded fails (forgetRecord)."

	| aPrevious |
	aPrevious := self instVarNamed: aSlotName.
	self instVarNamed: aSlotName put: aValue.
	undoLog add: [ self instVarNamed: aSlotName put: aPrevious ].
	^ aValue
]

{ #category : #decoding }
GtLSessionDecoder >> countIn: aDictionary at: aKey [
	"A token count of a usage record; a value that is not a number (null, a string) counts 0."
	| aValue |
	aValue := aDictionary at: aKey ifAbsent: [ 0 ].
	^ aValue isNumber ifTrue: [ aValue ] ifFalse: [ 0 ]
]

{ #category : #decoding }
GtLSessionDecoder >> decode: aDictionary line: aLine offset: anOffset into: aBatch [
	| aType |
	batch := aBatch.
	aType := self typeOf: aDictionary.
	undoLog := OrderedCollection new.
	self change: #lastTime to: ((self timeOf: aDictionary) ifNil: [ lastTime ]).
	record := GtLSessionRecord new
			line: aLine;
			offset: anOffset;
			time: lastTime;
			type: aType;
			yourself.
	self linkRecord: record from: aDictionary.
	aBatch addRecord: record.
	self decodeRecord: aDictionary.
	aBatch lastTime: lastTime
]

{ #category : #decoding }
GtLSessionDecoder >> decodeRecord: aDictionary [
	^ self subclassResponsibility
]

{ #category : #state }
GtLSessionDecoder >> forget: aKey in: aDictionary [
	"aKey removed from aDictionary, a part of my state, put back when the record being decoded fails (forgetRecord)."

	aDictionary
		at: aKey
		ifPresent: [ :aValue | 
			aDictionary removeKey: aKey.
			undoLog add: [ aDictionary at: aKey put: aValue ] ]
]

{ #category : #state }
GtLSessionDecoder >> forgetRecord [
	"The record being decoded failed: what it changed of my state is undone, last change first, so the records after it decode as if it had not been read (its entries are dropped by the batch)."

	undoLog reverseDo: [ :each | each value ].
	undoLog := OrderedCollection new
]

{ #category : #accessing }
GtLSessionDecoder >> formatName [
	^ self subclassResponsibility
]

{ #category : #initialization }
GtLSessionDecoder >> initialize [
	super initialize.
	self reset
]

{ #category : #decoding }
GtLSessionDecoder >> linkRecord: aRecord from: aDictionary [

]

{ #category : #state }
GtLSessionDecoder >> note: aValue at: aKey in: aDictionary [
	"aValue at aKey of aDictionary, a part of my state, undone when the record being decoded fails (forgetRecord)."

	| isPresent aPrevious |
	isPresent := aDictionary includesKey: aKey.
	aPrevious := aDictionary at: aKey ifAbsent: [ nil ].
	aDictionary at: aKey put: aValue.
	undoLog
		add: [ isPresent
				ifTrue: [ aDictionary at: aKey put: aPrevious ]
				ifFalse: [ aDictionary removeKey: aKey ifAbsent: [ nil ] ] ].
	^ aValue
]

{ #category : #state }
GtLSessionDecoder >> note: anObject in: aSet [
	"anObject added to aSet, a part of my state, undone when the record being decoded fails (forgetRecord)."

	(aSet includes: anObject) ifTrue: [ ^ anObject ].
	aSet add: anObject.
	undoLog add: [ aSet remove: anObject ifAbsent: [ nil ] ].
	^ anObject
]

{ #category : #adding }
GtLSessionDecoder >> noteInfo: aName value: aValue [
	"Session facts are given once, and again only when they change."

	aValue ifNil: [ ^ self ].
	(infos at: aName ifAbsent: [ nil ]) = aValue ifTrue: [ ^ self ].
	self
		note: aValue
		at: aName
		in: infos.
	self
		add: (GtLSessionInfo new
				name: aName;
				value: aValue;
				yourself)
]

{ #category : #initialization }
GtLSessionDecoder >> reset [
	lastTime := nil.
	undoLog := OrderedCollection new.
	infos := Dictionary new
]

{ #category : #decoding }
GtLSessionDecoder >> timeOf: aDictionary [
	"The record's own time, or nil when it has none or an invalid one."
	^ (aDictionary at: 'timestamp' ifAbsent: [ nil ])
		ifNotNil: [ :aString | [ aString asDateAndTime ] on: Error do: [ :anError | nil ] ]
]

{ #category : #decoding }
GtLSessionDecoder >> typeOf: aDictionary [
	^ aDictionary at: 'type' ifAbsent: [ nil ]
]
