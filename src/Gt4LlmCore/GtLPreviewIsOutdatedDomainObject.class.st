"
I am the error that applyRefactoring answers for an outdated preview: some of the methods, classes or Lepiter snippets that its changes target were changed after it was previewed, for example by another applied preview, a compiled method or an edit. A preview holds the whole new source of each target, computed when it was previewed, so applying it would overwrite these changes; nothing is applied ({{gtMethod:GtLRefactoringPreview>>#applyIfOutdated:}}).

My changeResults are the code and Lepiter change results between the snapshot taken when the preview was computed and the code as it is now. I list the first of them, as target and kind, in changesSincePreview, and their number in changesSincePreviewCount.
"
Class {
	#name : #GtLPreviewIsOutdatedDomainObject,
	#superclass : #GtLErroneousConditionDomainObject,
	#instVars : [
		'previewObjectId',
		'changeResults'
	],
	#category : #'Gt4LlmCore-Domain Objects'
}

{ #category : #'instance creation' }
GtLPreviewIsOutdatedDomainObject class >> previewObjectId: anObjectId changeResults: aCollection [
	^ self new
		previewObjectId: anObjectId;
		changeResults: aCollection;
		yourself
]

{ #category : #accessing }
GtLPreviewIsOutdatedDomainObject >> changeResults [
	^ changeResults
]

{ #category : #accessing }
GtLPreviewIsOutdatedDomainObject >> changeResults: aCollection [
	changeResults := aCollection asArray
]

{ #category : #accessing }
GtLPreviewIsOutdatedDomainObject >> changesSincePreview [
	^ (changeResults first: (changeResults size min: self maximumListedChanges))
		collect: [ :each | each llmChangeTarget , ' (' , each llmChangeKind , ')' ]
]

{ #category : #accessing }
GtLPreviewIsOutdatedDomainObject >> changesSincePreviewCount [
	^ changeResults size
]

{ #category : #magritte }
GtLPreviewIsOutdatedDomainObject >> changesSincePreviewCountDescription [
	<magritteDescription>
	^ MANumberDescription new
		label: 'Changes since preview count';
		accessor: #changesSincePreviewCount;
		comment: 'The number of changes made since the preview, also the ones not listed.';
		priority: 3;
		beRequired
]

{ #category : #magritte }
GtLPreviewIsOutdatedDomainObject >> changesSincePreviewDescription [
	<magritteDescription>
	^ MAToManyScalarRelationDescription new
		label: 'Changes since preview';
		accessor: #changesSincePreview;
		comment: 'The first changes made after the preview to the methods, classes and snippets that it changes, each as its target and kind, such as "Foo>>#bar (modified method)".';
		priority: 2;
		beRequired
]

{ #category : #accessing }
GtLPreviewIsOutdatedDomainObject >> errorMessage [
	^ self messageText
]

{ #category : #magritte }
GtLPreviewIsOutdatedDomainObject >> errorMessageDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Error message';
		accessor: #errorMessage;
		priority: 1;
		beRequired
]

{ #category : #views }
GtLPreviewIsOutdatedDomainObject >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	^ aDataView magritteObject: [ self ]
]

{ #category : #accessing }
GtLPreviewIsOutdatedDomainObject >> maximumListedChanges [
	"An outdated rename can have many changes: the first ones are enough to see why it is outdated"

	^ 20
]

{ #category : #accessing }
GtLPreviewIsOutdatedDomainObject >> messageText [
	| count listed |
	count := self changesSincePreviewCount.
	listed := ', ' join: (self changesSincePreview first: (count min: 3)).
	count > 3 ifTrue: [ listed := listed , ', ...' ].
	^ '{1} is outdated: {2} that it changes {3} changed after the preview ({4}). Applying it would overwrite {5}, so nothing was applied. Preview the refactoring again: the new preview starts from the code as it is now'
		format: {previewObjectId ifNil: [ 'The preview' ].
				count = 1
					ifTrue: [ 'a method, class or snippet' ]
					ifFalse: [ count printString , ' methods, classes or snippets' ].
				count = 1 ifTrue: [ 'was' ] ifFalse: [ 'were' ].
				listed.
				count = 1 ifTrue: [ 'this change' ] ifFalse: [ 'these changes' ]}
]

{ #category : #accessing }
GtLPreviewIsOutdatedDomainObject >> previewObjectId [
	^ previewObjectId
]

{ #category : #accessing }
GtLPreviewIsOutdatedDomainObject >> previewObjectId: anObjectId [
	previewObjectId := anObjectId
]
