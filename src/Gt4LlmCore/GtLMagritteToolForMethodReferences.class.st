"
Magritte-based tool for retrieving method references.
"
Class {
	#name : #GtLMagritteToolForMethodReferences,
	#superclass : #GtLAbstractMagritteFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #accessing }
GtLMagritteToolForMethodReferences >> description [
	^ 'Finds the senders of a selector: the methods that send it or name it as a symbol. Each method is listed once, at the class or trait that defines it: a method provided by a trait is listed only at the trait.

Arguments:
- methodName: a selector, such as at:put:, not a method reference. A method reference, such as Foo>>#bar, answers an errorMessage.

Return values:
- foundMethods: array of method references, such as Foo>>#bar or Foo class>>#bar
- mayHaveMore: boolean indicating if there are more matches than returned

Example JSON arguments:
{
  "methodName": "privatePerformToolCall:inContext:"
}

Example JSON response:
{
  "foundMethods": ["GtLAbstractMagritteFunctionTool>>#performToolCall:inContext:"],
  "mayHaveMore": false
}'
]

{ #category : #accessing }
GtLMagritteToolForMethodReferences >> methodNameDescription [
	<magritteDescription>

	^ MAStringDescription new
		label: 'Method name';
		accessor: #methodName;
		comment: 'A selector, such as at:put:, not a method reference.';
		beRequired
]

{ #category : #accessing }
GtLMagritteToolForMethodReferences >> name [
	^ 'methodReferences'
]

{ #category : #private }
GtLMagritteToolForMethodReferences >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	| arguments methodName selector references |
	arguments := aToolCall arguments ifNil: [ Dictionary new ].
	methodName := arguments at: 'methodName'.

	(methodName trimBoth isEmpty)
		ifTrue: [ ^ GtLMissingArgumentDomainObject new
				arguments: arguments;
				missingArgument: 'methodName' ].
	(self selectorArgumentProblemOf: 'methodName' in: arguments)
		ifNotNil: [ :aProblem | ^ aProblem ].

	selector := methodName asSymbol.
	references := self
		gtDo: [ (selector gtReferences result toArray
			await: GtLSettings futureExecutionConfiguration) wait ]
		gemstoneDo: [ (ClassOrganizer gtDefault referencesTo: selector) first ].

	^ GtLMethodsSearchResult fromReferences: references
]
