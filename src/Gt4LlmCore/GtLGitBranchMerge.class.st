"
The result of merging a local branch into another local branch.
"
Class {
	#name : #GtLGitBranchMerge,
	#superclass : #Object,
	#instVars : [
		'repositoryName',
		'sourceBranchName',
		'targetBranchName',
		'commitId',
		'squashed'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #accessing }
GtLGitBranchMerge >> commitId [
	^ commitId
]

{ #category : #accessing }
GtLGitBranchMerge >> commitId: aValue [
	commitId := aValue
]

{ #category : #magritte }
GtLGitBranchMerge >> commitIdDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #commitId;
		beReadOnly
]

{ #category : #'llm views' }
GtLGitBranchMerge >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	^ aDataView magritteObject: [ self ]
]

{ #category : #accessing }
GtLGitBranchMerge >> repositoryName [
	^ repositoryName
]

{ #category : #accessing }
GtLGitBranchMerge >> repositoryName: aValue [
	repositoryName := aValue
]

{ #category : #magritte }
GtLGitBranchMerge >> repositoryNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #repositoryName;
		beReadOnly
]

{ #category : #accessing }
GtLGitBranchMerge >> sourceBranchName [
	^ sourceBranchName
]

{ #category : #accessing }
GtLGitBranchMerge >> sourceBranchName: aValue [
	sourceBranchName := aValue
]

{ #category : #magritte }
GtLGitBranchMerge >> sourceBranchNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #sourceBranchName;
		beReadOnly
]

{ #category : #accessing }
GtLGitBranchMerge >> squashed [
	^ squashed
]

{ #category : #accessing }
GtLGitBranchMerge >> squashed: aBoolean [
	squashed := aBoolean
]

{ #category : #magritte }
GtLGitBranchMerge >> squashedDescription [
	<magritteDescription>
	^ MABooleanDescription new
		accessor: #squashed;
		beReadOnly
]

{ #category : #accessing }
GtLGitBranchMerge >> targetBranchName [
	^ targetBranchName
]

{ #category : #accessing }
GtLGitBranchMerge >> targetBranchName: aValue [
	targetBranchName := aValue
]

{ #category : #magritte }
GtLGitBranchMerge >> targetBranchNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #targetBranchName;
		beReadOnly
]
