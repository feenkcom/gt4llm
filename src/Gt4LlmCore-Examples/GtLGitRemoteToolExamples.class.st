"
Creates temporary local Git repositories for {{gtClass:GtLMagritteToolForGitPushExamples}}, pull, and fetch examples. The fixture never contacts a hosted remote.
"
Class {
	#name : #GtLGitRemoteToolExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#category : #'Gt4LlmCore-Examples-Examples'
}

{ #category : #private }
GtLGitRemoteToolExamples >> withClonedRepositoryDo: aBlock [
	| directory sourceLocation cloneLocation source clone file |
	directory := FileLocator temp asFileReference
			/ ('gt4llm-remote-tools-' , UUID new asString).
	sourceLocation := directory / 'source'.
	cloneLocation := directory / 'clone'.
	[ source := GtIceRepositoryCreator new
			location: sourceLocation;
			subdirectory: 'src';
			createNewRepositoryNamed: directory basename , '-source'.
	source register.
	file := sourceLocation / 'file.txt'.
	file writeStreamDo: [ :stream | stream nextPutAll: 'initial' ].
	source addFileToIndex: file basename.
	source workingCopy
		commitChanges: source workingCopy diffToReferenceCommit
		withMessage: 'Initial commit'
		force: true.
	clone := GtIceRepositoryCreator new
			location: cloneLocation;
			url: source location resolve asUrl asString;
			cloneRepository.
	clone name: directory basename , '-clone'.
	clone register.
	^ aBlock value: source value: clone ]
		ensure: [ clone ifNotNil: [ clone gtTerminateFileReaders; forget ].
			source ifNotNil: [ source gtTerminateFileReaders; forget ].
			directory exists ifTrue: [ directory gtDeleteAllWithRetries ] ]
]
