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
	^ 'Creates multiple classes and traits in a single request and reports each result. classes and traits are both required: [] when there are none. The traits are created first, in the order given, then the classes, so that a class or a later trait can use a trait of the same request, and a class can subclass an earlier class.
instanceSlotNames, classSlotNames and classVariableNames are lists of names; a trait has no classVariableNames. traitCompositionString takes trait names joined with +, such as "TFoo + TBar", or "{}" for no traits. A packageTagName that is omitted or "" puts the class in no tag.

The response has, under classes, one entry per trait and then per class, in the order of the request: the new definition, with currentClassName, isTrait, superclassName (null for a trait), packageName, packageTagName (null without a tag), comment, instanceSlotNames, classSlotNames, classVariableNames and traitCompositionString, or, when the creation failed, an errorMessage.

Example JSON arguments:
{
  "classes": [
    {"targetClassName": "MyClass", "superclassName": "Object", "packageName": "MyPackage", "packageTagName": "MyTag", "traitCompositionString": "TMyTrait"},
    {"targetClassName": "MySubclass", "superclassName": "MyClass", "packageName": "MyPackage", "instanceSlotNames": ["value"], "classSlotNames": ["valueTwo"]}
  ],
  "traits": [
    {"targetTraitName": "TMyTrait", "packageName": "MyPackage", "packageTagName": "MyTag"},
    {"targetTraitName": "TMyTraitTwo", "packageName": "MyPackage", "instanceSlotNames": ["value"], "classSlotNames": ["valueTwo"], "traitCompositionString": "TMyTrait"}
  ]
}

Example JSON response:
{
  "classes": [
    {"currentClassName": "TMyTrait", "isTrait": true, "superclassName": null, "packageName": "MyPackage", "packageTagName": "MyTag", "comment": "", "instanceSlotNames": [], "classSlotNames": [], "classVariableNames": [], "traitCompositionString": "{}"},
    {"currentClassName": "TMyTraitTwo", "isTrait": true, "superclassName": null, "packageName": "MyPackage", "packageTagName": null, "comment": "", "instanceSlotNames": ["value"], "classSlotNames": ["valueTwo"], "classVariableNames": [], "traitCompositionString": "TMyTrait"},
    {"currentClassName": "MyClass", "isTrait": false, "superclassName": "Object", "packageName": "MyPackage", "packageTagName": "MyTag", "comment": "", "instanceSlotNames": [], "classSlotNames": [], "classVariableNames": [], "traitCompositionString": "TMyTrait"},
    {"currentClassName": "MySubclass", "isTrait": false, "superclassName": "MyClass", "packageName": "MyPackage", "packageTagName": null, "comment": "", "instanceSlotNames": ["value"], "classSlotNames": ["valueTwo"], "classVariableNames": [], "traitCompositionString": "{}"}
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
