"
I describe a filter class whose instances have Magritte descriptions of their parameters (methods with <magritteDescription>), as the tools have. I make a new instance and write each parameter with the accessor of its description ({{gtMethod:GtLMagritteSearchFilterDescriptor>>#filterFor:}}); the instance says why it cannot be used (#problem). An example: {{gtMethod:GtLSearchStoredObjectClassFilter class>>#llmSearchFilterDescriptor}}.
"
Class {
	#name : #GtLMagritteSearchFilterDescriptor,
	#superclass : #GtLSearchFilterDescriptor,
	#instVars : [
		'searchFilterClass'
	],
	#category : #'Gt4LlmCore-Filters'
}

{ #category : #'instance creation' }
GtLMagritteSearchFilterDescriptor class >> type: aType comment: aComment searchFilterClass: aClass [
	"aClass describes its parameters with the Magritte descriptions of its instances and says why an instance cannot be used (#problem)"

	^ self new
		type: aType;
		comment: aComment;
		searchFilterClass: aClass;
		yourself
]

{ #category : #reading }
GtLMagritteSearchFilterDescriptor >> filterFor: aDictionary [
	"A new instance of my search filter class, with the value of each parameter written by the accessor of its description"

	| aFilter |
	aFilter := searchFilterClass new.
	self parameterDescriptions
		do: [ :each | 
			aDictionary
				at: each accessor selector asString
				ifPresent: [ :aValue | each accessor write: aValue to: aFilter ] ].
	^ aFilter
]

{ #category : #accessing }
GtLMagritteSearchFilterDescriptor >> parameterDescriptions [
	"The Magritte descriptions of the instances of my search filter class, by priority"

	^ searchFilterClass new magritteDescription children asArray
]

{ #category : #reading }
GtLMagritteSearchFilterDescriptor >> problemOf: aFilter [
	^ aFilter problem
]

{ #category : #accessing }
GtLMagritteSearchFilterDescriptor >> searchFilterClass [
	"The class of the filters I describe and make"

	^ searchFilterClass
]

{ #category : #accessing }
GtLMagritteSearchFilterDescriptor >> searchFilterClass: aClass [
	searchFilterClass := aClass
]
