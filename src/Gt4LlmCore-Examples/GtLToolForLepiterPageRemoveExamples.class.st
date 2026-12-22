Class {
	#name : #GtLToolForLepiterPageRemoveExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#category : #'Gt4LlmCore-Examples-Tools'
}

{ #category : #private }
GtLToolForLepiterPageRemoveExamples >> callRemovingPage: aPage with: aLogicalDatabase [
	| tool |
	tool := GtLToolForLepiterPageRemove new.
	tool database: aLogicalDatabase.
	^ self
		executeTool: tool
		withArguments: {'databaseId' -> aPage database uuidString.
				'pageUid' -> aPage uidString} asDictionary
]

{ #category : #examples }
GtLToolForLepiterPageRemoveExamples >> emptyDatabaseId [
	<gtExample>
	| call logicalDB tool |
	logicalDB := LeLogicalDatabase new.
	tool := GtLToolForLepiterPageRemove new.
	tool database: logicalDB.
	call := self
			executeTool: tool
			withArguments: {'pageUid' -> UUID new asString36.
					'databaseId' -> ''} asDictionary.
	self
		assertMissingArgument: call result targetObject
		withArgumentName: 'databaseId'
		errorMessage: 'The argument databaseId must not be blank'.
	^ call
]

{ #category : #examples }
GtLToolForLepiterPageRemoveExamples >> emptyPageUid [
	<gtExample>
	| call db logicalDB tool |
	db := LeExplicitlyAttachedLinksExamples new primaryDatabase.
	logicalDB := LeLogicalDatabase new primaryDB: db.
	tool := GtLToolForLepiterPageRemove new.
	tool database: logicalDB.
	call := self
			executeTool: tool
			withArguments: {'pageUid' -> ''.
					'databaseId' -> db uuidString} asDictionary.
	self
		assertMissingArgument: call result targetObject
		withArgumentName: 'pageUid'
		errorMessage: 'The argument pageUid must not be blank'.
	^ call
]

{ #category : #examples }
GtLToolForLepiterPageRemoveExamples >> missingDatabaseId [
	<gtExample>
	| call logicalDB tool |
	logicalDB := LeLogicalDatabase new.
	tool := GtLToolForLepiterPageRemove new.
	tool database: logicalDB.
	call := self
		executeTool: tool
		withArguments: {
			'pageUid' -> UUID new asString36
		} asDictionary.
	self
		assertMissingRequiredProperties: call result targetObject
		withPropertyNames: #('databaseId')
		path: #(nil)
		errorMessage: 'required properties missing [databaseId]'.
	^ call
]

{ #category : #examples }
GtLToolForLepiterPageRemoveExamples >> missingPageUid [
	<gtExample>
	| call logicalDB db tool |
	db := LeExplicitlyAttachedLinksExamples new primaryDatabase.
	logicalDB := LeLogicalDatabase new primaryDB: db.
	tool := GtLToolForLepiterPageRemove new.
	tool database: logicalDB.
	call := self
		executeTool: tool
		withArguments: {
			'databaseId' -> db uuidString
		} asDictionary.
	self
		assertMissingRequiredProperties: call result targetObject
		withPropertyNames: #('pageUid')
		path: #(nil)
		errorMessage: 'required properties missing [pageUid]'.
	^ call
]

{ #category : #examples }
GtLToolForLepiterPageRemoveExamples >> nilDatabaseId [
	<gtExample>
	| call logicalDB tool |
	logicalDB := LeLogicalDatabase new.
	tool := GtLToolForLepiterPageRemove new.
	tool database: logicalDB.
	call := self
		executeTool: tool
		withArguments: {
			'pageUid' -> UUID new asString36.
			'databaseId' -> nil
		} asDictionary.
	self
		assertJSONSchemaValidationError: call result targetObject
		withPath: #('databaseId')
		errorMessage: '@[databaseId] string expected'.
	^ call
]

{ #category : #examples }
GtLToolForLepiterPageRemoveExamples >> nilPageUid [
	<gtExample>
	| call db logicalDB tool |
	db := LeExplicitlyAttachedLinksExamples new primaryDatabase.
	logicalDB := LeLogicalDatabase new primaryDB: db.
	tool := GtLToolForLepiterPageRemove new.
	tool database: logicalDB.
	call := self
		executeTool: tool
		withArguments: {
			'pageUid' -> nil.
			'databaseId' -> db uuidString
		} asDictionary.
	self
		assertJSONSchemaValidationError: call result targetObject
		withPath: #('pageUid')
		errorMessage: '@[pageUid] string expected'.
	^ call
]

{ #category : #examples }
GtLToolForLepiterPageRemoveExamples >> pageRemoveWithTheDashedPageUid [
	"The page id can also be given in the dashed form of its UUID, as the stored page JSON shows it. The response gives it in base 36, as the other Lepiter tools do"

	<gtExample>
	| call db logicalDB page tool targetObject |
	db := LeExplicitlyAttachedLinksExamples new primaryDatabase.
	logicalDB := LeLogicalDatabase new primaryDB: db.
	page := db pageBuilder
			title: 'Page To Remove';
			add.
	tool := GtLToolForLepiterPageRemove new.
	tool database: logicalDB.
	call := self
			executeTool: tool
			withArguments: {'databaseId' -> db uuidString.
					'pageUid' -> page uid asString} asDictionary.
	targetObject := call result targetObject.
	self assert: targetObject status equals: 'removed'.
	self assert: targetObject pageUid equals: page uidString.
	self assert: (db pageWithID: page uid ifAbsent: [ nil ]) isNil.
	^ call
]

{ #category : #private }
GtLToolForLepiterPageRemoveExamples >> pageWithNestedSnippetsIn: aDatabase [
	"A page with a text snippet that has a Pharo child, which has a text child, then a second text snippet"

	| page intro code |
	page := aDatabase pageBuilder
			title: 'Page With Snippets';
			add.
	intro := LeTextSnippet string: 'Intro'.
	page addSnippet: intro.
	code := LePharoSnippet code: '3 + 4'.
	intro addSnippet: code.
	code addSnippet: (LeTextSnippet string: 'Detail').
	page addSnippet: (LeTextSnippet string: 'End').
	^ page
]

{ #category : #examples }
GtLToolForLepiterPageRemoveExamples >> removalOfAPageWithNestedSnippets [
	"The removal result has the snapshot of the page and of its snippets, and the removal results of the snippets, nested as removeLepiterSnippets answers them: the descendants of a top-level snippet, depth first, in its removedChildResults. They are all listed under the page, not on their own, and all have the database of the request"

	<gtExample>
	| db logicalDB page call result snapshot snippetResults |
	db := LeExplicitlyAttachedLinksExamples new primaryDatabase.
	logicalDB := LeLogicalDatabase new primaryDB: db.
	page := self pageWithNestedSnippetsIn: db.
	call := self callRemovingPage: page with: logicalDB.
	result := call result targetObject.

	snapshot := result removedPage.
	self assert: snapshot databaseName equals: db databaseName.
	self
		assert: (snapshot snippets collect: [ :each | each contentString ])
		equals: #('Intro' '3 + 4' 'Detail' 'End').
	self
		assert: (snapshot snippets collect: [ :each | each position ])
		equals: #(1 2 3 4).
	self
		assert: (snapshot topLevelSnippets collect: [ :each | each contentString ])
		equals: #('Intro' 'End').
	self
		assert: (snapshot childrenOf: snapshot snippets second)
		equals: {snapshot snippets third}.

	snippetResults := result removedSnippetResults.
	self
		assert: (snippetResults collect: [ :each | each removedSnippet contentString ])
		equals: #('Intro' 'End').
	self
		assert: (snippetResults first removedChildResults
				collect: [ :each | each removedSnippet contentString ])
		equals: #('3 + 4' 'Detail').
	self
		assert: (snippetResults first removedChildResults
				allSatisfy: [ :each | each removedWithSnippet = snippetResults first removedSnippet reference ]).
	self
		assert: snippetResults first removedChildSnippetUids
		equals: {snapshot snippets second snippetUid.
				snapshot snippets third snippetUid}.
	self assert: snippetResults second removedChildResults isEmpty.

	self
		assert: (result allResults collect: [ :each | each llmChangeKind ]) asArray
		equals: #('removed page' 'removed snippet' 'removed snippet' 'removed snippet' 'removed snippet').
	self
		assert: (result allResults allButFirst
				allSatisfy: [ :each | each removedWithPage == snapshot and: [ each isReportedOnItsOwn not ] ]).
	self
		assert: (result allResults allSatisfy: [ :each | each database == logicalDB ]).

	self assert: (result oldContentString beginsWith: '# Page With Snippets').
	self assert: (result oldContentString includesSubstring: '3 + 4').
	self assert: (result oldContentString includesSubstring: 'Detail').
	self assert: result newContentString equals: ''.
	self assert: result asDiffElement notNil.
	^ call
]

{ #category : #examples }
GtLToolForLepiterPageRemoveExamples >> removalSnapshotDoesNotFollowLaterChanges [
	"The removed page object stays live: changing it afterwards does not change the snapshots"

	<gtExample>
	| db page result |
	db := LeExplicitlyAttachedLinksExamples new primaryDatabase.
	page := self pageWithNestedSnippetsIn: db.
	result := (self
			callRemovingPage: page
			with: (LeLogicalDatabase new primaryDB: db)) result targetObject.
	page title: 'Renamed later'.
	page children first string: 'Edited later'.
	self assert: result removedPage pageTitle equals: 'Page With Snippets'.
	self assert: result removedPage snippets first contentString equals: 'Intro'.
	self
		assert: result removedSnippetResults first removedSnippet contentString
		equals: 'Intro'.
	self assert: (result oldContentString includesSubstring: 'Edited later') not.
	^ result
]

{ #category : #examples }
GtLToolForLepiterPageRemoveExamples >> removedSnippetsTreeOfAPage [
	"The Removed snippets view of a removed page shows its snippets as they were nested: (Intro > 3 + 4 > Detail), End. Each top-level snippet also shows its own subtree"

	<gtExample>
	| result contentsUnder intro code |
	result := self removalOfAPageWithNestedSnippets result targetObject.
	contentsUnder := [ :aResult | 
		(result removedSnippetResultsUnder: aResult)
			collect: [ :each | each removedSnippet contentString ] ].
	self
		assert: (result removedSnippetTreeRoots
				collect: [ :each | each removedSnippet contentString ])
		equals: #('Intro' 'End').
	intro := result removedSnippetTreeRoots first.
	self assert: (contentsUnder value: intro) equals: #('3 + 4').
	code := (result removedSnippetResultsUnder: intro) first.
	self assert: (contentsUnder value: code) equals: #('Detail').
	self
		assert: (contentsUnder value: result removedSnippetTreeRoots second)
		equals: #().
	self assert: intro removedSnippetTreeRoots equals: {intro}.
	self
		assert: ((intro removedSnippetResultsUnder: intro)
				collect: [ :each | each removedSnippet contentString ])
		equals: #('3 + 4').
	self
		assert: (result gtRemovedSnippetsFor: GtPhlowEmptyView new) title asString
		equals: 'Removed snippets'.
	^ result
]

{ #category : #examples }
GtLToolForLepiterPageRemoveExamples >> responseKeys [
	"The response names the page with the same keys as the other Lepiter tools: databaseId, pageUid and pageTitle"

	<gtExample>
	| call json |
	call := self successfulPageRemove.
	json := self jsonOf: call.
	self
		assert: json keys asSortedCollection asArray
		equals: #('databaseId' 'pageTitle' 'pageUid' 'status').
	self assert: (json at: 'pageTitle') equals: 'Page To Remove'.
	self assert: (json at: 'status') equals: 'removed'.
	^ json
]

{ #category : #examples }
GtLToolForLepiterPageRemoveExamples >> successfulPageRemove [
	"The tool answers the removal result of the page, from a snapshot taken just before the removal, with the database the tool was given"

	<gtExample>
	| call db logicalDB page pageUid result |
	db := LeExplicitlyAttachedLinksExamples new primaryDatabase.
	logicalDB := LeLogicalDatabase new primaryDB: db.
	page := db pageBuilder
			title: 'Page To Remove';
			add.
	pageUid := page uidString.
	call := self callRemovingPage: page with: logicalDB.
	result := call result targetObject.
	self assert: result class equals: GtLLepiterPageRemovalResult.
	self assert: result status equals: 'removed'.
	self assert: result databaseId equals: db uuidString.
	self assert: result pageUid equals: pageUid.
	self assert: result pageTitle equals: 'Page To Remove'.
	self
		assert: (db pageWithID: (UUID fromString36: pageUid) ifAbsent: [ nil ]) isNil.

	self assert: result llmChangeKind equals: 'removed page'.
	self assert: result database == logicalDB.
	self assert: result removedSnippetResults isEmpty.
	self assert: result oldContentString equals: '# Page To Remove' , String lf.
	self assert: result newContentString equals: ''.
	self
		assert: ((result gtLivePageFor: GtPhlowEmptyView new) isKindOf: GtPhlowEmptyView).
	^ call
]

{ #category : #examples }
GtLToolForLepiterPageRemoveExamples >> unknownPageIsReported [
	<gtExample>
	| call db tool unknownUid |
	db := LeExplicitlyAttachedLinksExamples new primaryDatabase.
	tool := GtLToolForLepiterPageRemove new.
	tool database: (LeLogicalDatabase new primaryDB: db).
	unknownUid := UUID new asString36.
	call := self
			executeTool: tool
			withArguments: {'databaseId' -> db uuidString.
					'pageUid' -> unknownUid} asDictionary.
	self assert: call result targetObject isGtLlmErrorDomainObject.
	self
		assert: (call result targetObject errorMessage
				beginsWith: 'Could not locate page with id ' , unknownUid).
	^ call
]
