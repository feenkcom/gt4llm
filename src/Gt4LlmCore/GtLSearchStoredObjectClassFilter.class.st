"
I match the stored objects of the class named className, or, with includeSubclasses, of its subclasses too.
"
Class {
	#name : #GtLSearchStoredObjectClassFilter,
	#superclass : #GtLSearchStoredObjectsFilter,
	#instVars : [
		'className',
		'includeSubclasses'
	],
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #'instance creation' }
GtLSearchStoredObjectClassFilter class >> className: aString [
	^ self className: aString includeSubclasses: false
]

{ #category : #'instance creation' }
GtLSearchStoredObjectClassFilter class >> className: aString includeSubclasses: aBoolean [
	^ self new
		className: aString;
		includeSubclasses: aBoolean;
		yourself
]

{ #category : #'agent filter descriptors' }
GtLSearchStoredObjectClassFilter class >> llmSearchFilterDescriptor [
	<gtLlmSearchFilterDescriptor>
	^ GtLMagritteSearchFilterDescriptor
		type: 'objectClassIs'
		comment: 'The class of the object (objectClassName) is exactly className, such as OrderedCollection or Object class; with includeSubclasses, also a subclass (needed for String: strings are ByteStrings or WideStrings). An unknown class or a trait is an error.'
		searchFilterClass: self
]

{ #category : #comparing }
GtLSearchStoredObjectClassFilter >> = anObject [
	self == anObject ifTrue: [ ^ true ].
	^ self class = anObject class
		and: [ self className = anObject className
				and: [ self includeSubclasses = anObject includeSubclasses ] ]
]

{ #category : #accessing }
GtLSearchStoredObjectClassFilter >> className [
	^ className
]

{ #category : #accessing }
GtLSearchStoredObjectClassFilter >> className: aString [
	"A name with spaces around it names the class without them"

	className := aString isString ifTrue: [ aString trimBoth ] ifFalse: [ aString ]
]

{ #category : #magritte }
GtLSearchStoredObjectClassFilter >> classNameDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Class name';
		accessor: #className;
		priority: 1;
		comment: 'The name of the class, such as OrderedCollection or Object class.';
		beRequired
]

{ #category : #accessing }
GtLSearchStoredObjectClassFilter >> filterClass [
	"The class named className, or nil. classNamed: also knows metaclasses, such as Object class"

	className isString ifFalse: [ ^ nil ].
	^ Smalltalk globals classNamed: className
]

{ #category : #comparing }
GtLSearchStoredObjectClassFilter >> hash [
	^ (self class hash bitXor: className hash) bitXor: self includeSubclasses hash
]

{ #category : #accessing }
GtLSearchStoredObjectClassFilter >> includeSubclasses [
	^ includeSubclasses ifNil: [ false ]
]

{ #category : #accessing }
GtLSearchStoredObjectClassFilter >> includeSubclasses: aBoolean [
	includeSubclasses := aBoolean
]

{ #category : #magritte }
GtLSearchStoredObjectClassFilter >> includeSubclassesDescription [
	<magritteDescription>
	^ MABooleanDescription new
		label: 'Include subclasses';
		accessor: #includeSubclasses;
		priority: 2;
		comment: 'Also the instances of its subclasses.';
		default: false;
		beOptional
]

{ #category : #testing }
GtLSearchStoredObjectClassFilter >> matches: aStoredObject ifUntestable: aBlock [
	"The class is read with a mirror primitive, so that a ProtoObject is tested too. A class removed after I was made has no instances"

	| aClass aFilterClass |
	aFilterClass := self filterClass ifNil: [ ^ false ].
	aClass := aStoredObject storedValueClass.
	^ [ self includeSubclasses
		ifTrue: [ aClass includesBehavior: aFilterClass ]
		ifFalse: [ aClass == aFilterClass ] ]
		on: Error
		do: [ :anError | aBlock value ]
]

{ #category : #testing }
GtLSearchStoredObjectClassFilter >> problem [
	| aClass |
	className isString ifFalse: [ ^ 'className must be a string.' ].
	className ifEmpty: [ ^ 'className must not be blank.' ].
	(includeSubclasses isNil or: [ includeSubclasses isBoolean ])
		ifFalse: [ ^ 'includeSubclasses must be a boolean.' ].
	aClass := self filterClass
			ifNil: [ ^ 'there is no class named ' , className , '.' ].
	aClass isTrait
		ifTrue: [ ^ className
				, ' is a trait; values are instances of classes. Give a class name.' ].
	^ nil
]

{ #category : #printing }
GtLSearchStoredObjectClassFilter >> storeCreationCodeOn: aStream [
	aStream
		nextPutAll: '(';
		nextPutAll: self class name;
		nextPutAll: ' className: ';
		print: className;
		nextPutAll: ' includeSubclasses: ';
		print: self includeSubclasses;
		nextPutAll: ')'
]
