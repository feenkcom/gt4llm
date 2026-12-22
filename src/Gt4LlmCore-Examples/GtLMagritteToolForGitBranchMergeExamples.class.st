"
Examples for regular and squash local branch merges through the LLM tool.
"
Class {
	#name : #GtLMagritteToolForGitBranchMergeExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#category : #'Gt4LlmCore-Examples-Examples'
}

{ #category : #private }
GtLMagritteToolForGitBranchMergeExamples >> isolateGitConfigOf: aRepository [
	aRepository
		runGitWithArgs: {'config'.
				'user.name'.
				'Example Author'}.
	aRepository
		runGitWithArgs: {'config'.
				'user.email'.
				'example@example.com'}.
	aRepository
		runGitWithArgs: {'config'.
				'commit.gpgsign'.
				'false'}
]

{ #category : #examples }
GtLMagritteToolForGitBranchMergeExamples >> normalMergePreservesFeatureCommit [
	<gtExample>
	<return: #GtLGitBranchMerge>
	^ self
		withCommittedRepositoryDo: [ :repository | 
			| featureCommit file result |
			repository createBranch: 'feature'.
			file := repository location / 'feature.txt'.
			file writeStreamDo: [ :stream | stream nextPutAll: 'feature' ].
			repository addFileToIndex: file basename.
			repository workingCopy
				commitChanges: repository workingCopy diffToReferenceCommit
				withMessage: 'Feature commit'
				force: true.
			featureCommit := repository headCommit id.
			(GtGitRepository fromIcebergRepository: repository)
				gtLepiterAwareCheckoutBranch: repository initialDefaultBranchName.
			file := repository location / 'main.txt'.
			file writeStreamDo: [ :stream | stream nextPutAll: 'main' ].
			repository addFileToIndex: file basename.
			repository workingCopy
				commitChanges: repository workingCopy diffToReferenceCommit
				withMessage: 'Main commit'
				force: true.
			result := (self
					executeTool: GtLMagritteToolForGitBranchMerge new
					withArguments: {'repositoryName' -> repository name.
							'sourceBranchName' -> 'feature'.
							'targetBranchName' -> repository initialDefaultBranchName.
							'squash' -> false} asDictionary) result targetObject.
			self assert: (result isKindOf: GtLGitBranchMerge).
			self assert: result squashed equals: false.
			self assert: repository head name equals: repository initialDefaultBranchName.
			self assert: result commitId = featureCommit equals: false.
			self assert: (repository hasLocalBranchNamed: 'feature').
			self
				assert: ((repository
						runGitWithArgs: {'rev-list'.
								'--parents'.
								'-n'.
								'1'.
								'HEAD'}) first splitOn: Character space) size
				equals: 3.
			result ]
]

{ #category : #examples }
GtLMagritteToolForGitBranchMergeExamples >> rejectsConflictingBranches [
	<gtExample>
	<return: #Array>
	^ self
		withCommittedRepositoryDo: [ :repository | 
			| file tool targetCommit normal squash |
			repository createBranch: 'feature'.
			file := repository location / 'initial.txt'.
			file writeStreamDo: [ :stream | stream nextPutAll: 'feature' ].
			repository addFileToIndex: file basename.
			repository workingCopy
				commitChanges: repository workingCopy diffToReferenceCommit
				withMessage: 'Feature change'
				force: true.
			(GtGitRepository fromIcebergRepository: repository)
				gtLepiterAwareCheckoutBranch: repository initialDefaultBranchName.
			file writeStreamDo: [ :stream | stream nextPutAll: 'main' ].
			repository addFileToIndex: file basename.
			repository workingCopy
				commitChanges: repository workingCopy diffToReferenceCommit
				withMessage: 'Main change'
				force: true.
			targetCommit := repository headCommit id.
			tool := GtLMagritteToolForGitBranchMerge new.
			normal := (self
					executeTool: tool
					withArguments: {'repositoryName' -> repository name.
							'sourceBranchName' -> 'feature'.
							'targetBranchName' -> repository initialDefaultBranchName.
							'squash' -> false} asDictionary) result targetObject.
			squash := (self
					executeTool: tool
					withArguments: {'repositoryName' -> repository name.
							'sourceBranchName' -> 'feature'.
							'targetBranchName' -> repository initialDefaultBranchName.
							'squash' -> true.
							'commitMessage' -> 'Conflict'} asDictionary) result targetObject.
			self assert: (normal isKindOf: GtLGitToolFailure).
			self assert: normal errorMessage equals: 'The branches have merge conflicts'.
			self assert: (squash isKindOf: GtLGitToolFailure).
			self assert: squash errorMessage equals: 'The branches have merge conflicts'.
			self assert: repository headCommit id equals: targetCommit.
			self assert: repository isDirty equals: false.
			{normal.
				squash} ]
]

{ #category : #examples }
GtLMagritteToolForGitBranchMergeExamples >> squashMergeCreatesOneCommit [
	<gtExample>
	<return: #GtLGitBranchMerge>
	^ self
		withCommittedRepositoryDo: [ :repository | 
			| mainCommit featureCommit file result |
			mainCommit := repository headCommit id.
			repository createBranch: 'feature'.
			file := repository location / 'feature.txt'.
			file writeStreamDo: [ :stream | stream nextPutAll: 'feature' ].
			repository addFileToIndex: file basename.
			repository workingCopy
				commitChanges: repository workingCopy diffToReferenceCommit
				withMessage: 'Feature commit'
				force: true.
			featureCommit := repository headCommit id.
			result := (self
					executeTool: GtLMagritteToolForGitBranchMerge new
					withArguments: {'repositoryName' -> repository name.
							'sourceBranchName' -> 'feature'.
							'targetBranchName' -> repository initialDefaultBranchName.
							'squash' -> true.
							'commitMessage' -> 'One feature commit'} asDictionary) result
					targetObject.
			self assert: (result isKindOf: GtLGitBranchMerge).
			self assert: result squashed equals: true.
			self assert: repository head name equals: repository initialDefaultBranchName.
			self assert: result commitId = featureCommit equals: false.
			self assert: result commitId = mainCommit equals: false.
			self assert: (repository hasLocalBranchNamed: 'feature').
			self
				assert: (repository
						runGitWithArgs: {'rev-list'.
								'--count'.
								repository initialDefaultBranchName}) first
				equals: '2'.
			self
				assert: (repository
						runGitWithArgs: {'show'.
								'-s'.
								'--format=%s'.
								'HEAD'}) first
				equals: 'One feature commit'.
			self
				assert: (repository
						runGitWithArgs: {'show'.
								'-s'.
								'--format=%G?'.
								'HEAD'}) first
				equals: 'N'.
			result ]
]

{ #category : #private }
GtLMagritteToolForGitBranchMergeExamples >> withCommittedRepositoryDo: aBlock [
	| directory repository file |
	directory := FileLocator temp asFileReference
			/ ('gt4llm-branch-merge-' , UUID new asString).
	[ repository := GtIceRepositoryCreator new
			location: directory;
			subdirectory: 'src';
			createNewRepositoryNamed: directory basename.
	repository register.
	self isolateGitConfigOf: repository.
	file := directory / 'initial.txt'.
	file writeStreamDo: [ :stream | stream nextPutAll: 'initial' ].
	repository addFileToIndex: file basename.
	repository workingCopy
		commitChanges: repository workingCopy diffToReferenceCommit
		withMessage: 'Initial commit'
		force: true.
	^ aBlock value: repository ]
		ensure: [ repository
				ifNotNil: [ repository
						gtTerminateFileReaders;
						forget ].
			directory exists ifTrue: [ directory gtDeleteAllWithRetries ] ]
]
