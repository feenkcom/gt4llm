"
Examples for GtLMethodIsNotExampleDomainObject data views.
"
Class {
	#name : #GtLMethodIsNotExampleDomainObjectExamples,
	#superclass : #GtLErroneousConditionDomainObjectExamples,
	#category : #'Gt4LlmCore-Examples-Domain Objects'
}

{ #category : #examples }
GtLMethodIsNotExampleDomainObjectExamples >> methodIsNotExampleDomainObject [
	<gtExample>
	<return: #GtLMethodIsNotExampleDomainObject>
	| domainObject compositeView dataBlock jsonData expectedJson |
	
	domainObject := GtLMethodIsNotExampleDomainObject new
		exampleReference: (GtLExampleReference fromString: 'GtLExampleRunDummyExamples>>#regularMethod');
		method: (GtLExampleRunDummyExamples >> #regularMethod).
	self assert: domainObject definingMethodReference isNil.
	self assert: domainObject errorMessage equals: 'GtLExampleRunDummyExamples>>#regularMethod is not an example'.
	
	compositeView := domainObject llmDataViewsFor: GtLDataView new.
	self assert: compositeView dataViews size equals: 1.
	
	dataBlock := compositeView serializeToLlmPrimiteData.
	self assertDataBlockHasOnlyJsonData: dataBlock.
	
	jsonData := dataBlock compositeJsonData.
	expectedJson := {
		'errorMessage' -> 'GtLExampleRunDummyExamples>>#regularMethod is not an example'.
		'exampleReference' -> 'GtLExampleRunDummyExamples>>#regularMethod'
	} asDictionary.
	self assert: jsonData equals: expectedJson.
	
	^ domainObject
]

{ #category : #examples }
GtLMethodIsNotExampleDomainObjectExamples >> methodIsNotExampleDomainObjectFromClassSideMethod [
	<gtExample>
	<return: #GtLMethodIsNotExampleDomainObject>
	| domainObject compositeView dataBlock jsonData expectedJson |
	
	domainObject := GtLMethodIsNotExampleDomainObject new
		exampleReference: (GtLExampleReference fromString: 'GtLMethodReference class>>#fromCompiledMethod:');
		method: (GtLMethodReference class >> #fromCompiledMethod:).
	self assert: domainObject definingMethodReference isNil.
	self assert: domainObject errorMessage equals: 'GtLMethodReference class>>#fromCompiledMethod: is not an example'.
	
	compositeView := domainObject llmDataViewsFor: GtLDataView new.
	self assert: compositeView dataViews size equals: 1.
	
	dataBlock := compositeView serializeToLlmPrimiteData.
	self assertDataBlockHasOnlyJsonData: dataBlock.
	
	jsonData := dataBlock compositeJsonData.
	expectedJson := {
		'errorMessage' -> 'GtLMethodReference class>>#fromCompiledMethod: is not an example'.
		'exampleReference' -> 'GtLMethodReference class>>#fromCompiledMethod:'
	} asDictionary.
	self assert: jsonData equals: expectedJson.
	
	^ domainObject
]
