"
Examples for GtLMethodCompilationResult domain object.
"
Class {
	#name : #GtLMethodCompilationResultExamples,
	#superclass : #GtLMethodChangeResultExamples,
	#category : #'Gt4LlmCore-Examples-Domain Objects'
}

{ #category : #examples }
GtLMethodCompilationResultExamples >> methodCompilationResultCreation [
	<gtExample>
	| oldMethod newMethod method result |
	oldMethod := GtLMethodWithSource new
		methodReference: (GtLMethodReference
			className: 'SampleClass'
			selector: 'sampleMethod'
			classSide: false);
		sourceCode: 'sampleMethod ^ 1';
		yourself.
	newMethod := GtLMethodWithSource new
		methodReference: (GtLMethodReference
			className: 'SampleClass'
			selector: 'sampleMethod'
			classSide: false);
		sourceCode: 'sampleMethod ^ 2';
		yourself.
	method := GtLMethodReference
		className: 'SampleClass'
		selector: 'sampleMethod'
		classSide: false.
	result := GtLMethodCompilationResult new
		oldMethod: oldMethod;
		newMethod: newMethod;
		status: 'compiled';
		yourself.
	self assert: result status equals: 'compiled'.
	self assert: result oldMethod sourceCode equals: 'sampleMethod ^ 1'.
	self assert: result newMethod sourceCode equals: 'sampleMethod ^ 2'.
	self assert: result methodReference equals: method.
	self assertResultIsMethod: result.
	self assertResultIsMethodModification: result.
	^ result
]

{ #category : #examples }
GtLMethodCompilationResultExamples >> methodCompilationResultDataViewSerialization [
	<gtExample>
	<return: #GtLPrimitiveMessageDataBlock>
	| domainObject compositeView dataBlock jsonData method expectedJson expectedTargetMethodReference |
	domainObject := self methodCompilationResultCreation.

	compositeView := domainObject llmDataViewsFor: GtLDataView new.
	self assert: compositeView dataViews size equals: 1.

	dataBlock := compositeView serializeToLlmPrimiteData.
	self assertDataBlockHasOnlyJsonData: dataBlock.

	jsonData := dataBlock compositeJsonData.
	method := jsonData at: 'methodReference'.
	expectedTargetMethodReference := 'SampleClass>>#sampleMethod'.
	expectedJson := jsonData class new
		at: 'status' put: 'compiled';
		at: 'methodReference' put: expectedTargetMethodReference;
		yourself.
	self assert: jsonData equals: expectedJson.

	^ dataBlock
]

{ #category : #examples }
GtLMethodCompilationResultExamples >> methodCompilationResultMethodAddition [
	<gtExample>
	| newMethod method result |
	newMethod := GtLMethodWithSource new
		methodReference: (GtLMethodReference
			className: 'SampleClass'
			selector: 'addedMethod'
			classSide: false);
		sourceCode: 'addedMethod ^ 42';
		yourself.
	method := GtLMethodReference
		className: 'SampleClass'
		selector: 'addedMethod'
		classSide: false.
	result := GtLMethodCompilationResult new
		oldMethod: nil;
		newMethod: newMethod;
		status: 'compiled';
		yourself.
	self assert: result oldMethod isNil.
	self assert: result newMethod sourceCode equals: 'addedMethod ^ 42'.
	self assert: result methodReference equals: method.
	self assert: result status equals: 'compiled'.
	self assertResultIsMethod: result.
	self assertResultIsMethodAddition: result.
	^ result
]

{ #category : #examples }
GtLMethodCompilationResultExamples >> methodCompilationResultMethodAdditionDataViewSerialization [
	<gtExample>
	<return: #GtLPrimitiveMessageDataBlock>
	| domainObject compositeView dataBlock jsonData method expectedJson expectedTargetMethodReference |
	domainObject := self methodCompilationResultMethodAddition.

	compositeView := domainObject llmDataViewsFor: GtLDataView new.
	self assert: compositeView dataViews size equals: 1.

	dataBlock := compositeView serializeToLlmPrimiteData.
	self assertDataBlockHasOnlyJsonData: dataBlock.

	jsonData := dataBlock compositeJsonData.
	method := jsonData at: 'methodReference'.
	expectedTargetMethodReference := 'SampleClass>>#addedMethod'.
	expectedJson := jsonData class new
		at: 'status' put: 'compiled';
		at: 'methodReference' put: expectedTargetMethodReference;
		yourself.
	self assert: jsonData equals: expectedJson.

	^ dataBlock
]
