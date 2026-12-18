"
Merges a local branch into a target branch, with an optional squash commit.
"
Class {
	#name : #GtLMagritteToolForGitBranchMerge,
	#superclass : #GtLAbstractMagritteFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #magritte }
GtLMagritteToolForGitBranchMerge >> commitMessageDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #commitMessage;
		label: 'Single commit message when squash is true'
]

{ #category : #accessing }
GtLMagritteToolForGitBranchMerge >> description [
	^ 'Merge an existing local source branch into an existing local target branch and leave the target checked out. Set squash true and provide commitMessage to create one new commit on the target, equivalent to git merge --squash then git commit. Regular merge preserves history. Rejects dirty, detached, missing, identical, or conflicting branches. Does not push or delete the source branch.'
]

{ #category : #accessing }
GtLMagritteToolForGitBranchMerge >> name [
	^ 'mergeLocalGitBranch'
]

{ #category : #private }
GtLMagritteToolForGitBranchMerge >> privatePerformToolCall: aToolCall inContext: aContext [
	| arguments repositoryName sourceName targetName squash commitMessage repository sourceBranch gitRepository merge |
	arguments := aToolCall arguments.
	repositoryName := arguments at: 'repositoryName'.
	sourceName := arguments at: 'sourceBranchName'.
	targetName := arguments at: 'targetBranchName'.
	squash := arguments at: 'squash'.
	commitMessage := arguments at: 'commitMessage' ifAbsent: [ nil ].
	repository := IceRepository registry
			detect: [ :each | each name = repositoryName ]
			ifNone: [ ^ GtLMissingDomainObject new objectName: repositoryName ].
	((repository isKindOf: IceGitCliRepository)
		or: [ repository isKindOf: IceLibgitRepository ])
		ifFalse: [ ^ GtLGitToolFailure new
				errorMessage: 'The named repository is not a Git repository';
				yourself ].
	sourceName = targetName
		ifTrue: [ ^ GtLGitToolFailure new
				errorMessage: 'Source and target branches must differ';
				yourself ].
	sourceBranch := repository branchNamed: sourceName ifAbsent: [ nil ].
	sourceBranch ifNil: [ ^ GtLMissingDomainObject new objectName: sourceName ].
	(repository branchNamed: targetName ifAbsent: [ nil ])
		ifNil: [ ^ GtLMissingDomainObject new objectName: targetName ].
	(repository head isDetached or: [ repository workingCopy isDetached ])
		ifTrue: [ ^ GtLGitToolFailure new
				errorMessage: 'The repository HEAD or image working copy is detached';
				yourself ].
	(repository isDirty or: [ repository workingCopy isModified ])
		ifTrue: [ ^ GtLGitToolFailure new
				errorMessage: 'Commit or discard working copy changes before merging';
				yourself ].
	squash
		ifTrue: [ (repository isKindOf: IceGitCliRepository)
				ifFalse: [ ^ GtLGitToolFailure new
						errorMessage: 'Squash merge requires an Iceberg Git CLI repository';
						yourself ].
			(commitMessage isNil or: [ commitMessage trimBoth isEmpty ])
				ifTrue: [ ^ GtLGitToolFailure new
						errorMessage: 'A nonempty commit message is required for squash';
						yourself ] ].
	gitRepository := GtGitRepository fromIcebergRepository: repository.
	[ repository head name = targetName
		ifFalse: [ gitRepository gtLepiterAwareCheckoutBranch: targetName ].
	merge := IceMerge new
			repository: repository;
			mergeCommit: sourceBranch commit;
			yourself.
	merge hasConflicts
		ifTrue: [ ^ GtLGitToolFailure new
				errorMessage: 'The branches have merge conflicts';
				yourself ].
	squash
		ifTrue: [ repository
				runGitWithArgs: {'merge'.
						'--squash'.
						sourceName}.
			repository hasStagedChanges
				ifFalse: [ ^ GtLGitToolFailure new
						errorMessage: 'The source branch has no changes to squash into the target';
						yourself ].
			repository
				runGitWithArgs: {'commit'.
						'-m'.
						commitMessage}.
			repository clearCaches.
			gitRepository gtLepiterAwareCheckoutBranch: targetName ]
		ifFalse: [ repository workingCopy mergeCommit: sourceBranch commit ] ]
		on: Error
		do: [ :anError | 
			^ GtLGitToolFailure new
				errorMessage: anError messageText;
				yourself ].
	Iceberg announcer announce: (IceRepositoryModified new repository: repository).
	^ GtLGitBranchMerge new
		repositoryName: repositoryName;
		sourceBranchName: sourceName;
		targetBranchName: targetName;
		commitId: repository headCommit id;
		squashed: squash;
		yourself
]

{ #category : #magritte }
GtLMagritteToolForGitBranchMerge >> repositoryNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #repositoryName;
		label: 'Exact registered repository name';
		beRequired
]

{ #category : #magritte }
GtLMagritteToolForGitBranchMerge >> sourceBranchNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #sourceBranchName;
		label: 'Existing local source branch';
		beRequired
]

{ #category : #magritte }
GtLMagritteToolForGitBranchMerge >> squashDescription [
	<magritteDescription>
	^ MABooleanDescription new
		accessor: #squash;
		label: 'Create one squash commit';
		beRequired
]

{ #category : #magritte }
GtLMagritteToolForGitBranchMerge >> targetBranchNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #targetBranchName;
		label: 'Existing local target branch';
		beRequired
]
