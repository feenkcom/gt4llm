"
I am a snapshot of a Lepiter page: the ids and name of its database, its uid and title, its content as markdown (as getLepiterPageContents gives it) and the snapshots ({{gtClass:GtLLepiterSnippetWithContent}}) of all its snippets, depth first. The parentSnippetUid of each snippet snapshot gives the tree.

I hold no live page: I describe the page as it was when I was taken. Build me with {{gtMethod:GtLLepiterPageWithContent class>>#fromPage:}}, while the page is still in its database.
"
Class {
	#name : #GtLLepiterPageWithContent,
	#superclass : #Object,
	#instVars : [
		'databaseId',
		'databaseName',
		'pageUid',
		'pageTitle',
		'markdown',
		'snippets'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #'instance creation' }
GtLLepiterPageWithContent class >> fromPage: aPage [
	"Take a snapshot of aPage, which must still be in its database"

	^ self new
		initializeFromPage: aPage;
		yourself
]

{ #category : #accessing }
GtLLepiterPageWithContent >> childrenOf: aSnippetWithContent [
	^ self snippets
		select: [ :each | each parentSnippetUid = aSnippetWithContent snippetUid ]
]

{ #category : #accessing }
GtLLepiterPageWithContent >> contentString [
	"Return the text that is shown and diffed: the title as a heading, then the markdown"

	^ String
		streamContents: [ :aStream | 
			aStream
				nextPutAll: '# ';
				nextPutAll: (self pageTitle ifNil: [ '' ]);
				lf.
			self markdown trimBoth
				ifNotEmpty: [ :aMarkdown | 
					aStream
						lf;
						nextPutAll: aMarkdown;
						lf ] ]
]

{ #category : #accessing }
GtLLepiterPageWithContent >> databaseId [
	^ databaseId
]

{ #category : #accessing }
GtLLepiterPageWithContent >> databaseName [
	^ databaseName
]

{ #category : #testing }
GtLLepiterPageWithContent >> existsInLepiter [
	^ self pageIfPresent: [ :aPage | true ] ifMissing: [ :aProblem | false ]
]

{ #category : #views }
GtLLepiterPageWithContent >> gtContentFor: aView [
	<gtView>
	^ aView textEditor
		title: 'Content';
		priority: 5;
		text: [ self contentString ]
]

{ #category : #views }
GtLLepiterPageWithContent >> gtDetailsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Details';
		priority: 10;
		items: [ {'Page title' -> self pageTitle.
				'Page uid' -> self pageUid.
				'Database name' -> self databaseName.
				'Database id' -> self databaseId.
				'Snippets' -> self snippets size} ];
		column: 'Property'
			text: [ :each | each key ]
			width: 150;
		column: 'Value' text: [ :each | each value ifNil: [ '' ] ];
		send: [ :each | each value ]
]

{ #category : #views }
GtLLepiterPageWithContent >> gtLivePageFor: aView [
	"The page as it is now, not as I recorded it. Empty when it is no longer in its database"

	<gtView>
	self existsInLepiter ifFalse: [ ^ aView empty ].
	^ aView forward
		title: 'Current page';
		priority: 15;
		object: [ self pageIfPresent: [ :aPage | aPage ] ifMissing: [ :aProblem | aProblem ] ];
		view: #gtLiveFor:
]

{ #category : #views }
GtLLepiterPageWithContent >> gtSnippetsFor: aView [
	<gtView>
	^ aView columnedTree
		title: 'Snippets';
		priority: 7;
		items: [ self topLevelSnippets ];
		children: [ :each | self childrenOf: each ];
		expandAll;
		column: 'Snippet' text: [ :each | each gtViewDescription ];
		column: 'Position'
			text: [ :each | each position ifNil: [ '' ] ]
			width: 70
]

{ #category : #printing }
GtLLepiterPageWithContent >> gtViewDescription [
	"Return how the views name me: my title and database"

	^ String
		streamContents: [ :aStream | 
			aStream
				nextPutAll: 'page: ';
				nextPutAll: (self pageTitle ifNil: [ '' ]).
			self databaseName
				ifNotNil: [ :aName | 
					aStream
						nextPutAll: ' (database ';
						nextPutAll: aName;
						nextPut: $) ] ]
]

{ #category : #initialization }
GtLLepiterPageWithContent >> initializeFromPage: aPage [
	databaseId := GtLLepiterSnippetReference databaseIdOf: aPage database.
	databaseName := (GtLLepiterSnippetReference databaseNameOf: aPage database)
			ifNotNil: [ :aName | aName asString copy ].
	pageUid := aPage uidString.
	pageTitle := aPage title ifNotNil: [ :aTitle | aTitle asString copy ].
	markdown := (GtLLepiterContentExporter new
			strictMode: false;
			page: aPage;
			export) withUnixLineEndings.
	snippets := aPage allChildrenDepthFirst
			collect: [ :each | GtLLepiterSnippetWithContent fromSnippet: each ]
			as: Array
]

{ #category : #accessing }
GtLLepiterPageWithContent >> markdown [
	^ markdown ifNil: [ '' ]
]

{ #category : #accessing }
GtLLepiterPageWithContent >> pageIfPresent: aPresentBlock ifMissing: aMissingBlock [
	"Resolve the page as it is now, in the logical database"

	^ self
		pageIn: LeDatabasesRegistry defaultLogicalDatabase
		ifPresent: aPresentBlock
		ifMissing: aMissingBlock
]

{ #category : #accessing }
GtLLepiterPageWithContent >> pageIn: aDatabase ifPresent: aPresentBlock ifMissing: aMissingBlock [
	"Resolve the page as it is now in aDatabase, a logical database or a single database. aMissingBlock gets an error domain object saying why it is not resolved"

	^ (GtLLepiterSnippetLocator database: aDatabase)
		pageWithUid: self pageUid
		databaseId: self databaseId
		ifFound: aPresentBlock
		ifNone: aMissingBlock
]

{ #category : #accessing }
GtLLepiterPageWithContent >> pageTitle [
	^ pageTitle
]

{ #category : #accessing }
GtLLepiterPageWithContent >> pageUid [
	^ pageUid
]

{ #category : #printing }
GtLLepiterPageWithContent >> printOn: aStream [
	super printOn: aStream.
	aStream
		parenthesize: [ aStream
				nextPutAll: (self pageTitle ifNil: [ '' ]);
				nextPutAll: ', ';
				print: self snippets size;
				nextPutAll: ' snippets' ]
]

{ #category : #accessing }
GtLLepiterPageWithContent >> snippets [
	"Return the snapshots of all the snippets of the page, depth first"

	^ snippets ifNil: [ #() ]
]

{ #category : #accessing }
GtLLepiterPageWithContent >> topLevelSnippets [
	^ self snippets select: [ :each | each parentSnippetUid isNil ]
]

{ #category : #accessing }
GtLLepiterPageWithContent >> topLevelSnippetsWithDescendants [
	"Return an association per top-level snippet, from its snapshot to those of its descendants. The snapshots are depth first: the descendants of a top-level snippet are the snapshots after it, up to the next top-level one"

	| groups |
	groups := OrderedCollection new.
	self snippets
		do: [ :each | 
			each parentSnippetUid
				ifNil: [ groups add: each -> OrderedCollection new ]
				ifNotNil: [ groups last value add: each ] ].
	^ groups asArray
]
