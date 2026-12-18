"
The local branch created and selected by a Git tool.
"
Class {
	#name : #GtLGitBranchCreation,
	#superclass : #Object,
	#instVars : [
		'repositoryName',
		'branchName',
		'commitId'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #accessing }
GtLGitBranchCreation >> branchName [
	^ branchName
]

{ #category : #accessing }
GtLGitBranchCreation >> branchName: aValue [
	branchName := aValue
]

{ #category : #magritte }
GtLGitBranchCreation >> branchNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #branchName;
		beReadOnly
]

{ #category : #accessing }
GtLGitBranchCreation >> commitId [
	^ commitId
]

{ #category : #accessing }
GtLGitBranchCreation >> commitId: aValue [
	commitId := aValue
]

{ #category : #magritte }
GtLGitBranchCreation >> commitIdDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #commitId;
		beReadOnly
]

{ #category : #'llm views' }
GtLGitBranchCreation >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	^ aDataView magritteObject: [ self ]
]

{ #category : #accessing }
GtLGitBranchCreation >> repositoryName [
	^ repositoryName
]

{ #category : #accessing }
GtLGitBranchCreation >> repositoryName: aValue [
	repositoryName := aValue
]

{ #category : #magritte }
GtLGitBranchCreation >> repositoryNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #repositoryName;
		beReadOnly
]
