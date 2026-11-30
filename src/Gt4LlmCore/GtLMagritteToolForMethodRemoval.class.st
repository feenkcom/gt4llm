"
Magritte-based tool for removing a method from a class.
"
Class {
	#name : #GtLMagritteToolForMethodRemoval,
	#superclass : #GtLAbstractMagritteFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #accessing }
GtLMagritteToolForMethodRemoval >> description [
	^ 'Removes a method from its class and reports the result.

Only a method defined by the class or trait itself is removed. For an inherited method, a method provided by a trait, a method that a trait requires or a trait conflict, the result is the error that getCodeOfMethod answers: definingMethodReference names the method that holds the source, or the requirement in the trait; for a trait conflict, conflictingMethodReferences lists the conflicting methods, and conflictLocationReference names the method where they conflict, or is null when they conflict in the requested class itself. Removing a method from a trait removes it, and its aliases, from every class that uses the trait, except where a class overrides it.

Arguments:
- methodReference: the method reference of the method to remove. '
		, GtLMethodReference encodedStringFormDescription
		, '

If the method reference does not parse, no method is removed: the answer is a single errorMessage that names the argument by its path, @[methodReference], with the value and the reason. An unknown class or method answers an error with the errorMessage "X is not found" and the missingObjectName X, where X is the class name or the reference that is not found.

Example JSON arguments:
{
  "methodReference": "MyClass>>#myMethod"
}

Example JSON response:
{
  "methodReference": "MyClass>>#myMethod",
  "status": "removed"
}'
]

{ #category : #magritte }
GtLMagritteToolForMethodRemoval >> methodReferenceDescription [
	<magritteDescription>
	^ GtLStringEncodedValueDescription new
		accessor: #methodReference;
		valueClass: GtLMethodReference;
		comment: 'The method reference of the method to remove.';
		beRequired
]

{ #category : #accessing }
GtLMagritteToolForMethodRemoval >> name [
	^ 'removeMethod'
]

{ #category : #'tool execution' }
GtLMagritteToolForMethodRemoval >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	^ self removeMethodNamed: (aToolCall arguments at: 'methodReference')
]

{ #category : #private }
GtLMagritteToolForMethodRemoval >> removeMethod: aMethod [
	| behavior methodWithSource classDescription |
	behavior := aMethod methodClass.
	methodWithSource := GtLMethodWithSource fromCompiledMethod: aMethod.
	classDescription := GtLClassDefinitionDescription
			fromClass: behavior instanceSide.
	[ behavior removeSelector: aMethod selector ]
		on: Error
		do: [ :ex | 
			^ GtLExceptionDomainObject new
				freeze: ex;
				errorReason: 'Error while removing method' ].
	^ GtLMethodRemovalResult new
		targetClass: classDescription;
		removedMethod: methodWithSource;
		status: 'removed';
		yourself
]

{ #category : #'tool execution' }
GtLMagritteToolForMethodRemoval >> removeMethodNamed: aMethodReference [
	^ aMethodReference
		compiledMethodIfPresent: [ :aMethod | self removeMethod: aMethod ]
		ifMissing: [ :anErrorResult | anErrorResult ]
]
