Class {
	#name : #GtLMagritteToolForMethodSource,
	#superclass : #GtLAbstractMagritteFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #accessing }
GtLMagritteToolForMethodSource >> description [
	^ 'Gets the source code of a method.

Arguments:
- methodReference: the method reference of the method whose source code to get. '
		, GtLMethodReference encodedStringFormDescription
		, '

Only a method defined by the class or trait itself is returned. For an inherited method or a method provided by a trait, the result is an error whose definingMethodReference names the method that holds the source; ask for that method instead. For a method that a trait requires, definingMethodReference names the requirement in the trait. For a trait conflict, conflictingMethodReferences lists the conflicting methods, and conflictLocationReference names the method where they conflict, or is null when they conflict in the requested class itself. If the method reference does not parse, no method is read: the answer is a single errorMessage that names the argument by its path, @[methodReference], with the value and the reason. An unknown class or method answers an error with the errorMessage "X is not found" and the missingObjectName X, where X is the class name or the reference that is not found.

Example JSON arguments:
{
  "methodReference": "Collection class>>#withAll:"
}

Example JSON response:
{
  "methodReference": "Collection class>>#withAll:",
  "sourceCode": "..."
}'
]

{ #category : #descriptions }
GtLMagritteToolForMethodSource >> methodReferenceDescription [
	<magritteDescription>
	^ GtLStringEncodedValueDescription new
		accessor: #methodReference;
		valueClass: GtLMethodReference;
		comment: 'The method reference of the method whose source code to get.';
		beRequired
]

{ #category : #accessing }
GtLMagritteToolForMethodSource >> name [
	^ 'getCodeOfMethod'
]

{ #category : #execution }
GtLMagritteToolForMethodSource >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	^ (aToolCall arguments at: 'methodReference')
		methodObjectIfMissing: [ :anErrorResult | anErrorResult ]
]
