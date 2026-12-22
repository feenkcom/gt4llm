"
I show the lookupGitRepository tool ({{gtClass:GtLMagritteToolForGitRepositoryLookup}}): it describes a repository of the image.
"
Class {
	#name : #GtLMagritteToolForGitRepositoryLookupExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#category : #'Gt4LlmCore-Examples-Examples'
}

{ #category : #examples }
GtLMagritteToolForGitRepositoryLookupExamples >> lookupRepositoryAnswersItsBranchAndOrigin [
	"The description of a repository has the name of its branch and the URL of its origin (empty without origin).
	The example makes its own repository in a temporary directory and registers it only while the tool looks it up"

	<gtExample>
	<return: #Array>
	| aDirectory anOriginUrl aRepository answers |
	aDirectory := FileLocator temp asFileReference / ('gt4llm-git-lookup-' , UUID new asString).
	anOriginUrl := 'https://example.com/gt4llm/lookup.git'.
	[ | aDescription aCall |
	aRepository := GtIceRepositoryCreator new
			location: aDirectory;
			subdirectory: 'src';
			createNewRepositoryNamed: aDirectory basename.
	aDescription := GtLGitRepositoryDescription new
			repository: (GtGitRepository fromIcebergRepository: aRepository);
			yourself.
	self assert: aDescription origin equals: ''.
	aRepository addRemote: (IceGitRemote name: 'origin' url: anOriginUrl).
	aRepository register.
	aCall := self
			executeTool: GtLMagritteToolForGitRepositoryLookup new
			withArguments: {'repositoryName' -> aRepository name} asDictionary.
	aDescription := aCall result targetObject.
	answers := {aDescription repositoryName. aDescription branch. aDescription origin}.
	self
		assert: answers
		equals: {aRepository name. aRepository head name. anOriginUrl} ]
		ensure: [ aRepository ifNotNil: [ aRepository gtTerminateFileReaders; forget ].
			aDirectory exists ifTrue: [ aDirectory gtDeleteAllWithRetries ] ].
	^ answers
]
