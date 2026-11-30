"
I parse a method reference written as a signature, validate it and create it as an instance of my reference class: {{gtClass:GtLMethodReference}} or {{gtClass:GtLExampleReference}}. {{gtMethod:GtLMethodReferenceParser>>#referenceClassName:selector:classSide:}} validates the class name of a reference made from its parts.

I accept ClassName>>#selector and ClassName class>>#selector, with spaces around the parts, a selector without # and a quoted selector (#'==>'); the words that may follow the class name are my reference class's #classSideWords (a method reference also accepts classTrait). I reject a value that is not a string, an empty string, a string without >>, a missing or invalid class name or selector, other words after the class name, and a class name with a space, by signalling a {{gtClass:GtLStringEncodedValueParseError}} with the reason.

I use only String and Character protocol, so I also run on GemStone.
"
Class {
	#name : #GtLMethodReferenceParser,
	#superclass : #Object,
	#instVars : [
		'input',
		'referenceClass'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #'instance creation' }
GtLMethodReferenceParser class >> on: aString referenceClass: aReferenceClass [
	^ self new
		input: aString;
		referenceClass: aReferenceClass;
		yourself
]

{ #category : #'instance creation' }
GtLMethodReferenceParser class >> referenceClass: aReferenceClass [
	^ self new
		referenceClass: aReferenceClass;
		yourself
]

{ #category : #'private - parsing' }
GtLMethodReferenceParser >> checkClassName: aClassName [
	"The side is not part of the class name"

	(aClassName notNil and: [ aClassName includes: Character space ])
		ifTrue: [ self
				signalInvalid: aClassName
				reason: 'the class name contains a space; the side is given separately' ]
]

{ #category : #'private - parsing' }
GtLMethodReferenceParser >> classNameFromPart: aClassPart [
	| aWords |
	aWords := aClassPart substrings.
	aWords isEmpty
		ifTrue: [ ^ self signalInvalid: input reason: 'the class name before >> is missing' ].
	(self isIdentifier: aWords first)
		ifFalse: [ ^ self
				signalInvalid: input
				reason: aWords first , ' is not a valid class name' ].
	^ aWords first
]

{ #category : #'private - parsing' }
GtLMethodReferenceParser >> classSideFromPart: aClassPart [
	| aWords aReason |
	aWords := aClassPart substrings.
	aWords size = 1 ifTrue: [ ^ false ].
	(aWords size = 2 and: [ referenceClass classSideWords includes: aWords last ])
		ifTrue: [ ^ true ].
	(aWords size = 2 and: [ aWords last = 'classTrait' ])
		ifTrue: [ ^ self signalInvalid: input reason: referenceClass classTraitReason ].
	aReason := WriteStream on: String new.
	aReason nextPutAll: 'only '.
	referenceClass classSideWords
		do: [ :each | aReason nextPutAll: each ]
		separatedBy: [ aReason nextPutAll: ' or ' ].
	aReason
		nextPutAll: ' may follow the class name in ';
		nextPutAll: (self trimmed: aClassPart).
	^ self signalInvalid: input reason: aReason contents
]

{ #category : #accessing }
GtLMethodReferenceParser >> input [
	^ input
]

{ #category : #accessing }
GtLMethodReferenceParser >> input: aString [
	input := aString
]

{ #category : #'private - parsing' }
GtLMethodReferenceParser >> isBinarySelectorCharacter: aCharacter [
	^ '!%&*+,-/<=>?@\~|' includes: aCharacter
]

{ #category : #'private - parsing' }
GtLMethodReferenceParser >> isIdentifier: aString [
	aString isEmpty ifTrue: [ ^ false ].
	(aString first isLetter or: [ aString first = $_ ]) ifFalse: [ ^ false ].
	^ aString allSatisfy: [ :each | each isAlphaNumeric or: [ each = $_ ] ]
]

{ #category : #'private - parsing' }
GtLMethodReferenceParser >> isValidSelector: aString [
	| aStream |
	aString isEmpty ifTrue: [ ^ false ].
	(aString allSatisfy: [ :each | self isBinarySelectorCharacter: each ])
		ifTrue: [ ^ true ].
	(aString includes: $:) ifFalse: [ ^ self isIdentifier: aString ].
	aString last = $: ifFalse: [ ^ false ].
	aStream := ReadStream on: aString.
	[ aStream atEnd ]
		whileFalse: [ (self isIdentifier: (aStream upTo: $:)) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : #parsing }
GtLMethodReferenceParser >> parse [
	| aTrimmed aSeparatorIndex aClassPart aSelectorPart |
	input isString
		ifFalse: [ ^ self signalInvalid: input reason: 'a string is expected' ].
	aTrimmed := self trimmed: input.
	aTrimmed isEmpty
		ifTrue: [ ^ self signalInvalid: input reason: 'the string is empty' ].
	aSeparatorIndex := aTrimmed indexOfSubCollection: '>>'.
	aSeparatorIndex = 0
		ifTrue: [ ^ self signalInvalid: input reason: '>> is missing' ].
	aClassPart := aTrimmed copyFrom: 1 to: aSeparatorIndex - 1.
	aSelectorPart := aTrimmed copyFrom: aSeparatorIndex + 2 to: aTrimmed size.
	^ self
		referenceClassName: (self classNameFromPart: aClassPart)
		selector: (self selectorFromPart: aSelectorPart)
		classSide: (self classSideFromPart: aClassPart)
]

{ #category : #accessing }
GtLMethodReferenceParser >> referenceClass [
	^ referenceClass
]

{ #category : #accessing }
GtLMethodReferenceParser >> referenceClass: aReferenceClass [
	referenceClass := aReferenceClass
]

{ #category : #parsing }
GtLMethodReferenceParser >> referenceClassName: aClassName selector: aSelector classSide: aBoolean [
	self checkClassName: aClassName.
	^ referenceClass new
		methodClassName: aClassName;
		methodName: aSelector;
		classSide: aBoolean;
		yourself
]

{ #category : #'private - parsing' }
GtLMethodReferenceParser >> selectorFromPart: aSelectorPart [
	| aSelector |
	aSelector := self trimmed: aSelectorPart.
	(aSelector notEmpty and: [ aSelector first = $# ])
		ifTrue: [ aSelector := self trimmed: (aSelector copyFrom: 2 to: aSelector size) ].
	(aSelector size >= 2 and: [ aSelector first = $' and: [ aSelector last = $' ] ])
		ifTrue: [ aSelector := aSelector copyFrom: 2 to: aSelector size - 1 ].
	aSelector isEmpty
		ifTrue: [ ^ self signalInvalid: input reason: 'the selector after >> is missing' ].
	(self isValidSelector: aSelector)
		ifFalse: [ ^ self signalInvalid: input reason: aSelector , ' is not a valid selector' ].
	^ aSelector
]

{ #category : #'private - parsing' }
GtLMethodReferenceParser >> signalInvalid: aString reason: aReason [
	^ GtLStringEncodedValueParseError
		signalFor: referenceClass
		input: aString
		reason: aReason
]

{ #category : #'private - parsing' }
GtLMethodReferenceParser >> trimmed: aString [
	| aStart anEnd |
	aStart := 1.
	anEnd := aString size.
	[ aStart <= anEnd and: [ (aString at: aStart) isSeparator ] ]
		whileTrue: [ aStart := aStart + 1 ].
	[ anEnd >= aStart and: [ (aString at: anEnd) isSeparator ] ]
		whileTrue: [ anEnd := anEnd - 1 ].
	^ aString copyFrom: aStart to: anEnd
]
