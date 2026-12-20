Class {
	#name : #GtLToolForLepiterPageCreateExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #examples }
GtLToolForLepiterPageCreateExamples >> addedPageHasNoRemovedSnippetsTree [
	<gtExample>
	| result |
	result := self successfulPageCreate result targetObject.
	self assert: result removedSnippetTreeRoots isEmpty.
	self
		assert: ((result gtRemovedSnippetsFor: GtPhlowEmptyView new) isKindOf: GtPhlowEmptyView).
	^ result
]

{ #category : #examples }
GtLToolForLepiterPageCreateExamples >> creationSnapshotDoesNotFollowLaterChanges [
	"The snapshot describes the page as it was created: snippets added and a title changed afterwards are not in it. The Current page view shows the page as it is now, found in the database of the request"

	<gtExample>
	| result page currentPageView |
	result := self successfulPageCreate result targetObject.
	page := result newPage
			pageIn: result database
			ifPresent: [ :aPage | aPage ]
			ifMissing: [ :aProblem | nil ].
	self assert: page notNil.
	page addSnippet: (LeTextSnippet string: 'Added later').
	page title: 'Renamed later'.
	self assert: result newPage pageTitle equals: 'New Page'.
	self assert: result newPage snippets isEmpty.
	self assert: result newContentString equals: '# New Page' , String lf.
	currentPageView := result gtLivePageFor: GtPhlowEmptyView new.
	self assert: currentPageView title asString equals: 'Current page'.
	^ result
]

{ #category : #examples }
GtLToolForLepiterPageCreateExamples >> emptyDatabaseId [
	<gtExample>
	| call db logicalDB tool |
	db := LeExplicitlyAttachedLinksExamples new primaryDatabase.
	logicalDB := LeLogicalDatabase new primaryDB: db.
	tool := GtLToolForLepiterPageCreate new.
	tool database: logicalDB.
	call := self
			executeTool: tool
			withArguments: {'title' -> 'New Page'.
					'databaseId' -> ''} asDictionary.
	self
		assertMissingArgument: call result targetObject
		withArgumentName: 'databaseId'
		errorMessage: 'The argument databaseId must not be blank'.
	^ call
]

{ #category : #examples }
GtLToolForLepiterPageCreateExamples >> emptyTitle [
	<gtExample>
	| call db logicalDB tool |
	db := LeExplicitlyAttachedLinksExamples new primaryDatabase.
	logicalDB := LeLogicalDatabase new primaryDB: db.
	tool := GtLToolForLepiterPageCreate new.
	tool database: logicalDB.
	call := self
			executeTool: tool
			withArguments: {'title' -> ''.
					'databaseId' -> db uuidString} asDictionary.
	self
		assertMissingArgument: call result targetObject
		withArgumentName: 'title'
		errorMessage: 'The argument title must not be blank'.
	^ call
]

{ #category : #examples }
GtLToolForLepiterPageCreateExamples >> existingTitleIsRefused [
	"A title that a page of the database already has is refused with a message, not with the error of Lepiter"

	<gtExample>
	| call db tool |
	db := LeExplicitlyAttachedLinksExamples new primaryDatabase.
	db pageBuilder
		title: 'Existing Page';
		add.
	tool := GtLToolForLepiterPageCreate new.
	tool database: (LeLogicalDatabase new primaryDB: db).
	call := self
			executeTool: tool
			withArguments: {'title' -> 'Existing Page'.
					'databaseId' -> db uuidString} asDictionary.
	self assert: call result targetObject isGtLlmErrorDomainObject.
	self
		assert: (call result targetObject errorMessage
				beginsWith: 'A page titled ''Existing Page'' is already in').
	self
		assert: (db pagesByName select: [ :each | each title = 'Existing Page' ]) size
		equals: 1.
	^ call
]

{ #category : #examples }
GtLToolForLepiterPageCreateExamples >> missingDatabaseId [
	<gtExample>
	| call db logicalDB tool |
	db := LeExplicitlyAttachedLinksExamples new primaryDatabase.
	logicalDB := LeLogicalDatabase new primaryDB: db.
	tool := GtLToolForLepiterPageCreate new.
	tool database: logicalDB.
	call := self
		executeTool: tool
		withArguments: {
			'title' -> 'New Page'
		} asDictionary.
	self
		assertMissingRequiredProperties: call result targetObject
		withPropertyNames: #('databaseId')
		path: #(nil)
		errorMessage: 'required properties missing [databaseId]'.
	^ call
]

{ #category : #examples }
GtLToolForLepiterPageCreateExamples >> missingTitle [
	<gtExample>
	| call db logicalDB tool |
	db := LeExplicitlyAttachedLinksExamples new primaryDatabase.
	logicalDB := LeLogicalDatabase new primaryDB: db.
	tool := GtLToolForLepiterPageCreate new.
	tool database: logicalDB.
	call := self
		executeTool: tool
		withArguments: {
			'databaseId' -> db uuidString
		} asDictionary.
	self
		assertMissingRequiredProperties: call result targetObject
		withPropertyNames: #('title')
		path: #(nil)
		errorMessage: 'required properties missing [title]'.
	^ call
]

{ #category : #examples }
GtLToolForLepiterPageCreateExamples >> nilDatabaseId [
	<gtExample>
	| call db logicalDB tool |
	db := LeExplicitlyAttachedLinksExamples new primaryDatabase.
	logicalDB := LeLogicalDatabase new primaryDB: db.
	tool := GtLToolForLepiterPageCreate new.
	tool database: logicalDB.
	call := self
		executeTool: tool
		withArguments: {
			'title' -> 'New Page'.
			'databaseId' -> nil
		} asDictionary.
	self
		assertJSONSchemaValidationError: call result targetObject
		withPath: #('databaseId')
		errorMessage: '@[databaseId] string expected'.
	^ call
]

{ #category : #examples }
GtLToolForLepiterPageCreateExamples >> nilTitle [
	<gtExample>
	| call db logicalDB tool |
	db := LeExplicitlyAttachedLinksExamples new primaryDatabase.
	logicalDB := LeLogicalDatabase new primaryDB: db.
	tool := GtLToolForLepiterPageCreate new.
	tool database: logicalDB.
	call := self
		executeTool: tool
		withArguments: {
			'title' -> nil.
			'databaseId' -> db uuidString
		} asDictionary.
	self
		assertJSONSchemaValidationError: call result targetObject
		withPath: #('title')
		errorMessage: '@[title] string expected'.
	^ call
]

{ #category : #examples }
GtLToolForLepiterPageCreateExamples >> responseKeys [
	"The response names the page with the same keys as the other Lepiter tools: databaseId, pageUid and pageTitle"

	<gtExample>
	| call json |
	call := self successfulPageCreate.
	json := self jsonOf: call.
	self
		assert: json keys asSortedCollection asArray
		equals: #('databaseId' 'pageTitle' 'pageUid' 'status').
	self assert: (json at: 'pageTitle') equals: 'New Page'.
	self assert: (json at: 'status') equals: 'created'.
	^ json
]

{ #category : #examples }
GtLToolForLepiterPageCreateExamples >> successfulPageCreate [
	"The tool answers the addition result of the page, from a snapshot taken just after the creation, with the database the tool was given"

	<gtExample>
	| call db logicalDB tool pageUid page result |
	db := LeExplicitlyAttachedLinksExamples new primaryDatabase.
	logicalDB := LeLogicalDatabase new primaryDB: db.
	tool := GtLToolForLepiterPageCreate new.
	tool database: logicalDB.
	call := self
			executeTool: tool
			withArguments: {'title' -> 'New Page'.
					'databaseId' -> db uuidString} asDictionary.
	result := call result targetObject.
	self assert: result class equals: GtLLepiterPageAdditionResult.
	self assert: result status equals: 'created'.
	self assert: result databaseId equals: db uuidString.
	pageUid := result pageUid.
	page := logicalDB pageWithID: (UUID fromString36: pageUid) ifAbsent: [ nil ].
	self assert: page notNil.
	self assert: page title equals: 'New Page'.
	self assert: page children isEmpty.

	self assert: result pageTitle equals: 'New Page'.
	self assert: result llmChangeKind equals: 'added page'.
	self assert: result isLepiterChangeResult.
	self assert: result allResults equals: {result}.
	self assert: result database == logicalDB.
	self assert: result newPage snippets isEmpty.
	self assert: result oldContentString equals: ''.
	self assert: result newContentString equals: '# New Page' , String lf.
	self assert: result llmChangeTarget equals: 'page New Page (' , pageUid , ')'.
	self assert: result asDiffElement notNil.
	^ call
]

{ #category : #examples }
GtLToolForLepiterPageCreateExamples >> toolOnTheLogicalDatabaseRecordsNoDatabase [
	"A tool given no database uses the logical database: its results record none, so that their views look in the logical database of the time they are opened"

	<gtExample>
	| result |
	result := self successfulPageCreate result targetObject.
	GtLToolForLepiterPageCreate new recordDatabaseIn: result.
	self assert: result database isNil.
	self
		assert: result lookupDatabase
		equals: LeDatabasesRegistry defaultLogicalDatabase.
	^ result
]

{ #category : #examples }
GtLToolForLepiterPageCreateExamples >> unknownDatabaseIsReported [
	<gtExample>
	| call tool |
	tool := GtLToolForLepiterPageCreate new.
	tool
		database: (LeLogicalDatabase new
				primaryDB: LeExplicitlyAttachedLinksExamples new primaryDatabase).
	call := self
			executeTool: tool
			withArguments: {'title' -> 'New Page'.
					'databaseId' -> 'missing-uuid-42'} asDictionary.
	self assert: call result targetObject isGtLlmErrorDomainObject.
	self
		assert: call result targetObject errorMessage
		equals: 'Could not locate the database with id missing-uuid-42. The lepiterKnowledgeBases tool lists the databases and their ids.'.
	^ call
]
