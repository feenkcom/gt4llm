"
A rejected local Git tool operation with an explanation the caller can act on.
"
Class {
	#name : #GtLGitToolFailure,
	#superclass : #GtLErroneousConditionDomainObject,
	#instVars : [
		'errorMessage'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #accessing }
GtLGitToolFailure >> errorMessage [
	^ errorMessage
]

{ #category : #accessing }
GtLGitToolFailure >> errorMessage: aString [
	errorMessage := aString
]

{ #category : #magritte }
GtLGitToolFailure >> errorMessageDescription [
	<magritteDescription>
	^ MAStringDescription new
		accessor: #errorMessage;
		beReadOnly
]

{ #category : #'llm views' }
GtLGitToolFailure >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	^ aDataView magritteObject: [ self ]
]

{ #category : #accessing }
GtLGitToolFailure >> messageText [
	^ self errorMessage
]
