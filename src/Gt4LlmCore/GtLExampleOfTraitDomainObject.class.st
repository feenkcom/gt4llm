"
I am the error answered for an example reference that names an example of a trait: a trait's examples run in a class that uses the trait, not in the trait. My errorMessage names the same example in such a class: the first by name of the classes that use the trait directly, through another trait or through a superclass, that are not abstract and in which the example reference runs the trait's example method ({{gtMethod:GtLExampleOfTraitDomainObject>>#runsExampleIn:}}). Without one, it says so. When the trait gets the example from another trait, my definingMethodReference names that trait's method. exampleMethodRun answers me; examplesInClassesRun answers my errorMessage for each example of a trait in its classNames ({{gtClass:GtLExampleOfTraitStatus}}).
"
Class {
	#name : #GtLExampleOfTraitDomainObject,
	#superclass : #GtLErroneousConditionDomainObject,
	#instVars : [
		'exampleReference',
		'trait',
		'method'
	],
	#category : #'Gt4LlmCore-Domain Objects'
}

{ #category : #'instance creation' }
GtLExampleOfTraitDomainObject class >> example: aGtExample [
	^ self new
		exampleReference: (GtLExampleReference fromExample: aGtExample);
		trait: aGtExample receiverClass instanceSide;
		method: aGtExample method;
		yourself
]

{ #category : #accessing }
GtLExampleOfTraitDomainObject >> classUsingTrait [
	"The first by name, so that the message names the same class each time"

	^ ((self classesUsing: trait) asSortedCollection: [ :a :b | a name <= b name ])
		detect: [ :each | each isAbstract not and: [ self runsExampleIn: each ] ]
		ifNone: [ nil ]
]

{ #category : #private }
GtLExampleOfTraitDomainObject >> classesUsing: aTrait [
	| aClasses |
	aClasses := Set new.
	aTrait users
		do: [ :each | 
			each isTrait
				ifTrue: [ aClasses addAll: (self classesUsing: each) ]
				ifFalse: [ aClasses
						addAll: (each instanceSide withAllSubclasses reject: [ :aClass | aClass isObsolete ]) ] ].
	^ aClasses
]

{ #category : #accessing }
GtLExampleOfTraitDomainObject >> definingMethodReference [
	^ exampleReference definingMethodReferenceOf: method
]

{ #category : #magritte }
GtLExampleOfTraitDomainObject >> definingMethodReferenceDescription [
	"Only for an example that the trait gets from another trait, so that the key is absent otherwise"

	<magritteDescription>
	self definingMethodReference ifNil: [ ^ nil ].
	^ GtLStringEncodedValueDescription new
		label: 'Defining method reference';
		accessor: #definingMethodReference;
		valueClass: GtLMethodReference;
		comment: 'The method of another trait that holds the source of the example.';
		beOptional
]

{ #category : #'api - accessing' }
GtLExampleOfTraitDomainObject >> errorMessage [
	^ self messageText
]

{ #category : #magritte }
GtLExampleOfTraitDomainObject >> errorMessageDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Error message';
		accessor: #errorMessage;
		beRequired
]

{ #category : #accessing }
GtLExampleOfTraitDomainObject >> exampleReference [
	^ exampleReference
]

{ #category : #accessing }
GtLExampleOfTraitDomainObject >> exampleReference: anExampleReference [
	exampleReference := anExampleReference
]

{ #category : #magritte }
GtLExampleOfTraitDomainObject >> exampleReferenceDescription [
	<magritteDescription>
	^ GtLStringEncodedValueDescription new
		label: 'Example reference';
		accessor: #exampleReference;
		valueClass: GtLExampleReference;
		beRequired
]

{ #category : #private }
GtLExampleOfTraitDomainObject >> exampleReferenceIn: aClass [
	^ GtLExampleReference
		className: aClass name
		selector: exampleReference methodName
		classSide: exampleReference isClassSide
]

{ #category : #'llm views' }
GtLExampleOfTraitDomainObject >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	
	^ aDataView magritteObject: [ self ]
]

{ #category : #'api - accessing' }
GtLExampleOfTraitDomainObject >> messageText [
	^ self classUsingTrait
		ifNil: [ '{1} is an example of a trait: it runs in a class that uses the trait, and no class that uses {2} has this example'
				format: {exampleReference signatureString.
						trait name} ]
		ifNotNil: [ :aClass | 
			'{1} is an example of a trait: it runs in a class that uses the trait, such as {2}'
				format: {exampleReference signatureString.
						(self exampleReferenceIn: aClass) signatureString} ]
]

{ #category : #accessing }
GtLExampleOfTraitDomainObject >> method [
	^ method
]

{ #category : #accessing }
GtLExampleOfTraitDomainObject >> method: aCompiledMethod [
	method := aCompiledMethod
]

{ #category : #private }
GtLExampleOfTraitDomainObject >> runsExampleIn: aClass [
	"Whether exampleMethodRun runs my example for the example reference in aClass: aClass resolves it to an example whose method has the source of mine, not to an override or to nothing"

	^ (self exampleReferenceIn: aClass)
		exampleIfPresent: [ :anExample | 
			(GtLMethodReference fromDefinitionOf: anExample method)
				= (GtLMethodReference fromDefinitionOf: method) ]
		ifMissing: [ :anError | false ]
]

{ #category : #accessing }
GtLExampleOfTraitDomainObject >> trait [
	^ trait
]

{ #category : #accessing }
GtLExampleOfTraitDomainObject >> trait: aTrait [
	trait := aTrait
]
