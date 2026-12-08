"
I am the outputSettings of a paginated tool: how much text the items of its pages have. I am abstract: each kind of page has a subclass with the limits of its own strings: {{gtClass:GtLObjectStorageOutputSettings}} for listObjectStorage, {{gtClass:GtLPaginationObjectsOutputSettings}} for pages of objects, such as those of an iterator made by code. I hold totalStringLimit, the most characters of the strings of the items in one page; a subclass whose items have no strings answers nil for its description, so it has no such key.

My limits are Magritte number descriptions. Besides its minimum (also in the JSON schema), a description says its default ({{gtMethod:MADescription>>#default}}) and the range a value is clamped to, with a warning: the properties #largestLimit and #smallestLimit (a value from 1 up to it is raised to it, for a limit whose minimum 0 leaves a string out).

- Magritte reads me from the outputSettings argument of the first call; {{gtMethod:GtLPaginationOutputSettings>>#problem}} refuses a value that is not an integer or is below its minimum.
- {{gtMethod:GtLPaginationOutputSettings>>#resolvedWithWarningsDo:}} answers the settings a page builder uses: every limit given or defaulted, within its range.
- getResultPage changes some of them for one page: {{gtMethod:GtLPaginationOutputSettings>>#withValuesFrom:}} answers a copy with the keys given; null stands for the default.
- Every page shows the settings it was made with: the page writes me with my Magritte descriptions. A limit that is not set, such as totalStringLimit by default, has no key ({{gtMethod:MADescription>>#beOmittedWhenNil}}): the JSON schema of the first call refuses null, so that the settings of a page can be passed again as they are.

How the total limit applies: {{gtMethod:GtLPaginationPageBuilder>>#applyTotalStringLimitTo:on:}}.
"
Class {
	#name : #GtLPaginationOutputSettings,
	#superclass : #Object,
	#instVars : [
		'totalStringLimit'
	],
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #strings }
GtLPaginationOutputSettings class >> cut: aString to: aNumber [
	"aString with at most aNumber characters (at least 10), ending in the cut marker [..] when it is cut"

	aString size <= aNumber ifTrue: [ ^ aString ].
	^ (aString first: aNumber - 4) , '[..]'
]

{ #category : #descriptions }
GtLPaginationOutputSettings class >> limitDescription [
	"A limit: an optional integer; the subclasses add its minimum, default and range"

	^ MANumberDescription new
		beIntegerInJsonSchema;
		beOptional;
		yourself
]

{ #category : #printing }
GtLPaginationOutputSettings >> echoString [
	"My limits in short, as in the summary of an iterator"

	^ ', '
		join: (self settings
				collect: [ :each | 
					each key , ' '
						, (each value ifNil: [ 'none' ] ifNotNil: [ :aValue | aValue printString ]) ])
]

{ #category : #views }
GtLPaginationOutputSettings >> gtSettingsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Settings';
		priority: 1;
		items: [ self settings ];
		column: 'Key' text: [ :each | each key ];
		column: 'Value' text: [ :each | each value ifNil: [ '' ] ];
		send: [ :each | each value ]
]

{ #category : #accessing }
GtLPaginationOutputSettings >> keys [
	"The keys of my JSON object"

	^ (self limitDescriptions
		collect: [ :each | each accessor readSelector asString ]) asArray
]

{ #category : #accessing }
GtLPaginationOutputSettings >> limitDescriptions [
	^ self magritteDescription children
]

{ #category : #printing }
GtLPaginationOutputSettings >> printOn: aStream [
	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		nextPutAll: self echoString;
		nextPut: $)
]

{ #category : #checking }
GtLPaginationOutputSettings >> problem [
	"An error message for a limit that is not an integer or is below its minimum, or nil. Integral floats, such as 300.0, are accepted"

	self limitDescriptions
		do: [ :aDescription | 
			| aValue aKey |
			aValue := aDescription read: self.
			aKey := aDescription accessor readSelector asString.
			aValue
				ifNotNil: [ (aValue isNumber
						and: [ aValue isInteger
								or: [ aValue isFloat and: [ aValue isFinite and: [ aValue fractionPart = 0 ] ] ] ])
						ifFalse: [ ^ 'outputSettings ' , aKey , ' must be an integer, not ' , aValue printString
								, '.' ].
					aValue < aDescription min
						ifTrue: [ ^ 'outputSettings ' , aKey , ' must be at least '
								, aDescription min printString , ', not ' , aValue printString , '.' ] ] ].
	^ nil
]

{ #category : #private }
GtLPaginationOutputSettings >> resolvedValueOf: aDescription warningsDo: aBlock [
	| aValue aKey smallest largest |
	aValue := (aDescription read: self) ifNil: [ ^ aDescription default ].
	aValue := aValue asInteger.
	aKey := aDescription accessor readSelector asString.
	largest := aDescription propertyAt: #largestLimit ifAbsent: [ nil ].
	(largest notNil and: [ aValue > largest ])
		ifTrue: [ aBlock
				value: 'outputSettings ' , aKey , ' ' , aValue printString , ' is above the maximum '
						, largest printString , ': ' , largest printString , ' was used.'.
			^ largest ].
	smallest := aDescription propertyAt: #smallestLimit ifAbsent: [ nil ].
	(smallest notNil and: [ aValue > 0 and: [ aValue < smallest ] ])
		ifTrue: [ aBlock
				value: 'outputSettings ' , aKey , ' ' , aValue printString
						, ' is below the smallest limit ' , smallest printString , ': '
						, smallest printString , ' was used.'.
			^ smallest ].
	^ aValue
]

{ #category : #resolving }
GtLPaginationOutputSettings >> resolvedWithWarningsDo: aBlock [
	"Return a copy whose limits are the integers to use: the default for a limit not given, and a value outside the range of its limit clamped. aBlock gets the warning of each clamped value. I have no problem"

	| resolved |
	resolved := self copy.
	self limitDescriptions
		do: [ :aDescription | 
			aDescription
				write: (self resolvedValueOf: aDescription warningsDo: aBlock)
				to: resolved ].
	^ resolved
]

{ #category : #accessing }
GtLPaginationOutputSettings >> settings [
	"My limits as key -> value, nil for none or the default"

	^ self limitDescriptions
		collect: [ :each | each accessor readSelector asString -> (each read: self) ]
]

{ #category : #accessing }
GtLPaginationOutputSettings >> totalStringLimit [
	^ totalStringLimit
]

{ #category : #accessing }
GtLPaginationOutputSettings >> totalStringLimit: aNumberOrNil [
	totalStringLimit := aNumberOrNil
]

{ #category : #magritte }
GtLPaginationOutputSettings >> totalStringLimitDescription [
	<magritteDescription>
	^ self class limitDescription
		label: 'Total string limit';
		accessor: #totalStringLimit;
		priority: 10;
		comment: 'The most characters of the strings of all the items of one page, counted together. From the first item that does not fit on, the items have no strings, nextOffset points to that item, and the page has a totalStringLimitReport; the first item of a page always keeps its strings, cut to fit. Defaults to none; from 100 to 100000.';
		min: 100;
		propertyAt: #largestLimit put: 100000;
		beOmittedWhenNil;
		yourself
]

{ #category : #resolving }
GtLPaginationOutputSettings >> withValuesFrom: aJsonObject [
	"Return a copy with the values of the keys of aJsonObject, which are all mine; a null value stands for the default. Resolve the copy before using it"

	| changed |
	changed := self copy.
	self limitDescriptions
		do: [ :aDescription | 
			aJsonObject
				at: aDescription accessor readSelector asString
				ifPresent: [ :aValue | aDescription write: aValue to: changed ] ].
	^ changed
]
