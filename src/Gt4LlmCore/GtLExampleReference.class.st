"
I name an example as the example tools receive and return it: ExampleClass>>#selector, or ExampleClass class>>#selector for a class-side example. ExampleClass is the class that runs the example (GtExample>>#receiverClass), which may inherit the example method from a superclass or get it from a trait; I never name the defining class.

I am a value written like {{gtClass:GtLMethodReference}}, parsed by {{gtClass:GtLMethodReferenceParser}} and printed by {{gtClass:GtLAbstractMethodReference}}; unlike a method reference, I reject classTrait, because I name the class that runs the example, not a trait.

{{gtMethod:GtLExampleReference>>#exampleIfPresent:ifMissing:}} resolves me to a GtExample whose receiver class is my class, also for an inherited example method or one from a trait; an example of a trait itself resolves to a {{gtClass:GtLExampleOfTraitDomainObject}}, since it runs in a class that uses the trait. {{gtMethod:GtLExampleReference class>>#addPropertiesOf:to:}} writes the exampleReference and, only when my class does not define the example method itself, its definingMethodReference: the superclass or trait method that holds the source ({{gtMethod:GtLExampleReference>>#definingMethodReferenceOf:}}).
"
Class {
	#name : #GtLExampleReference,
	#superclass : #GtLAbstractMethodReference,
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #converting }
GtLExampleReference class >> addPropertiesOf: aGtExample to: aJsonObject [
	"The example as its class runs it and, only when its class does not define the example method itself, the definingMethodReference: the key is absent otherwise"

	aJsonObject at: 'exampleReference' put: (self fromExample: aGtExample) signatureString.
	(self definingMethodReferenceOfExample: aGtExample)
		ifNotNil: [ :aReference | aJsonObject at: 'definingMethodReference' put: aReference signatureString ].
	^ aJsonObject
]

{ #category : #parsing }
GtLExampleReference class >> classTraitReason [
	^ 'write class, not classTrait, for a class-side example'
]

{ #category : #converting }
GtLExampleReference class >> definingMethodReferenceOfExample: aGtExample [
	"The method reference of the superclass or trait method that holds the source of the example method, nil for a method that the class that runs the example defines itself"

	^ (self fromExample: aGtExample) definingMethodReferenceOf: aGtExample method
]

{ #category : #'string encoding' }
GtLExampleReference class >> encodedStringFormDescription [
	^ 'An example reference: ExampleClass>>#selector, or ExampleClass class>>#selector for a class-side example.'
]

{ #category : #'string encoding' }
GtLExampleReference class >> encodedValueNoun [
	^ 'an example reference'
]

{ #category : #'instance creation' }
GtLExampleReference class >> fromExample: aGtExample [
	"The class that runs the example, which may inherit its method"

	<gsCode: '	| aReceiverClass |
	aReceiverClass := self receiverClassOf: aGtExample.
	^ self
		className: aReceiverClass theNonMetaClass name
		selector: aGtExample selector
		classSide: aReceiverClass isMeta'>
	| aReceiverClass |
	aReceiverClass := self receiverClassOf: aGtExample.
	^ self
		className: aReceiverClass instanceSide name
		selector: aGtExample selector
		classSide: aReceiverClass isClassSide
]

{ #category : #testing }
GtLExampleReference class >> isExampleOfAbstractClass: aGtExample [
	"An example collected from an abstract class itself, which runs only in its concrete subclasses, as GT runs the examples of a package. GemStone classes do not answer isAbstract"

	<gsCode: '	^ false'>
	| aClass |
	aClass := (self receiverClassOf: aGtExample) instanceSide.
	^ aClass isTrait not and: [ aClass isAbstract ]
]

{ #category : #testing }
GtLExampleReference class >> isExampleOfTrait: aGtExample [
	"An example collected from a trait itself, which runs only in a class that uses the trait. GemStone has no traits"

	<gsCode: '	^ false'>
	^ (self receiverClassOf: aGtExample) instanceSide isTrait
]

{ #category : #private }
GtLExampleReference class >> receiverClassOf: aGtExample [
	"The class that runs the example"

	<gsCode: '	"Only on GemStone: a GtExample without #receiverClass (an older GtExample) runs in its method class"
	^ (aGtExample respondsTo: #receiverClass)
		ifTrue: [ aGtExample receiverClass ]
		ifFalse: [ aGtExample methodClass ]'>
	^ aGtExample receiverClass
]

{ #category : #accessing }
GtLExampleReference class >> refusalOf: aGtExample [
	"The error that the example answers instead of running, or nil when it runs: an example of a trait runs in the classes that use the trait, an example of an abstract class in its concrete subclasses"

	(self isExampleOfTrait: aGtExample)
		ifTrue: [ ^ GtLExampleOfTraitDomainObject example: aGtExample ].
	(self isExampleOfAbstractClass: aGtExample)
		ifTrue: [ ^ GtLExampleOfAbstractClassDomainObject example: aGtExample ].
	^ nil
]

{ #category : #converting }
GtLExampleReference >> definingMethodReferenceOf: aCompiledMethod [
	"The method reference of the method that holds the source of aCompiledMethod, as getCodeOfMethods names it: a superclass method, or the trait method for a copy that my class or a superclass gets from a trait. Nil when my class defines the method itself; names are compared, so no class is looked up. GemStone has no traits"

	<gsCode: '	| aReference |
	aReference := GtLMethodReference fromCompiledMethod: aCompiledMethod.
	^ (aReference methodClassName = self methodClassName
		and: [ aReference isClassSide = self isClassSide ])
		ifTrue: [ nil ]
		ifFalse: [ aReference ]'>
	| aReference |
	aReference := GtLMethodReference fromDefinitionOf: aCompiledMethod.
	^ (aReference methodClassName = self methodClassName
		and: [ aReference isClassSide = self isClassSide ])
		ifTrue: [ nil ]
		ifFalse: [ aReference ]
]

{ #category : #enumerating }
GtLExampleReference >> exampleIfPresent: aPresentBlock ifMissing: anErrorBlock [
	"Resolved as GT collects the examples of my class: an inherited example method is an example of my class also when my class overrides its selector without the pragma. The example is built with my class as receiver. An example of a trait runs only in a class that uses the trait, and an example of an abstract class only in its concrete subclasses"

	^ self
		behaviorIfPresent: [ :aBehavior | 
			(GtExampleFactory new
				sourceClass: aBehavior instanceSide;
				gtExamplesAllContained)
				detect: [ :each | (self class fromExample: each) = self ]
				ifFound: [ :anExample | 
					(self class refusalOf: anExample)
						ifNil: [ aPresentBlock value: anExample ]
						ifNotNil: [ :aRefusal | anErrorBlock value: aRefusal ] ]
				ifNone: [ (aBehavior lookupSelector: self methodName asSymbol)
						ifNil: [ anErrorBlock
								value: (GtLMissingDomainObject new objectName: self signatureString) ]
						ifNotNil: [ :aMethod | 
							anErrorBlock
								value: (GtLMethodIsNotExampleDomainObject new
										exampleReference: self;
										method: aMethod;
										yourself) ] ] ]
		ifMissing: anErrorBlock
]

{ #category : #'llm views' }
GtLExampleReference >> llmDataKey [
	^ 'exampleReference'
]
