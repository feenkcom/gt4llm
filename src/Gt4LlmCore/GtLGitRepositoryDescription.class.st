"
Repository metadata exposed to an LLM. Retains the GT repository for contextual inspection.
"
Class {
	#name : #GtLGitRepositoryDescription,
	#superclass : #Object,
	#instVars : [
		'repository'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #accessing }
GtLGitRepositoryDescription >> branch [
	"The name of the current branch, or an empty String when the head is not a branch"

	| aHead |
	aHead := repository icebergRepository head.
	^ aHead isBranch
		ifTrue: [ aHead name ]
		ifFalse: [ '' ]
]

{ #category : #magritte }
GtLGitRepositoryDescription >> branchDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #branch;
		beReadOnly
]

{ #category : #llm }
GtLGitRepositoryDescription >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	^ aDataView magritteObject: [ self ]
]

{ #category : #accessing }
GtLGitRepositoryDescription >> location [
	^ repository icebergRepository location
		ifNil: [ '' ]
		ifNotNil: [ :aLocation | aLocation fullName ]
]

{ #category : #magritte }
GtLGitRepositoryDescription >> locationDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #location;
		beReadOnly
]

{ #category : #accessing }
GtLGitRepositoryDescription >> origin [
	"The URL of the origin remote, or an empty String when the repository has none"

	| anOrigin |
	anOrigin := repository icebergRepository origin.
	^ anOrigin isUndefined
		ifTrue: [ '' ]
		ifFalse: [ anOrigin url ]
]

{ #category : #magritte }
GtLGitRepositoryDescription >> originDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #origin;
		beReadOnly
]

{ #category : #accessing }
GtLGitRepositoryDescription >> repository [
	^ repository
]

{ #category : #accessing }
GtLGitRepositoryDescription >> repository: anObject [
	repository := anObject
]

{ #category : #accessing }
GtLGitRepositoryDescription >> repositoryName [
	^ repository name
]

{ #category : #magritte }
GtLGitRepositoryDescription >> repositoryNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #repositoryName;
		beReadOnly
]
