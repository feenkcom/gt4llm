"
Checks MCP serialization of Git tool results and failures.
"
Class {
	#name : #GtLGitToolSerializationExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples-Examples'
}

{ #category : #examples }
GtLGitToolSerializationExamples >> gitResultsSerializeForMcp [
	<gtExample>
	<return: #Array>
	| objects serialized |
	objects := {GtLGitPackageAddition new
				repositoryName: 'repo';
				packageName: 'Package';
				yourself.
			GtLGitBranchCreation new
				repositoryName: 'repo';
				branchName: 'feature';
				commitId: 'abc';
				yourself.
			GtLGitBranchMerge new
				repositoryName: 'repo';
				sourceBranchName: 'feature';
				targetBranchName: 'main';
				commitId: 'def';
				squashed: true;
				yourself.
			GtLGitRepositoryOperation new
				repositoryName: 'repo';
				branchName: 'main';
				commitId: 'def';
				operation: 'fetch';
				remoteNames: 'origin';
				yourself.
			GtLGitToolFailure new
				errorMessage: 'Package already belongs to repo';
				yourself}.
	serialized := objects
			collect: [ :each | 
				| contents |
				contents := (GtLWrappedObjectModel new model: each)
						serializeForMCPResponseOutput.
				self assert: contents size equals: 1.
				STONJSON fromString: (contents first at: 'text') ].
	self assert: (serialized first at: 'packageName') equals: 'Package'.
	self assert: (serialized second at: 'branchName') equals: 'feature'.
	self assert: (serialized third at: 'squashed') equals: true.
	self assert: (serialized fourth at: 'operation') equals: 'fetch'.
	self
		assert: (serialized fifth at: 'errorMessage')
		equals: 'Package already belongs to repo'.
	^ serialized
]
