"
Reads a trait composition string without evaluating it. The string is the form Pharo prints for a trait composition, limited to trait names joined with +, such as TFoo + TBar, or {} for no traits.
"
Class {
	#name : #GtLTraitCompositionParser,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #parsing }
GtLTraitCompositionParser >> compositionFrom: aString ifError: errorBlock [
	| expression traits |
	aString isAllSeparators ifTrue: [ ^ #() asTraitComposition ].
	expression := RBParser
			parseExpression: aString
			onError: [ :aMessage :aPosition | ^ errorBlock value: (self unsupportedError: aString) ].
	(expression isDynamicArray and: [ expression statements isEmpty ])
		ifTrue: [ ^ #() asTraitComposition ].
	traits := (self
			traitNamesIn: expression
			ifError: [ :anError | ^ errorBlock value: anError ])
			collect: [ :aName | self traitNamed: aName ifError: [ :anError | ^ errorBlock value: anError ] ].
	self
		validateUniqueTraits: traits
		ifError: [ :anError | ^ errorBlock value: anError ].
	^ traits asTraitComposition
]

{ #category : #private }
GtLTraitCompositionParser >> traitNamed: aName ifError: errorBlock [
	| trait |
	trait := Smalltalk globals
			at: aName asSymbol
			ifAbsent: [ ^ errorBlock value: (GtLMissingDomainObject new objectName: aName) ].
	trait isTrait
		ifFalse: [ ^ errorBlock
				value: (GtLProblemDomainObject new errorMessage: aName , ' is not a trait') ].
	^ trait
]

{ #category : #private }
GtLTraitCompositionParser >> traitNamesIn: aNode ifError: errorBlock [
	aNode isVariable ifTrue: [ ^ {aNode name} ].
	(aNode isMessage and: [ aNode selector = #+ ])
		ifFalse: [ ^ errorBlock value: (self unsupportedError: aNode sourceCode) ].
	^ (self
		traitNamesIn: aNode receiver
		ifError: [ :anError | ^ errorBlock value: anError ])
		, (self
				traitNamesIn: aNode arguments first
				ifError: [ :anError | ^ errorBlock value: anError ])
]

{ #category : #private }
GtLTraitCompositionParser >> unsupportedError: aString [
	^ GtLProblemDomainObject new
		errorMessage: 'traitCompositionString takes only trait names joined with +, such as TFoo + TBar, or {} for no traits; it does not support '
				, aString
]

{ #category : #private }
GtLTraitCompositionParser >> validateUniqueTraits: traits ifError: errorBlock [
	| seen |
	seen := IdentitySet new.
	traits
		do: [ :aTrait | 
			(seen includes: aTrait)
				ifTrue: [ ^ errorBlock
						value: (GtLProblemDomainObject new
								errorMessage: aTrait name , ' is given more than once') ].
			seen add: aTrait ]
]
