Class {
	#name : #GtLFilesContents,
	#superclass : #Object,
	#instVars : [
		'files'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #accessing }
GtLFilesContents >> files [
	^ files
]

{ #category : #accessing }
GtLFilesContents >> files: aCollection [
	files := aCollection
]

{ #category : #accessing }
GtLFilesContents >> filesDescription [
	<magritteDescription>

	^ MAToManyRelationDescription new
			accessor: #files;
			classes: {GtLFileContentsDomainObject};
			beRequired
]

{ #category : #views }
GtLFilesContents >> gtFilesFor: aView [
	<gtView>
	<gtLlmView>
	^ aView columnedList
		title: 'Files';
		priority: 1;
		items: [ self files ];
		column: 'File' text: [ :each | each path ];
		column: 'Content' text: [ :each | 
			(each contents first: (100 min: each contents size)) ]
]

{ #category : #testing }
GtLFilesContents >> isGtLlmErrorDomainObject [
	"I am an error only when no file contents was read: with some files I am a result, and each failure is one of my files"

	| results |
	results := self files ifNil: [ ^ false ].
	^ results notEmpty
		and: [ results allSatisfy: [ :each | each isGtLlmErrorDomainObject ] ]
]

{ #category : #'llm views' }
GtLFilesContents >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	
	^ aDataView magritteObject: [ self ]
]
