"
Pulls the current local Git branch through GT's Lepiter-aware checkout path.
"
Class {
	#name : #GtLMagritteToolForGitPull,
	#superclass : #GtLAbstractMagritteFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #accessing }
GtLMagritteToolForGitPull >> description [
	^ 'Pull the tracked branch of the current local branch in a registered Iceberg Git repository. GT reloads affected packages and Lepiter content. Rejects dirty or detached working copies and repositories without a remote.'
]

{ #category : #accessing }
GtLMagritteToolForGitPull >> name [
	^ 'pullGitRepository'
]

{ #category : #private }
GtLMagritteToolForGitPull >> privatePerformToolCall: aToolCall inContext: aContext [
	| repositoryName repository result |
	repositoryName := aToolCall arguments at: 'repositoryName'.
	repository := IceRepository registry
			detect: [ :each | each name = repositoryName ]
			ifNone: [ ^ GtLMissingDomainObject new objectName: repositoryName ].
	((repository isKindOf: IceGitCliRepository)
		or: [ repository isKindOf: IceLibgitRepository ])
		ifFalse: [ ^ GtLGitToolFailure new
				errorMessage: 'The named repository is not a Git repository';
				yourself ].
	(repository head isDetached or: [ repository workingCopy isDetached ])
		ifTrue: [ ^ GtLGitToolFailure new
				errorMessage: 'The repository HEAD or image working copy is detached';
				yourself ].
	(repository isDirty or: [ repository workingCopy isModified ])
		ifTrue: [ ^ GtLGitToolFailure new
				errorMessage: 'Commit or discard working copy changes before pulling';
				yourself ].
	repository remotes isEmpty
		ifTrue: [ ^ GtLGitToolFailure new
				errorMessage: 'The repository has no remote to pull from';
				yourself ].
	[ (GtGitRepository fromIcebergRepository: repository) gtLepiterAwarePull ]
		on: Error
		do: [ :anError | 
			^ GtLGitToolFailure new
				errorMessage: anError messageText;
				yourself ].
	result := GtLGitRepositoryOperation forRepository: repository operation: 'pull'.
	repository branch hasUpstream
		ifTrue: [ result remoteNames: repository branch upstream remote name ].
	^ result
]

{ #category : #magritte }
GtLMagritteToolForGitPull >> repositoryNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #repositoryName;
		label: 'Exact registered repository name';
		beRequired
]
