"
Reads a GtLClassCreationRequest or a GtLTraitCreationRequest for a new class or trait. An omitted field gives no value: no variables, no traits and no tag. A trait request answers Trait as its superclass.
"
Class {
	#name : #GtLClassCreationDataExtractor,
	#superclass : #GtLClassDataExtractor,
	#instVars : [
		'targetClassName',
		'comment'
	],
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #'omitted fields' }
GtLClassCreationDataExtractor >> classSlotsWhenOmitted [
	^ #()
]

{ #category : #'omitted fields' }
GtLClassCreationDataExtractor >> classVariablesWhenOmitted [
	^ #()
]

{ #category : #accessing }
GtLClassCreationDataExtractor >> comment [
	^ comment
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
GtLClassCreationDataExtractor >> extractSuperclassIfError: errorBlock [
	"A trait request answers Trait as its superclass"

	request isTraitCreationRequest ifTrue: [ ^ superclass := Trait ].
	superclass := self
			superclassNamed: (request superclassName ifNil: [ '' ]) asString trimBoth
			ifError: [ :anError | ^ errorBlock value: anError ]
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

{ #category : #'omitted fields' }
GtLClassCreationDataExtractor >> instanceSlotsWhenOmitted [
	^ #()
]

{ #category : #'omitted fields' }
GtLClassCreationDataExtractor >> packageNameWhenOmitted [
	^ ''
]

{ #category : #'omitted fields' }
GtLClassCreationDataExtractor >> packageTagNameWhenOmitted [
	^ nil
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
GtLClassCreationDataExtractor >> targetClassName [
	^ targetClassName
]

{ #category : #'omitted fields' }
GtLClassCreationDataExtractor >> traitCompositionWhenOmitted [
	^ #() asTraitComposition
]
