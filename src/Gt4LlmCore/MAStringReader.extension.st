Extension { #name : #MAStringReader }

{ #category : #'*Gt4LlmCore' }
MAStringReader >> visitStringEncodedValueDescription: aDescription [
	self
		object: ([ aDescription valueClass fromEncodedString: self contents ]
				on: GtLStringEncodedValueParseError
				do: [ :anError | MAReadError signal: anError messageText ])
]

{ #category : #'*Gt4LlmCore' }
MAStringReader >> visitStringEncodedValuesDescription: aDescription [
	"The entries are separated by commas and trimmed (MAStringWriter>>#visitStringEncodedValuesDescription: writes a comma and a space). A part that is empty after trimming means that the comma before it belongs to the entry before it, as in Foo>>#,, Bar>>#baz"

	| anEntries |
	anEntries := OrderedCollection new.
	(self contents splitOn: $,)
		do: [ :aPart | 
			| aTrimmed |
			aTrimmed := aPart trimBoth.
			aTrimmed isEmpty
				ifTrue: [ anEntries ifNotEmpty: [ anEntries addLast: anEntries removeLast , ',' ] ]
				ifFalse: [ anEntries add: aTrimmed ] ].
	self
		object: ([ anEntries
				collect: [ :each | aDescription valueClass fromEncodedString: each ]
				as: Array ]
				on: GtLStringEncodedValueParseError
				do: [ :anError | MAReadError signal: anError messageText ])
]
