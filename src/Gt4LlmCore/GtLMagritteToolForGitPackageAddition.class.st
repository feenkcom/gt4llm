"
Adds an existing image package to a registered Iceberg Git repository.
"
Class {
	#name : #GtLMagritteToolForGitPackageAddition,
	#superclass : #GtLAbstractMagritteFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #accessing }
GtLMagritteToolForGitPackageAddition >> description [
	^ 'Add an existing image package to a registered local Iceberg Git repository by exact repository and package names. The package becomes part of the working copy; this does not commit or push. Rejects missing packages and packages already assigned to a repository.'
]

{ #category : #accessing }
GtLMagritteToolForGitPackageAddition >> name [
	^ 'addPackageToGitRepository'
]

{ #category : #magritte }
GtLMagritteToolForGitPackageAddition >> packageNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #packageName;
		label: 'Existing image package name';
		beRequired
]

{ #category : #private }
GtLMagritteToolForGitPackageAddition >> privatePerformToolCall: aToolCall inContext: aContext [
	| repositoryName packageName repository package assignedRepository |
	repositoryName := aToolCall arguments at: 'repositoryName'.
	packageName := aToolCall arguments at: 'packageName'.
	repository := IceRepository registry
			detect: [ :each | each name = repositoryName ]
			ifNone: [ ^ GtLMissingDomainObject new objectName: repositoryName ].
	((repository isKindOf: IceGitCliRepository)
		or: [ repository isKindOf: IceLibgitRepository ])
		ifFalse: [ ^ GtLGitToolFailure new
				errorMessage: 'The named repository is not a Git repository';
				yourself ].
	package := self packageOrganizer packageNamed: packageName ifAbsent: [ nil ].
	package ifNil: [ ^ GtLMissingDomainObject new objectName: packageName ].
	assignedRepository := IceRepository
			registeredRepositoryIncludingPackage: package.
	assignedRepository
		ifNotNil: [ ^ GtLGitToolFailure new
				errorMessage: 'The package already belongs to repository ' , assignedRepository name;
				yourself ].
	repository workingCopy addPackageNamed: packageName.
	Iceberg announcer announce: (IceRepositoryModified new repository: repository).
	^ GtLGitPackageAddition new
		repositoryName: repositoryName;
		packageName: packageName;
		yourself
]

{ #category : #magritte }
GtLMagritteToolForGitPackageAddition >> repositoryNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #repositoryName;
		label: 'Exact registered repository name';
		beRequired
]
