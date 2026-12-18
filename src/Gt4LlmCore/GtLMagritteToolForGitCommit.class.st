"
Commits all GT working copy changes in a registered Iceberg Git repository.
"
Class {
	#name : #GtLMagritteToolForGitCommit,
	#superclass : #GtLAbstractMagritteFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #magritte }
GtLMagritteToolForGitCommit >> commitMessageDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #commitMessage;
		label: 'Commit message';
		beRequired
]

{ #category : #accessing }
GtLMagritteToolForGitCommit >> description [
	^ 'Commit all current GT working copy changes in a registered Iceberg Git repository with the supplied message. Includes loaded packages, Lepiter data, and other repository files. Returns the new local commit. Does not push.'
]

{ #category : #accessing }
GtLMagritteToolForGitCommit >> name [
	^ 'commitGitRepository'
]

{ #category : #private }
GtLMagritteToolForGitCommit >> privatePerformToolCall: aToolCall inContext: aContext [
	| repositoryName message repository |
	repositoryName := aToolCall arguments at: 'repositoryName'.
	message := aToolCall arguments at: 'commitMessage'.
	repository := IceRepository registry
			detect: [ :each | each name = repositoryName ]
			ifNone: [ ^ GtLMissingDomainObject new objectName: repositoryName ].
	((repository isKindOf: IceGitCliRepository)
		or: [ repository isKindOf: IceLibgitRepository ])
		ifFalse: [ ^ GtLGitToolFailure new
				errorMessage: 'The named repository is not a Git repository';
				yourself ].
	message trimBoth isEmpty
		ifTrue: [ ^ GtLGitToolFailure new
				errorMessage: 'A nonempty commit message is required';
				yourself ].
	(repository head isDetached or: [ repository workingCopy isDetached ])
		ifTrue: [ ^ GtLGitToolFailure new
				errorMessage: 'The repository HEAD or image working copy is detached';
				yourself ].
	[ (GtGitRepository fromIcebergRepository: repository) executeCommit: message ]
		on: Error
		do: [ :anError | 
			^ GtLGitToolFailure new
				errorMessage: ((anError isKindOf: IceNothingToCommit)
						ifTrue: [ 'There are no changes to commit' ]
						ifFalse: [ anError messageText ]);
				yourself ].
	^ GtLGitRepositoryOperation forRepository: repository operation: 'commit'
]

{ #category : #magritte }
GtLMagritteToolForGitCommit >> repositoryNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #repositoryName;
		label: 'Exact registered repository name';
		beRequired
]
