"
Holds information about multiple files or directories.
"
Class {
	#name : #GtLFilesInformation,
	#superclass : #Object,
	#instVars : [
		'files'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #accessing }
GtLFilesInformation >> files [
	^ files
]

{ #category : #accessing }
GtLFilesInformation >> files: aCollection [
	files := aCollection
]

{ #category : #magritte }
GtLFilesInformation >> filesDescription [
	<magritteDescription>

	^ MAToManyRelationDescription new
		label: 'Files';
		accessor: #files;
		classes: {GtLFileInformation};
		beRequired
]

{ #category : #'gt-view' }
GtLFilesInformation >> gtFilesFor: aView [
	<gtView>
	<gtLlmView>
	^ aView columnedList
		title: 'Files';
		priority: 1;
		items: [ self files ];
		column: 'Path' text: [ :each | each path ];
		column: 'Type' text: [ :each | each type ];
		column: 'Size' text: [ :each | each size printString ];
		column: 'Permissions' text: [ :each | each permissions ]
]

{ #category : #testing }
GtLFilesInformation >> isGtLlmErrorDomainObject [
	"I am an error only when no file information was read: with some files I am a result, and each failure is one of my files"

	| results |
	results := self files ifNil: [ ^ false ].
	^ results notEmpty
		and: [ results allSatisfy: [ :each | each isGtLlmErrorDomainObject ] ]
]

{ #category : #'llm views' }
GtLFilesInformation >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	
	^ aDataView magritteObject: [ self ]
]
