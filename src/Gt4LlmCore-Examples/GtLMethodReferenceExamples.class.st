Class {
	#name : #GtLMethodReferenceExamples,
	#superclass : #GtLDomainObjectExamples,
	#category : #'Gt4LlmCore-Examples-Domain Objects'
}

{ #category : #examples }
GtLMethodReferenceExamples >> classNameWithSpaceIsRejected [
	"The side is not part of the class name: className:selector:classSide: rejects a class name with a space"

	<gtExample>
	| anError |
	anError := [ GtLMethodReference
			className: 'Collection class'
			selector: 'withAll:'
			classSide: false.
		nil ] on: GtLStringEncodedValueParseError do: [ :anException | anException ].
	self assert: anError notNil.
	self assert: anError input equals: 'Collection class'.
	self
		assert: anError reason
		equals: 'the class name contains a space; the side is given separately'.
	self
		assert: (GtLMethodReference
				className: 'Collection'
				selector: 'withAll:'
				classSide: true) signatureString
		equals: 'Collection class>>#withAll:'.
	^ anError
]

{ #category : #examples }
GtLMethodReferenceExamples >> differentMethodReferences [
	<gtExample>
	| first second |
	first := GtLMethodReference fromString: 'Object>>#printString'.
	second := GtLMethodReference fromString: 'Object>>#yourself'.
	self assert: first ~= second.
	^ first
]

{ #category : #'examples - signature' }
GtLMethodReferenceExamples >> equalReferencesFromEveryConstructor [
	"Equality and hash are on the class name, the selector and the side, whatever made the method reference"

	<gtExample>
	| aReferences |
	aReferences := {GtLMethodReference fromString: 'Collection class>>#withAll:'.
			GtLMethodReference fromCompiledMethod: Collection class >> #withAll:.
			GtLMethodReference
				className: 'Collection'
				selector: 'withAll:'
				classSide: true.
			GtLMethodReference
				className: #Collection
				selector: #withAll:
				classSide: true}.
	aReferences
		do: [ :each | 
			self assert: each equals: aReferences first.
			self assert: each hash equals: aReferences first hash.
			self assert: each methodClassName isSymbol not.
			self assert: each methodName isSymbol not ].
	self assert: aReferences asSet size equals: 1.
	self
		assert: (GtLMethodReference fromString: 'Collection>>#withAll:') ~= aReferences first.
	^ aReferences
]

{ #category : #examples }
GtLMethodReferenceExamples >> inheritedClassSideMethodReferenceMissingDomainObject [
	<gtExample>
	<return: #GtLMissingInheritedMethodDomainObject>
	| aReference domainObject definingMethodReference |
	aReference := GtLMethodReference
			className: #GtLMethodReferenceExamples
			selector: #new
			classSide: true.
	definingMethodReference := GtLMethodReferenceExamples class lookupSelector: #new.

	self assert: (GtLMethodReferenceExamples class includesSelector: #new) not.
	self assert: aReference existsInImage equals: false.

	domainObject := aReference
			compiledMethodIfPresent: [ :aMethod | aMethod ]
			ifMissing: [ :anErrorResult | anErrorResult ].
	self assert: (domainObject isKindOf: GtLMissingInheritedMethodDomainObject).
	self
		assert: domainObject missingObjectName
		equals: 'GtLMethodReferenceExamples class>>#new'.
	self
		assert: domainObject definingMethodReference
		equals: (GtLMethodReference fromCompiledMethod: definingMethodReference).

	^ domainObject
]

{ #category : #examples }
GtLMethodReferenceExamples >> inheritedMethodReference [
	<gtExample>
	<return: #GtLMethodReference>
	| aReference |
	aReference := GtLMethodReference
			className: #GtLMethodReferenceExamples
			selector: #printString
			classSide: false.

	self assert: (GtLMethodReferenceExamples includesSelector: #printString) not.
	self assert: aReference existsInImage equals: false.

	^ aReference
]

{ #category : #examples }
GtLMethodReferenceExamples >> inheritedMethodReferenceLookup [
	<gtExample>
	<return: #CompiledMethod>
	| method |
	method := self inheritedMethodReference
			lookupCompiledMethodIfPresent: [ :aMethod | aMethod ]
			ifMissing: [ :anErrorResult | anErrorResult ].

	self
		assert: method
		equals: (GtLMethodReferenceExamples lookupSelector: #printString).

	^ method
]

{ #category : #examples }
GtLMethodReferenceExamples >> inheritedMethodReferenceMissingDomainObject [
	<gtExample>
	<return: #GtLMissingInheritedMethodDomainObject>
	| domainObject definingReference |
	domainObject := self inheritedMethodReference
			compiledMethodIfPresent: [ :aMethod | aMethod ]
			ifMissing: [ :anErrorResult | anErrorResult ].
	definingReference := GtLMethodReference
			fromCompiledMethod: (GtLMethodReferenceExamples lookupSelector: #printString).

	self assert: (domainObject isKindOf: GtLMissingInheritedMethodDomainObject).
	self assert: domainObject isGtLlmErrorDomainObject.
	self
		assert: domainObject missingObjectName
		equals: 'GtLMethodReferenceExamples>>#printString'.
	self assert: domainObject definingMethodReference equals: definingReference.
	self
		assert: domainObject errorMessage
		equals: 'GtLMethodReferenceExamples>>#printString is not defined in its own class: it is inherited. Its source is '
				, definingReference signatureString.

	^ domainObject
]

{ #category : #examples }
GtLMethodReferenceExamples >> inheritedMethodReferenceMissingDomainObjectDataViewSerialization [
	<gtExample>
	<return: #GtLPrimitiveMessageDataBlock>
	| domainObject compositeView dataBlock jsonData |
	domainObject := self inheritedMethodReferenceMissingDomainObject.
	compositeView := domainObject llmDataViewsFor: GtLDataView new.
	self assert: compositeView dataViews size equals: 1.

	dataBlock := compositeView serializeToLlmPrimiteData.
	self assertDataBlockHasOnlyJsonData: dataBlock.

	jsonData := dataBlock compositeJsonData.
	self
		assert: (jsonData at: 'missingObjectName')
		equals: domainObject missingObjectName.
	self assert: (jsonData at: 'errorMessage') equals: domainObject errorMessage.
	self
		assert: (jsonData at: 'definingMethodReference')
		equals: domainObject definingMethodReference methodClassName , '>>#printString'.

	^ dataBlock
]

{ #category : #examples }
GtLMethodReferenceExamples >> missingLocalMethodDomainObjectWithoutDefiningMethod [
	"Without a defining method the error message falls back to the general one"

	<gtExample>
	<return: #GtLMissingTraitMethodDomainObject>
	| domainObject |
	domainObject := GtLMissingTraitMethodDomainObject new.
	self assert: domainObject errorMessage equals: ''.
	domainObject objectName: 'Example>>#method'.
	self assert: domainObject errorMessage equals: 'Example>>#method is not found'.
	^ domainObject
]

{ #category : #examples }
GtLMethodReferenceExamples >> nonClassGlobalMethodReferenceMissingDomainObject [
	"A global that is not a class is reported as a missing class"

	<gtExample>
	<return: #GtLMissingDomainObject>
	| domainObject |
	domainObject := self
			resolveMethod: #printString
			inClassNamed: 'Smalltalk'
			classSide: false.
	self assert: domainObject class equals: GtLMissingDomainObject.
	self assert: domainObject errorMessage equals: 'Smalltalk is not found'.
	^ domainObject
]

{ #category : #examples }
GtLMethodReferenceExamples >> nonExistingMethodReference [
	<gtExample>
	| aReference |
	aReference := GtLMethodReference
			className: #GtLMethodReferenceExamples
			selector: #nonExistingSelector
			classSide: false.

	self
		assert: aReference signatureString
		equals: 'GtLMethodReferenceExamples>>#nonExistingSelector'.
	self assert: aReference existsInImage equals: false.

	^ aReference
]

{ #category : #'examples - signature' }
GtLMethodReferenceExamples >> parseErrorNamesTheExpectedForm [
	<gtExample>
	| anError |
	anError := [ GtLMethodReference fromString: 'Collection withAll:' ]
			on: GtLStringEncodedValueParseError
			do: [ :anException | anException ].
	self
		assert: anError messageText
		equals: '"Collection withAll:" is not a method reference: >> is missing. Expected: '
				, (GtLStringEncodedValueParseError expectedFormDescriptionOf: GtLMethodReference).
	self
		assert: (GtLMethodReference encodedStringFormDescription
				includesSubstring: 'Collection class>>#withAll:').
	self
		assert: (GtLMethodReference fromString: 'Collection class>>#withAll:') existsInImage.
	^ anError
]

{ #category : #'examples - signature' }
GtLMethodReferenceExamples >> parseErrorQuotesTheInputAsJson [
	"The input is quoted as in JSON: quotes, backslashes, newlines, carriage returns and tabs are escaped"

	<gtExample>
	| anError |
	anError := [ GtLMethodReference
			fromString: 'Foo' , (String with: Character lf) , 'bar' , (String with: Character tab) , '"\'
					, (String with: Character cr) , '>>#x'.
		nil ] on: GtLStringEncodedValueParseError do: [ :anException | anException ].
	self assert: anError notNil.
	self assert: anError inputPrintString equals: '"Foo\nbar\t\"\\\r>>#x"'.
	^ anError
]

{ #category : #'examples - signature' }
GtLMethodReferenceExamples >> parsedRejectedForms [
	"An invalid method reference signals a parse error with the input and the reason. An unknown class or method is not a parse error"

	<gtExample>
	| aForms |
	aForms := {'' -> 'the string is empty'.
			'   ' -> 'the string is empty'.
			'Collection withAll:' -> '>> is missing'.
			'>>#withAll:' -> 'the class name before >> is missing'.
			'3Foo>>#bar' -> '3Foo is not a valid class name'.
			'Smalltalk.Foo>>#bar' -> 'Smalltalk.Foo is not a valid class name'.
			'Foo Bar>>#bar'
				-> 'only class or classTrait may follow the class name in Foo Bar'.
			'Foo class class>>#bar'
				-> 'only class or classTrait may follow the class name in Foo class class'.
			'Foo>>#' -> 'the selector after >> is missing'.
			'Foo>>#at:put' -> 'at:put is not a valid selector'.
			'Foo>>#at::' -> 'at:: is not a valid selector'.
			'Foo>>#:at:' -> ':at: is not a valid selector'.
			'Foo>>##x' -> '#x is not a valid selector'.
			'Foo>>#print On:' -> 'print On: is not a valid selector'.
			'Foo>>#bar>>#baz' -> 'bar>>#baz is not a valid selector'}.
	aForms
		do: [ :each | 
			| anError |
			anError := [ GtLMethodReference fromString: each key.
				nil ] on: GtLStringEncodedValueParseError do: [ :anException | anException ].
			self assert: anError notNil.
			self assert: anError input equals: each key.
			self assert: anError reason equals: each value.
			self assert: anError valueClass equals: GtLMethodReference ].
	self
		assert: (GtLMethodReference fromString: 'ClassThatDoesNotExist>>#unknownSelector42')
				existsInImage not.
	^ aForms
]

{ #category : #'examples - signature' }
GtLMethodReferenceExamples >> parsedTolerantForms [
	"Spaces around the string and its parts, a missing #, a quoted selector and classTrait as the side are accepted"

	<gtExample>
	| aForms |
	aForms := {'Collection class>>#withAll:' -> 'Collection class>>#withAll:'.
			'  Collection   class  >>  #withAll:  ' -> 'Collection class>>#withAll:'.
			'Collection class>>withAll:' -> 'Collection class>>#withAll:'.
			'Collection classTrait>>#withAll:' -> 'Collection class>>#withAll:'.
			'Boolean>>#''==>''' -> 'Boolean>>#==>'.
			'Boolean>>''==>''' -> 'Boolean>>#==>'.
			'Boolean>>#==>' -> 'Boolean>>#==>'.
			'Dictionary>>#at:put:' -> 'Dictionary>>#at:put:'.
			'Object>>#>>' -> 'Object>>#>>'.
			'Foo>>#_bar2' -> 'Foo>>#_bar2'}.
	aForms
		do: [ :each | 
			self
				assert: (GtLMethodReference fromString: each key) signatureString
				equals: each value ].
	^ aForms
]

{ #category : #'examples - signature' }
GtLMethodReferenceExamples >> printedBinarySelectorSignature [
	"Binary selectors are printed unquoted, unlike Pharo prints some of them (Boolean>>#'==>')"

	<gtExample>
	| aReference |
	aReference := GtLMethodReference fromCompiledMethod: Boolean >> #'==>'.
	self assert: aReference signatureString equals: 'Boolean>>#==>'.
	self
		assert: (GtLMethodReference fromCompiledMethod: SequenceableCollection >> #,)
				signatureString
		equals: 'SequenceableCollection>>#,'.
	^ aReference
]

{ #category : #'examples - signature' }
GtLMethodReferenceExamples >> printedClassSideSignature [
	<gtExample>
	| aReference |
	aReference := GtLMethodReference
			fromCompiledMethod: Collection class >> #withAll:.
	self assert: aReference signatureString equals: 'Collection class>>#withAll:'.
	^ aReference
]

{ #category : #'examples - signature' }
GtLMethodReferenceExamples >> printedInstanceSideSignature [
	<gtExample>
	| aReference |
	aReference := GtLMethodReference
			className: 'Dictionary'
			selector: 'at:put:'
			classSide: false.
	self assert: aReference signatureString equals: 'Dictionary>>#at:put:'.
	self assert: aReference encodedString equals: aReference signatureString.
	self
		assert: aReference printString
		equals: 'a GtLMethodReference(Dictionary>>#at:put:)'.
	^ aReference
]

{ #category : #'examples - signature' }
GtLMethodReferenceExamples >> printedTraitClassSideSignature [
	"The class side of a trait prints as class, without looking the trait up, so that it reads the same in every response"

	<gtExample>
	| aReference |
	aReference := GtLMethodReference
			fromCompiledMethod: TGtLExampleTrait classSide >> #classTraitMethod.
	self
		assert: aReference signatureString
		equals: 'TGtLExampleTrait class>>#classTraitMethod'.
	self
		assert: (GtLMethodReference fromString: 'TGtLExampleTrait classTrait>>#classTraitMethod')
		equals: aReference.
	self
		assert: aReference compiledMethod
		equals: TGtLExampleTrait classSide >> #classTraitMethod.
	^ aReference
]

{ #category : #examples }
GtLMethodReferenceExamples >> referenceFromCompiledMethodClassSide [
	<gtExample>
	| aReference |
	aReference := GtLMethodReference
			fromCompiledMethod: GtLMethodReference class >> #fromCompiledMethod:.

	self assert: aReference methodName equals: 'fromCompiledMethod:'.
	self assert: aReference methodClassName equals: 'GtLMethodReference'.
	self assert: aReference isClassSide equals: true.
	self
		assert: aReference signatureString
		equals: 'GtLMethodReference class>>#fromCompiledMethod:'.
	self assert: aReference methodClass equals: GtLMethodReference class.
	self
		assert: aReference compiledMethod
		equals: GtLMethodReference class >> #fromCompiledMethod:.

	^ aReference
]

{ #category : #examples }
GtLMethodReferenceExamples >> referenceFromCompiledMethodClassSideDataViewSerialization [
	<gtExample>
	<return: #GtLPrimitiveMessageDataBlock>
	| domainObject compositeView dataBlock expected |
	domainObject := self referenceFromCompiledMethodClassSide.
	compositeView := domainObject llmDataViewsFor: GtLDataView new.
	self assert: compositeView dataViews size equals: 1.

	dataBlock := compositeView serializeToLlmPrimiteData.
	self assertDataBlockHasOnlyJsonData: dataBlock.

	expected := Dictionary new
			at: 'methodReference' put: 'GtLMethodReference class>>#fromCompiledMethod:';
			yourself.
	self assertDataBlock: dataBlock hasLlmJsonData: expected.

	^ dataBlock
]

{ #category : #examples }
GtLMethodReferenceExamples >> referenceFromCompiledMethodInstanceSide [
	<gtExample>
	| aReference |
	aReference := GtLMethodReference
			fromCompiledMethod: GtLMethodReferenceExamples >> #referenceFromCompiledMethodInstanceSide.

	self
		assert: aReference methodName
		equals: 'referenceFromCompiledMethodInstanceSide'.
	self
		assert: aReference methodClassName
		equals: 'GtLMethodReferenceExamples'.
	self assert: aReference isClassSide equals: false.
	self
		assert: aReference signatureString
		equals: 'GtLMethodReferenceExamples>>#referenceFromCompiledMethodInstanceSide'.
	self
		assert: aReference methodClass
		equals: GtLMethodReferenceExamples.
	self
		assert: aReference compiledMethod
		equals: GtLMethodReferenceExamples >> #referenceFromCompiledMethodInstanceSide.
	self assert: aReference existsInImage.

	^ aReference
]

{ #category : #examples }
GtLMethodReferenceExamples >> referenceFromCompiledMethodInstanceSideDataViewSerialization [
	<gtExample>
	<return: #GtLPrimitiveMessageDataBlock>
	| domainObject compositeView dataBlock expected |
	domainObject := self referenceFromCompiledMethodInstanceSide.
	compositeView := domainObject llmDataViewsFor: GtLDataView new.
	self assert: compositeView dataViews size equals: 1.

	dataBlock := compositeView serializeToLlmPrimiteData.
	self assertDataBlockHasOnlyJsonData: dataBlock.

	expected := Dictionary new
			at: 'methodReference'
				put: 'GtLMethodReferenceExamples>>#referenceFromCompiledMethodInstanceSide';
			yourself.
	self assertDataBlock: dataBlock hasLlmJsonData: expected.

	^ dataBlock
]

{ #category : #private }
GtLMethodReferenceExamples >> resolveMethod: aSelector inClassNamed: aClassName classSide: aBoolean [
	^ (GtLMethodReference
		className: aClassName
		selector: aSelector
		classSide: aBoolean)
		compiledMethodIfPresent: [ :aMethod | aMethod ]
		ifMissing: [ :anErrorResult | anErrorResult ]
]

{ #category : #'examples - signature' }
GtLMethodReferenceExamples >> signaturesRoundTrip [
	"Printing and parsing again gives an equal method reference, for unary, binary and keyword selectors, both sides and a trait"

	<gtExample>
	| aReferences |
	aReferences := {Collection class >> #withAll:.
			Boolean >> #'==>'.
			SequenceableCollection >> #,.
			Dictionary >> #at:put:.
			Object >> #printString.
			TGtLExampleTrait classSide >> #classTraitMethod}
			collect: [ :each | GtLMethodReference fromCompiledMethod: each ].
	aReferences
		do: [ :each | 
			self assert: (GtLMethodReference fromString: each signatureString) equals: each.
			self
				assert: (GtLMethodReference fromEncodedString: each encodedString)
				equals: each ].
	^ aReferences
]
