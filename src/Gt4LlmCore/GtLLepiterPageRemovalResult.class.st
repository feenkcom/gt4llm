"
I describe a page that was removed, as removeLepiterPage answers it: `removedPage` is its snapshot just before the removal. My status is 'removed'.

Removing a page removes its snippets too. `removedSnippetResults` has one {{gtClass:GtLLepiterSnippetRemovalResult}} per top-level snippet, with the results of its descendants nested in its `removedChildResults`, as removeLepiterSnippets answers them. Each of these results has the snapshot of the page in its `removedWithPage`. They are not in my JSON. Build me with {{gtMethod:GtLLepiterPageRemovalResult class>>#removedPage:}}.
"
Class {
	#name : #GtLLepiterPageRemovalResult,
	#superclass : #GtLLepiterPageChangeResult,
	#instVars : [
		'removedPage',
		'removedSnippetResults'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #'instance creation' }
GtLLepiterPageRemovalResult class >> removedPage: aPageWithContent [
	"A removal result of the page, with the removal results of its snippets: one per top-level snippet, with its descendants nested, as removeLepiterSnippets answers them"

	^ self new
		removedPage: aPageWithContent;
		removedSnippetResults: (aPageWithContent topLevelSnippetsWithDescendants
				collect: [ :aGroup | 
					GtLLepiterSnippetRemovalResult new
						removedSnippet: aGroup key;
						removedWithPage: aPageWithContent;
						removedChildResults: (aGroup value
								collect: [ :aDescendant | 
									GtLLepiterSnippetRemovalResult new
										removedSnippet: aDescendant;
										removedWithSnippet: aGroup key reference;
										removedWithPage: aPageWithContent;
										yourself ]);
						yourself ]);
		yourself
]

{ #category : #accessing }
GtLLepiterPageRemovalResult >> allResults [
	^ {self}
		, (self removedSnippetResults flatCollect: [ :each | each allResults ])
]

{ #category : #views }
GtLLepiterPageRemovalResult >> gtViewChangeIcon [
	^ self class removalIcon
]

{ #category : #initialization }
GtLLepiterPageRemovalResult >> initialize [
	super initialize.
	status := 'removed'
]

{ #category : #refactoring }
GtLLepiterPageRemovalResult >> llmChangeKind [
	^ 'removed page'
]

{ #category : #accessing }
GtLLepiterPageRemovalResult >> oldStatePage [
	^ removedPage
]

{ #category : #accessing }
GtLLepiterPageRemovalResult >> removedPage [
	^ removedPage
]

{ #category : #accessing }
GtLLepiterPageRemovalResult >> removedPage: aPageWithContent [
	removedPage := aPageWithContent
]

{ #category : #accessing }
GtLLepiterPageRemovalResult >> removedSnippetResults [
	"Return the removal results of the top-level snippets of the page, which hold those of their descendants"

	^ removedSnippetResults ifNil: [ #() ]
]

{ #category : #accessing }
GtLLepiterPageRemovalResult >> removedSnippetResults: aCollection [
	removedSnippetResults := aCollection asArray
]

{ #category : #accessing }
GtLLepiterPageRemovalResult >> removedSnippetTreeResults [
	^ self removedSnippetResults flatCollect: [ :each | each allResults ]
]

{ #category : #accessing }
GtLLepiterPageRemovalResult >> removedSnippetTreeRoots [
	^ self removedSnippetResults
]

{ #category : #accessing }
GtLLepiterPageRemovalResult >> targetPage [
	^ removedPage
]
