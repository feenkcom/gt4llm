"
Examples for pulling Git branches from temporary local remotes.
"
Class {
	#name : #GtLMagritteToolForGitPullExamples,
	#superclass : #GtLGitRemoteToolExamples,
	#category : #'Gt4LlmCore-Examples-Examples'
}

{ #category : #examples }
GtLMagritteToolForGitPullExamples >> pullsFromLocalRemoteAndRejectsDirtyCopy [
	<gtExample>
	<noTest>
	<return: #Array>
	^ self
		withClonedRepositoryDo: [ :source :clone | 
			| file tool pulled noRemote dirty |
			file := source location / 'file.txt'.
			file writeStreamDo: [ :stream | stream nextPutAll: 'remote change' ].
			source addFileToIndex: file basename.
			source workingCopy
				commitChanges: source workingCopy diffToReferenceCommit
				withMessage: 'Remote change'
				force: true.
			tool := GtLMagritteToolForGitPull new.
			pulled := (self
					executeTool: tool
					withArguments: {'repositoryName' -> clone name} asDictionary) result
					targetObject.
			self assert: (pulled isKindOf: GtLGitRepositoryOperation).
			self assert: pulled operation equals: 'pull'.
			self assert: pulled remoteNames equals: 'origin'.
			self assert: pulled commitId equals: source headCommit id.
			self assert: clone headCommit id equals: source headCommit id.
			self assert: (clone location / 'file.txt') contents equals: 'remote change'.
			noRemote := (self
					executeTool: tool
					withArguments: {'repositoryName' -> source name} asDictionary) result
					targetObject.
			self assert: (noRemote isKindOf: GtLGitToolFailure).
			self
				assert: noRemote errorMessage
				equals: 'The repository has no remote to pull from'.
			file := clone location / 'file.txt'.
			file writeStreamDo: [ :stream | stream nextPutAll: 'local dirty change' ].
			dirty := (self
					executeTool: tool
					withArguments: {'repositoryName' -> clone name} asDictionary) result
					targetObject.
			self assert: (dirty isKindOf: GtLGitToolFailure).
			{pulled.
				noRemote.
				dirty} ]
]
