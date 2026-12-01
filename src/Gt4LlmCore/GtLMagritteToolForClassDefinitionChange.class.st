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
	^ 'Changes the definition of a class or trait: its superclass, instance variables, class instance variables, class variables, trait composition, package and package tag. A trait takes no superclassName and no classVariableNames.

An omitted field keeps its current value. A given value replaces the current one, so include what to keep. Besides targetClassName, the class or trait to change, the fields have the names and forms of the lookupClass answer: instanceSlotNames, classSlotNames and classVariableNames are lists of names, the slots leaving out the ones of the traits; traitCompositionString is such as "TFoo + TBar", and takes only trait names joined with +; packageName and packageTagName are names, with "" for a null packageTagName. An empty value empties the field: [] removes all the variables of a list, "" or "{}" all the traits, and a packageTagName "" puts the class in no tag.

The response is the new definition: currentClassName, isTrait, superclassName (null for a trait), packageName, packageTagName (null without a tag), instanceSlotNames, classSlotNames, classVariableNames, traitCompositionString and comment.

Example JSON arguments, adding the trait TBar and the class variable Cache to a class that uses TFoo and has the class variables A and B:
{"classChangeRequest": {"targetClassName": "MyClass", "traitCompositionString": "TFoo + TBar", "classVariableNames": ["A", "B", "Cache"]}}'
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
