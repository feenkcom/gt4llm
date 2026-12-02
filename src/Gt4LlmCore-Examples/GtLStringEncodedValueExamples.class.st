"
I exemplify the string-encoded value descriptions ({{gtClass:GtLStringEncodedValueDescription}}, {{gtClass:GtLStringEncodedValuesDescription}}) with {{gtClass:GtLExampleGridPoint}} and {{gtClass:GtLMethodReference}}: JSON schema, JSON output, reading tool arguments, errors, visitors that do not know the descriptions, and Magritte string conversion.
"
Class {
	#name : #GtLStringEncodedValueExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples-Magritte'
}

{ #category : #examples }
GtLStringEncodedValueExamples >> frameInputWithInvalidNestedValues [
	"A to-one relation puts its name, and a plain list of objects its name and the 0-based index, in front of the locations of the nested values; every invalid value is reported once"

	<gtExample>
	| anError |
	anError := [ (GtLResponseMagritteFormat new
			name: 'Parameters';
			modelClass: GtLExampleGridPointsFrame)
			readGenericDomainObjectsFrom: '{"holder": {"origin": "1@", "corners": []}, "holders": [{"origin": "2@2", "corners": ["3@4"]}, {"origin": "x", "corners": ["5@6", "5@"]}]}' ]
			on: NeoJSONParseError
			do: [ :anException | anException ].
	self assert: (anError isKindOf: GtLStringEncodedArgumentsError).
	self
		assert: anError messageText
		equals: '@[holder/origin] "1@" is not a grid point: '''' is not an integer. @[holders/1/origin] "x" is not a grid point: @ is missing. @[holders/1/corners/1] "5@" is not a grid point: '''' is not an integer. Expected: '
				, GtLExampleGridPoint encodedStringFormDescription.
	^ anError
]

{ #category : #examples }
GtLStringEncodedValueExamples >> frameInputWithInvalidValuesInTwoLists [
	"Two lists of the same class get a mapping each, so an invalid value is reported under the list it is in"

	<gtExample>
	| anError |
	anError := [ (GtLResponseMagritteFormat new
			name: 'Parameters';
			modelClass: GtLExampleGridPointsFrame)
			readGenericDomainObjectsFrom: '{"holders": [{"origin": "x", "corners": []}], "otherHolders": [{"origin": "1@1", "corners": ["y"]}]}' ]
			on: NeoJSONParseError
			do: [ :anException | anException ].
	self assert: (anError isKindOf: GtLStringEncodedArgumentsError).
	self
		assert: anError messageText
		equals: '@[holders/0/origin] "x" is not a grid point: @ is missing. @[otherHolders/0/corners/0] "y" is not a grid point: @ is missing. Expected: '
				, GtLExampleGridPoint encodedStringFormDescription.
	^ anError
]

{ #category : #examples }
GtLStringEncodedValueExamples >> frameInputWithValidNestedValues [
	<gtExample>
	| anArguments |
	anArguments := (GtLResponseMagritteFormat new
			name: 'Parameters';
			modelClass: GtLExampleGridPointsFrame)
			readGenericDomainObjectsFrom: '{"holder": {"origin": "1@2", "corners": []}, "holders": [{"corners": ["3@4"]}]}'.
	self assert: (anArguments at: 'holder') origin equals: (GtLExampleGridPoint x: 1 y: 2).
	self assert: (anArguments at: 'holders') size equals: 1.
	self
		assert: (anArguments at: 'holders') first corners
		equals: {GtLExampleGridPoint x: 3 y: 4}.
	^ anArguments
]

{ #category : #examples }
GtLStringEncodedValueExamples >> holder [
	<gtExample>
	| aHolder |
	aHolder := GtLExampleGridPointsHolder new
			corners: {GtLExampleGridPoint x: 1 y: 2.
					GtLExampleGridPoint x: -3 y: 4};
			yourself.
	self assert: aHolder origin isNil.
	^ aHolder
]

{ #category : #examples }
GtLStringEncodedValueExamples >> holderAsString [
	"The string rendering writes the encoded strings"

	<gtExample>
	| aHolder aStream |
	aHolder := self holder
			origin: (GtLExampleGridPoint x: 7 y: 8);
			yourself.
	aStream := WriteStream on: String new.
	aHolder magritteDescription
		acceptMagritte: (GtMagriteStringStreamDataCreationVisitor new
				currentObject: aHolder;
				stringStream: aStream).
	self assert: aStream contents equals: '7@8 1@2 -3@4'.
	^ aStream contents
]

{ #category : #examples }
GtLStringEncodedValueExamples >> holderInput [
	"Tool arguments are read into values of the value class; a missing optional argument stays missing"

	<gtExample>
	| aFormat anArguments |
	aFormat := GtLResponseMagritteFormat new
			name: 'Parameters';
			modelClass: GtLExampleGridPointsHolder.
	anArguments := aFormat
			readGenericDomainObjectsFrom: '{"origin": "5@6", "corners": ["1@2", " 3 @ 4 "]}'.
	self assert: (anArguments at: 'origin') equals: (GtLExampleGridPoint x: 5 y: 6).
	self
		assert: (anArguments at: 'corners')
		equals: {GtLExampleGridPoint x: 1 y: 2.
				GtLExampleGridPoint x: 3 y: 4}.
	anArguments := aFormat readGenericDomainObjectsFrom: '{"corners": []}'.
	self assert: (anArguments includesKey: 'origin') not.
	self assert: (anArguments at: 'corners') isEmpty.
	^ anArguments
]

{ #category : #examples }
GtLStringEncodedValueExamples >> holderInputWithInvalidListEntries [
	"All the invalid entries of a list are reported at once, with their 0-based indexes, in the form of the schema validator"

	<gtExample>
	| anError aDomainObject |
	anError := [ (GtLResponseMagritteFormat new
			name: 'Parameters';
			modelClass: GtLExampleGridPointsHolder)
			readGenericDomainObjectsFrom: '{"corners": ["1@2", "a@2", "3", "4@4"]}' ]
			on: NeoJSONParseError
			do: [ :anException | anException ].
	self assert: (anError isKindOf: GtLStringEncodedArgumentsError).
	self
		assert: anError messageText
		equals: '@[corners/1] "a@2" is not a grid point: ''a'' is not an integer. @[corners/2] "3" is not a grid point: @ is missing. Expected: '
				, GtLExampleGridPoint encodedStringFormDescription.
	aDomainObject := anError gtLlmArgumentsErrorDomainObject.
	self assert: aDomainObject isGtLlmErrorDomainObject.
	self assert: aDomainObject errorMessage equals: anError messageText.
	^ anError
]

{ #category : #examples }
GtLStringEncodedValueExamples >> holderInputWithInvalidValue [
	"An invalid single value names the argument"

	<gtExample>
	| anError |
	anError := [ (GtLResponseMagritteFormat new
			name: 'Parameters';
			modelClass: GtLExampleGridPointsHolder)
			readGenericDomainObjectsFrom: '{"origin": "5,6", "corners": []}' ]
			on: NeoJSONParseError
			do: [ :anException | anException ].
	self assert: (anError isKindOf: GtLStringEncodedArgumentsError).
	self
		assert: anError messageText
		equals: '@[origin] "5,6" is not a grid point: @ is missing. Expected: '
				, GtLExampleGridPoint encodedStringFormDescription.
	^ anError
]

{ #category : #examples }
GtLStringEncodedValueExamples >> holderInputWithNonStrings [
	"A list entry that is not a string, null included, is reported as an invalid entry; a value that is not a list as an invalid list"

	<gtExample>
	| aFormat anError |
	aFormat := GtLResponseMagritteFormat new
			name: 'Parameters';
			modelClass: GtLExampleGridPointsHolder.
	anError := [ aFormat
			readGenericDomainObjectsFrom: '{"corners": ["1@2", 3, null]}' ]
			on: NeoJSONParseError
			do: [ :anException | anException ].
	self assert: (anError isKindOf: GtLStringEncodedArgumentsError).
	self
		assert: anError messageText
		equals: '@[corners/1] 3 is not a grid point: a string is expected. @[corners/2] null is not a grid point: a string is expected. Expected: '
				, GtLExampleGridPoint encodedStringFormDescription.
	anError := [ aFormat readGenericDomainObjectsFrom: '{"corners": "1@2"}' ]
			on: NeoJSONParseError
			do: [ :anException | anException ].
	self
		assert: anError messageText
		equals: '@[corners] "1@2" is not a grid point: an array of strings is expected. Expected: '
				, GtLExampleGridPoint encodedStringFormDescription.
	^ anError
]

{ #category : #examples }
GtLStringEncodedValueExamples >> holderInputWithTwoInvalidProperties [
	"Every invalid value of a call is reported, also in two properties of one object"

	<gtExample>
	| anError |
	anError := [ (GtLResponseMagritteFormat new
			name: 'Parameters';
			modelClass: GtLExampleGridPointsHolder)
			readGenericDomainObjectsFrom: '{"origin": "1@", "corners": ["3@4", "x", 7, null]}' ]
			on: NeoJSONParseError
			do: [ :anException | anException ].
	self assert: (anError isKindOf: GtLStringEncodedArgumentsError).
	self
		assert: anError messageText
		equals: '@[origin] "1@" is not a grid point: '''' is not an integer. @[corners/1] "x" is not a grid point: @ is missing. @[corners/2] 7 is not a grid point: a string is expected. @[corners/3] null is not a grid point: a string is expected. Expected: '
				, GtLExampleGridPoint encodedStringFormDescription.
	^ anError
]

{ #category : #examples }
GtLStringEncodedValueExamples >> holderOutput [
	"Values are written as their encoded strings; a nil value is written as null, under its key"

	<gtExample>
	| aJson aString |
	aJson := GtMagritteJSONDataExporter exportObject: self holder.
	self assert: (aJson at: 'corners') asArray equals: #('1@2' '-3@4').
	self assert: (aJson includesKey: 'origin').
	self assert: (aJson at: 'origin') isNil.
	aString := NeoJSONWriter toString: aJson.
	self assert: aString equals: '{"corners":["1@2","-3@4"],"origin":null}'.
	^ aJson
]

{ #category : #examples }
GtLStringEncodedValueExamples >> holderSchema [
	"A single value is a JSON string, a list an array of strings; both explain the form of the value class"

	<gtExample>
	| aSchema aProperties |
	aSchema := (GtMagritteJSONSchemaExporter
			forModelClass: GtLExampleGridPointsHolder) exportSchema raw.
	aProperties := aSchema at: 'properties'.
	self assert: ((aProperties at: 'origin') at: 'type') equals: 'string'.
	self
		assert: ((aProperties at: 'origin') at: 'description')
		equals: 'Where the grid starts, or null. '
				, GtLExampleGridPoint encodedStringFormDescription.
	self assert: ((aProperties at: 'corners') at: 'type') equals: 'array'.
	self
		assert: ((aProperties at: 'corners') at: 'description')
		equals: 'The corners of the grid.'.
	self
		assert: (((aProperties at: 'corners') at: 'items') at: 'type')
		equals: 'string'.
	self
		assert: (((aProperties at: 'corners') at: 'items') at: 'description')
		equals: GtLExampleGridPoint encodedStringFormDescription.
	self assert: (aSchema at: 'required') asArray equals: #('corners').
	^ aSchema
]

{ #category : #examples }
GtLStringEncodedValueExamples >> magritteStringConversion [
	"Magritte forms convert with fromString: and toString:; fromString: answers a value of the kind, not a String"

	<gtExample>
	| aHolder anError |
	aHolder := self holder.
	self
		assert: (aHolder originDescription fromString: '9@10')
		equals: (GtLExampleGridPoint x: 9 y: 10).
	self
		assert: (aHolder originDescription toString: (GtLExampleGridPoint x: 1 y: 1))
		equals: '1@1'.
	self
		assert: (aHolder cornersDescription fromString: '1@2, -3@4')
		equals: aHolder corners.
	self
		assert: (aHolder cornersDescription toString: aHolder corners)
		equals: '1@2, -3@4'.
	anError := [ aHolder originDescription fromString: 'zz' ]
			on: MAReadError
			do: [ :anException | anException ].
	self assert: (anError isKindOf: MAReadError).
	self
		assert: (GtLStringEncodedValueDescription new
				valueClass: GtLMethodReference;
				fromString: 'Collection class>>#withAll:')
		equals: (GtLMethodReference fromCompiledMethod: Collection class >> #withAll:).
	^ aHolder
]

{ #category : #examples }
GtLStringEncodedValueExamples >> magritteStringFormWithTheCommaSelector [
	"A list in the Magritte string form is split on commas; a part that is empty after trimming gives its comma back to the entry before it, so the binary selector , round-trips"

	<gtExample>
	| aDescription aReferences |
	aDescription := GtLStringEncodedValuesDescription new valueClass: GtLMethodReference.
	aReferences := {GtLMethodReference fromString: 'Foo>>#,'.
			GtLMethodReference fromString: 'Bar>>#baz'.
			GtLMethodReference fromString: 'Baz class>>#,'}.
	self
		assert: (aDescription toString: aReferences)
		equals: 'Foo>>#,, Bar>>#baz, Baz class>>#,'.
	self
		assert: (aDescription fromString: (aDescription toString: aReferences))
		equals: aReferences.
	self
		assert: (aDescription fromString: 'Foo>>#, , Bar>>#baz ,Baz class>>#,')
		equals: aReferences.
	^ aReferences
]

{ #category : #examples }
GtLStringEncodedValueExamples >> methodReferencesInAToolSchema [
	"Tools only declare the description: the schema of getCodeOfMethods explains the form of a method reference"

	<gtExample>
	| aSchema aMethods |
	aSchema := GtLMagritteToolForMethodsSource new parametersDescription schema raw.
	aMethods := (aSchema at: 'properties') at: 'methodReferences'.
	self assert: (aMethods at: 'type') equals: 'array'.
	self
		assert: ((aMethods at: 'items') at: 'description')
		equals: GtLMethodReference encodedStringFormDescription.
	^ aSchema
]

{ #category : #examples }
GtLStringEncodedValueExamples >> otherJsonParseErrorsKeepTheirAnswer [
	"Only the string-encoded argument errors answer a short error; other NeoJSON parse errors answer the frozen exception, as before"

	<gtExample>
	| anError aDomainObject |
	anError := [ NeoJSONReader fromString: '{"a": ' ]
			on: NeoJSONParseError
			do: [ :anException | anException ].
	aDomainObject := anError gtLlmArgumentsErrorDomainObject.
	self assert: (aDomainObject isKindOf: GtLExceptionDomainObject).
	self assert: aDomainObject isGtLlmErrorDomainObject.
	^ aDomainObject
]

{ #category : #examples }
GtLStringEncodedValueExamples >> plainListOfObjectsWithInvalidReferences [
	"A plain list of objects (a to-many relation of one class) reports each invalid method reference of its entries with the full path"

	<gtExample>
	| anError |
	anError := [ (GtLResponseMagritteFormat new
			name: 'Parameters';
			modelClass: GtLMethodsWithSource)
			readGenericDomainObjectsFrom: '{"methods": [{"methodReference": "A>>#b", "sourceCode": "b"}, {"methodReference": "Foo bar", "sourceCode": "x"}, {"methodReference": "Baz qux", "sourceCode": "y"}]}' ]
			on: NeoJSONParseError
			do: [ :anException | anException ].
	self
		assert: anError messageText
		equals: '@[methods/1/methodReference] "Foo bar" is not a method reference: >> is missing. @[methods/2/methodReference] "Baz qux" is not a method reference: >> is missing. Expected: '
				, (GtLStringEncodedValueParseError expectedFormDescriptionOf: GtLMethodReference).
	^ anError
]

{ #category : #examples }
GtLStringEncodedValueExamples >> visitorThatDoesNotKnowTheDescriptions [
	"A visitor that knows only string and to-many scalar relation descriptions visits the string-encoded descriptions as these"

	<gtExample>
	| aVisitor |
	aVisitor := GtLExampleDescriptionKindVisitor new.
	aVisitor visit: GtLExampleGridPointsHolder new magritteDescription.
	self
		assert: (aVisitor visitedKinds asArray sorted: [ :a :b | a key <= b key ])
		equals: {#corners -> #toManyScalar.
				#origin -> #string}.
	^ aVisitor
]
