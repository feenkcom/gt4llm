"
Examples for GtLMethodsRemovalResult domain object.
"
Class {
	#name : #GtLMethodsRemovalResultExamples,
	#superclass : #GtLDomainObjectExamples,
	#category : #'Gt4LlmCore-Examples-Domain Objects'
}

{ #category : #examples }
GtLMethodsRemovalResultExamples >> methodListExpandsToTheRemovedSource [
	<gtExample>
	| result expander |
	result := self methodsRemovalResultCreation.
	self
		assert: (result gtMethodsListFor: GtPhlowEmptyView new) title asString
		equals: 'Method list'.
	expander := result newRemovedMethodExpanderFor: result methods first.
	self assert: expander isCollapsed.
	expander expand.
	self assert: expander isExpanded.
	self
		assert: result methods first oldStateMethodSourceCode
		equals: 'method1 ^ 1'.
	self assert: result methods first newStateMethodSourceCode isEmpty.
	^ expander
]

{ #category : #examples }
GtLMethodsRemovalResultExamples >> methodListIsEmptyWithoutMethods [
	<gtExample>
	| result |
	result := GtLMethodsRemovalResult new.
	self
		assert: ((result gtMethodsListFor: GtPhlowEmptyView new) isKindOf: GtPhlowEmptyView).
	^ result
]

{ #category : #examples }
GtLMethodsRemovalResultExamples >> methodsRemovalResultCreation [
	<gtExample>
	| methodOne methodTwo result |
	methodOne := GtLMethodRemovalResult new
		removedMethod: (GtLMethodWithSource new
			methodReference: (GtLMethodReference
				className: 'SampleClass'
				selector: 'method1'
				classSide: false);
			sourceCode: 'method1 ^ 1';
			yourself);
		status: 'removed';
		yourself.
	methodTwo := GtLMethodRemovalResult new
		removedMethod: (GtLMethodWithSource new
			methodReference: (GtLMethodReference
				className: 'SampleClass'
				selector: 'method2'
				classSide: true);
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
									at: 'methodReference'
										put: 'SampleClass>>#method1';
									yourself.
								NeoJSONObject new
									at: 'status' put: 'removed';
									at: 'methodReference'
										put: 'SampleClass class>>#method2';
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
