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
