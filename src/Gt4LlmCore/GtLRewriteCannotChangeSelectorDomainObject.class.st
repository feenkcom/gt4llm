"
I am the error that previewRewrite answers for a method-pattern rewrite that changes the selector of a method it matches: the rewrite would compile the new method in place of the method with the new selector, or fail when the class has none, and it would not update the senders. My errorMessage points to renameMethod.
"
Class {
	#name : #GtLRewriteCannotChangeSelectorDomainObject,
	#superclass : #GtLErroneousConditionDomainObject,
	#instVars : [
		'methodReference',
		'newSelector'
	],
	#category : #'Gt4LlmCore-Domain Objects'
}

{ #category : #accessing }
GtLRewriteCannotChangeSelectorDomainObject >> errorMessage [
	^ self messageText
]

{ #category : #magritte }
GtLRewriteCannotChangeSelectorDomainObject >> errorMessageDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Error message';
		accessor: #errorMessage;
		priority: 1;
		beRequired
]

{ #category : #views }
GtLRewriteCannotChangeSelectorDomainObject >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	^ aDataView magritteObject: [ self ]
]

{ #category : #accessing }
GtLRewriteCannotChangeSelectorDomainObject >> messageText [
	^ 'A method-pattern rewrite must keep the selector, but it changes the selector of {1} to {2}. Use renameMethod to change a selector'
		format: {methodReference signatureString.
				newSelector}
]

{ #category : #accessing }
GtLRewriteCannotChangeSelectorDomainObject >> methodReference [
	^ methodReference
]

{ #category : #accessing }
GtLRewriteCannotChangeSelectorDomainObject >> methodReference: aMethodReference [
	methodReference := aMethodReference
]

{ #category : #magritte }
GtLRewriteCannotChangeSelectorDomainObject >> methodReferenceDescription [
	<magritteDescription>
	^ GtLStringEncodedValueDescription new
		label: 'Method reference';
		accessor: #methodReference;
		valueClass: GtLMethodReference;
		comment: 'The method that the method pattern matches.';
		priority: 2;
		beRequired
]

{ #category : #accessing }
GtLRewriteCannotChangeSelectorDomainObject >> newSelector [
	^ newSelector
]

{ #category : #accessing }
GtLRewriteCannotChangeSelectorDomainObject >> newSelector: aString [
	newSelector := aString asString
]

{ #category : #magritte }
GtLRewriteCannotChangeSelectorDomainObject >> newSelectorDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'New selector';
		accessor: #newSelector;
		comment: 'The selector of the method that the rewrite would compile.';
		priority: 3;
		beRequired
]
