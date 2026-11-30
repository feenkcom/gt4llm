"
I am the error answered for an example reference that names an example of a trait: a trait's examples run in a class that uses the trait, not in the trait. My errorMessage names the same example in such a class: the first by name of the classes that use the trait directly, through another trait or through a superclass, that are not abstract and in which the example reference runs the trait's example method. Without one, it says so. When the trait gets the example from another trait, my definingMethodReference names that trait's method.
"
Class {
	#name : #GtLExampleCannotRunInTraitDomainObject,
	#superclass : #GtLExampleCannotRunDomainObject,
	#instVars : [
		'trait'
	],
	#category : #'Gt4LlmCore-Domain Objects'
}

{ #category : #testing }
GtLExampleCannotRunInTraitDomainObject class >> appliesToExample: aGtExample [
	"An example collected from a trait itself, which runs only in a class that uses the trait. GemStone has no traits"

	<gsCode: '	^ false'>
	^ aGtExample receiverClass instanceSide isTrait
]

{ #category : #'instance creation' }
GtLExampleCannotRunInTraitDomainObject class >> example: aGtExample [
	^ self new
		exampleReference: (GtLExampleReference fromExample: aGtExample);
		trait: aGtExample receiverClass instanceSide;
		method: aGtExample method;
		yourself
]

{ #category : #accessing }
GtLExampleCannotRunInTraitDomainObject >> classUsingTrait [
	^ self firstClassRunningExampleAmong: (self classesUsing: trait)
]

{ #category : #private }
GtLExampleCannotRunInTraitDomainObject >> classesUsing: aTrait [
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

{ #category : #'api - accessing' }
GtLExampleCannotRunInTraitDomainObject >> messageText [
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
GtLExampleCannotRunInTraitDomainObject >> trait [
	^ trait
]

{ #category : #accessing }
GtLExampleCannotRunInTraitDomainObject >> trait: aTrait [
	trait := aTrait
]
