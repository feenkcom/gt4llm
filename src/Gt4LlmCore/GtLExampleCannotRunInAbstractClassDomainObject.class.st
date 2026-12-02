"
I am the error answered for an example reference that names an example of an abstract class: as GT runs the examples of a package, the examples of an abstract class, its own and the inherited ones, run in its concrete subclasses, not in the abstract class. My errorMessage names the same example in such a subclass: the first by name in which the example reference runs the example method. Without one, it says so.
"
Class {
	#name : #GtLExampleCannotRunInAbstractClassDomainObject,
	#superclass : #GtLExampleCannotRunDomainObject,
	#instVars : [
		'abstractClass'
	],
	#category : #'Gt4LlmCore-Domain Objects'
}

{ #category : #testing }
GtLExampleCannotRunInAbstractClassDomainObject class >> appliesToExample: aGtExample [
	"An example collected from an abstract class itself, which runs only in its concrete subclasses, as GT runs the examples of a package. GemStone classes do not answer isAbstract"

	<gsCode: '	^ false'>
	| aClass |
	aClass := aGtExample receiverClass instanceSide.
	^ aClass isTrait not and: [ aClass isAbstract ]
]

{ #category : #'instance creation' }
GtLExampleCannotRunInAbstractClassDomainObject class >> example: aGtExample [
	^ self new
		exampleReference: (GtLExampleReference fromExample: aGtExample);
		abstractClass: aGtExample receiverClass instanceSide;
		method: aGtExample method;
		yourself
]

{ #category : #accessing }
GtLExampleCannotRunInAbstractClassDomainObject >> abstractClass [
	^ abstractClass
]

{ #category : #accessing }
GtLExampleCannotRunInAbstractClassDomainObject >> abstractClass: aClass [
	abstractClass := aClass
]

{ #category : #accessing }
GtLExampleCannotRunInAbstractClassDomainObject >> concreteSubclassRunningExample [
	^ self
		firstClassRunningExampleAmong: (abstractClass allSubclasses reject: [ :each | each isObsolete ])
]

{ #category : #accessing }
GtLExampleCannotRunInAbstractClassDomainObject >> messageText [
	^ self concreteSubclassRunningExample
		ifNil: [ '{1} is an example of an abstract class: it runs in the concrete subclasses, and no concrete subclass of {2} has this example'
				format: {exampleReference signatureString.
						abstractClass name} ]
		ifNotNil: [ :aClass | 
			'{1} is an example of an abstract class: it runs in the concrete subclasses, such as {2}'
				format: {exampleReference signatureString.
						(self exampleReferenceIn: aClass) signatureString} ]
]
