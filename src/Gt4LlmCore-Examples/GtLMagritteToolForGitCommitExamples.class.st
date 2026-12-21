"
Examples for committing local Git repository changes through the LLM tool.
"
Class {
	#name : #GtLMagritteToolForGitCommitExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#category : #'Gt4LlmCore-Examples-Examples'
}

{ #category : #examples }
GtLMagritteToolForGitCommitExamples >> commitChangesAndRejectEmptyCommit [
	<gtExample>
	<return: #Array>
	| directory repository file tool committed empty blankMessage missingRepository initialId |
	directory := FileLocator temp asFileReference
			/ ('gt4llm-commit-tool-' , UUID new asString).
	[ repository := GtIceRepositoryCreator new
			location: directory;
			subdirectory: 'src';
			createNewRepositoryNamed: directory basename.
	repository register.
	file := directory / 'file.txt'.
	file writeStreamDo: [ :stream | stream nextPutAll: 'initial' ].
	repository addFileToIndex: file basename.
	repository workingCopy
		commitChanges: repository workingCopy diffToReferenceCommit
		withMessage: 'Initial commit'
		force: true.
	initialId := repository headCommit id.
	file writeStreamDo: [ :stream | stream nextPutAll: 'changed' ].
	tool := GtLMagritteToolForGitCommit new.
	committed := (self
			executeTool: tool
			withArguments: {'repositoryName' -> repository name.
					'commitMessage' -> 'Change file'} asDictionary) result targetObject.
	self assert: (committed isKindOf: GtLGitRepositoryOperation).
	self assert: committed operation equals: 'commit'.
	self assert: committed commitId equals: repository headCommit id.
	self assert: committed commitId = initialId equals: false.
	empty := (self
			executeTool: tool
			withArguments: {'repositoryName' -> repository name.
					'commitMessage' -> 'No changes'} asDictionary) result targetObject.
	self assert: (empty isKindOf: GtLGitToolFailure).
	self assert: empty errorMessage equals: 'There are no changes to commit'.
	blankMessage := (self
			executeTool: tool
			withArguments: {'repositoryName' -> repository name.
					'commitMessage' -> '   '} asDictionary) result targetObject.
	self assert: (blankMessage isKindOf: GtLGitToolFailure).
	missingRepository := (self
			executeTool: tool
			withArguments: {'repositoryName' -> 'Gt4LlmMissingCommitRepository'.
					'commitMessage' -> 'Change file'} asDictionary) result targetObject.
	self assert: (missingRepository isKindOf: GtLMissingDomainObject) ]
		ensure: [ repository ifNotNil: [ repository gtTerminateFileReaders; forget ].
			directory exists ifTrue: [ directory gtDeleteAllWithRetries ] ].
	^ {committed.
		empty.
		blankMessage.
		missingRepository}
]
