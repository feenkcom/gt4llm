"
Extracts and holds intermediate data needed to change a class signature from a GtLClassChangeRequest.
"
Class {
	#name : #GtLClassChangeDataExtractor,
	#superclass : #Object,
	#instVars : [
		'request',
		'targetClass',
		'superclass',
		'instanceVariables',
		'classVariables',
		'packageName',
		'packageTagName',
		'classInstanceVariables',
		'traitComposition'
	],
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #accessing }
GtLClassChangeDataExtractor >> classInstanceVariables [
	^ classInstanceVariables
]

{ #category : #accessing }
GtLClassChangeDataExtractor >> classInstanceVariables: aCollection [
	classInstanceVariables := aCollection
]

{ #category : #accessing }
GtLClassChangeDataExtractor >> classVariables [
	^ classVariables
]

{ #category : #accessing }
GtLClassChangeDataExtractor >> classVariables: aCollection [
	classVariables := aCollection
]

{ #category : #extraction }
GtLClassChangeDataExtractor >> extractAllIfError: errorBlock [
	"Extract all data from the request.
	Calls errorBlock for validation errors."

	<gsCode: ' | composition |
 self extractTargetClassIfError: [ :error | ^ errorBlock value: error ].
 self extractSuperclassIfError: [ :error | ^ errorBlock value: error ].
 composition := (request traitCompositionString ifNil: [ '''' ]) asString trimBoth.
 (composition isEmpty or: [ composition = ''{}'' ]) ifFalse: [
 ^ errorBlock value: (GtLProblemDomainObject new errorMessage: ''GemStone does not support Trait composition'') ].
 self extractVariables.
 traitComposition := ''{}''.
 self extractPackageIfError: [ :error | ^ errorBlock value: error ].
 self extractPackageTagIfError: [ :error | ^ errorBlock value: error ]'>
	self extractTargetClassIfError: errorBlock.
	self validateTraitRequestIfError: errorBlock.
	self extractSuperclassIfError: errorBlock.
	self extractVariables.
	self extractTraitComposition.
	self extractPackageIfError: errorBlock.
	self extractPackageTagIfError: errorBlock
]

{ #category : #extraction }
GtLClassChangeDataExtractor >> extractPackageIfError: errorBlock [
	<gsCode: ' packageName := request package ifNil: [ targetClass category ] ifNotNil: [ :value | value asString trimBoth ].
 packageName isEmpty ifTrue: [ ^ errorBlock value: (GtLMissingDomainObject new objectName: ''package'') ]'>
	"Extract the package name from the request.
	If not provided, use the current package of the target class."
	| packageValue |
	
	packageValue := request package.
	packageValue notNil
		ifTrue: [
			| pkgName |
			pkgName := packageValue asString trimBoth.
			pkgName isEmpty
				ifTrue: [ ^ errorBlock value: (GtLMissingDomainObject new objectName: 'package') ].
			packageName := pkgName ]
		ifFalse: [ packageName := targetClass package name ]
]

{ #category : #extraction }
GtLClassChangeDataExtractor >> extractPackageTagIfError: errorBlock [
	<gsCode: ' packageTagName := nil'>
	"Extract the package tag name from the request.
	If not provided, use the current package of the target class."

	| packageTagValue |
	packageTagValue := request packageTag.
	packageTagValue notNil
		ifTrue: [ | pkgTagName |
			pkgTagName := packageTagValue asString trimBoth.
			pkgTagName isEmpty
				ifTrue: [ packageTagName := nil ]
				ifFalse: [ packageTagName := pkgTagName ] ]
		ifFalse: [ targetClass packageTag isRoot
				ifTrue: [ packageTagName := nil ]
				ifFalse: [ packageTagName := targetClass packageTag name ] ]
]

{ #category : #extraction }
GtLClassChangeDataExtractor >> extractSuperclassIfError: errorBlock [
	"Extract and validate the superclass from the request.
	If not provided, use the current superclass of the target class."

	<gsCode: ' | name |
 request superclassName ifNil: [ superclass := targetClass superclass. ^ self ].
 name := request superclassName asString trimBoth.
 name = ''Trait'' ifTrue: [ ^ errorBlock value: (GtLProblemDomainObject new errorMessage: ''GemStone does not support Trait modification'') ].
 superclass := GsSession currentSession objectNamed: name asSymbol.
 superclass ifNil: [ ^ errorBlock value: (GtLMissingDomainObject new objectName: name) ].
 (superclass isBehavior and: [ superclass isTrait not ]) ifFalse: [
 ^ errorBlock value: (GtLProblemDomainObject new errorMessage: ''Superclass must be a class; Traits are not supported in GemStone'') ]'>
	| superclassName |
	request superclassName ifNil: [ ^ superclass := targetClass superclass ].
	superclassName := request superclassName asString trimBoth.
	superclassName isEmpty
		ifTrue: [ ^ errorBlock value: (GtLMissingDomainObject new objectName: 'superclassName') ].
	superclass := Smalltalk globals
			at: superclassName asSymbol
			ifAbsent: [ ^ errorBlock value: (GtLMissingDomainObject new objectName: superclassName) ].
	(superclass isBehavior and: [ superclass isTrait not ])
		ifFalse: [ ^ errorBlock
				value: (GtLProblemDomainObject new errorMessage: superclassName , ' is not a class') ]
]

{ #category : #extraction }
GtLClassChangeDataExtractor >> extractTargetClassIfError: errorBlock [
	"Extract and validate the target class from the request."

	<gsCode: ' | name |
 name := (request targetClassName ifNil: [ '''' ]) asString trimBoth.
 name isEmpty ifTrue: [ ^ errorBlock value: (GtLMissingDomainObject new objectName: ''targetClassName'') ].
 name = ''Trait'' ifTrue: [ ^ errorBlock value: (GtLProblemDomainObject new errorMessage: ''GemStone does not support Trait modification'') ].
 targetClass := GsSession currentSession objectNamed: name asSymbol.
 targetClass ifNil: [ ^ errorBlock value: (GtLMissingDomainObject new objectName: name) ].
 targetClass isBehavior ifFalse: [ ^ errorBlock value: (GtLProblemDomainObject new errorMessage: ''Target must be a class'') ].
 targetClass isTrait ifTrue: [ ^ errorBlock value: (GtLProblemDomainObject new errorMessage: ''GemStone does not support Trait modification'') ]'>
	| className |
	className := (request targetClassName ifNil: [ '' ]) asString trimBoth.
	className isEmpty
		ifTrue: [ ^ errorBlock value: (GtLMissingDomainObject new objectName: 'targetClassName') ].
	targetClass := Smalltalk globals
			at: className asSymbol
			ifAbsent: [ ^ errorBlock value: (GtLMissingDomainObject new objectName: className) ].
	targetClass isBehavior
		ifFalse: [ ^ errorBlock
				value: (GtLProblemDomainObject new
						errorMessage: className , ' is not a class or a trait') ]
]

{ #category : #extraction }
GtLClassChangeDataExtractor >> extractTraitComposition [
	"An omitted composition keeps the current one; an empty one, '' or '{}', removes all the traits"

	| aString |
	request traitCompositionString
		ifNil: [ ^ traitComposition := targetClass traitComposition copyTraitExpression ].
	aString := request traitCompositionString asString trimBoth.
	traitComposition := aString isEmpty
			ifTrue: [ #() ]
			ifFalse: [ targetClass compiler evaluate: aString ]
]

{ #category : #extracting }
GtLClassChangeDataExtractor >> extractVariables [
	"An omitted list keeps the current variables; a given list replaces them, so an empty one removes them all"

	<gsCode: ' instanceVariables := (self namesIn: request instanceVariables)
		ifNil: [ targetClass instVarNames collect: #asString ].
	classInstanceVariables := (self namesIn: request classInstanceVariables)
		ifNil: [ targetClass class instVarNames collect: #asString ].
	classVariables := (self namesIn: request classVariables)
		ifNil: [ targetClass classVarNames collect: #asString ]'>
	instanceVariables := (self namesIn: request instanceVariables)
			ifNil: [ targetClass localSlots collect: [ :slot | slot copy ] ]
			ifNotNil: [ :names | names collect: [ :each | each asSymbol asSlot ] ].
	classInstanceVariables := (self namesIn: request classInstanceVariables)
			ifNil: [ targetClass classSide localSlots collect: [ :slot | slot copy ] ]
			ifNotNil: [ :names | names collect: [ :each | each asSymbol asSlot ] ].
	classVariables := (self namesIn: request classVariables)
			ifNil: [ targetClass classVariables collect: [ :variable | variable copy ] ]
			ifNotNil: [ :names | names collect: [ :each | each asSymbol asClassVariable ] ]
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
				'Instance slots' -> instanceVariables.
				'Class slots' -> classInstanceVariables.
				'Class variables' -> classVariables.
				'Package name' -> packageName.
				'Package tag name' -> packageTagName} ];
		column: 'Property' text: #key;
		column: 'Value' text: #value;
		send: #value
]

{ #category : #accessing }
GtLClassChangeDataExtractor >> instanceVariables [
	^ instanceVariables
]

{ #category : #accessing }
GtLClassChangeDataExtractor >> instanceVariables: aCollection [
	instanceVariables := aCollection
]

{ #category : #private }
GtLClassChangeDataExtractor >> namesIn: aCollectionOrNil [
	^ aCollectionOrNil
		ifNotNil: [ :names | names collect: [ :each | each asString trimBoth ] ]
]

{ #category : #accessing }
GtLClassChangeDataExtractor >> packageName [
	^ packageName
]

{ #category : #accessing }
GtLClassChangeDataExtractor >> packageName: aString [
	packageName := aString
]

{ #category : #accessing }
GtLClassChangeDataExtractor >> packageTagName [
	^ packageTagName
]

{ #category : #accessing }
GtLClassChangeDataExtractor >> packageTagName: aString [
	packageTagName := aString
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
GtLClassChangeDataExtractor >> request [
	^ request
]

{ #category : #accessing }
GtLClassChangeDataExtractor >> request: aGtLClassChangeRequest [
	request := aGtLClassChangeRequest
]

{ #category : #accessing }
GtLClassChangeDataExtractor >> superclass [
	^ superclass
]

{ #category : #accessing }
GtLClassChangeDataExtractor >> superclass: aClass [
	superclass := aClass
]

{ #category : #accessing }
GtLClassChangeDataExtractor >> targetClass [
	^ targetClass
]

{ #category : #accessing }
GtLClassChangeDataExtractor >> targetClass: aClass [
	targetClass := aClass
]

{ #category : #accessing }
GtLClassChangeDataExtractor >> traitComposition [
	^ traitComposition
]

{ #category : #accessing }
GtLClassChangeDataExtractor >> traitComposition: anObject [
	traitComposition := anObject
]

{ #category : #extracting }
GtLClassChangeDataExtractor >> validateTraitRequestIfError: errorBlock [
	"A trait has no superclass and no class variables: Pharo would ignore the superclass and hide the class variables from the trait definition"

	targetClass isTrait ifFalse: [ ^ self ].
	request superclassName
		ifNotNil: [ ^ errorBlock
				value: (GtLProblemDomainObject new
						errorMessage: targetClass name , ' is a trait: it has no superclass') ].
	(request classVariables ifNil: [ #() ])
		ifNotEmpty: [ ^ errorBlock
				value: (GtLProblemDomainObject new
						errorMessage: targetClass name , ' is a trait: it has no class variables') ]
]
