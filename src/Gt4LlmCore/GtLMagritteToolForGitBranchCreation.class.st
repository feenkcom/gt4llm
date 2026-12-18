"
Creates and switches to a local Git branch in a registered Iceberg repository.
"
Class {
	#name : #GtLMagritteToolForGitBranchCreation,
	#superclass : #GtLAbstractMagritteFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #magritte }
GtLMagritteToolForGitBranchCreation >> branchNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #branchName;
		label: 'New local branch name';
		beRequired
]

{ #category : #accessing }
GtLMagritteToolForGitBranchCreation >> description [
	^ 'Create a new local branch at HEAD in a registered Iceberg Git repository and switch to it. Rejects a dirty or out-of-sync working copy, detached HEAD, an unborn repository, and an existing branch. Does not push.'
]

{ #category : #accessing }
GtLMagritteToolForGitBranchCreation >> name [
	^ 'createLocalGitBranch'
]

{ #category : #private }
GtLMagritteToolForGitBranchCreation >> privatePerformToolCall: aToolCall inContext: aContext [
	| repositoryName branchName repository |
	repositoryName := aToolCall arguments at: 'repositoryName'.
	branchName := aToolCall arguments at: 'branchName'.
	repository := IceRepository registry
			detect: [ :each | each name = repositoryName ]
			ifNone: [ ^ GtLMissingDomainObject new objectName: repositoryName ].
	((repository isKindOf: IceGitCliRepository)
		or: [ repository isKindOf: IceLibgitRepository ])
		ifFalse: [ ^ GtLGitToolFailure new
				errorMessage: 'The named repository is not a Git repository';
				yourself ].
	branchName isEmpty
		ifTrue: [ ^ GtLGitToolFailure new
				errorMessage: 'The branch name must not be empty';
				yourself ].
	(repository head isDetached or: [ repository workingCopy isDetached ])
		ifTrue: [ ^ GtLGitToolFailure new
				errorMessage: 'The repository HEAD or image working copy is detached';
				yourself ].
	repository headCommit isNoCommit
		ifTrue: [ ^ GtLGitToolFailure new
				errorMessage: 'The repository has no commit from which to create a branch';
				yourself ].
	(repository isDirty or: [ repository workingCopy isModified ])
		ifTrue: [ ^ GtLGitToolFailure new
				errorMessage: 'Commit or discard working copy changes before creating a branch';
				yourself ].
	(repository hasLocalBranchNamed: branchName)
		ifTrue: [ ^ GtLGitToolFailure new
				errorMessage: 'A local branch with that name already exists';
				yourself ].
	[ repository createBranch: branchName ]
		on: Error
		do: [ :anError | 
			^ GtLGitToolFailure new
				errorMessage: anError messageText;
				yourself ].
	Iceberg announcer announce: (IceRepositoryModified new repository: repository).
	^ GtLGitBranchCreation new
		repositoryName: repositoryName;
		branchName: repository head name;
		commitId: repository headCommit id;
		yourself
]

{ #category : #magritte }
GtLMagritteToolForGitBranchCreation >> repositoryNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #repositoryName;
		label: 'Exact registered repository name';
		beRequired
]
