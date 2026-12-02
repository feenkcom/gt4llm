"
Magritte-based tool for retrieving method source code in a GtRBNamespace model. Takes a method reference ({{gtClass:GtLMethodReference}}) as parameter.
"
Class {
	#name : #GtLRefactoringToolForMethodSource,
	#superclass : #GtLAbstractRefactoringMagritteTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #'llm-generated' }
GtLRefactoringToolForMethodSource >> description [
	^ 'Gets the source code of a method of the refactoring model.

Arguments:
- methodReference: the method reference of the method whose source code to get. '
		, GtLMethodReference encodedStringFormDescription
		, '

Example JSON arguments:
{
  "methodReference": "Collection class>>#withAll:"
}'
]

{ #category : #magritte }
GtLRefactoringToolForMethodSource >> methodReferenceDescription [
	<magritteDescription>
	^ GtLStringEncodedValueDescription new
		accessor: #methodReference;
		valueClass: GtLMethodReference;
		beRequired
]

{ #category : #'llm-generated' }
GtLRefactoringToolForMethodSource >> name [
	^ 'rbMethodSource'
]

{ #category : #executing }
GtLRefactoringToolForMethodSource >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	| aReference targetClass searchClass method |
	self model
		ifNil: [ ^ GtLMissingInformationDomainObject new
				missingModelName: 'model' ].
	aReference := aToolCall arguments at: 'methodReference'.
	
	targetClass := self model classNamed: aReference methodClassName.
	targetClass ifNil: [ ^ GtLMissingDomainObject new objectName: aReference methodClassName ].
	searchClass := aReference isClassSide
			ifTrue: [ targetClass classSide ]
			ifFalse: [ targetClass ].
	method := searchClass methodFor: aReference methodName asSymbol.
	method
		ifNil: [ ^ GtLMissingDomainObject new
				objectName: aReference signatureString ].
	^ GtLRefactoringMethodSourceCodeDomainObject new
		model: self model;
		method: method
]
