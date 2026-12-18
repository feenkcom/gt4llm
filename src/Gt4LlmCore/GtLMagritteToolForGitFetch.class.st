"
Fetches all configured Git remotes without changing the local branch or loaded code.
"
Class {
	#name : #GtLMagritteToolForGitFetch,
	#superclass : #GtLAbstractMagritteFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #accessing }
GtLMagritteToolForGitFetch >> description [
	^ 'Fetch commits and branches from all configured remotes of a registered Iceberg Git repository. Report fetched remote names and the unchanged local HEAD. Does not merge, switch branches, or load code.'
]

{ #category : #accessing }
GtLMagritteToolForGitFetch >> name [
	^ 'fetchGitRepository'
]

{ #category : #private }
GtLMagritteToolForGitFetch >> privatePerformToolCall: aToolCall inContext: aContext [
	| repositoryName repository remotes result |
	repositoryName := aToolCall arguments at: 'repositoryName'.
	repository := IceRepository registry
			detect: [ :each | each name = repositoryName ]
			ifNone: [ ^ GtLMissingDomainObject new objectName: repositoryName ].
	((repository isKindOf: IceGitCliRepository)
		or: [ repository isKindOf: IceLibgitRepository ])
		ifFalse: [ ^ GtLGitToolFailure new
				errorMessage: 'The named repository is not a Git repository';
				yourself ].
	remotes := repository remotes.
	remotes isEmpty
		ifTrue: [ ^ GtLGitToolFailure new
				errorMessage: 'The repository has no remote to fetch from';
				yourself ].
	[ (GtGitRepository fromIcebergRepository: repository) fetch ]
		on: Error
		do: [ :anError | 
			^ GtLGitToolFailure new
				errorMessage: anError messageText;
				yourself ].
	result := GtLGitRepositoryOperation
			forRepository: repository
			operation: 'fetch'.
	result remoteNames: (', ' join: (remotes collect: #name)).
	^ result
]

{ #category : #magritte }
GtLMagritteToolForGitFetch >> repositoryNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #repositoryName;
		label: 'Exact registered repository name';
		beRequired
]
