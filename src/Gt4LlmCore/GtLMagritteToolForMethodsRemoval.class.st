"
Magritte-based tool for removing multiple methods from classes.
"
Class {
	#name : #GtLMagritteToolForMethodsRemoval,
	#superclass : #GtLAbstractMagritteFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #accessing }
GtLMagritteToolForMethodsRemoval >> description [
	^ 'Removes multiple methods across classes and reports each result, in the order of the methodReferences argument.

Only methods defined by the class or trait itself are removed. For an inherited method, a method provided by a trait, a method that a trait requires or a trait conflict, the entry is the error that getCodeOfMethods answers: definingMethodReference names the method that holds the source, or the requirement in the trait; for a trait conflict, conflictingMethodReferences lists the conflicting methods, and conflictLocationReference names the method where they conflict, or is null when they conflict in the requested class itself. Removing a method from a trait removes it, and its aliases, from every class that uses the trait, except where a class overrides it.

Arguments:
- methodReferences: the method references of the methods to remove. '
		, GtLMethodReference encodedStringFormDescription
		, '

If a method reference does not parse, no method is removed: the answer is a single errorMessage that names each such entry by its 0-based path, such as @[methodReferences/1], with the value and the reason. An unknown class or method answers an error with the errorMessage "X is not found" and the missingObjectName X, where X is the class name or the reference that is not found.

Example JSON arguments:
{
  "methodReferences": ["MyClass>>#method1", "MyClass class>>#method2"]
}

Example JSON response:
{
  "methods": [
    {"methodReference": "MyClass>>#method1", "status": "removed"},
    {"methodReference": "MyClass class>>#method2", "status": "removed"}
  ]
}'
]

{ #category : #magritte }
GtLMagritteToolForMethodsRemoval >> methodReferencesDescription [
	<magritteDescription>
	^ GtLStringEncodedValuesDescription new
		accessor: #methodReferences;
		valueClass: GtLMethodReference;
		comment: 'The method references of the methods to remove.';
		beRequired
]

{ #category : #accessing }
GtLMagritteToolForMethodsRemoval >> name [
	^ 'removeMethods'
]

{ #category : #'tool api' }
GtLMagritteToolForMethodsRemoval >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	| methodReferences results |
	
	methodReferences :=  aToolCall arguments at: 'methodReferences'.
	results := methodReferences collect: [ :aMethodReference |
		self removeMethodNamed: aMethodReference ].
		
	^ GtLMethodsRemovalResult new
		methods: results asArray;
		yourself
]

{ #category : #private }
GtLMagritteToolForMethodsRemoval >> removeMethodNamed: aMethodReference [
	<gsCode: ' | className targetClass behavior selector removedMethod classDescription |
 className := aMethodReference methodClassName.
 className = ''Trait'' ifTrue: [
 ^ GtLProblemDomainObject new errorMessage: ''GemStone does not support Trait modification'' ].
 targetClass := GsSession currentSession objectNamed: className asSymbol.
 targetClass ifNil: [ ^ GtLMissingDomainObject new objectName: className ].
 targetClass isBehavior ifFalse: [ ^ GtLProblemDomainObject new errorMessage: ''Target must be a class'' ].
 targetClass isTrait ifTrue: [
 ^ GtLProblemDomainObject new errorMessage: ''GemStone does not support Trait modification'' ].
 behavior := aMethodReference isClassSide ifTrue: [ targetClass class ] ifFalse: [ targetClass ].
 selector := aMethodReference methodName asSymbol.
 (behavior includesSelector: selector environmentId: 0) ifFalse: [
 ^ GtLMissingDomainObject new objectName: aMethodReference signatureString ].
 removedMethod := GtLMethodWithSource new
 methodReference: aMethodReference;
 sourceCode: (behavior compiledMethodAt: selector environmentId: 0) sourceString;
 yourself.
 classDescription := GtLClassDefinitionDescription fromClass: targetClass.
 [ behavior removeSelector: selector environmentId: 0 ]
 on: Error do: [ :error |
 ^ GtLExceptionDomainObject new
 freeze: error;
 errorReason: ''Error while removing method'' ].
 ^ GtLMethodRemovalResult new
 targetClass: classDescription;
 removedMethod: removedMethod;
 status: ''removed'';
 yourself'>
	^ GtLMagritteToolForMethodRemoval new
		removeMethodNamed: aMethodReference
]
