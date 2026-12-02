Class {
	#name : #GtLUnexpectedDomainObjectExamples,
	#superclass : #GtLErroneousConditionDomainObjectExamples,
	#category : #'Gt4LlmCore-Examples-Domain Objects'
}

{ #category : #examples }
GtLUnexpectedDomainObjectExamples >> basicUnexpectedDomainObject [
	<gtExample>
	<return: #GtLUnexpectedDomainObject>
	| domainObject |
	domainObject := GtLUnexpectedDomainObject new
		objectName: 'ExistingClass';
		yourself.
	self assert: domainObject objectName equals: 'ExistingClass'.
	self assert: domainObject messageText equals: 'ExistingClass already exists'.
	self assert: domainObject isGtLlmErrorDomainObject.
	^ domainObject
]

{ #category : #examples }
GtLUnexpectedDomainObjectExamples >> emptyUnexpectedDomainObject [
	<gtExample>
	<return: #GtLUnexpectedDomainObject>
	| domainObject compositeView dataBlock jsonData expectedJson |
	
	domainObject := GtLUnexpectedDomainObject new.
	self assert: domainObject objectName isNil.
	self assert: domainObject messageText equals: 'nil already exists'.
	
	compositeView := domainObject llmDataViewsFor: GtLDataView new.
	self assert: compositeView dataViews size equals: 1.
	
	dataBlock := compositeView serializeToLlmPrimiteData.
	self assertDataBlockHasOnlyJsonData: dataBlock.
	
	jsonData := dataBlock compositeJsonData.
	expectedJson := {
		'objectName' -> nil.
		'errorMessage' -> 'nil already exists'
	} asDictionary.
	self assert: jsonData equals: expectedJson.
	
	^ domainObject
]

{ #category : #examples }
GtLUnexpectedDomainObjectExamples >> unexpectedDomainObjectDataViewSerialization [
	<gtExample>
	<return: #GtLPrimitiveMessageDataBlock>
	| domainObject compositeView dataBlock expectedJson |
	
	domainObject := self basicUnexpectedDomainObject.
	compositeView := domainObject llmDataViewsFor: GtLDataView new.
	self assert: compositeView dataViews size equals: 1.
	
	dataBlock := compositeView serializeToLlmPrimiteData.
	self assertDataBlockHasOnlyJsonData: dataBlock.
	
	expectedJson := {
		'objectName' -> 'ExistingClass'.
		'errorMessage' -> 'ExistingClass already exists'
	} asDictionary.
	self assertDataBlock: dataBlock hasLlmJsonData: expectedJson.
	
	^ dataBlock
]
