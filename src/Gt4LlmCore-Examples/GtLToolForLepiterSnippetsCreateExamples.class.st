Class {
	#name : #GtLToolForLepiterSnippetsCreateExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#instVars : [
		'logicalDatabase'
	],
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> absentArgumentIsReportedAsMissing [
	"An argument that is not given at all, which only a call that skips the JSON schema can make, is reported as missing rather than blank"

	<gtExample>
	| aProblem |
	aProblem := self toolOnLogicalDatabase
			missingArgumentAmong: #('pageUid' 'snippetText')
			inArguments: {'pageUid' -> 'somePageUid'} asDictionary.
	self
		assertMissingArgument: aProblem
		withArgumentName: 'snippetText'
		errorMessage: 'Missing argument called snippetText'.
	^ aProblem
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> allSnippetsWithErrors [
	<gtExample>
	"Creates multiple snippets where all fail with different errors"
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.
	
	call := self
		executeTool: tool
		withArguments: {
			'snippets' -> {
				Dictionary new
					at: 'TextSnippet'
					put: (Dictionary new
						at: 'pageUid' put: page uidString;
						at: 'snippetText' put: '';
						yourself);
					yourself.
				Dictionary new
					at: 'PharoSnippet'
					put: (Dictionary new
						at: 'pageUid' put: page uidString;
						at: 'pharoCode' put: '';
						yourself);
					yourself.
				Dictionary new
					at: 'PythonSnippet'
					put: (Dictionary new
						at: 'pageUid' put: page uidString;
						at: 'pythonCode' put: '';
						yourself);
					yourself.
				Dictionary new
					at: 'ShellSnippet'
					put: (Dictionary new
						at: 'pageUid' put: page uidString;
						at: 'shellCode' put: '';
						yourself);
					yourself
			}
		} asDictionary.
	targetObject := call result targetObject.
	
	self assert: targetObject snippets size equals: 4.
	self assert: (targetObject snippets allSatisfy: [ :each | each isKindOf: GtLMissingArgumentDomainObject ]).
	
	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> ambiguousPageIdIsRefused [
	"A page id that is in two databases (a page copied by hand) is refused, naming the databases. With the databaseId, the snippet is created in that database"
	<gtExample>
	| databases pageUid newLogicalDatabase tool arguments call result secondPage |
	
	databases := #('one' 'two')
			collect: [ :aName | 
				| aFolder aStore |
				aFolder := FileSystem memory / aName.
				aFolder ensureCreateDirectory.
				aStore := LeLocalStoreLoad current.
				aStore localRoot: aFolder.
				aStore loadAndMonitorFrom: aFolder ].
	[ pageUid := UUID new.
	databases
		do: [ :aDatabase | 
			aDatabase
				addPage: ((LePage named: 'Copied page')
						basicUid: pageUid;
						yourself) ].
	newLogicalDatabase := LeLogicalDatabase new
			primaryDB: databases first;
			addDB: databases second;
			yourself.
	tool := GtLToolForLepiterSnippetsCreate new.
	tool database: newLogicalDatabase.
	arguments := Dictionary new
			at: 'pageUid' put: pageUid asString36;
			at: 'snippetText' put: 'New snippet text';
			yourself.
	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'TextSnippet' put: arguments;
									yourself}} asDictionary.
	result := call result targetObject snippets first.
	self assert: (result isKindOf: GtLProblemDomainObject).
	self assert: (result errorMessage includesSubstring: 'is in several databases').
	self
		assert: (result errorMessage includesSubstring: databases second uuidString).
	self
		assert: (databases
				allSatisfy: [ :each | 
					(each
						pageWithID: pageUid
						ifPresent: [ :aPage | aPage children size ]
						ifAbsent: [ -1 ]) = 0 ]).
	arguments at: 'databaseId' put: databases second uuidString.
	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'TextSnippet' put: arguments;
									yourself}} asDictionary.
	result := call result targetObject snippets first.
	self assert: result status equals: 'created'.
	self
		assert: result targetSnippetReference databaseId
		equals: databases second uuidString.
	secondPage := databases second
			pageWithID: pageUid
			ifPresent: [ :aPage | aPage ]
			ifAbsent: [ nil ].
	self assert: secondPage children size equals: 1.
	self
		assert: secondPage children first uid uidString
		equals: result targetSnippetReference snippetUid ]
		ensure: [ databases do: [ :each | each stopMonitoring ] ].
	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> codeOfOnlySpacesIsRefused [
	"Code that is only white space is refused like empty code, naming the argument of the snippet type"

	<gtExample>
	| call page |
	page := self pageInLogicalDatabase.
	call := self
			executeTool: self toolOnLogicalDatabase
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'PharoSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'pharoCode' put: '  	';
												yourself);
									yourself}} asDictionary.
	self
		assertMissingArgument: call result targetObject snippets first
		withArgumentName: 'pharoCode'
		errorMessage: 'The argument pharoCode must not be blank'.
	self assert: page children isEmpty.
	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> creationResultsRecordTheDatabaseOfTheRequest [
	"The addition result has the database the tool was given: its Current snippet view finds the new snippet there, though it is not in the logical database of the image"

	<gtExample>
	| result |
	result := self successfulTextSnippetCreate result targetObject snippets first.
	self assert: result database == self logicalDatabase.
	self
		assert: (result gtLiveSnippetFor: GtPhlowEmptyView new) title asString
		equals: 'Current snippet'.
	^ result
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> emptyExampleClassName [
	<gtExample>
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'ExampleSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'exampleClassName' put: '';
												at: 'exampleMethodName' put: 'someMethod';
												yourself);
									yourself}} asDictionary.
	targetObject := call result targetObject.

	self
		assertMissingArgument: targetObject snippets first
		withArgumentName: 'exampleClassName'
		errorMessage: 'The argument exampleClassName must not be blank'.

	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> emptyExampleMethodName [
	<gtExample>
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'ExampleSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'exampleClassName' put: 'SomeClass';
												at: 'exampleMethodName' put: '';
												yourself);
									yourself}} asDictionary.
	targetObject := call result targetObject.

	self
		assertMissingArgument: targetObject snippets first
		withArgumentName: 'exampleMethodName'
		errorMessage: 'The argument exampleMethodName must not be blank'.

	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> emptyPharoCode [
	<gtExample>
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'PharoSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'pharoCode' put: '';
												yourself);
									yourself}} asDictionary.
	targetObject := call result targetObject.

	self
		assertMissingArgument: targetObject snippets first
		withArgumentName: 'pharoCode'
		errorMessage: 'The argument pharoCode must not be blank'.

	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> emptyPythonCode [
	<gtExample>
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'PythonSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'pythonCode' put: '';
												yourself);
									yourself}} asDictionary.
	targetObject := call result targetObject.

	self
		assertMissingArgument: targetObject snippets first
		withArgumentName: 'pythonCode'
		errorMessage: 'The argument pythonCode must not be blank'.

	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> emptyShellCode [
	<gtExample>
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'ShellSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'shellCode' put: '';
												yourself);
									yourself}} asDictionary.
	targetObject := call result targetObject.

	self
		assertMissingArgument: targetObject snippets first
		withArgumentName: 'shellCode'
		errorMessage: 'The argument shellCode must not be blank'.

	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> existingPictureAttachmentIsNotCopied [
	<gtExample>
	| call pictureSnippet targetObject tool page attachmentUrl |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.
	attachmentUrl := 'attachments/already-stored-picture.png'.

	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'PictureSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'urlString' put: attachmentUrl;
												yourself);
									yourself}} asDictionary.
	targetObject := call result targetObject.
	pictureSnippet := targetObject snippets first targetSnippetReference
			snippetIn: tool database
			ifPresent: [ :aSnippet | aSnippet ]
			ifMissing: [ :aProblem | nil ].

	self assert: pictureSnippet urlString equals: attachmentUrl.

	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> logicalDatabase [
	<gtExample>
	^ logicalDatabase
		ifNil: [ | db |
			db := LeExplicitlyAttachedLinksExamples new primaryDatabase.
			logicalDatabase := LeLogicalDatabase new primaryDB: db.
			self assert: logicalDatabase primaryDB equals: db.
			logicalDatabase ]
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> missingPictureUrlString [
	<gtExample>
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'PictureSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'urlString' put: '';
												yourself);
									yourself}} asDictionary.
	targetObject := call result targetObject.

	self
		assertMissingArgument: targetObject snippets first
		withArgumentName: 'urlString'
		errorMessage: 'The argument urlString must not be blank'.

	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> missingSnippetPageUid [
	<gtExample>
	| call targetObject tool |
	tool := self toolOnLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'TextSnippet'
										put: (Dictionary new
												at: 'pageUid' put: '';
												at: 'snippetText' put: 'Updated text';
												yourself);
									yourself}} asDictionary.
	targetObject := call result targetObject.

	self
		assertMissingArgument: targetObject snippets first
		withArgumentName: 'pageUid'
		errorMessage: 'The argument pageUid must not be blank'.

	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> missingSnippetText [
	<gtExample>
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'TextSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'snippetText' put: '';
												yourself);
									yourself}} asDictionary.
	targetObject := call result targetObject.

	self
		assertMissingArgument: targetObject snippets first
		withArgumentName: 'snippetText'
		errorMessage: 'The argument snippetText must not be blank'.

	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> missingSnippets [
	<gtExample>
	| call |
	call := self
			executeTool: GtLToolForLepiterSnippetsCreate new
			withArguments: Dictionary new.
	self
		assertMissingRequiredProperties: call result targetObject
		withPropertyNames: #('snippets')
		path: #(nil)
		errorMessage: 'required properties missing [snippets]'.
	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> mixedSuccessAndErrorSnippets [
	"Creates multiple snippets where some succeed and some fail due to empty content"

	<gtExample>
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'TextSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'snippetText' put: 'Valid text';
												yourself);
									yourself.
								Dictionary new
									at: 'PharoSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'pharoCode' put: '';
												yourself);
									yourself.
								Dictionary new
									at: 'PythonSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'pythonCode' put: 'print(1)';
												yourself);
									yourself}} asDictionary.
	targetObject := call result targetObject.

	self assert: targetObject snippets size equals: 3.
	self assert: targetObject snippets first status equals: 'created'.
	self assert: targetObject snippets second missingArgument equals: 'pharoCode'.
	self assert: targetObject snippets third status equals: 'created'.

	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> multipleSnippetsWithDifferentErrors [
	"Creates multiple snippets with different types of errors"

	<gtExample>
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'TextSnippet'
										put: (Dictionary new
												at: 'pageUid' put: '';
												at: 'snippetText' put: 'Text with empty pageUid';
												yourself);
									yourself.
								Dictionary new
									at: 'PharoSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'pharoCode' put: '';
												yourself);
									yourself.
								Dictionary new
									at: 'ExampleSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'exampleClassName' put: '';
												at: 'exampleMethodName' put: 'someMethod';
												yourself);
									yourself}} asDictionary.
	targetObject := call result targetObject.

	self assert: targetObject snippets size equals: 3.
	self assert: targetObject snippets first missingArgument equals: 'pageUid'.
	self assert: targetObject snippets second missingArgument equals: 'pharoCode'.
	self
		assert: targetObject snippets third missingArgument
		equals: 'exampleClassName'.

	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> nilPageUidInTextSnippet [
	<gtExample>
	"Test that a null pageUid is caught by JSON schema validation."
	| call targetObject tool |
	tool := self toolOnLogicalDatabase.
	
	call := self
		executeTool: tool
		withArguments: {
			'snippets' -> {
				Dictionary new
					at: 'TextSnippet'
					put: (Dictionary new
						at: 'pageUid' put: nil;
						at: 'snippetText' put: 'Some text';
						yourself);
					yourself
			}
		} asDictionary.
	targetObject := call result targetObject.
	
	"JSON schema validation returns an error for null in string slot"
	self assert: (targetObject isKindOf: GtLJSONSchemaValidationErrorDomainObject).
	
	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> nilSnippetTextInTextSnippet [
	<gtExample>
	"Test that a null snippetText is caught by JSON schema validation."
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.
	
	call := self
		executeTool: tool
		withArguments: {
			'snippets' -> {
				Dictionary new
					at: 'TextSnippet'
					put: (Dictionary new
						at: 'pageUid' put: page uidString;
						at: 'snippetText' put: nil;
						yourself);
					yourself
			}
		} asDictionary.
	targetObject := call result targetObject.
	
	"JSON schema validation returns an error for null in required string slot"
	self assert: (targetObject isKindOf: GtLJSONSchemaValidationErrorDomainObject).
	
	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> noSnippetDiffsWhenEverySnippetFailed [
	<gtExample>
	| result |
	result := self allSnippetsWithErrors result targetObject.
	self assert: result allChangeResults isEmpty.
	self
		assert: ((result gtChangesDiffListFor: GtPhlowEmptyView new) isKindOf: GtPhlowEmptyView).
	^ result
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> pageInLogicalDatabase [
	<gtExample>
	| logicalDB page |
	logicalDB := self logicalDatabase.
	page := logicalDB primaryDB pageBuilder title: 'Snippet Page'; add.
	self assert: page isNotNil.
	^ page
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> successfulAllSnippetTypesCreate [
	<gtExample>
	"Creates all supported snippet types including ExampleSnippet and PictureSnippet"
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
		executeTool: tool
		withArguments: {
			'snippets' -> {
				Dictionary new
					at: 'TextSnippet'
					put: (Dictionary new
						at: 'pageUid' put: page uidString;
						at: 'snippetText' put: 'Text snippet';
						yourself);
					yourself.
				Dictionary new
					at: 'PharoSnippet'
					put: (Dictionary new
						at: 'pageUid' put: page uidString;
						at: 'pharoCode' put: 'Object new';
						yourself);
					yourself.
				Dictionary new
					at: 'PythonSnippet'
					put: (Dictionary new
						at: 'pageUid' put: page uidString;
						at: 'pythonCode' put: 'import os';
						yourself);
					yourself.
				Dictionary new
					at: 'ShellSnippet'
					put: (Dictionary new
						at: 'pageUid' put: page uidString;
						at: 'shellCode' put: 'pwd';
						yourself);
					yourself.
				Dictionary new
					at: 'ExampleSnippet'
					put: (Dictionary new
						at: 'pageUid' put: page uidString;
						at: 'exampleClassName' put: self class name;
						at: 'exampleMethodName' put: 'successfulSnippetCreate';
						yourself);
					yourself.
				Dictionary new
					at: 'PictureSnippet'
					put: (Dictionary new
						at: 'pageUid' put: page uidString;
						at: 'urlString' put: 'https://example.com/picture.png';
						at: 'caption' put: 'Picture snippet';
						at: 'previewHeight' put: 200;
						yourself);
					yourself
			}
		} asDictionary.
	targetObject := call result targetObject.

	self assert: targetObject snippets size equals: 6.
	self assert: (targetObject snippets allSatisfy: [ :each | each status = 'created' ]).

	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> successfulExampleSnippetCreate [
	<gtExample>
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'ExampleSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'exampleClassName' put: self class name;
												at: 'exampleMethodName' put: 'successfulSnippetCreate';
												yourself);
									yourself}} asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLLepiterSnippetsChangeResult).

	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> successfulMultipleSnippetTypesCreate [
	<gtExample>
	"Creates multiple snippets of different types: Text, Pharo, Python, Shell"
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.
	
	call := self
		executeTool: tool
		withArguments: {
			'snippets' -> {
				Dictionary new
					at: 'TextSnippet'
					put: (Dictionary new
						at: 'pageUid' put: page uidString;
						at: 'snippetText' put: 'Introduction text';
						yourself);
					yourself.
				Dictionary new
					at: 'PharoSnippet'
					put: (Dictionary new
						at: 'pageUid' put: page uidString;
						at: 'pharoCode' put: '1 + 2';
						yourself);
					yourself.
				Dictionary new
					at: 'PythonSnippet'
					put: (Dictionary new
						at: 'pageUid' put: page uidString;
						at: 'pythonCode' put: 'x = 42';
						yourself);
					yourself.
				Dictionary new
					at: 'ShellSnippet'
					put: (Dictionary new
						at: 'pageUid' put: page uidString;
						at: 'shellCode' put: 'ls -la';
						yourself);
					yourself
			}
		} asDictionary.
	targetObject := call result targetObject.
	
	self assert: targetObject snippets size equals: 4.
	self assert: (targetObject snippets allSatisfy: [ :each | each status = 'created' ]).
	
	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> successfulNestedSnippetCreate [
	<gtExample>
	| call targetObject childSnippets tool page parentSnippet childSnippet |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.
	parentSnippet := page snippetBuilder
			string: 'Parent snippet text';
			add.

	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'PharoSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'parentSnippetUid' put: parentSnippet uidString;
												at: 'pharoCode' put: 'Transcript show: 1';
												yourself);
									yourself}} asDictionary.
	targetObject := call result targetObject.
	self assert: (targetObject isKindOf: GtLLepiterSnippetsChangeResult).
	childSnippets := targetObject snippets.
	self assert: childSnippets size equals: 1.

	self assert: page children size equals: 1.
	self assert: parentSnippet children size equals: 1.
	childSnippet := parentSnippet children anyOne.
	self
		assert: childSnippet uidString
		equals: childSnippets anyOne targetSnippetReference snippetUid.

	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> successfulPharoSnippetCreate [
	<gtExample>
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'PharoSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'pharoCode' put: 'Transcript show: 1';
												yourself);
									yourself}} asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLLepiterSnippetsChangeResult).

	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> successfulPictureSnippetCreate [
	<gtExample>
	| call pictureSnippet targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'PictureSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'urlString' put: 'https://example.com/picture.png';
												at: 'caption' put: 'An example picture';
												at: 'previewHeight' put: 200;
												yourself);
									yourself}} asDictionary.
	targetObject := call result targetObject.

	self assert: targetObject snippets size equals: 1.
	pictureSnippet := targetObject snippets first targetSnippetReference
			snippetIn: tool database
			ifPresent: [ :aSnippet | aSnippet ]
			ifMissing: [ :aProblem | nil ].
	self assert: (pictureSnippet isKindOf: LePictureSnippet).
	self assert: pictureSnippet urlString equals: 'https://example.com/picture.png'.
	self assert: pictureSnippet caption equals: 'An example picture'.
	self assert: pictureSnippet previewHeight equals: 200.

	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> successfulPythonSnippetCreate [
	<gtExample>
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'PythonSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'pythonCode' put: 'print(1)';
												yourself);
									yourself}} asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLLepiterSnippetsChangeResult).

	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> successfulShellSnippetCreate [
	<gtExample>
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'ShellSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'shellCode' put: 'echo "Hello"';
												yourself);
									yourself}} asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLLepiterSnippetsChangeResult).

	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> successfulSnippetCreate [
	"A created snippet is added at the end of the page; the response names it by its reference only"

	<gtExample>
	| call tool page result expectedReference |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.
	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'TextSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'snippetText' put: 'New snippet text';
												yourself);
									yourself}} asDictionary.
	result := call result targetObject snippets first.
	self assert: (result isKindOf: GtLLepiterSnippetAdditionResult).
	self assert: result status equals: 'created'.
	self assert: result newSnippet snippetType equals: 'text'.
	self
		assert: page children last uid uidString
		equals: result targetSnippetReference snippetUid.
	self assert: page children last string equals: 'New snippet text'.
	expectedReference := Dictionary new
			at: 'pageUid' put: page uidString;
			at: 'snippetUid' put: result targetSnippetReference snippetUid;
			yourself.
	(GtLLepiterSnippetReference databaseIdOf: page database)
		ifNotNil: [ :anId | expectedReference at: 'databaseId' put: anId ].
	self
		assert: (self jsonOf: call)
		equals: (Dictionary new
				at: 'snippets'
					put: {Dictionary new
								at: 'status' put: 'created';
								at: 'targetSnippetReference' put: expectedReference;
								yourself};
				yourself).
	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> successfulSnippetsCreateMultiple [
	"Each requested snippet gets its own result, in order, and the snippets are added at the end of the page in that order"

	<gtExample>
	| call tool page results |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.
	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'TextSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'snippetText' put: 'Notes';
												yourself);
									yourself.
								Dictionary new
									at: 'PythonSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'pythonCode' put: 'print(2)';
												yourself);
									yourself}} asDictionary.
	results := call result targetObject snippets.
	self
		assert: (results collect: [ :each | each class ]) asArray
		equals: {GtLLepiterSnippetAdditionResult.
				GtLLepiterSnippetAdditionResult}.
	self
		assert: (results collect: [ :each | each newSnippet snippetType ]) asArray
		equals: #('text' 'python').
	self
		assert: (results collect: [ :each | each newSnippet contentString ]) asArray
		equals: #('Notes' 'print(2)').
	self
		assert: ((page children asArray last: 2) collect: [ :each | each uid uidString ])
		equals: (results collect: [ :each | each targetSnippetReference snippetUid ]) asArray.
	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> successfulTextSnippetCreate [
	<gtExample>
	| call targetObject tool page |
	tool := self toolOnLogicalDatabase.
	page := self pageInLogicalDatabase.

	call := self
			executeTool: tool
			withArguments: {'snippets'
						-> {Dictionary new
									at: 'TextSnippet'
										put: (Dictionary new
												at: 'pageUid' put: page uidString;
												at: 'snippetText' put: 'New snippet text';
												yourself);
									yourself}} asDictionary.
	targetObject := call result targetObject.

	self assert: (targetObject isKindOf: GtLLepiterSnippetsChangeResult).

	^ call
]

{ #category : #examples }
GtLToolForLepiterSnippetsCreateExamples >> toolOnLogicalDatabase [
	<gtExample>
	| tool logicalDB |
	logicalDB := self logicalDatabase.
	tool := GtLToolForLepiterSnippetsCreate new.
	tool database: logicalDB.
	self assert: tool database equals: logicalDB.
	^ tool
]
