"
I am the abstract superclass of the results that describe one change of Lepiter, made by a Lepiter tool or a refactoring: the snippet change results ({{gtClass:GtLLepiterSnippetChangeResult}}) and the page change results ({{gtClass:GtLLepiterPageChangeResult}}), as {{gtClass:GtLCodeChangeResult}} is for the changes of code.

I hold:
- `status`: 'created', 'updated' or 'removed';
- `database`: the database the tool looked the snippet or page up in, when the tool was given one (examples use detached databases), else nil. It is not in the JSON. My views find the snippet or page as it is now in my `lookupDatabase`: my database, else the logical database of the time they are opened. A tool records it with {{gtMethod:GtLAbstractLepiterTool>>#recordDatabaseIn:}}.

`allResults` answers me with the results of the snippets changed with me: the descendants of a removed snippet, or the snippets of a removed page. My LLM JSON comes from the Magritte descriptions of my subclasses.
"
Class {
	#name : #GtLLepiterChangeResult,
	#superclass : #GtLChangeResult,
	#instVars : [
		'status',
		'database'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #testing }
GtLLepiterChangeResult class >> isAbstract [
	^ self == GtLLepiterChangeResult
]

{ #category : #accessing }
GtLLepiterChangeResult >> allResults [
	"Return me and the results of the snippets changed with me"

	^ {self}
]

{ #category : #accessing }
GtLLepiterChangeResult >> database [
	"Return the database the tool looked the snippet or page up in, when it was given one; nil for the logical database"

	^ database
]

{ #category : #accessing }
GtLLepiterChangeResult >> database: aDatabaseOrNil [
	database := aDatabaseOrNil
]

{ #category : #views }
GtLLepiterChangeResult >> gtRemovedSnippetsFor: aView [
	<gtView>
	<gtLlmView>
	self removedSnippetTreeRoots ifEmpty: [ ^ aView empty ].
	^ aView columnedTree
		title: 'Removed snippets';
		priority: 6;
		items: [ self removedSnippetTreeRoots ];
		children: [ :each | self removedSnippetResultsUnder: each ];
		expandAll;
		column: 'Snippet'
			text: [ :each | 
				GtLLepiterSnippetWithContent
					viewTargetOfType: each removedSnippet snippetType
					content: each removedSnippet contentString
					pageTitle: nil ];
		column: 'Position'
			text: [ :each | each removedSnippet position ifNil: [ '' ] ]
			width: 70;
		send: [ :each | each ]
]

{ #category : #testing }
GtLLepiterChangeResult >> isLepiterChangeResult [
	^ true
]

{ #category : #'llm views' }
GtLLepiterChangeResult >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	^ aDataView magritteObject: [ self ]
]

{ #category : #accessing }
GtLLepiterChangeResult >> lookupDatabase [
	"Return the database in which the views find the snippet or page as it is now: my database, else the current logical database"

	^ database ifNil: [ LeDatabasesRegistry defaultLogicalDatabase ]
]

{ #category : #accessing }
GtLLepiterChangeResult >> removedSnippetResultsUnder: aSnippetRemovalResult [
	"Return the removal results of the children of the snippet of aSnippetRemovalResult, in their order in the page"

	| aParentUid |
	aParentUid := aSnippetRemovalResult removedSnippet snippetUid.
	^ self removedSnippetTreeResults
		select: [ :each | each removedSnippet parentSnippetUid = aParentUid ]
]

{ #category : #accessing }
GtLLepiterChangeResult >> removedSnippetTreeResults [
	"Return the removal results of all the snippets of the tree of the snippets removed with me"

	^ #()
]

{ #category : #accessing }
GtLLepiterChangeResult >> removedSnippetTreeRoots [
	"Return the removal results at the top of the tree of the snippets removed with me"

	^ #()
]

{ #category : #accessing }
GtLLepiterChangeResult >> status [
	^ status
]

{ #category : #accessing }
GtLLepiterChangeResult >> status: aString [
	status := aString
]
