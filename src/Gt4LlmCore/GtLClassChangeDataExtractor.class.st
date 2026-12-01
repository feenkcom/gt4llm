"
Reads a GtLClassChangeRequest for an existing class or trait. An omitted field keeps the current value of the class; a trait takes no superclass and no class variables.
"
Class {
	#name : #GtLClassChangeDataExtractor,
	#superclass : #GtLClassDataExtractor,
	#instVars : [
		'targetClass'
	],
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #'omitted fields' }
GtLClassChangeDataExtractor >> classSlotsWhenOmitted [
	<gsCode: '^ targetClass class instVarNames collect: #asString'>
	^ targetClass classSide localSlots collect: [ :slot | slot copy ]
]

{ #category : #'omitted fields' }
GtLClassChangeDataExtractor >> classVariablesWhenOmitted [
	<gsCode: '^ targetClass classVarNames collect: #asString'>
	^ targetClass classVariables collect: [ :variable | variable copy ]
]

{ #category : #extraction }
GtLClassChangeDataExtractor >> extractAllIfError: errorBlock [
	"Extract all data from the request, or answer the first validation error through errorBlock"

	<gsCode: ' | composition |
 self extractTargetClassIfError: [ :error | ^ errorBlock value: error ].
 self extractSuperclassIfError: [ :error | ^ errorBlock value: error ].
 composition := (request traitCompositionString ifNil: [ '''' ]) asString trimBoth.
 (composition isEmpty or: [ composition = ''{}'' ]) ifFalse: [
 ^ errorBlock value: (GtLProblemDomainObject new errorMessage: ''GemStone does not support Trait composition'') ].
 self extractVariablesIfError: [ :error | ^ errorBlock value: error ].
 traitComposition := ''{}''.
 self extractPackageIfError: [ :error | ^ errorBlock value: error ].
 self extractPackageTagIfError: [ :error | ^ errorBlock value: error ]'>
	self extractTargetClassIfError: [ :anError | ^ errorBlock value: anError ].
	self validateTraitRequestIfError: [ :anError | ^ errorBlock value: anError ].
	self extractSuperclassIfError: [ :anError | ^ errorBlock value: anError ].
	self extractVariablesIfError: [ :anError | ^ errorBlock value: anError ].
	self extractTraitCompositionIfError: [ :anError | ^ errorBlock value: anError ].
	self extractPackageIfError: [ :anError | ^ errorBlock value: anError ].
	self extractPackageTagIfError: [ :anError | ^ errorBlock value: anError ]
]

{ #category : #extraction }
GtLClassChangeDataExtractor >> extractSuperclassIfError: errorBlock [
	"An omitted superclass keeps the current one"

	<gsCode: ' | name |
 request superclassName ifNil: [ superclass := targetClass superclass. ^ self ].
 name := request superclassName asString trimBoth.
 name isEmpty ifTrue: [ ^ errorBlock value: (GtLProblemDomainObject new errorMessage: ''superclassName is empty'') ].
 name = ''Trait'' ifTrue: [ ^ errorBlock value: (GtLProblemDomainObject new errorMessage: ''GemStone does not support Trait modification'') ].
 superclass := GsSession currentSession objectNamed: name asSymbol.
 superclass ifNil: [ ^ errorBlock value: (GtLMissingDomainObject new objectName: name) ].
 (superclass isBehavior and: [ superclass isTrait not ]) ifFalse: [
 ^ errorBlock value: (GtLProblemDomainObject new errorMessage: ''Superclass must be a class; Traits are not supported in GemStone'') ]'>
	request superclassName ifNil: [ ^ superclass := targetClass superclass ].
	superclass := self
			superclassNamed: request superclassName asString trimBoth
			ifError: [ :anError | ^ errorBlock value: anError ]
]

{ #category : #extraction }
GtLClassChangeDataExtractor >> extractTargetClassIfError: errorBlock [
	<gsCode: ' | name |
 name := (request targetClassName ifNil: [ '''' ]) asString trimBoth.
 name isEmpty ifTrue: [ ^ errorBlock value: (GtLProblemDomainObject new errorMessage: ''targetClassName is empty'') ].
 name = ''Trait'' ifTrue: [ ^ errorBlock value: (GtLProblemDomainObject new errorMessage: ''GemStone does not support Trait modification'') ].
 targetClass := GsSession currentSession objectNamed: name asSymbol.
 targetClass ifNil: [ ^ errorBlock value: (GtLMissingDomainObject new objectName: name) ].
 targetClass isBehavior ifFalse: [ ^ errorBlock value: (GtLProblemDomainObject new errorMessage: ''Target must be a class'') ].
 targetClass isTrait ifTrue: [ ^ errorBlock value: (GtLProblemDomainObject new errorMessage: ''GemStone does not support Trait modification'') ]'>
	| className |
	className := (request targetClassName ifNil: [ '' ]) asString trimBoth.
	className isEmpty
		ifTrue: [ ^ errorBlock
				value: (GtLProblemDomainObject new errorMessage: 'targetClassName is empty') ].
	targetClass := Smalltalk globals
			at: className asSymbol
			ifAbsent: [ ^ errorBlock value: (GtLMissingDomainObject new objectName: className) ].
	targetClass isBehavior
		ifFalse: [ ^ errorBlock
				value: (GtLProblemDomainObject new
						errorMessage: className , ' is not a class or a trait') ]
]

{ #category : #views }
GtLClassChangeDataExtractor >> gtDetailsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Details';
		priority: 10;
		items: [ {'Request' -> request.
				'Target class' -> targetClass.
				'Superclass' -> superclass.
				'Instance slots' -> instanceSlots.
				'Class slots' -> classSlots.
				'Class variables' -> classVariables.
				'Package name' -> packageName.
				'Package tag name' -> packageTagName} ];
		column: 'Property' text: #key;
		column: 'Value' text: #value;
		send: #value
]

{ #category : #'omitted fields' }
GtLClassChangeDataExtractor >> instanceSlotsWhenOmitted [
	<gsCode: '^ targetClass instVarNames collect: #asString'>
	^ targetClass localSlots collect: [ :slot | slot copy ]
]

{ #category : #'omitted fields' }
GtLClassChangeDataExtractor >> packageNameWhenOmitted [
	<gsCode: '^ targetClass category'>
	^ targetClass package name
]

{ #category : #'omitted fields' }
GtLClassChangeDataExtractor >> packageTagNameWhenOmitted [
	^ targetClass packageTag isRoot
		ifTrue: [ nil ]
		ifFalse: [ targetClass packageTag name ]
]

{ #category : #printing }
GtLClassChangeDataExtractor >> printOn: aStream [
	super printOn: aStream.
	aStream parenthesize: [
		targetClass ifNotNil: [ :aClass |
			aStream nextPutAll: aClass name ].
		packageName ifNotNil: [ :aPackage |
			aStream nextPutAll: ' — ';
				nextPutAll: aPackage ] ]
]

{ #category : #accessing }
GtLClassChangeDataExtractor >> targetClass [
	^ targetClass
]

{ #category : #'omitted fields' }
GtLClassChangeDataExtractor >> traitCompositionWhenOmitted [
	^ targetClass traitComposition copyTraitExpression
]

{ #category : #extracting }
GtLClassChangeDataExtractor >> validateTraitRequestIfError: errorBlock [
	"A trait has no superclass and no class variables: Pharo would ignore the superclass and hide the class variables from the trait definition"

	targetClass isTrait ifFalse: [ ^ self ].
	request superclassName
		ifNotNil: [ ^ errorBlock
				value: (GtLProblemDomainObject new
						errorMessage: targetClass name , ' is a trait: it has no superclass') ].
	(request classVariableNames ifNil: [ #() ])
		ifNotEmpty: [ ^ errorBlock
				value: (GtLProblemDomainObject new
						errorMessage: targetClass name , ' is a trait: it has no class variables') ]
]
