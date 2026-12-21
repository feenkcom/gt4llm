"
Examples for adding packages to Git repositories through the LLM tool.
"
Class {
	#name : #GtLMagritteToolForGitPackageAdditionExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#category : #'Gt4LlmCore-Examples-Examples'
}

{ #category : #examples }
GtLMagritteToolForGitPackageAdditionExamples >> addExistingPackageAndRejectInvalidRequests [
	<gtExample>
	<return: #Array>
	| directory repository packageName tool result duplicate missingPackage missingRepository |
	directory := FileLocator temp asFileReference
			/ ('gt4llm-package-addition-' , UUID new asString).
	packageName := 'Gt4LlmTemporaryPackage' , UUID new asString copyWithout: $-.
	tool := GtLMagritteToolForGitPackageAddition new.
	[ repository := GtIceRepositoryCreator new
			location: directory;
			subdirectory: 'src';
			createNewRepositoryNamed: directory basename.
	repository register.
	(RBAddPackageChange addPackageNamed: packageName) execute.
	result := (self
			executeTool: tool
			withArguments: {'repositoryName' -> repository name.
					'packageName' -> packageName} asDictionary) result targetObject.
	self assert: result repositoryName equals: repository name.
	self assert: result packageName equals: packageName.
	self assert: (repository workingCopy includesPackageNamed: packageName).
	duplicate := (self
			executeTool: tool
			withArguments: {'repositoryName' -> repository name.
					'packageName' -> packageName} asDictionary) result targetObject.
	self assert: (duplicate isKindOf: GtLGitToolFailure).
	missingPackage := (self
			executeTool: tool
			withArguments: {'repositoryName' -> repository name.
					'packageName' -> 'Gt4LlmPackageThatDoesNotExist'} asDictionary) result
			targetObject.
	self assert: (missingPackage isKindOf: GtLMissingDomainObject).
	missingRepository := (self
			executeTool: tool
			withArguments: {'repositoryName' -> 'Gt4LlmRepositoryThatDoesNotExist'.
					'packageName' -> packageName} asDictionary) result targetObject.
	self assert: (missingRepository isKindOf: GtLMissingDomainObject) ]
		ensure: [ repository ifNotNil: [ repository gtTerminateFileReaders; forget ].
			(self packageOrganizer includesPackageNamed: packageName)
				ifTrue: [ (RBRemovePackageChange removePackageNamed: packageName) execute ].
			directory exists ifTrue: [ directory gtDeleteAllWithRetries ] ].
	^ {result.
		duplicate.
		missingPackage.
		missingRepository}
]
