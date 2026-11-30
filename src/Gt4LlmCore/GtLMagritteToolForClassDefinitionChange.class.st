"
Magritte-based tool for changing a class signature (superclass, instance variables, class variables, and package).
"
Class {
	#name : #GtLMagritteToolForClassDefinitionChange,
	#superclass : #GtLAbstractMagritteFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #'private - change' }
GtLMagritteToolForClassDefinitionChange >> applyClassChangeUsing: extractor [
	<gsCode: ' | oldClass updatedClass originalDescription dictionary |
 oldClass := extractor targetClass.
 originalDescription := GtLClassDefinitionDescription fromClass: oldClass.
 [
 dictionary := System myUserProfile symbolList detect: [ :each |
 (each at: oldClass name ifAbsent: [ nil ]) == oldClass ].
 updatedClass := extractor superclass
 subclass: oldClass name
 instVarNames: extractor instanceVariables
 classVars: extractor classVariables
 classInstVars: extractor classInstanceVariables
 poolDictionaries: oldClass sharedPools
 category: extractor packageName
 inDictionary: dictionary
 options: #().
 updatedClass == oldClass ifFalse: [
 oldClass selectors do: [ :selector |
 updatedClass compileMethod: (oldClass compiledMethodAt: selector) sourceString
 category: (oldClass categoryOfSelector: selector) environmentId: 0 ].
 oldClass class selectors do: [ :selector |
 updatedClass class compileMethod: (oldClass class compiledMethodAt: selector) sourceString
 category: (oldClass class categoryOfSelector: selector) environmentId: 0 ] ].
 updatedClass comment: oldClass comment.
 ClassOrganizer gtDefault addClass: updatedClass
 ] on: Error do: [ :error | ^ GtLProblemDomainObject new errorMessage: error description ].
 ^ GtLClassModificationResult new
 originalClass: originalDescription;
 updatedClass: (GtLClassDefinitionDescription fromClass: updatedClass);
 yourself'>
	| updatedClass originalDescription |
	
	"Capture original state before modifying"
	originalDescription := GtLClassDefinitionDescription 
		fromClass: extractor targetClass.
	
	updatedClass := [
		| builder |
		builder := ShiftClassBuilder new.
		builder fillFor: extractor targetClass.
		builder superclass: extractor superclass.
		builder traitComposition: extractor traitComposition. 
		builder slots: extractor instanceVariables.
		builder classSlots: extractor classInstanceVariables.
		builder sharedVariables: extractor classVariables.
		builder package: extractor packageName.
		builder tag: extractor packageTagName.
		
		extractor targetClass isTrait ifTrue: [ builder beTrait ].
		
		builder install ]
		on: Error
		do: [ :error |
			^ (GtLExceptionDomainObject freeze: error)
					errorReason: 'Error while changing class signature' ].
	
	^ GtLClassModificationResult new
		originalClass: originalDescription;
		updatedClass: (GtLClassDefinitionDescription fromClass: updatedClass);
		yourself
]

{ #category : #'magritte-description' }
GtLMagritteToolForClassDefinitionChange >> classChangeRequestDescription [
	<magritteDescription>
	^ MAToOneRelationDescription new
		accessor: #classChangeRequest;
		classes: { GtLClassChangeRequest };
		beRequired
]

{ #category : #accessing }
GtLMagritteToolForClassDefinitionChange >> description [
	^ 'Changes the definition of a class or trait: its superclass, instance variables, class instance variables, class variables, trait composition, package and package tag. A trait takes no superclassName and no classVariables.

A given list or traitCompositionString replaces the whole current one, so include what to keep, as lookupClass answers it: instanceVariables, classInstanceVariables and classVariables take its instanceSlotNames, classSlotNames and classVariableNames, which leave out the slots of the traits, and traitCompositionString takes its traitCompositionString as it is, such as "TFoo + TBar". Omitted fields and empty lists keep their current value, so a list cannot remove the last variable; "{}" removes all the traits.

The response is the new definition: currentClassName, superclassName, packageName, instanceSlotNames, classSlotNames, classVariableNames and traitCompositionString.

Example JSON arguments, adding the trait TBar and the class variable Cache to a class that uses TFoo and has the class variables A and B:
{"classChangeRequest": {"targetClassName": "MyClass", "traitCompositionString": "TFoo + TBar", "classVariables": ["A", "B", "Cache"]}}'
]

{ #category : #accessing }
GtLMagritteToolForClassDefinitionChange >> name [
	^ 'changeClassOrTraitSignature'
]

{ #category : #private }
GtLMagritteToolForClassDefinitionChange >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	| extractor |
	
	extractor := GtLClassChangeDataExtractor new.
	extractor request: (aToolCall arguments at: 'classChangeRequest').
	
	extractor extractAllIfError: [ :anError | ^ anError ].
	^ self applyClassChangeUsing: extractor
]
