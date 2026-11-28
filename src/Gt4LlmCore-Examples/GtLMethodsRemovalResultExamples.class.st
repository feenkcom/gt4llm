"
Examples for GtLMethodsRemovalResult domain object.
"
Class {
	#name : #GtLMethodsRemovalResultExamples,
	#superclass : #GtLDomainObjectExamples,
	#category : #'Gt4LlmCore-Examples-Domain Objects'
}

{ #category : #examples }
GtLMethodsRemovalResultExamples >> methodsRemovalResultCreation [
	<gtExample>
	| methodOne methodTwo result |
	methodOne := GtLMethodRemovalResult new
		removedMethod: (GtLMethodWithSource new
			methodReference: (GtLMethodReference new
				methodClassName: 'SampleClass';
				methodName: 'method1';
				classSide: false;
				yourself);
			sourceCode: 'method1 ^ 1';
			yourself);
		status: 'removed';
		yourself.
	methodTwo := GtLMethodRemovalResult new
		removedMethod: (GtLMethodWithSource new
			methodReference: (GtLMethodReference new
				methodClassName: 'SampleClass';
				methodName: 'method2';
				classSide: true;
				yourself);
			sourceCode: 'method2 ^ 2';
			yourself);
		status: 'removed';
		yourself.
	result := GtLMethodsRemovalResult new
		methods: { methodOne. methodTwo };
		yourself.
	self assert: result methods size equals: 2.
	self assert: result methods first status equals: 'removed'.
	self assert: result methods second status equals: 'removed'.
	^ result
]

{ #category : #examples }
GtLMethodsRemovalResultExamples >> methodsRemovalResultDataViewSerialization [
	<gtExample>
	<return: #GtLPrimitiveMessageDataBlock>
	| domainObject compositeView dataBlock expected |
	domainObject := self methodsRemovalResultCreation.
	compositeView := domainObject llmDataViewsFor: GtLDataView new.
	self assert: compositeView dataViews size equals: 1.

	dataBlock := compositeView serializeToLlmPrimiteData.
	self assertDataBlockHasOnlyJsonData: dataBlock.

	expected := Dictionary new
			at: 'methods'
				put: (NeoJSONArray
						withAll: {NeoJSONObject new
									at: 'status' put: 'removed';
									at: 'targetMethodReference'
										put: (NeoJSONObject new
												at: 'methodClassName' put: 'SampleClass';
												at: 'methodName' put: 'method1';
												at: 'classSide' put: false;
												yourself);
									yourself.
								NeoJSONObject new
									at: 'status' put: 'removed';
									at: 'targetMethodReference'
										put: (NeoJSONObject new
												at: 'methodClassName' put: 'SampleClass';
												at: 'methodName' put: 'method2';
												at: 'classSide' put: true;
												yourself);
									yourself});
			yourself.
	self assertDataBlock: dataBlock hasLlmJsonData: expected.

	^ dataBlock
]

{ #category : #examples }
GtLMethodsRemovalResultExamples >> methodsRemovalResultIsAnErrorOnlyWhenNoMethodWasRemoved [
	"A result in which no method was removed is an error; a result with a removed method, or an empty one, is not"

	<gtExample>
	| result mixed |
	result := GtLMethodsRemovalResult new
			methods: {GtLMissingDomainObject new objectName: 'SampleClass>>#missingMethod'};
			yourself.
	self assert: result isGtLlmErrorDomainObject.
	self assert: result successfulMethodsRemovalResult isEmpty.
	mixed := GtLMethodsRemovalResult new
			methods: {self methodsRemovalResultCreation methods first.
					GtLMissingDomainObject new objectName: 'SampleClass>>#missingMethod'};
			yourself.
	self assert: mixed isGtLlmErrorDomainObject not.
	self assert: self methodsRemovalResultCreation isGtLlmErrorDomainObject not.
	self
		assert: (GtLMethodsRemovalResult new
				methods: #();
				yourself) isGtLlmErrorDomainObject not.
	self assert: GtLMethodsRemovalResult new isGtLlmErrorDomainObject not.
	^ result
]
