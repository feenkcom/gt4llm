"
I name a method by class name, selector and side, and I am a value: two method references are equal when the three are, whatever made them (#fromString:, #fromCompiledMethod:, #className:selector:classSide:).

In the LLM tools I am a value written as a plain string, as Pharo prints a method: Foo>>#bar, Foo class>>#bar. {{gtClass:GtLMethodReferenceParser}} parses it; it also accepts classTrait, a selector without # and a quoted selector, and signals a {{gtClass:GtLStringEncodedValueParseError}} with the reason otherwise. The printer of {{gtClass:GtLAbstractMethodReference}} does not look the class up, so the class side of a trait prints as class too. I implement the protocol of {{gtClass:GtLStringEncodedValueDescription}} (#fromEncodedString:, #encodedString, #encodedStringFormDescription, #encodedStringFormDetails, #encodedValueNoun), so tools describe me with that description or with {{gtClass:GtLStringEncodedValuesDescription}}.

I name the place where the method's source is defined. I resolve only to a method that the class (or its metaclass, for the class side) defines itself. A method that the class inherits, or gets from a trait, resolves to an error domain object: {{gtClass:GtLMissingInheritedMethodDomainObject}}, {{gtClass:GtLMissingTraitMethodDomainObject}}, {{gtClass:GtLMissingRequiredTraitMethodDomainObject}} or {{gtClass:GtLMissingTraitConflictMethodDomainObject}}. These name the method or methods that define the source, so they can be used in a new request.

{{gtMethod:GtLMethodReference>>#lookupCompiledMethodIfPresent:ifMissing:}} looks the method up through the superclasses instead.
"
Class {
	#name : #GtLMethodReference,
	#superclass : #GtLAbstractMethodReference,
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #parsing }
GtLMethodReference class >> classSideWords [
	^ #('class' 'classTrait')
]

{ #category : #private }
GtLMethodReference class >> definitionOf: aCompiledMethod [
	"A conflict is defined where it is. #originMethod answers a copy for an alias inside a sequence such as (TA @ {#b -> #a}) + TB; ask the trait composition instead, and repeat, because the used trait can hold a copy too"

	| anOrigin |
	(aCompiledMethod isFromTrait and: [ aCompiledMethod isConflict not ])
		ifFalse: [ ^ aCompiledMethod ].
	anOrigin := aCompiledMethod originMethod.
	anOrigin isFromTrait ifFalse: [ ^ anOrigin ].
	anOrigin := aCompiledMethod methodClass traitComposition
			compiledMethodAt: aCompiledMethod selector.
	^ anOrigin == aCompiledMethod
		ifTrue: [ aCompiledMethod ]
		ifFalse: [ self definitionOf: anOrigin ]
]

{ #category : #'string encoding' }
GtLMethodReference class >> encodedStringFormDescription [
	^ 'A method reference: ClassName>>#selector, or ClassName class>>#selector for the class side, such as Dictionary>>#at:put: or Collection class>>#withAll:.'
]

{ #category : #'string encoding' }
GtLMethodReference class >> encodedStringFormDetails [
	^ 'The class side of a trait is also written class (classTrait is accepted). '
		, super encodedStringFormDetails
]

{ #category : #'string encoding' }
GtLMethodReference class >> encodedValueNoun [
	^ 'a method reference'
]

{ #category : #'instance creation' }
GtLMethodReference class >> fromCompiledMethod: aMethod [ 
	^ self new 
			initializeFromCompiledMethod: aMethod 
]

{ #category : #'instance creation' }
GtLMethodReference class >> fromDefinitionOf: aCompiledMethod [
	"Return the method reference of the method whose source defines aCompiledMethod: the trait method for a copy provided by a trait, aCompiledMethod itself otherwise"

	^ self fromCompiledMethod: (self definitionOf: aCompiledMethod)
]

{ #category : #accessing }
GtLMethodReference >> compiledMethod [
	^ self
		compiledMethodIfPresent: [ :aMethod | aMethod ]
		ifMissing: [ :aMissingDomainObject | NotFound signal: aMissingDomainObject errorMessage ]
]

{ #category : #enumerating }
GtLMethodReference >> compiledMethodIfPresent: aPresentBlock ifMissing: anErrorBlock [
	"A method reference names the place where the method's source is defined. Only a method the class (or metaclass) defines itself is present; an inherited method or a copy provided by a trait is missing, and the error names the method that defines it."

	^ self
		behaviorIfPresent: [ :aBehavior | 
			| aSelector |
			aSelector := self methodName asSymbol.
			(aBehavior includesLocalSelector: aSelector)
				ifTrue: [ aPresentBlock value: aBehavior >> aSelector ]
				ifFalse: [ anErrorBlock value: (self missingMethodDomainObjectIn: aBehavior) ] ]
		ifMissing: anErrorBlock
]

{ #category : #testing }
GtLMethodReference >> existsInImage [
	^ self 
			compiledMethodIfPresent: [ :each | true ] 
			ifMissing: [ :each | false ]
]

{ #category : #'gt - views' }
GtLMethodReference >> gtActionBrowseEntryFor: anAction [
	<gtAction>
	
	self existsInImage ifFalse: [ ^ anAction noAction ].
	
	^ anAction button
			label: 'Browse';
			priority: 3;
			tooltip: 'Browse current version of this method';
			action: [ :aButton | 
				aButton phlow spawnTool: (GtMethodCoderTool compiledMethod:
						self compiledMethod)  ] 
]

{ #category : #views }
GtLMethodReference >> gtClassCoderViewFor: aView [
	<gtView>
	<gtCodeChangeView>
	
	self existsInImage ifFalse: [ ^ aView empty ].
	
	^ aView explicit
		title: 'Coder';
		priority: 20;
		stencil: [ (GtCoderElement forMethod: self compiledMethod) disablePlayPage ]
]

{ #category : #'gt - views' }
GtLMethodReference >> gtDetailsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Details';
		priority: 2;
		items: [ {
			'Method class' -> self methodClassName.
			'Method name' -> self methodName.
			'Class side' -> self isClassSide.
			'Signature' -> self signatureString.
			'Exists in image' -> self existsInImage } ];
		column: 'Property' text: [ :assoc | assoc key ] width: 250;
		column: 'Value' text: [ :assoc | assoc value ];
		send: [ :assoc | assoc value ]
]

{ #category : #initialization }
GtLMethodReference >> initializeFromCompiledMethod: aMethod [
	<gsCode: '	methodClassName := aMethod methodClass theNonMetaClass name asString.
	methodName := aMethod selector asString.
	classSide := aMethod methodClass isMeta'>
	methodClassName := aMethod methodClass instanceSide name asString.
	methodName := aMethod selector asString.
	classSide := aMethod methodClass isClassSide
]

{ #category : #'llm views' }
GtLMethodReference >> llmDataKey [
	^ 'methodReference'
]

{ #category : #enumerating }
GtLMethodReference >> lookupCompiledMethodIfPresent: aPresentBlock ifMissing: anErrorBlock [
	^ self
		behaviorIfPresent: [ :aBehavior | 
			(aBehavior lookupSelector: self methodName asSymbol)
				ifNil: [ anErrorBlock
						value: (GtLMissingDomainObject new objectName: self signatureString) ]
				ifNotNil: [ :aMethod | aPresentBlock value: aMethod ] ]
		ifMissing: anErrorBlock
]

{ #category : #accessing }
GtLMethodReference >> methodClass [
	| targetClass |
	targetClass := self methodClassName asClass.
	self isClassSide 
		ifTrue: [ targetClass := targetClass class ].
	^ targetClass
]

{ #category : #enumerating }
GtLMethodReference >> methodObjectIfMissing: anErrorBlock [
	^ self
		compiledMethodIfPresent: [ :aMethod | 
			aMethod isSourceSearchable
				ifTrue: [ GtLMethodWithSource fromCompiledMethod: aMethod ]
				ifFalse: [ GtLNotSourceSearchableMethod  fromCompiledMethod: aMethod ] ]
		ifMissing: anErrorBlock
]

{ #category : #private }
GtLMethodReference >> missingMethodDomainObjectFor: aMethod reportedAs: aMissingLocalMethodClass [
	aMethod isConflict
		ifTrue: [ ^ GtLMissingTraitConflictMethodDomainObject
				method: self
				conflict: aMethod ].
	aMethod isExplicitlyRequired
		ifTrue: [ ^ self missingRequiredMethodDomainObjectFor: aMethod ].
	^ aMissingLocalMethodClass method: self definedBy: aMethod
]

{ #category : #private }
GtLMethodReference >> missingMethodDomainObjectIn: aBehavior [
	"Only called when aBehavior does not define the method itself, so a method in its method dictionary is a copy provided by a trait"

	| aSelector |
	aSelector := self methodName asSymbol.
	(aBehavior includesSelector: aSelector)
		ifTrue: [ ^ self
				missingMethodDomainObjectFor: aBehavior >> aSelector
				reportedAs: GtLMissingTraitMethodDomainObject ].
	^ (aBehavior lookupSelector: aSelector)
		ifNil: [ GtLMissingDomainObject new objectName: self signatureString ]
		ifNotNil: [ :anInheritedMethod | 
			self
				missingMethodDomainObjectFor: anInheritedMethod
				reportedAs: GtLMissingInheritedMethodDomainObject ]
]

{ #category : #private }
GtLMethodReference >> missingRequiredMethodDomainObjectFor: aRequirement [
	"A superclass may implement what the trait requires; the lookup can first meet further copies of the requirement"

	^ (aRequirement methodClass superclass
		ifNotNil: [ :aSuperclass | aSuperclass lookupSelector: aRequirement selector ])
		ifNil: [ GtLMissingRequiredTraitMethodDomainObject
				method: self
				definedBy: aRequirement ]
		ifNotNil: [ :anInheritedMethod | 
			self
				missingMethodDomainObjectFor: anInheritedMethod
				reportedAs: GtLMissingInheritedMethodDomainObject ]
]
