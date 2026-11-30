"
Magritte-based tool for looking up class descriptions.
"
Class {
	#name : #GtLMagritteToolForClassLookup,
	#superclass : #GtLAbstractMagritteFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #magritte }
GtLMagritteToolForClassLookup >> classNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Class name';
		accessor: #className;
		comment: 'The name of the class or trait, without " class".';
		beRequired
]

{ #category : #accessing }
GtLMagritteToolForClassLookup >> description [
	^ 'Answers the definition of a class or trait: currentClassName, superclassName (null for a trait), isTrait, packageName, packageTagName (null without a tag), comment, instanceSlotNames and classSlotNames (the instance variables and class instance variables that the class defines itself, not inherited ones or ones of its traits), classVariableNames, and traitCompositionString, such as "TMyTrait + TOtherTrait", or "{}" without traits.

allInstanceMethodNames and allClassMethodNames are the selectors of each side: its own methods, extension methods from other packages and methods provided by its traits, but not inherited methods. For a method provided by a trait, getCodeOfMethods names the trait method that holds the source.

An unknown name answers an errorMessage.

Example JSON arguments:
{"className": "Collection"}'
]

{ #category : #accessing }
GtLMagritteToolForClassLookup >> name [
	^ 'lookupClass'
]

{ #category : #private }
GtLMagritteToolForClassLookup >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	| arguments className class |
	arguments := aToolCall arguments.
	
	className := arguments at: 'className'.
	class := className
		asClassIfAbsent: [ ^ GtLMissingDomainObject new objectName: className ].

	^ GtLClassDescription fromClass: class
]
