Class {
	#name : #GtLMagritteToolForMethodsSource,
	#superclass : #GtLAbstractMagritteFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #accessing }
GtLMagritteToolForMethodsSource >> description [
	^ 'Gets the source code of methods, in the order of the methodReferences argument.

Arguments:
- methodReferences: the method references of the methods whose source code to get. '
		, GtLMethodReference encodedStringFormDescription
		, '

Only methods defined by the class or trait itself are returned. For an inherited method or a method provided by a trait, the entry is an error whose definingMethodReference names the method that holds the source; ask for that method instead. For a method that a trait requires, definingMethodReference names the requirement in the trait. For a trait conflict, conflictingMethodReferences lists the conflicting methods, and conflictLocationReference names the method where they conflict, or is null when they conflict in the requested class itself. If a method reference does not parse, no method is read: the answer is a single errorMessage that names each such entry by its 0-based path, such as @[methodReferences/1], with the value and the reason. An unknown class or method answers an error with the errorMessage "X is not found" and the missingObjectName X, where X is the class name or the reference that is not found.

Example JSON arguments:
{
  "methodReferences": ["Collection class>>#withAll:", "GtLMagritteToolForMethodsSource>>#privatePerformToolCall:inContext:"]
}

Example JSON response:
{
  "methods": [
    {"methodReference": "Collection class>>#withAll:", "sourceCode": "..."},
    {"methodReference": "GtLMagritteToolForMethodsSource>>#privatePerformToolCall:inContext:", "sourceCode": "..."}
  ]
}

Example JSON response for an inherited method:
{
  "methods": [
    {"definingMethodReference": "Collection>>#isEmpty", "errorMessage": "OrderedCollection>>#isEmpty is not defined in its own class: it is inherited. Its source is Collection>>#isEmpty", "missingObjectName": "OrderedCollection>>#isEmpty"}
  ]
}'
]

{ #category : #descriptions }
GtLMagritteToolForMethodsSource >> methodReferencesDescription [
	<magritteDescription>
	^ GtLStringEncodedValuesDescription new
		accessor: #methodReferences;
		valueClass: GtLMethodReference;
		comment: 'The method references of the methods whose source code to get.';
		beRequired
]

{ #category : #accessing }
GtLMagritteToolForMethodsSource >> name [
	^ 'getCodeOfMethods'
]

{ #category : #execution }
GtLMagritteToolForMethodsSource >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	| methodObjects |
	methodObjects := (aToolCall arguments at: 'methodReferences')
			collect: [ :aReference | 
				aReference methodObjectIfMissing: [ :anErrorResult | anErrorResult ] ].
	^ GtLMethodsWithSource new 
			methods: methodObjects asArray
]
