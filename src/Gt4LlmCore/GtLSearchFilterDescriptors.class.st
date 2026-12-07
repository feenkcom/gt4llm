"
I am the descriptors of a filter family: the {{gtClass:GtLSearchFilterDescriptor}}s that the class-side methods with the pragma <gtLlmSearchFilterDescriptor> of a filter class and its subclasses answer ({{gtMethod:GtLSearchFilterDescriptors class>>#forFamily:}}), sorted by type. A tool publishes their types (the schema enum, the description lines) and reads its conditions with them.
"
Class {
	#name : #GtLSearchFilterDescriptors,
	#superclass : #Object,
	#instVars : [
		'descriptors'
	],
	#category : #'Gt4LlmCore-Filters'
}

{ #category : #'instance creation' }
GtLSearchFilterDescriptors class >> forFamily: aFilterClass [
	"The descriptors declared on the class side of aFilterClass and its subclasses, by methods with the pragma <gtLlmSearchFilterDescriptor>"

	| someDescriptors |
	someDescriptors := OrderedCollection new.
	aFilterClass
		withAllSubclassesDo: [ :aClass | 
			(Pragma allNamed: #gtLlmSearchFilterDescriptor in: aClass class)
				do: [ :aPragma | someDescriptors add: (aClass perform: aPragma methodSelector) ] ].
	^ self new descriptors: someDescriptors
]

{ #category : #printing }
GtLSearchFilterDescriptors >> descriptionText [
	"The signature and the comment of each of my descriptors, for the description of a tool"

	^ String cr join: (self descriptors collect: [ :each | each descriptionText ])
]

{ #category : #accessing }
GtLSearchFilterDescriptors >> descriptorOfType: aTypeName ifAbsent: aBlock [
	^ self descriptors detect: [ :each | each type = aTypeName ] ifNone: aBlock
]

{ #category : #accessing }
GtLSearchFilterDescriptors >> descriptors [
	"My descriptors, sorted by type"

	^ descriptors ifNil: [ #() ]
]

{ #category : #accessing }
GtLSearchFilterDescriptors >> descriptors: someDescriptors [
	"Two descriptors with one type would make the second unreachable: that is an error of the family"

	| someNames |
	someNames := someDescriptors collect: [ :each | each type ].
	someNames asSet size = someNames size
		ifFalse: [ self
				error: 'Duplicate condition types: '
						, (', '
								join: (someNames asSet select: [ :aName | (someNames occurrencesOf: aName) > 1 ])
										asSortedCollection) ].
	descriptors := someDescriptors asArray sorted: [ :a :b | a type <= b type ]
]

{ #category : #views }
GtLSearchFilterDescriptors >> gtDescriptorsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Descriptors';
		priority: 1;
		items: [ self descriptors ];
		column: 'Signature' text: [ :each | each signature ];
		column: 'Comment' text: [ :each | each comment ]
]

{ #category : #printing }
GtLSearchFilterDescriptors >> printOn: aStream [
	super printOn: aStream.
	aStream
		nextPutAll: ' (';
		nextPutAll: (', ' join: self typeNames);
		nextPut: $)
]

{ #category : #accessing }
GtLSearchFilterDescriptors >> typeNames [
	^ self descriptors collect: [ :each | each type ]
]
