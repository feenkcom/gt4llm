"
I am the error answered for an example reference that names an example of an abstract class: as GT runs the examples of a package, the examples of an abstract class, its own and the inherited ones, run in its concrete subclasses, not in the abstract class. My errorMessage names the same example in such a subclass: the first by name in which the example reference runs the example method. Without one, it says so.
"
Class {
	#name : #GtLExampleOfAbstractClassDomainObject,
	#superclass : #GtLExampleRunsInOtherClassesDomainObject,
	#instVars : [
		'abstractClass'
	],
	#category : #'Gt4LlmCore-Domain Objects'
}

{ #category : #'instance creation' }
GtLExampleOfAbstractClassDomainObject class >> example: aGtExample [
	^ self new
		exampleReference: (GtLExampleReference fromExample: aGtExample);
		abstractClass: aGtExample receiverClass instanceSide;
		method: aGtExample method;
		yourself
]

{ #category : #accessing }
GtLExampleOfAbstractClassDomainObject >> abstractClass [
	^ abstractClass
]

{ #category : #accessing }
GtLExampleOfAbstractClassDomainObject >> abstractClass: aClass [
	abstractClass := aClass
]

{ #category : #accessing }
GtLExampleOfAbstractClassDomainObject >> concreteSubclassRunningExample [
	^ self
		firstClassRunningExampleAmong: (abstractClass allSubclasses reject: [ :each | each isObsolete ])
]

{ #category : #accessing }
GtLExampleOfAbstractClassDomainObject >> messageText [
	^ self concreteSubclassRunningExample
		ifNil: [ '{1} is an example of an abstract class: it runs in the concrete subclasses, and no concrete subclass of {2} has this example'
				format: {exampleReference signatureString.
						abstractClass name} ]
		ifNotNil: [ :aClass | 
			'{1} is an example of an abstract class: it runs in the concrete subclasses, such as {2}'
				format: {exampleReference signatureString.
						(self exampleReferenceIn: aClass) signatureString} ]
]
