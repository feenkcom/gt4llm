"
Extracts and holds intermediate data needed to create a class from a GtLClassCreationRequest.
"
Class {
	#name : #GtLClassCreationDataExtractor,
	#superclass : #Object,
	#instVars : [
		'request',
		'targetClassName',
		'superclass',
		'classVariables',
		'traitComposition',
		'packageName',
		'comment',
		'packageTagName',
		'instanceSlots',
		'classSlots'
	],
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #accessing }
GtLClassCreationDataExtractor >> classInstanceVariables [
	^ classSlots
]

{ #category : #accessing }
GtLClassCreationDataExtractor >> classInstanceVariables: aCollection [
	classSlots := aCollection
]

{ #category : #accessing }
GtLClassCreationDataExtractor >> classVariables [
	^ classVariables
]

{ #category : #accessing }
GtLClassCreationDataExtractor >> classVariables: aCollection [
	classVariables := aCollection
]

{ #category : #accessing }
GtLClassCreationDataExtractor >> comment [
	^ comment
]

{ #category : #accessing }
GtLClassCreationDataExtractor >> comment: aString [
	comment := aString
]

{ #category : #extraction }
GtLClassCreationDataExtractor >> extractAllIfError: errorBlock [
	"Extract all data from the request, or answer the first validation error through errorBlock"

	self extractTargetClassNameIfError: [ :anError | ^ errorBlock value: anError ].
	self extractSuperclassIfError: [ :anError | ^ errorBlock value: anError ].
	self extractVariablesIfError: [ :anError | ^ errorBlock value: anError ].
	self extractTraitCompositionIfError: [ :anError | ^ errorBlock value: anError ].
	self extractPackageIfError: [ :anError | ^ errorBlock value: anError ].
	self extractPackageTagIfError: [ :anError | ^ errorBlock value: anError ].
	self extractComment
]

{ #category : #extraction }
GtLClassCreationDataExtractor >> extractComment [
	"Extract the comment from the request, with the line endings that the image stores, CR"

	| commentValue commentString |
	commentValue := request comment.
	commentString := commentValue
			ifNil: [ nil ]
			ifNotNil: [ commentValue asString trimBoth withInternalLineEndings ].
	(commentString notNil and: [ commentString isEmpty ])
		ifTrue: [ commentString := nil ].

	comment := commentString
]

{ #category : #extraction }
GtLClassCreationDataExtractor >> extractPackageIfError: errorBlock [
	packageName := (request packageName ifNil: [ '' ]) asString trimBoth.
	packageName isEmpty
		ifTrue: [ ^ errorBlock
				value: (GtLProblemDomainObject new errorMessage: 'packageName is empty') ]
]

{ #category : #extraction }
GtLClassCreationDataExtractor >> extractPackageTagIfError: errorBlock [
	"Extract and validate the package tag name from the request."

	| packageTagValue pkgTagName |
	packageTagValue := request packageTagName.
	pkgTagName := (packageTagValue ifNil: [ '' ]) asString trimBoth.
	pkgTagName isEmpty
		ifTrue: [ packageTagName := nil ]
		ifFalse: [ packageTagName := pkgTagName ]
]

{ #category : #extraction }
GtLClassCreationDataExtractor >> extractSuperclassIfError: errorBlock [
	"A trait request answers Trait as its superclass; a class takes a class, not a trait, as superclass"

	| superclassName |
	superclassName := (request superclassName ifNil: [ '' ]) asString trimBoth.
	superclassName isEmpty
		ifTrue: [ ^ errorBlock
				value: (GtLProblemDomainObject new errorMessage: 'superclassName is empty') ].
	superclass := Smalltalk globals
			at: superclassName asSymbol
			ifAbsent: [ ^ errorBlock value: (GtLMissingDomainObject new objectName: superclassName) ].
	request isTraitCreationRequest ifTrue: [ ^ self ].
	superclass == Trait
		ifTrue: [ ^ errorBlock
				value: (GtLProblemDomainObject new
						errorMessage: 'A class cannot have Trait as superclass: give traits under traits') ].
	(superclass isBehavior and: [ superclass isTrait not ])
		ifFalse: [ ^ errorBlock
				value: (GtLProblemDomainObject new errorMessage: superclassName , ' is not a class') ]
]

{ #category : #extraction }
GtLClassCreationDataExtractor >> extractTargetClassNameIfError: errorBlock [
	| aName |
	aName := (request targetClassName ifNil: [ '' ]) asString trimBoth.
	aName isEmpty
		ifTrue: [ ^ errorBlock
				value: (GtLProblemDomainObject new errorMessage: request targetNameKey , ' is empty') ].
	(Smalltalk globals includesKey: aName asSymbol)
		ifTrue: [ ^ errorBlock value: (GtLUnexpectedDomainObject new objectName: aName) ].
	targetClassName := aName asSymbol
]

{ #category : #extraction }
GtLClassCreationDataExtractor >> extractTraitCompositionIfError: errorBlock [
	traitComposition := GtLTraitCompositionParser new
			compositionFrom: (request traitCompositionString ifNil: [ '' ]) asString
			ifError: [ :anError | ^ errorBlock value: anError ]
]

{ #category : #extraction }
GtLClassCreationDataExtractor >> extractVariablesIfError: errorBlock [
	"An omitted list gives no variables"

	| validator |
	validator := GtLVariableNamesValidator new.
	instanceSlots := ((validator
			namesIn: request instanceSlotNames
			field: 'instanceSlotNames'
			ifError: [ :anError | ^ errorBlock value: anError ]) ifNil: [ #() ])
			collect: [ :each | each asSymbol asSlot ].
	classSlots := ((validator
			namesIn: request classSlotNames
			field: 'classSlotNames'
			ifError: [ :anError | ^ errorBlock value: anError ]) ifNil: [ #() ])
			collect: [ :each | each asSymbol asSlot ].
	classVariables := ((validator
			namesIn: request classVariableNames
			field: 'classVariableNames'
			ifError: [ :anError | ^ errorBlock value: anError ]) ifNil: [ #() ])
			collect: [ :each | each asSymbol asClassVariable ]
]

{ #category : #views }
GtLClassCreationDataExtractor >> gtDetailsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Details';
		priority: 10;
		items: [
			{ 'Request' -> request.
			  'Target class name' -> targetClassName.
			  'Superclass' -> superclass.
			  'Instance slots' -> instanceSlots.
			  'Class slots' -> classSlots.
			  'Class variables' -> classVariables.
			  'Trait composition' -> traitComposition.
			  'Package name' -> packageName.
			  'Package tag name' -> packageTagName.
			  'Comment' -> comment } ];
		column: 'Property' text: #key;
		column: 'Value' text: #value;
		send: #value
]

{ #category : #accessing }
GtLClassCreationDataExtractor >> instanceVariables [
	^ instanceSlots
]

{ #category : #accessing }
GtLClassCreationDataExtractor >> instanceVariables: aCollection [
	instanceSlots := aCollection
]

{ #category : #accessing }
GtLClassCreationDataExtractor >> packageName [
	^ packageName
]

{ #category : #accessing }
GtLClassCreationDataExtractor >> packageName: aString [
	packageName := aString
]

{ #category : #accessing }
GtLClassCreationDataExtractor >> packageTagName [
	^ packageTagName
]

{ #category : #accessing }
GtLClassCreationDataExtractor >> packageTagName: aString [
	packageTagName := aString
]

{ #category : #printing }
GtLClassCreationDataExtractor >> printOn: aStream [
	aStream nextPutAll: 'aGtLClassCreationDataExtractor'.
	targetClassName ifNotNil: [ 
		aStream
			nextPutAll: ' (';
			nextPutAll: targetClassName;
			nextPut: $) ]
]

{ #category : #accessing }
GtLClassCreationDataExtractor >> request [
	^ request
]

{ #category : #accessing }
GtLClassCreationDataExtractor >> request: aGtLClassCreationRequest [
	request := aGtLClassCreationRequest
]

{ #category : #accessing }
GtLClassCreationDataExtractor >> superclass [
	^ superclass
]

{ #category : #accessing }
GtLClassCreationDataExtractor >> superclass: aClass [
	superclass := aClass
]

{ #category : #accessing }
GtLClassCreationDataExtractor >> targetClassName [
	^ targetClassName
]

{ #category : #accessing }
GtLClassCreationDataExtractor >> targetClassName: aSymbol [
	targetClassName := aSymbol
]

{ #category : #accessing }
GtLClassCreationDataExtractor >> traitComposition [
	^ traitComposition
]

{ #category : #accessing }
GtLClassCreationDataExtractor >> traitComposition: aTraitComposition [
	traitComposition := aTraitComposition
]
