Class {
	#name : #GtLToolForSearchFilterExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #'examples - data views' }
GtLToolForSearchFilterExamples >> searchFilterDataViewSerialization [
	<gtExample>
	<return: #GtLPrimitiveMessageDataBlock>
	| call domainObject compositeView dataBlock jsonData |
	call := self searchFilterForExampleMethods.
	domainObject := call result targetObject.
	compositeView := domainObject llmDataViewsFor: GtLDataView new.
	self assert: compositeView dataViews size equals: 1.
	
	dataBlock := compositeView serializeToLlmPrimiteData.
	self assertDataBlockHasOnlyJsonData: dataBlock.
	
	jsonData := dataBlock llmJsonData.
	self assert: (jsonData at: 'query') equals: 'GtLToolForSearchFilterExamples gtMethodsInClass & #gtExample gtPragmas'.
	self assert: (jsonData at: 'itemsAsPrintStrings') isNotEmpty.
	self assert: ((jsonData at: 'itemsAsPrintStrings') anySatisfy: [ :item | 
		item includesSubstring: 'searchFilterForExampleMethods' ]).
	
	^ dataBlock
]

{ #category : #examples }
GtLToolForSearchFilterExamples >> searchFilterForExampleMethods [
	<gtExample>
	| call targetObject |
	call := self
		executeTool: GtLToolForSearchFilter new
		withArguments: {
			'query' -> 'GtLToolForSearchFilterExamples gtMethodsInClass & #gtExample gtPragmas'
		} asDictionary.
	targetObject := call result targetObject.
	self assert: (targetObject isKindOf: GtLSearchFilterDomainObject).
	self assert: targetObject isGtLlmErrorDomainObject not.
	self assert: targetObject items isNotEmpty.
	self assert: (targetObject items anySatisfy: [ :eachMethod |
		eachMethod methodClass = GtLToolForSearchFilterExamples
			and: [ eachMethod selector = #searchFilterForExampleMethods ] ]).
	^ call
]

{ #category : #examples }
GtLToolForSearchFilterExamples >> searchFilterWithError [
	<gtExample>
	| call targetObject |
	call := self
		executeTool: GtLToolForSearchFilter new
		withArguments: {
			'query' -> 'self error: ''boom'''
		} asDictionary.
	targetObject := call result targetObject.
	self assert: targetObject isGtLlmErrorDomainObject.
	self assert: (targetObject description beginsWith: 'There was an error when evaluating the query: ').
	self assert: (targetObject description includesSubstring: 'boom').
	^ call
]

{ #category : #examples }
GtLToolForSearchFilterExamples >> searchFilterWithMissingQuery [
	<gtExample>
	| call |
	call := self
		executeTool: GtLToolForSearchFilter new
		withArguments: Dictionary new.
	self
		assertMissingRequiredProperties: call result targetObject
		withPropertyNames: #('query')
		path: #(nil)
		errorMessage: 'required properties missing [query]'.
	^ call
]
