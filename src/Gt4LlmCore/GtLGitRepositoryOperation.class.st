"
The outcome of a local Git repository operation. {{gtClass:GtLMagritteToolForGitCommit}} and the Git synchronization tools return this object.
"
Class {
	#name : #GtLGitRepositoryOperation,
	#superclass : #Object,
	#instVars : [
		'repositoryName',
		'branchName',
		'commitId',
		'operation',
		'remoteNames'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #'instance creation' }
GtLGitRepositoryOperation class >> forRepository: aRepository operation: aString [
	^ self new
		repositoryName: aRepository name;
		branchName: aRepository head name;
		commitId: (aRepository headCommit isNoCommit
				ifTrue: [ '' ]
				ifFalse: [ aRepository headCommit id ]);
		operation: aString;
		remoteNames: '';
		yourself
]

{ #category : #accessing }
GtLGitRepositoryOperation >> branchName [
	^ branchName
]

{ #category : #accessing }
GtLGitRepositoryOperation >> branchName: aValue [
	branchName := aValue
]

{ #category : #magritte }
GtLGitRepositoryOperation >> branchNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #branchName;
		beReadOnly
]

{ #category : #accessing }
GtLGitRepositoryOperation >> commitId [
	^ commitId
]

{ #category : #accessing }
GtLGitRepositoryOperation >> commitId: aValue [
	commitId := aValue
]

{ #category : #magritte }
GtLGitRepositoryOperation >> commitIdDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #commitId;
		beReadOnly
]

{ #category : #'llm views' }
GtLGitRepositoryOperation >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	^ aDataView magritteObject: [ self ]
]

{ #category : #accessing }
GtLGitRepositoryOperation >> operation [
	^ operation
]

{ #category : #accessing }
GtLGitRepositoryOperation >> operation: aValue [
	operation := aValue
]

{ #category : #magritte }
GtLGitRepositoryOperation >> operationDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #operation;
		beReadOnly
]

{ #category : #accessing }
GtLGitRepositoryOperation >> remoteNames [
	^ remoteNames
]

{ #category : #accessing }
GtLGitRepositoryOperation >> remoteNames: aValue [
	remoteNames := aValue
]

{ #category : #magritte }
GtLGitRepositoryOperation >> remoteNamesDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #remoteNames;
		beReadOnly
]

{ #category : #accessing }
GtLGitRepositoryOperation >> repositoryName [
	^ repositoryName
]

{ #category : #accessing }
GtLGitRepositoryOperation >> repositoryName: aValue [
	repositoryName := aValue
]

{ #category : #magritte }
GtLGitRepositoryOperation >> repositoryNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #repositoryName;
		beReadOnly
]
