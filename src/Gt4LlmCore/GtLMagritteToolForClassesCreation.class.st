"
Magritte-based tool for creating multiple classes in a single request.
"
Class {
	#name : #GtLMagritteToolForClassesCreation,
	#superclass : #GtLAbstractMagritteFunctionTool,
	#category : #'Gt4LlmCore-Tools'
}

{ #category : #'magritte-description' }
GtLMagritteToolForClassesCreation >> classesDescription [
	<magritteDescription>
	^ MAToManyRelationDescription new
		accessor: #classes;
		classes: { GtLClassCreationRequest };
		beRequired
]

{ #category : #accessing }
GtLMagritteToolForClassesCreation >> description [
	^ 'Creates multiple classes and traits in a single request and reports each result. classes and traits are both required: [] when there are none.
Trait names usually start with "T". instanceVariables, classInstanceVariables and classVariables are names separated by spaces. traitCompositionString takes trait names joined with +, such as "TFoo + TBar", or "{}" for no traits. A packageTagName that is omitted or "" puts the class in no tag.

The response lists the traits, then the classes, under classes, each with currentClassName, superclassName (null for a trait), packageName, packageTagName (null without a tag), comment, instanceSlotNames, classSlotNames, classVariableNames and traitCompositionString, or with the error of its creation.

Example JSON arguments:
{
  "classes": [
    {"targetClassName": "MyClass", "superclassName": "Object", "packageName": "MyPackage", "packageTagName": "MyTag", "traitCompositionString": "TMyTrait"},
    {"targetClassName": "MySubclass", "superclassName": "MyClass", "packageName": "MyPackage", "instanceVariables": "value", "classInstanceVariables": "valueTwo"}
  ],
  "traits": [
    {"targetTraitName": "TMyTrait", "packageName": "MyPackage", "packageTagName": "MyTag", "traitCompositionString": "{}"},
    {"targetTraitName": "TMyTraitTwo", "packageName": "MyPackage", "instanceVariables": "value", "classInstanceVariables": "valueTwo", "traitCompositionString": "TMyTrait"}
  ]
}

Example JSON response:
{
  "classes": [
    {"currentClassName": "TMyTrait", "superclassName": null, "packageName": "MyPackage", "packageTagName": "MyTag", "comment": "", "instanceSlotNames": [], "classSlotNames": [], "classVariableNames": [], "traitCompositionString": "{}"},
    {"currentClassName": "TMyTraitTwo", "superclassName": null, "packageName": "MyPackage", "packageTagName": null, "comment": "", "instanceSlotNames": ["value"], "classSlotNames": ["valueTwo"], "classVariableNames": [], "traitCompositionString": "TMyTrait"},
    {"currentClassName": "MyClass", "superclassName": "Object", "packageName": "MyPackage", "packageTagName": "MyTag", "comment": "", "instanceSlotNames": [], "classSlotNames": [], "classVariableNames": [], "traitCompositionString": "TMyTrait"},
    {"currentClassName": "MySubclass", "superclassName": "MyClass", "packageName": "MyPackage", "packageTagName": null, "comment": "", "instanceSlotNames": ["value"], "classSlotNames": ["valueTwo"], "classVariableNames": [], "traitCompositionString": "{}"}
  ]
}'
]

{ #category : #accessing }
GtLMagritteToolForClassesCreation >> name [
	^ 'createClassesAndTraits'
]

{ #category : #private }
GtLMagritteToolForClassesCreation >> privatePerformToolCall: aToolCall inContext: anExecutionContext [
	| classCreationRequests classResults creationTool traitsCreationRequests traitsResults |
	
	creationTool := GtLMagritteToolForClassCreation new.
	
	traitsCreationRequests := aToolCall arguments at: 'traits'.
	traitsResults := traitsCreationRequests collect: [ :request |
		creationTool createClassFromRequest: request ].
	
	classCreationRequests := aToolCall arguments at: 'classes'.
	classResults := classCreationRequests collect: [ :request |
		creationTool createClassFromRequest: request ].
		
	^ GtLClassesCreationResult new 
			classes: traitsResults asArray, classResults asArray
]

{ #category : #'magritte-description' }
GtLMagritteToolForClassesCreation >> traitsDescription [
	<magritteDescription>
	^ MAToManyRelationDescription new
		accessor: #traits;
		classes: { GtLTraitCreationRequest };
		beRequired
]
