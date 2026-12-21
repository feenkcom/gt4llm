"
Examples of the Lepiter page change results ({{gtClass:GtLLepiterPageAdditionResult}}, {{gtClass:GtLLepiterPageRemovalResult}}) and their page snapshots ({{gtClass:GtLLepiterPageWithContent}}), built without the tools: their JSON, which createLepiterPage and removeLepiterPage answer. They use a detached database with an id, which is never added to the logical database.
"
Class {
	#name : #GtLLepiterPageChangeResultExamples,
	#superclass : #GtLDomainObjectExamples,
	#category : #'Gt4LlmCore-Examples-Domain Objects'
}

{ #category : #examples }
GtLLepiterPageChangeResultExamples >> pageAdditionResultDataViewSerialization [
	"The JSON of an addition result names the page by the keys of the other Lepiter tools; the snapshot itself and the database of the request are left out"

	<gtExample>
	| snapshot result compositeView dataBlock |
	snapshot := self pageSnapshot.
	result := GtLLepiterPageAdditionResult new
			newPage: snapshot;
			yourself.
	compositeView := result llmDataViewsFor: GtLDataView new.
	self assert: compositeView dataViews size equals: 1.
	dataBlock := compositeView serializeToLlmPrimiteData.
	self assertDataBlockHasOnlyJsonData: dataBlock.
	self
		assertDataBlock: dataBlock
		hasLlmJsonData: (Dictionary new
				at: 'status' put: 'created';
				at: 'pageUid' put: snapshot pageUid;
				at: 'pageTitle' put: 'Test Page';
				at: 'databaseId' put: snapshot databaseId;
				yourself).
	^ dataBlock
]

{ #category : #examples }
GtLLepiterPageChangeResultExamples >> pageRemovalResultDataViewSerialization [
	"The JSON of a removal result is the one of an addition result with the status removed: the results of the removed snippets are left out"

	<gtExample>
	| snapshot result compositeView dataBlock |
	snapshot := self pageSnapshot.
	result := GtLLepiterPageRemovalResult removedPage: snapshot.
	self assert: result allResults size equals: 3.
	compositeView := result llmDataViewsFor: GtLDataView new.
	self assert: compositeView dataViews size equals: 1.
	dataBlock := compositeView serializeToLlmPrimiteData.
	self assertDataBlockHasOnlyJsonData: dataBlock.
	self
		assertDataBlock: dataBlock
		hasLlmJsonData: (Dictionary new
				at: 'status' put: 'removed';
				at: 'pageUid' put: snapshot pageUid;
				at: 'pageTitle' put: 'Test Page';
				at: 'databaseId' put: snapshot databaseId;
				yourself).
	^ dataBlock
]

{ #category : #examples }
GtLLepiterPageChangeResultExamples >> pageSnapshot [
	"A snapshot of a page with a text snippet that has a Pharo child"

	<gtExample>
	| page snippet snapshot |
	page := LeExplicitlyAttachedLinksExamples new primaryDatabase pageBuilder
			title: 'Test Page';
			add.
	snippet := LeTextSnippet string: 'Intro'.
	page addSnippet: snippet.
	snippet addSnippet: (LePharoSnippet code: '3 + 4').
	snapshot := GtLLepiterPageWithContent fromPage: page.
	self assert: snapshot pageUid equals: page uidString.
	self assert: snapshot databaseId equals: page database uuidString.
	self assert: snapshot pageTitle equals: 'Test Page'.
	self
		assert: (snapshot snippets collect: [ :each | each contentString ])
		equals: #('Intro' '3 + 4').
	self
		assert: snapshot topLevelSnippetsWithDescendants
		equals: {snapshot snippets first -> (OrderedCollection with: snapshot snippets second)}.
	self
		assert: (snapshot contentString
				beginsWith: '# Test Page' , String lf , String lf , 'Intro').
	^ snapshot
]
