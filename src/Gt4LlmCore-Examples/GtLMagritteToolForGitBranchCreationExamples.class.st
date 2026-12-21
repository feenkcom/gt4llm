"
Examples for creating local Git branches through the LLM tool.
"
Class {
	#name : #GtLMagritteToolForGitBranchCreationExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#category : #'Gt4LlmCore-Examples-Examples'
}

{ #category : #examples }
GtLMagritteToolForGitBranchCreationExamples >> createBranchAndRejectExistingBranch [
	<gtExample>
	<return: #Array>
	| directory repository file tool created duplicate dirty |
	directory := FileLocator temp asFileReference
			/ ('gt4llm-branch-creation-' , UUID new asString).
	[ repository := GtIceRepositoryCreator new
			location: directory;
			subdirectory: 'src';
			createNewRepositoryNamed: directory basename.
	repository register.
	file := directory / 'initial.txt'.
	file writeStreamDo: [ :stream | stream nextPutAll: 'initial' ].
	repository addFileToIndex: file basename.
	repository workingCopy
		commitChanges: repository workingCopy diffToReferenceCommit
		withMessage: 'Initial commit'
		force: true.
	tool := GtLMagritteToolForGitBranchCreation new.
	created := (self
			executeTool: tool
			withArguments: {'repositoryName' -> repository name.
					'branchName' -> 'feature'} asDictionary) result targetObject.
	self assert: created branchName equals: 'feature'.
	self assert: repository head name equals: 'feature'.
	self assert: created commitId equals: repository headCommit id.
	duplicate := (self
			executeTool: tool
			withArguments: {'repositoryName' -> repository name.
					'branchName' -> 'feature'} asDictionary) result targetObject.
	self assert: (duplicate isKindOf: GtLGitToolFailure).
	file writeStreamDo: [ :stream | stream nextPutAll: 'changed' ].
	dirty := (self
			executeTool: tool
			withArguments: {'repositoryName' -> repository name.
					'branchName' -> 'another'} asDictionary) result targetObject.
	self assert: (dirty isKindOf: GtLGitToolFailure).
	self assert: (repository hasLocalBranchNamed: 'another') equals: false ]
		ensure: [ repository ifNotNil: [ repository gtTerminateFileReaders; forget ].
			directory exists ifTrue: [ directory gtDeleteAllWithRetries ] ].
	^ {created.
		duplicate.
		dirty}
]
