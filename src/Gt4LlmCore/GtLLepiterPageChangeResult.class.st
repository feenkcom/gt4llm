"
I describe the creation or the removal of a Lepiter page, from snapshots ({{gtClass:GtLLepiterPageWithContent}}) of the page. createLepiterPage and removeLepiterPage answer me, as the class tools answer their class change results. I never hold the live page: my Current page view finds it by its uid in my lookupDatabase.

My LLM JSON is my `status`, `databaseId`, `pageUid` and `pageTitle`, read from my snapshot. My diff goes from the old to the new content string of the page ('' when absent): its title and its markdown.

No refactoring creates or removes pages, so I am never an entry of a refactoring report.
"
Class {
	#name : #GtLLepiterPageChangeResult,
	#superclass : #GtLLepiterChangeResult,
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #testing }
GtLLepiterPageChangeResult class >> isAbstract [
	^ self == GtLLepiterPageChangeResult
]

{ #category : #converting }
GtLLepiterPageChangeResult >> asDiffElement [
	"The line diff from the old to the new content of the page: its title and its markdown"

	^ (GtDiffElementWithLabelStencil new
		fromLabelText: 'Old page:';
		toLabelText: 'New page:';
		change: (GtDiffBuilder
				computeDifferencesFrom: self oldContentString
				to: self newContentString
				using: GtLineDiffSplitter new);
		yourself) asElement
]

{ #category : #accessing }
GtLLepiterPageChangeResult >> databaseId [
	^ self targetPage ifNotNil: [ :aSnapshot | aSnapshot databaseId ]
]

{ #category : #magritte }
GtLLepiterPageChangeResult >> databaseIdDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Database id';
		accessor: #databaseId;
		comment: 'The id of the database of the page.';
		priority: 2;
		beRequired
]

{ #category : #views }
GtLLepiterPageChangeResult >> gtChangesFor: aView [
	<gtView>
	<gtLlmView>
	
	^ aView columnedList
		title: 'Changes';
		priority: 7;
		items: [ self allResults ];
		column: ''
			stencil: [ :each | each gtViewChangeIcon asElement ]
			width: 26;
		column: 'Change'
			text: [ :each | each llmChangeKind ]
			width: 160;
		column: 'Target' text: [ :each | each gtViewChangeTarget ]
]

{ #category : #views }
GtLLepiterPageChangeResult >> gtDetailsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Details';
		priority: 10;
		items: [ {'Kind' -> self llmChangeKind.
				'Status' -> self status.
				'Page' -> self llmChangeTarget.
				'Shown as' -> self gtViewChangeTarget.
				'Old page' -> self oldStatePage.
				'New page' -> self newStatePage} ];
		column: 'Property'
			text: [ :each | each key ]
			width: 150;
		column: 'Value' text: [ :each | each value ifNil: [ '' ] ];
		send: [ :each | each value ]
]

{ #category : #views }
GtLLepiterPageChangeResult >> gtDiffFor: aView [
	<gtView>
	<gtLlmView>
	self targetPage ifNil: [ ^ aView empty ].
	^ aView explicit
		title: 'Diff';
		priority: 5;
		stencil: [ self asDiffElement ]
]

{ #category : #views }
GtLLepiterPageChangeResult >> gtLivePageFor: aView [
	"The page as it is now, in the database of the request, which can differ from my new snapshot if it changed since. Empty for a removed page"

	<gtView>
	| aPage |
	self targetPage ifNil: [ ^ aView empty ].
	aPage := self targetPage
			pageIn: self lookupDatabase
			ifPresent: [ :aLivePage | aLivePage ]
			ifMissing: [ :aProblem | ^ aView empty ].
	^ aView forward
		title: 'Current page';
		priority: 15;
		object: [ aPage ];
		view: #gtLiveFor:
]

{ #category : #views }
GtLLepiterPageChangeResult >> gtViewChangeTarget [
	^ self targetPage
		ifNil: [ 'page' ]
		ifNotNil: [ :aSnapshot | aSnapshot gtViewDescription ]
]

{ #category : #refactoring }
GtLLepiterPageChangeResult >> llmChangeEntry [
	"No refactoring creates or removes pages: a report never lists me"

	^ self shouldNotImplement
]

{ #category : #refactoring }
GtLLepiterPageChangeResult >> llmChangeTarget [
	"Name the page by its title and uid"

	| aSnapshot |
	aSnapshot := self targetPage.
	aSnapshot ifNil: [ ^ 'page' ].
	^ String
		streamContents: [ :aStream | 
			aStream
				nextPutAll: 'page ';
				nextPutAll: (aSnapshot pageTitle ifNil: [ '' ]);
				nextPutAll: ' (';
				nextPutAll: (aSnapshot pageUid ifNil: [ '' ]);
				nextPut: $) ]
]

{ #category : #accessing }
GtLLepiterPageChangeResult >> newContentString [
	^ self newStatePage
		ifNil: [ '' ]
		ifNotNil: [ :aSnapshot | aSnapshot contentString ]
]

{ #category : #accessing }
GtLLepiterPageChangeResult >> newStatePage [
	"Return the snapshot after the change, or nil if the page no longer exists"

	^ nil
]

{ #category : #accessing }
GtLLepiterPageChangeResult >> oldContentString [
	^ self oldStatePage
		ifNil: [ '' ]
		ifNotNil: [ :aSnapshot | aSnapshot contentString ]
]

{ #category : #accessing }
GtLLepiterPageChangeResult >> oldStatePage [
	"Return the snapshot before the change, or nil if the page did not exist"

	^ nil
]

{ #category : #accessing }
GtLLepiterPageChangeResult >> pageTitle [
	^ self targetPage ifNotNil: [ :aSnapshot | aSnapshot pageTitle ]
]

{ #category : #magritte }
GtLLepiterPageChangeResult >> pageTitleDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Page title';
		accessor: #pageTitle;
		comment: 'The title of the page.';
		priority: 4;
		beRequired
]

{ #category : #accessing }
GtLLepiterPageChangeResult >> pageUid [
	^ self targetPage ifNotNil: [ :aSnapshot | aSnapshot pageUid ]
]

{ #category : #magritte }
GtLLepiterPageChangeResult >> pageUidDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Page uid';
		accessor: #pageUid;
		comment: 'The id of the page (base 36).';
		priority: 3;
		beRequired
]

{ #category : #printing }
GtLLepiterPageChangeResult >> printOn: aStream [
	super printOn: aStream.
	self targetPage ifNil: [ ^ self ].
	aStream
		parenthesize: [ aStream
				nextPutAll: self llmChangeTarget;
				nextPutAll: ', ';
				nextPutAll: (self status ifNil: [ '' ]) ]
]

{ #category : #magritte }
GtLLepiterPageChangeResult >> statusDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Status';
		accessor: #status;
		comment: 'created or removed.';
		priority: 1;
		beRequired
]

{ #category : #accessing }
GtLLepiterPageChangeResult >> targetPage [
	"Return the snapshot (GtLLepiterPageWithContent) that names the changed page"

	^ self subclassResponsibility
]
