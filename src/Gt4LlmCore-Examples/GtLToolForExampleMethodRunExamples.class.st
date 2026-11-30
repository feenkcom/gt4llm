"
Examples for GtLMagritteToolForExampleMethodRun.
"
Class {
	#name : #GtLToolForExampleMethodRunExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#instVars : [
		'theDatabase'
	],
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #private }
GtLToolForExampleMethodRunExamples >> ensureLepiterPageForObject: anObject withSnippetCode: aString [
	| page snippet |
	self gtDo: [ ] gemstoneDo: [ ^ self ].
	page := LePage pharoClassName: anObject class name.
	snippet := LePharoSnippet new.
	snippet code: aString.
	page addSnippet: snippet.
	self theDatabase addPage: page.
	self assert: page children size equals: 1
]

{ #category : #examples }
GtLToolForExampleMethodRunExamples >> exampleRunError [
	<gtExample>
	| tool call targetObject |
	tool := GtLToolForExampleMethodRun new.
	call := self
		executeTool: tool
		withArguments: {
			'exampleReference' -> 'GtLExampleRunDummyExamples>>#errorExample'
			} asDictionary
		inContext: (GtLToolExecutionContext new 
			lepiterDatabase: self theDatabase).
	targetObject := call result targetObject.
	self assert: (targetObject isKindOf: GtLExampleWithResult).
	self assert: targetObject isErrorResult.
	self assert: targetObject playgroundPageReference isNil.
	^ call
]

{ #category : #examples }
GtLToolForExampleMethodRunExamples >> exampleRunFailure [
	<gtExample>
	| tool call targetObject |
	tool := GtLToolForExampleMethodRun new.
	call := self
		executeTool: tool
		withArguments: {
			'exampleReference' -> 'GtLExampleRunDummyExamples>>#failingExample'
			} asDictionary
		inContext: (GtLToolExecutionContext new 
			lepiterDatabase: self theDatabase).
	targetObject := call result targetObject.
	self assert: (targetObject isKindOf: GtLExampleWithResult).
	self assert: targetObject isFailureResult.
	self assert: targetObject playgroundPageReference isNil.
	^ call
]

{ #category : #examples }
GtLToolForExampleMethodRunExamples >> exampleRunForInvalidReference [
	<gtExample>
	| call |
	call := self
			executeTool: GtLToolForExampleMethodRun new
			withArguments: {'exampleReference' -> 'GtTMoneyExamples'} asDictionary.
	self
		assertArgumentsError: call result targetObject
		errorMessage: '@[exampleReference] "GtTMoneyExamples" is not an example reference: >> is missing. Expected: '
				, (GtLStringEncodedValueParseError expectedFormDescriptionOf: GtLExampleReference).
	^ call
]

{ #category : #examples }
GtLToolForExampleMethodRunExamples >> exampleRunForMissingExample [
	<gtExample>
	| call |
	call := self
			executeTool: GtLToolForExampleMethodRun new
			withArguments: Dictionary new.
	self
		assertMissingRequiredProperties: call result targetObject
		withPropertyNames: #('exampleReference')
		path: #(nil)
		errorMessage: 'required properties missing [exampleReference]'.
	^ call
]

{ #category : #examples }
GtLToolForExampleMethodRunExamples >> exampleRunForNonExampleMethod [
	<gtExample>
	| call targetObject |
	call := self
		executeTool: GtLToolForExampleMethodRun new
		withArguments: {
			'exampleReference' -> 'GtLExampleRunDummyExamples>>#regularMethod'
		} asDictionary.
	targetObject := call result targetObject.
	self assert: (targetObject isKindOf: GtLMethodIsNotExampleDomainObject).
	self assert: targetObject method name equals: 'GtLExampleRunDummyExamples>>#regularMethod'.
	^ call
]

{ #category : #examples }
GtLToolForExampleMethodRunExamples >> exampleRunForUnknownClass [
	<gtExample>
	| call |
	call := self
		executeTool: GtLToolForExampleMethodRun new
		withArguments: {
			'exampleReference' -> 'NonExistentClassXYZ123>>#someMethod'
		} asDictionary.
	self
		assertMissingObject: call result targetObject
		withObjectName: 'NonExistentClassXYZ123'
		errorMessage: 'NonExistentClassXYZ123 is not found'.
	^ call
]

{ #category : #examples }
GtLToolForExampleMethodRunExamples >> exampleRunForUnknownMethod [
	<gtExample>
	| call |
	call := self
		executeTool: GtLToolForExampleMethodRun new
		withArguments: {
			'exampleReference' -> 'GtTMoneyExamples>>#nonExistentMethodXYZ123'
		} asDictionary.
	self
		assertMissingObject: call result targetObject
		withObjectName: 'GtTMoneyExamples>>#nonExistentMethodXYZ123'
		errorMessage: 'GtTMoneyExamples>>#nonExistentMethodXYZ123 is not found'.
	^ call
]

{ #category : #examples }
GtLToolForExampleMethodRunExamples >> exampleRunOfInheritedExample [
	"Example methods are often inherited: the example is looked up from the named class"

	<gtExample>
	| call targetObject |
	call := self
			executeTool: GtLToolForExampleMethodRun new
			withArguments: {'exampleReference' -> 'GtLTextFileExamples>>#fromFileReferenceForPdf'} asDictionary.
	targetObject := call result targetObject.
	self assert: (targetObject isKindOf: GtLExampleWithResult).
	self
		assert: targetObject exampleReference signatureString
		equals: 'GtLTextFileExamples>>#fromFileReferenceForPdf'.
	self
		assert: targetObject definingMethodReference signatureString
		equals: 'GtLFileReferenceExamples>>#fromFileReferenceForPdf'.
	^ call
]

{ #category : #examples }
GtLToolForExampleMethodRunExamples >> exampleRunSerializesForMcp [
	<gtExample>
	| call data |
	call := self exampleRunSuccessStoresObjectId.
	data := NeoJSONReader fromString:
		(GtMagritteJSONDataExporter forObject: call result targetObject) exportObjectAsJsonString.
	self assert: (data at: 'statusText') equals: 'success'.
	self assert: (data at: 'exampleReference') equals: 'GtLExampleRunDummyExamples>>#successfulExample'.
	self assert: (data at: 'objectId') isString.
	self assert: ((data at: 'result') at: 'objectId') equals: (data at: 'objectId').
	self assert: (((data at: 'result') at: 'objectValue') at: 'objectPrintString') equals: '42'.
	^ call
]

{ #category : #examples }
GtLToolForExampleMethodRunExamples >> exampleRunSuccess [
	<gtExample>
	| tool call targetObject resultObject |
	resultObject := GtLExampleRunDummyExamples new successfulExample.
	self
		ensureLepiterPageForObject: resultObject
		withSnippetCode: 'GtLExampleRunDummyExamples new successfulExample'.
	tool := GtLToolForExampleMethodRun new.
	call := self
			executeTool: tool
			withArguments: {'exampleReference'
						-> 'GtLExampleRunDummyExamples>>#successfulExample'} asDictionary
			inContext: (GtLToolExecutionContext new lepiterDatabase: self theDatabase).
	targetObject := call result targetObject.
	self assert: (targetObject isKindOf: GtLExampleWithResult).
	self assert: targetObject isSuccessResult.
	self assert: targetObject objectId isNil.
	self
		gtDo: [ self assert: targetObject playgroundPageReference notNil.
			self
				assert: targetObject playgroundPageReference databaseId
				equals: self theDatabase primaryDB uuidString.
			self
				assert: targetObject playgroundPageReference pageUid
				equals: self theDatabase pages first uid asString36 ]
		gemstoneDo: [ self assert: targetObject playgroundPageReference isNil ].
	^ call
]

{ #category : #examples }
GtLToolForExampleMethodRunExamples >> exampleRunSuccessStoresObjectId [
	<gtExample>
	| objectStorage tool call targetObject objectId storedObject resultObject |
	resultObject := GtLExampleRunDummyExamples new successfulExample.
	self
		ensureLepiterPageForObject: resultObject
		withSnippetCode: 'GtLExampleRunDummyExamples new successfulExample'.
	objectStorage := GtLObjectStorage new.
	tool := GtLToolForExampleMethodRun new.
	call := self
			executeTool: tool
			withArguments: {'exampleReference'
						-> 'GtLExampleRunDummyExamples>>#successfulExample'} asDictionary
			inContext: (GtLToolExecutionContext new
					objectStorage: objectStorage;
					lepiterDatabase: self theDatabase).
	targetObject := call result targetObject.
	self assert: (targetObject isKindOf: GtLExampleWithResult).
	self assert: targetObject isSuccessResult.
	self
		gtDo: [ self assert: targetObject playgroundPageReference notNil.
			self
				assert: targetObject playgroundPageReference databaseId
				equals: self theDatabase primaryDB uuidString.
			self
				assert: targetObject playgroundPageReference pageUid
				equals: self theDatabase pages first uid asString36 ]
		gemstoneDo: [ self assert: targetObject playgroundPageReference isNil ].
	objectId := targetObject objectId.
	self assert: objectId isString.
	self assert: (objectStorage objectAt: objectId) equals: 42.
	storedObject := objectStorage storedObjectAt: objectId.
	self
		assert: storedObject reason class
		equals: GtLStoredObjectExampleMethodReason.
	self
		assert: storedObject reason asReasonString
		equals: 'GtLExampleRunDummyExamples>>#successfulExample'.
	^ call
]

{ #category : #accessing }
GtLToolForExampleMethodRunExamples >> theDatabase [
	self gtDo: [ ] gemstoneDo: [ ^ nil ].
	^ theDatabase ifNil: [
		| db |
		db := LeExplicitlyAttachedLinksExamples new emptyDatabase.
		theDatabase := LeLogicalDatabase new primaryDB: db ]
]
