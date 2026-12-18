"
Pushes the current local Git branch through GT's configured upstream.
"
Class {
	#name : #GtLMagritteToolForGitPush,
	#superclass : #GtLAbstractMagritteFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #accessing }
GtLMagritteToolForGitPush >> description [
	^ 'Push the current local branch of a registered Iceberg Git repository to its configured upstream, or origin if no upstream is configured. Rejects uncommitted or detached working copies. Does not create a commit.'
]

{ #category : #accessing }
GtLMagritteToolForGitPush >> name [
	^ 'pushGitRepository'
]

{ #category : #private }
GtLMagritteToolForGitPush >> privatePerformToolCall: aToolCall inContext: aContext [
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
				errorMessage: 'Commit or discard working copy changes before pushing';
				yourself ].
	repository remotes isEmpty
		ifTrue: [ ^ GtLGitToolFailure new
				errorMessage: 'The repository has no remote to push to';
				yourself ].
	[ (GtGitRepository fromIcebergRepository: repository) push ]
		on: Error
		do: [ :anError | 
			^ GtLGitToolFailure new
				errorMessage: anError messageText;
				yourself ].
	result := GtLGitRepositoryOperation forRepository: repository operation: 'push'.
	repository branch hasUpstream
		ifTrue: [ result remoteNames: repository branch upstream remote name ].
	^ result
]

{ #category : #magritte }
GtLMagritteToolForGitPush >> repositoryNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #repositoryName;
		label: 'Exact registered repository name';
		beRequired
]
