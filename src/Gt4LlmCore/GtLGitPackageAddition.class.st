"
The result of adding an existing image package to a registered Git repository.
"
Class {
	#name : #GtLGitPackageAddition,
	#superclass : #Object,
	#instVars : [
		'repositoryName',
		'packageName'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #'llm views' }
GtLGitPackageAddition >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	^ aDataView magritteObject: [ self ]
]

{ #category : #accessing }
GtLGitPackageAddition >> packageName [
	^ packageName
]

{ #category : #accessing }
GtLGitPackageAddition >> packageName: aString [
	packageName := aString
]

{ #category : #magritte }
GtLGitPackageAddition >> packageNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #packageName;
		beReadOnly
]

{ #category : #accessing }
GtLGitPackageAddition >> repositoryName [
	^ repositoryName
]

{ #category : #accessing }
GtLGitPackageAddition >> repositoryName: aString [
	repositoryName := aString
]

{ #category : #magritte }
GtLGitPackageAddition >> repositoryNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #repositoryName;
		beReadOnly
]
