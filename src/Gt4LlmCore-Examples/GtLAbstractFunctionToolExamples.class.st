"
Abstract superclass for examples testing GtLAbstractFunctionTool and its subclasses.
"
Class {
	#name : #GtLAbstractFunctionToolExamples,
	#superclass : #Object,
	#traits : 'TGtLDataBlockSerializationAssertions + TGtLDataViewAssertions + TGtLInvalidInputDataAssertions',
	#classTraits : 'TGtLDataBlockSerializationAssertions classTrait + TGtLDataViewAssertions classTrait + TGtLInvalidInputDataAssertions classTrait',
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #asserting }
GtLAbstractFunctionToolExamples >> assertArgumentsError: aDomainObject errorMessage: anErrorMessage [
	"Assert that the domain object is the short error answered for arguments that do not parse, such as invalid method references"

	self assert: aDomainObject isGtLlmErrorDomainObject.
	self assert: (aDomainObject isKindOf: GtLProblemDomainObject).
	self assert: aDomainObject errorMessage equals: anErrorMessage
]

{ #category : #assertions }
GtLAbstractFunctionToolExamples >> assertNoAlternativeMessage: aString alternatives: aCollectionOfKeys keys: aKeysString [
	"The anyOf error of an item that fits no alternative; the alternatives come in the order of the subclasses, which depends on the image history"

	| prefix suffix |
	prefix := '@[transformations/0] anyOf expected: an object with the keys of one of the alternatives: '.
	suffix := '. Its keys are: ' , aKeysString , '.'.
	self assert: (aString beginsWith: prefix).
	self assert: (aString endsWith: suffix).
	self
		assert: ((aString copyFrom: prefix size + 1 to: aString size - suffix size)
				substrings: '; ') asSet
		equals: aCollectionOfKeys asSet
]

{ #category : #assertions }
GtLAbstractFunctionToolExamples >> assertProblem: aDomainObject withErrorMessage: anErrorMessage [
	self assert: aDomainObject isGtLlmErrorDomainObject.
	self assert: (aDomainObject isKindOf: GtLProblemDomainObject).
	self assert: aDomainObject errorMessage equals: anErrorMessage.
	self assert: aDomainObject messageText equals: anErrorMessage
]

{ #category : #asserting }
GtLAbstractFunctionToolExamples >> expectedMethodReferenceForm [
	^ GtLStringEncodedValueParseError expectedFormDescriptionOf: GtLMethodReference
]
