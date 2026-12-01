"
Reads a class tool request into what the class builder needs: the superclass, the slots and variables, the trait composition, the package and the tag. Each field is checked; the first problem is answered through the error block. A subclass tells what an omitted field means, in the *WhenOmitted methods: the change keeps the current value, the creation gives none.
"
Class {
	#name : #GtLClassDataExtractor,
	#superclass : #Object,
	#instVars : [
		'request',
		'superclass',
		'instanceSlots',
		'classSlots',
		'classVariables',
		'traitComposition',
		'packageName',
		'packageTagName'
	],
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #accessing }
GtLClassDataExtractor >> classSlots [
	^ classSlots
]

{ #category : #'omitted fields' }
GtLClassDataExtractor >> classSlotsWhenOmitted [
	^ self subclassResponsibility
]

{ #category : #accessing }
GtLClassDataExtractor >> classVariables [
	^ classVariables
]

{ #category : #'omitted fields' }
GtLClassDataExtractor >> classVariablesWhenOmitted [
	^ self subclassResponsibility
]

{ #category : #extraction }
GtLClassDataExtractor >> extractPackageIfError: errorBlock [
	"A class is always in a package: an empty name is refused"

	packageName := (request packageName ifNil: [ self packageNameWhenOmitted ])
			asString trimBoth.
	packageName isEmpty
		ifTrue: [ ^ errorBlock
				value: (GtLProblemDomainObject new errorMessage: 'packageName is empty') ]
]

{ #category : #extraction }
GtLClassDataExtractor >> extractPackageTagIfError: errorBlock [
	"An empty name puts the class in no tag. GemStone has no package tags"

	<gsCode: ' packageTagName := nil'>
	packageTagName := request packageTagName
			ifNil: [ self packageTagNameWhenOmitted ]
			ifNotNil: [ :aName | aName asString trimBoth ifEmpty: [ nil ] ]
]

{ #category : #extraction }
GtLClassDataExtractor >> extractTraitCompositionIfError: errorBlock [
	traitComposition := request traitCompositionString
			ifNil: [ self traitCompositionWhenOmitted ]
			ifNotNil: [ :aString | 
				GtLTraitCompositionParser new
					compositionFrom: aString asString
					ifError: [ :anError | ^ errorBlock value: anError ] ]
]

{ #category : #extraction }
GtLClassDataExtractor >> extractVariablesIfError: errorBlock [
	"A given list replaces the variables, so an empty one gives none"

	<gsCode: ' | validator |
	validator := GtLVariableNamesValidator new.
	instanceSlots := (validator
			namesIn: request instanceSlotNames
			field: ''instanceSlotNames''
			ifError: [ :error | ^ errorBlock value: error ])
		ifNil: [ self instanceSlotsWhenOmitted ].
	classSlots := (validator
			namesIn: request classSlotNames
			field: ''classSlotNames''
			ifError: [ :error | ^ errorBlock value: error ])
		ifNil: [ self classSlotsWhenOmitted ].
	classVariables := (validator
			namesIn: request classVariableNames
			field: ''classVariableNames''
			ifError: [ :error | ^ errorBlock value: error ])
		ifNil: [ self classVariablesWhenOmitted ]'>
	| validator |
	validator := GtLVariableNamesValidator new.
	instanceSlots := (validator
			namesIn: request instanceSlotNames
			field: 'instanceSlotNames'
			ifError: [ :anError | ^ errorBlock value: anError ])
			ifNil: [ self instanceSlotsWhenOmitted ]
			ifNotNil: [ :names | names collect: [ :each | each asSymbol asSlot ] ].
	classSlots := (validator
			namesIn: request classSlotNames
			field: 'classSlotNames'
			ifError: [ :anError | ^ errorBlock value: anError ])
			ifNil: [ self classSlotsWhenOmitted ]
			ifNotNil: [ :names | names collect: [ :each | each asSymbol asSlot ] ].
	classVariables := (validator
			namesIn: request classVariableNames
			field: 'classVariableNames'
			ifError: [ :anError | ^ errorBlock value: anError ])
			ifNil: [ self classVariablesWhenOmitted ]
			ifNotNil: [ :names | names collect: [ :each | each asSymbol asClassVariable ] ]
]

{ #category : #accessing }
GtLClassDataExtractor >> instanceSlots [
	^ instanceSlots
]

{ #category : #'omitted fields' }
GtLClassDataExtractor >> instanceSlotsWhenOmitted [
	^ self subclassResponsibility
]

{ #category : #accessing }
GtLClassDataExtractor >> packageName [
	^ packageName
]

{ #category : #'omitted fields' }
GtLClassDataExtractor >> packageNameWhenOmitted [
	^ self subclassResponsibility
]

{ #category : #accessing }
GtLClassDataExtractor >> packageTagName [
	^ packageTagName
]

{ #category : #'omitted fields' }
GtLClassDataExtractor >> packageTagNameWhenOmitted [
	^ self subclassResponsibility
]

{ #category : #accessing }
GtLClassDataExtractor >> request [
	^ request
]

{ #category : #accessing }
GtLClassDataExtractor >> request: aRequest [
	request := aRequest
]

{ #category : #accessing }
GtLClassDataExtractor >> superclass [
	^ superclass
]

{ #category : #private }
GtLClassDataExtractor >> superclassNamed: aName ifError: errorBlock [
	"A class takes a class as superclass: not a trait, Trait or another global"

	| aClass |
	aName isEmpty
		ifTrue: [ ^ errorBlock
				value: (GtLProblemDomainObject new errorMessage: 'superclassName is empty') ].
	aClass := Smalltalk globals
			at: aName asSymbol
			ifAbsent: [ ^ errorBlock value: (GtLMissingDomainObject new objectName: aName) ].
	aClass == Trait
		ifTrue: [ ^ errorBlock
				value: (GtLProblemDomainObject new
						errorMessage: 'A class cannot have Trait as superclass') ].
	(aClass isBehavior and: [ aClass isTrait not ])
		ifFalse: [ ^ errorBlock
				value: (GtLProblemDomainObject new errorMessage: aName , ' is not a class') ].
	^ aClass
]

{ #category : #accessing }
GtLClassDataExtractor >> traitComposition [
	^ traitComposition
]

{ #category : #'omitted fields' }
GtLClassDataExtractor >> traitCompositionWhenOmitted [
	^ self subclassResponsibility
]
