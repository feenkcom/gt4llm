"
I am the answer of the lookupClass tool: the definition of a class or trait, with its trait composition, and the selectors of the methods that each of its sides defines itself, including extension methods and the methods of its traits, but not the inherited ones ({{gtMethod:GtLClassDescription class>>#fromClass:}}).
"
Class {
	#name : #GtLClassDescription,
	#superclass : #Object,
	#instVars : [
		'currentClassName',
		'superclassName',
		'comment',
		'packageName',
		'instanceSlotNames',
		'classSlotNames',
		'allInstanceMethodNames',
		'allClassMethodNames',
		'packageTagName',
		'traitCompositionString',
		'isTrait',
		'classVariables'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #'instance creation' }
GtLClassDescription class >> fromClass: aClass [
	"What each side defines itself: its slots, and the selectors of its methods, with the extension methods and the methods of its traits, not the inherited ones. The slots of its traits are left out, as changeClassOrTraitSignature takes only the slots of the class. The class side of a class or trait with traits also gets the methods of TraitedClass, the trait machinery: they are left out"

	<gsCode: '	^ self new
		currentClassName: aClass name;
		superclassName: (aClass superclass ifNil: [ nil ] ifNotNil: [ :aSuperclass | aSuperclass name ]);
		comment: aClass comment;
		packageName: aClass category;
		packageTagName: nil;
		instanceSlotNames: aClass instVarNames;
		classSlotNames: aClass class instVarNames;
		allInstanceMethodNames: aClass selectors asArray;
		allClassMethodNames: aClass class selectors asArray;
		yourself'>
	^ self new
		currentClassName: aClass name;
		superclassName: (aClass superclass ifNil: [ nil ] ifNotNil: [ :aSuperclass | aSuperclass name ]);
		comment: aClass instanceSide comment;
		packageName: aClass package name;
		packageTagName: (aClass packageTag isRoot ifTrue: [ nil ] ifFalse: [ aClass packageTag name ]);
		instanceSlotNames: (aClass localSlots collect: [ :each | each name ]) asArray;
		classSlotNames: (aClass class localSlots collect: [ :each | each name ]) asArray;
		classVariableNames: (aClass classVariables collect: [ :each | each name ]) asArray;
		allInstanceMethodNames: (aClass methods asArray collect: [ :aMethod | aMethod selector ]);
		allClassMethodNames: ((aClass class methods reject: [ :aMethod | aMethod origin == TraitedClass ])
				asArray collect: [ :aMethod | aMethod selector ]);
		traitCompositionString: aClass traitCompositionString;
		isTrait: aClass isTrait;
		yourself
]

{ #category : #accessing }
GtLClassDescription >> allClassMethodNames [
	^ allClassMethodNames ifNil: [ #() ]
]

{ #category : #accessing }
GtLClassDescription >> allClassMethodNames: aCollection [
	allClassMethodNames := aCollection
]

{ #category : #magritte }
GtLClassDescription >> allClassMethodNamesDescription [
	<magritteDescription>
	^ MAToManyScalarRelationDescription new
		label: 'Class methods';
		accessor: #allClassMethodNames;
		classes: {String};
		beRequired;
		yourself
]

{ #category : #accessing }
GtLClassDescription >> allInstanceMethodNames [
	^ allInstanceMethodNames ifNil: [ #() ]
]

{ #category : #accessing }
GtLClassDescription >> allInstanceMethodNames: aCollection [
	allInstanceMethodNames := aCollection
]

{ #category : #magritte }
GtLClassDescription >> allInstanceMethodNamesDescription [
	<magritteDescription>
	^ MAToManyScalarRelationDescription new
		label: 'Instance methods';
		accessor: #allInstanceMethodNames;
		classes: {String};
		beRequired;
		yourself
]

{ #category : #accessing }
GtLClassDescription >> classSlotNames [
	^ classSlotNames ifNil: [ #() ]
]

{ #category : #accessing }
GtLClassDescription >> classSlotNames: aCollection [
	classSlotNames := aCollection
]

{ #category : #magritte }
GtLClassDescription >> classSlotNamesDescription [
	<magritteDescription>
	^ MAToManyScalarRelationDescription new
		label: 'Class slots';
		accessor: #classSlotNames;
		classes: {String};
		beRequired;
		yourself
]

{ #category : #accessing }
GtLClassDescription >> classVariableNames [
	"GtLGemStoneClassDescription keeps its own"

	^ classVariables ifNil: [ #() ]
]

{ #category : #accessing }
GtLClassDescription >> classVariableNames: aCollection [
	classVariables := aCollection
]

{ #category : #magritte }
GtLClassDescription >> classVariableNamesDescription [
	<magritteDescription>
	^ MAToManyScalarRelationDescription new
		label: 'Class variables';
		accessor: #classVariableNames;
		classes: {String};
		beRequired;
		yourself
]

{ #category : #accessing }
GtLClassDescription >> comment [
	^ comment
]

{ #category : #accessing }
GtLClassDescription >> comment: aString [
	comment := aString
]

{ #category : #magritte }
GtLClassDescription >> commentDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Comment';
		accessor: #comment;
		beRequired
]

{ #category : #accessing }
GtLClassDescription >> currentClassName [
	^ currentClassName
]

{ #category : #accessing }
GtLClassDescription >> currentClassName: aString [
	currentClassName := aString
]

{ #category : #magritte }
GtLClassDescription >> currentClassNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Class';
		accessor: #currentClassName;
		name: #currentClassName;
		beRequired;
		yourself
]

{ #category : #'as yet unclassified' }
GtLClassDescription >> gtClassCoderViewFor: aView [
	<gtView>
	<gtLlmView>
	| aClass |
	aClass := self currentClassName asClassIfAbsent: [^ aView empty].
	^ aView explicit
		title: 'Class';
		priority: 0;
		stencil: [ | container |
			container := BrVerticalPane new.
			container
					matchParent;
					background: container theme default backdropBackground.
			container
				addAptitude: (BrLayoutResizerAptitude new common: [ container children ]);
				addChild: ((GtCoderElement forClass: aClass)
						disablePlayPage;
						margin: (BlInsets all: 10);
						background: container theme default contentBackground;
						addAptitude: BrShadowAptitude).
			container ]
]

{ #category : #'gt-views' }
GtLClassDescription >> gtClassMethodsFor: aView [
	<gtView>
	<gtLlmView>
	self allClassMethodNames ifNil: [ ^ aView empty ].
	^ aView list
		title: 'Class methods';
		priority: 3;
		items: [ self allClassMethodNames ];
		itemText: [ :each | each asString ]
]

{ #category : #'gt-views' }
GtLClassDescription >> gtDetailsFor: aView [
	<gtView>
	<gtLlmView>
	^ aView columnedList
		title: 'Details';
		priority: 1;
		items: [ {
			{'Class'. self currentClassName}.
			{'Superclass'. self superclassName}.
			{'Package'. self packageName}.
			{'Comment'. self comment}
		} ];
		column: 'Field' text: [ :each | each first ];
		column: 'Value' text: [ :each | each second printString ]
]

{ #category : #'gt-views' }
GtLClassDescription >> gtInstanceMethodsFor: aView [
	<gtView>
	<gtLlmView>
	self allInstanceMethodNames ifNil: [ ^ aView empty ].
	^ aView list
		title: 'Instance methods';
		priority: 2;
		items: [ self allInstanceMethodNames ];
		itemText: [ :each | each asString ]
]

{ #category : #accessing }
GtLClassDescription >> instanceSlotNames [
	^ instanceSlotNames ifNil: [ #() ]
]

{ #category : #accessing }
GtLClassDescription >> instanceSlotNames: aCollection [
	instanceSlotNames := aCollection
]

{ #category : #magritte }
GtLClassDescription >> instanceSlotNamesDescription [
	<magritteDescription>
	^ MAToManyScalarRelationDescription new
		label: 'Instance slots';
		accessor: #instanceSlotNames;
		classes: {String};
		beRequired;
		yourself
]

{ #category : #accessing }
GtLClassDescription >> isTrait [
	^ isTrait ifNil: [ false ]
]

{ #category : #accessing }
GtLClassDescription >> isTrait: aBoolean [
	isTrait := aBoolean
]

{ #category : #magritte }
GtLClassDescription >> isTraitDescription [
	<magritteDescription>
	^ MABooleanDescription new
		label: 'Is trait';
		accessor: #isTrait;
		name: #isTrait;
		beRequired;
		yourself
]

{ #category : #'llm - views' }
GtLClassDescription >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	
	^ aDataView magritteObject: [ self ]
]

{ #category : #accessing }
GtLClassDescription >> packageName [
	^ packageName
]

{ #category : #accessing }
GtLClassDescription >> packageName: aString [
	packageName := aString
]

{ #category : #magritte }
GtLClassDescription >> packageNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Package';
		accessor: #packageName;
		name: #packageName;
		beRequired;
		yourself
]

{ #category : #accessing }
GtLClassDescription >> packageTagName [
	^ packageTagName
]

{ #category : #accessing }
GtLClassDescription >> packageTagName: aString [
	packageTagName := aString
]

{ #category : #magritte }
GtLClassDescription >> packageTagNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Package tag';
		accessor: #packageTagName;
		name: #packageTagName;
		beRequired;
		yourself
]

{ #category : #printing }
GtLClassDescription >> printOn: aStream [
	super printOn: aStream.
	aStream parenthesize: [
		self currentClassName ifNotNil: [ :aName |
			aStream nextPutAll: aName ].
		self packageName ifNotNil: [ :aPackage |
			aStream nextPutAll: ' — ';
				nextPutAll: aPackage ] ]
]

{ #category : #accessing }
GtLClassDescription >> superclassName [
	^ superclassName
]

{ #category : #accessing }
GtLClassDescription >> superclassName: aStringOrNil [
	superclassName := aStringOrNil
]

{ #category : #magritte }
GtLClassDescription >> superclassNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Superclass';
		accessor: #superclassName;
		name: #superclassName;
		yourself
]

{ #category : #accessing }
GtLClassDescription >> traitCompositionString [
	"GemStone classes have no traits"

	^ traitCompositionString ifNil: [ '{}' ]
]

{ #category : #accessing }
GtLClassDescription >> traitCompositionString: aString [
	traitCompositionString := aString
]

{ #category : #magritte }
GtLClassDescription >> traitCompositionStringDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Trait composition';
		accessor: #traitCompositionString;
		name: #traitCompositionString;
		beRequired;
		yourself
]
