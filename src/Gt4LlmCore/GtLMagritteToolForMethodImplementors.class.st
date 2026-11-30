"
Magritte-based tool for retrieving method implementors.
"
Class {
	#name : #GtLMagritteToolForMethodImplementors,
	#superclass : #GtLAbstractMagritteFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #accessing }
GtLMagritteToolForMethodImplementors >> description [
	^ 'Finds the methods that implement a selector. Each method is listed once, at the class or trait that defines it: a method provided by a trait is listed only at the trait.

Arguments:
- methodName: a selector, such as at:put:, not a method reference. A method reference, such as Foo>>#bar, answers an errorMessage.

Return values:
- foundMethods: array of method references, such as Foo>>#bar or Foo class>>#bar
- mayHaveMore: boolean indicating if there are more matches than returned

Example JSON arguments:
{
  "methodName": "performToolCall:"
}

Example JSON response:
{
  "foundMethods": ["GtLAbstractFunctionTool>>#performToolCall:"],
  "mayHaveMore": false
}'
]

{ #category : #accessing }
GtLMagritteToolForMethodImplementors >> methodNameDescription [
	<magritteDescription>

	^ MAStringDescription new
		label: 'Method name';
		accessor: #methodName;
		comment: 'A selector, such as at:put:, not a method reference.';
		beRequired
]

{ #category : #accessing }
GtLMagritteToolForMethodImplementors >> name [
	^ 'getImplementors'
]

{ #category : #private }
GtLMagritteToolForMethodImplementors >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	| arguments methodName selector implementors |
	arguments := aToolCall arguments ifNil: [ Dictionary new ].
	methodName := arguments at: 'methodName'.

	(methodName trimBoth isEmpty)
		ifTrue: [ ^ GtLMissingArgumentDomainObject new
				arguments: arguments;
				missingArgument: 'methodName' ].
	(self selectorArgumentProblemOf: 'methodName' in: arguments)
		ifNotNil: [ :aProblem | ^ aProblem ].

	selector := methodName asSymbol.
	implementors := self
		gtDo: [ (selector gtImplementors result toArray
			await: GtLSettings futureExecutionConfiguration) wait ]
		gemstoneDo: [ ClassOrganizer gtDefault implementorsOf: selector ].

	^ GtLMethodsSearchResult fromReferences: implementors
]
