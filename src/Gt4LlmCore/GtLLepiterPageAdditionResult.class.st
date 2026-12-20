"
I describe a page that was created, as createLepiterPage answers it: `newPage` is its snapshot just after the creation. My status is 'created'.
"
Class {
	#name : #GtLLepiterPageAdditionResult,
	#superclass : #GtLLepiterPageChangeResult,
	#instVars : [
		'newPage'
	],
	#category : #'Gt4LlmCore-Magritte Objects'
}

{ #category : #views }
GtLLepiterPageAdditionResult >> gtViewChangeIcon [
	^ self class additionIcon
]

{ #category : #initialization }
GtLLepiterPageAdditionResult >> initialize [
	super initialize.
	status := 'created'
]

{ #category : #refactoring }
GtLLepiterPageAdditionResult >> llmChangeKind [
	^ 'added page'
]

{ #category : #accessing }
GtLLepiterPageAdditionResult >> newPage [
	^ newPage
]

{ #category : #accessing }
GtLLepiterPageAdditionResult >> newPage: aPageWithContent [
	newPage := aPageWithContent
]

{ #category : #accessing }
GtLLepiterPageAdditionResult >> newStatePage [
	^ newPage
]

{ #category : #accessing }
GtLLepiterPageAdditionResult >> targetPage [
	^ newPage
]
