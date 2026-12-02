"
I am the abstract superclass of the method references that the LLM tools exchange as plain strings: values written as signatures, such as Foo>>#bar or Foo class>>#bar. My subclasses are {{gtClass:GtLMethodReference}} and {{gtClass:GtLExampleReference}}.

{{gtClass:GtLMethodReferenceParser}} parses and validates the string form ({{gtMethod:GtLAbstractMethodReference class>>#fromString:}}) and the class name given to {{gtMethod:GtLAbstractMethodReference class>>#className:selector:classSide:}}; it reads #classSideWords and #classTraitReason of my subclasses. I hold the three parts (#methodClassName, #methodName, #isClassSide) with their normalising setters, =/hash, the only printer ({{gtMethod:GtLAbstractMethodReference>>#printSignatureOn:}}), which does not look the class up, and the only class lookup ({{gtMethod:GtLAbstractMethodReference>>#behaviorIfPresent:ifMissing:}}, with its GemStone variant). My subclasses implement the protocol of {{gtClass:GtLStringEncodedValueDescription}}.
"
Class {
	#name : #GtLAbstractMethodReference,
	#superclass : #Object,
	#instVars : [
		'methodClassName',
		'methodName',
		'classSide'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #'instance creation' }
GtLAbstractMethodReference class >> className: aClassName selector: aSelector classSide: aBoolean [
	^ (GtLMethodReferenceParser referenceClass: self)
		referenceClassName: aClassName
		selector: aSelector
		classSide: aBoolean
]

{ #category : #parsing }
GtLAbstractMethodReference class >> classSideWords [
	"The words that may follow the class name for the class side"

	^ #('class')
]

{ #category : #parsing }
GtLAbstractMethodReference class >> classTraitReason [
	^ 'classTrait is not accepted, write class for the class side'
]

{ #category : #'string encoding' }
GtLAbstractMethodReference class >> encodedStringFormDescription [
	^ self subclassResponsibility
]

{ #category : #'string encoding' }
GtLAbstractMethodReference class >> encodedStringFormDetails [
	^ 'Spaces around the parts, a selector without # and a quoted selector (#''==>'') are accepted.'
]

{ #category : #'string encoding' }
GtLAbstractMethodReference class >> encodedValueNoun [
	^ self subclassResponsibility
]

{ #category : #'string encoding' }
GtLAbstractMethodReference class >> fromEncodedString: aString [
	^ self fromString: aString
]

{ #category : #'instance creation' }
GtLAbstractMethodReference class >> fromString: aString [
	^ (GtLMethodReferenceParser on: aString referenceClass: self) parse
]

{ #category : #comparing }
GtLAbstractMethodReference >> = anObject [
	self == anObject ifTrue: [ ^ true ].
	self class = anObject class ifFalse: [ ^ false ].
	^ self methodClassName = anObject methodClassName
		and: [ self methodName = anObject methodName
				and: [ self isClassSide = anObject isClassSide ] ]
]

{ #category : #enumerating }
GtLAbstractMethodReference >> behaviorIfPresent: aPresentBlock ifMissing: anErrorBlock [
	<gsCode: '	| targetClass |
	targetClass := GsSession currentSession objectNamed: self methodClassName asSymbol.
	(targetClass notNil and: [ targetClass isBehavior ])
		ifFalse: [ ^ anErrorBlock
				value: (GtLMissingDomainObject new objectName: self methodClassName) ].
	self isClassSide ifTrue: [ targetClass := targetClass class ].
	^ aPresentBlock value: targetClass'>
	| targetClass |
	targetClass := Smalltalk at: self methodClassName asSymbol ifAbsent: [ nil ].
	(targetClass notNil and: [ targetClass isBehavior ])
		ifFalse: [ ^ anErrorBlock
				value: (GtLMissingDomainObject new objectName: self methodClassName) ].
	self isClassSide ifTrue: [ targetClass := targetClass class ].
	^ aPresentBlock value: targetClass
]

{ #category : #accessing }
GtLAbstractMethodReference >> classSide: aBoolean [
	classSide := aBoolean = true
]

{ #category : #converting }
GtLAbstractMethodReference >> encodedString [
	^ self signatureString
]

{ #category : #comparing }
GtLAbstractMethodReference >> hash [
	^ (self methodClassName hash bitXor: self methodName hash)
		bitXor: self isClassSide hash
]

{ #category : #testing }
GtLAbstractMethodReference >> isClassSide [
	^ classSide = true
]

{ #category : #'llm views' }
GtLAbstractMethodReference >> llmDataKey [
	^ self subclassResponsibility
]

{ #category : #'llm views' }
GtLAbstractMethodReference >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	
	^ aDataView jsonObject: [ :aJsonObject | aJsonObject at: self llmDataKey put: self signatureString ]
]

{ #category : #accessing }
GtLAbstractMethodReference >> methodClassName [
	^ methodClassName
]

{ #category : #accessing }
GtLAbstractMethodReference >> methodClassName: aString [
	methodClassName := aString ifNotNil: [ aString asString ]
]

{ #category : #accessing }
GtLAbstractMethodReference >> methodName [
	^ methodName
]

{ #category : #accessing }
GtLAbstractMethodReference >> methodName: aString [
	methodName := aString ifNotNil: [ aString asString ]
]

{ #category : #printing }
GtLAbstractMethodReference >> printOn: aStream [
	super printOn: aStream.
	aStream nextPut: $(.
	self printSignatureOn: aStream.
	aStream nextPut: $)
]

{ #category : #printing }
GtLAbstractMethodReference >> printSignatureOn: aStream [
	"Always ' class', also for a trait (TFoo class == TFoo classTrait), so that printing needs no class lookup and the text is the same after renames and on GemStone. Printing classTrait for traits would need that lookup"

	aStream nextPutAll: (self methodClassName ifNil: [ '' ]).
	self isClassSide ifTrue: [ aStream nextPutAll: ' class' ].
	aStream
		nextPutAll: '>>#';
		nextPutAll: (self methodName ifNil: [ '' ])
]

{ #category : #printing }
GtLAbstractMethodReference >> signatureString [
	| aStream |
	aStream := WriteStream on: String new.
	self printSignatureOn: aStream.
	^ aStream contents
]
