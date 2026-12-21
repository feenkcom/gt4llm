"
Examples for pushing local Git branches to temporary local remotes.
"
Class {
	#name : #GtLMagritteToolForGitPushExamples,
	#superclass : #GtLGitRemoteToolExamples,
	#category : #'Gt4LlmCore-Examples-Examples'
}

{ #category : #examples }
GtLMagritteToolForGitPushExamples >> pushesNewBranchAndSetsUpstream [
	<gtExample>
	<noTest>
	<return: #GtLGitRepositoryOperation>
	^ self
		withClonedRepositoryDo: [ :source :clone | 
			| file pushed |
			clone createBranch: 'feature'.
			file := clone location / 'feature.txt'.
			file writeStreamDo: [ :stream | stream nextPutAll: 'new branch' ].
			clone addFileToIndex: file basename.
			clone workingCopy
				commitChanges: clone workingCopy diffToReferenceCommit
				withMessage: 'Feature commit'
				force: true.
			pushed := (self
					executeTool: GtLMagritteToolForGitPush new
					withArguments: {'repositoryName' -> clone name} asDictionary) result
					targetObject.
			self assert: (pushed isKindOf: GtLGitRepositoryOperation).
			self assert: pushed branchName equals: 'feature'.
			self assert: pushed remoteNames equals: 'origin'.
			self assert: clone branch hasUpstream.
			self
				assert: (source branchNamed: 'feature') commit id
				equals: clone headCommit id.
			pushed ]
]

{ #category : #examples }
GtLMagritteToolForGitPushExamples >> pushesToLocalRemoteAndRejectsUnsafeRequests [
	<gtExample>
	<noTest>
	<return: #Array>
	^ self
		withClonedRepositoryDo: [ :source :clone | 
			| file tool pushed noRemote dirty |
			source createBranch: 'holding'.
			file := clone location / 'file.txt'.
			file writeStreamDo: [ :stream | stream nextPutAll: 'changed' ].
			clone addFileToIndex: file basename.
			clone workingCopy
				commitChanges: clone workingCopy diffToReferenceCommit
				withMessage: 'Changed file'
				force: true.
			tool := GtLMagritteToolForGitPush new.
			pushed := (self
					executeTool: tool
					withArguments: {'repositoryName' -> clone name} asDictionary) result
					targetObject.
			self assert: (pushed isKindOf: GtLGitRepositoryOperation).
			self assert: pushed operation equals: 'push'.
			self assert: pushed remoteNames equals: 'origin'.
			self assert: pushed commitId equals: clone headCommit id.
			self
				assert: (source branchNamed: source initialDefaultBranchName) commit id
				equals: clone headCommit id.
			noRemote := (self
					executeTool: tool
					withArguments: {'repositoryName' -> source name} asDictionary) result
					targetObject.
			self assert: (noRemote isKindOf: GtLGitToolFailure).
			self
				assert: noRemote errorMessage
				equals: 'The repository has no remote to push to'.
			file writeStreamDo: [ :stream | stream nextPutAll: 'dirty' ].
			dirty := (self
					executeTool: tool
					withArguments: {'repositoryName' -> clone name} asDictionary) result
					targetObject.
			self assert: (dirty isKindOf: GtLGitToolFailure).
			{pushed.
				noRemote.
				dirty} ]
]
