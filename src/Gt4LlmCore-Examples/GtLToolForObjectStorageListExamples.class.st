Class {
	#name : #GtLToolForObjectStorageListExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #examples }
GtLToolForObjectStorageListExamples >> invoiceStorage [
	"A storage with invoices in collections, a string, an example result and a number whose code mentions invoices"

	<gtExample>
	| storage |
	storage := GtLObjectStorage new.
	storage
		addNewObject: (Dictionary new
				at: #number put: 'invoice-1';
				at: #total put: 120;
				yourself)
		reason: (self
				reasonForCode: 'Dictionary new at: #number put: ''invoice-1''; at: #total put: 120; yourself').
	storage
		addNewObject: (OrderedCollection with: 'invoice-2' with: 'invoice-3')
		reason: (self reasonForCode: 'OrderedCollection with: ''invoice-2'' with: ''invoice-3''').
	storage
		addNewObject: #('invoice-4')
		reason: (GtLStoredObjectExampleMethodReason
				toolCall: GtLFunctionToolCall new
				exampleReference: nil).
	storage addNewObject: 'invoice-5' reason: (self reasonForCode: '''invoice-5''').
	storage addNewObject: 42 reason: (self reasonForCode: 'invoices size').
	self assert: storage size equals: 5.
	^ storage
]

{ #category : #examples }
GtLToolForObjectStorageListExamples >> listEmptyObjectStorage [
	<gtExample>
	| objectStorage call targetObject |
	objectStorage := GtLObjectStorage new.
	call := self
			executeTool: GtLToolForObjectStorageList new
			withArguments: Dictionary new
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	targetObject := call result targetObject.
	self assert: (targetObject isKindOf: GtLObjectStorageListPage).
	self assert: targetObject items isEmpty.
	self assert: targetObject isLastPage.
	self assert: objectStorage size equals: 0.
	^ call
]

{ #category : #examples }
GtLToolForObjectStorageListExamples >> listObjectsWithStorage [
	<gtExample>
	| objectStorage call targetObject oneItem twoItem |
	objectStorage := GtLObjectStorage new.
	objectStorage
		addNewObject: 'One'
		reason: (GtLStoredObjectStringReason text: 'first string').
	objectStorage
		addNewObject: 2
		reason: (GtLStoredObjectStringReason text: 'second number').
	call := self
			executeTool: GtLToolForObjectStorageList new
			withArguments: Dictionary new
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	targetObject := call result targetObject.
	self assert: (targetObject isKindOf: GtLObjectStorageListPage).
	self
		assert: (targetObject items collect: #objectValueString) asArray
		equals: #('2' '''One''').
	oneItem := targetObject items
			detect: [ :each | each objectValueString = '''One''' ].
	twoItem := targetObject items detect: [ :each | each objectValueString = '2' ].
	self assert: oneItem reasonString equals: 'first string'.
	self assert: twoItem reasonString equals: 'second number'.
	^ call
]

{ #category : #examples }
GtLToolForObjectStorageListExamples >> listObjectsWithoutStorage [
	<gtExample>
	| call |
	call := self
		executeTool: GtLToolForObjectStorageList new
		withArguments: Dictionary new.
	self
		assertMissingInformation: call result targetObject
		withModelName: 'objectStorage'
		errorMessage: 'Missing objectStorage'.
	^ call
]

{ #category : #examples }
GtLToolForObjectStorageListExamples >> listWithSeveralConditionsAndOutputSettings [
	"Calls listObjectStorage with JSON arguments as an agent sends them: the collections that print with invoice, except example results, two per page, with values cut at 30 characters. Edit the JSON to explore other filters and settings; the page shows the filter as it was read"

	<gtExample>
	| storage arguments page |
	storage := self invoiceStorage.
	arguments := STONJSON
			fromString: '{
	"filter": {"operator": "and", "conditions": [
		{"type": "objectClassIs", "parameters": {"className": "Collection", "includeSubclasses": true}},
		{"type": "printStringContains", "parameters": {"substring": "invoice"}},
		{"type": "reasonKindIs", "parameters": {"kind": "example"}, "negate": true}]},
	"includeIterators": false,
	"pageSize": 2,
	"outputSettings": {"objectValueStringLimit": 30, "reasonStringLimit": 40, "totalStringLimit": 1000}}'.
	page := (self
			executeTool: GtLToolForObjectStorageList new
			withArguments: arguments
			inContext: (GtLToolExecutionContext new objectStorage: storage)) result
			targetObject.
	self assert: (page isKindOf: GtLObjectStorageListPage).
	self
		assert: ((page filter at: 'conditions') collect: [ :each | each at: 'type' ]) asArray
		equals: #('objectClassIs' 'printStringContains' 'reasonKindIs').
	self assert: ((page filter at: 'conditions') last at: 'negate').
	self assert: page totalCount equals: 3.
	self
		assert: (page items collect: #objectValueString) asArray
		equals: #('''invoice-5''' 'an OrderedCollection(''invo[..]').
	self assert: page nextOffset equals: 2.
	self
		assert: (storage
				storedObjectAt: page iteratorId
				ifPresent: [ :each | true ]
				ifAbsent: [ false ]).
	^ page
]

{ #category : #fixtures }
GtLToolForObjectStorageListExamples >> reasonForCode: aString [
	^ GtLStoredObjectCodeExecutionReason
		toolCall: (GtLFunctionToolCall new
				arguments: {'code' -> aString} asDictionary;
				yourself)
]
