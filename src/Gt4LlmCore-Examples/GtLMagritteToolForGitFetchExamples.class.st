"
Examples for fetching Git commits from temporary local remotes.
"
Class {
	#name : #GtLMagritteToolForGitFetchExamples,
	#superclass : #GtLGitRemoteToolExamples,
	#category : #'Gt4LlmCore-Examples-Examples'
}

{ #category : #examples }
GtLMagritteToolForGitFetchExamples >> fetchesRemoteCommitWithoutChangingHead [
	<gtExample>
	<noTest>
	<return: #Array>
	^ self
		withClonedRepositoryDo: [ :source :clone | 
			| file tool fetched noRemote originalId remoteId |
			originalId := clone headCommit id.
			file := source location / 'file.txt'.
			file writeStreamDo: [ :stream | stream nextPutAll: 'remote change' ].
			source addFileToIndex: file basename.
			source workingCopy
				commitChanges: source workingCopy diffToReferenceCommit
				withMessage: 'Remote change'
				force: true.
			tool := GtLMagritteToolForGitFetch new.
			fetched := (self
					executeTool: tool
					withArguments: {'repositoryName' -> clone name} asDictionary) result
					targetObject.
			self assert: (fetched isKindOf: GtLGitRepositoryOperation).
			self assert: fetched operation equals: 'fetch'.
			self assert: fetched remoteNames equals: 'origin'.
			self assert: fetched commitId equals: originalId.
			self assert: clone headCommit id equals: originalId.
			remoteId := (clone
					runGitWithArgs: {'rev-parse'.
							'refs/remotes/origin/' , clone initialDefaultBranchName}) first.
			self assert: remoteId equals: source headCommit id.
			noRemote := (self
					executeTool: tool
					withArguments: {'repositoryName' -> source name} asDictionary) result
					targetObject.
			self assert: (noRemote isKindOf: GtLGitToolFailure).
			self
				assert: noRemote errorMessage
				equals: 'The repository has no remote to fetch from'.
			{fetched.
				noRemote} ]
]
