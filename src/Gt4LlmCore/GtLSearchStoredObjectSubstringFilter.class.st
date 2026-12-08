"
I match the stored objects with substring, ignoring case, in one of their texts; my subclasses say which text.
"
Class {
	#name : #GtLSearchStoredObjectSubstringFilter,
	#superclass : #GtLSearchStoredObjectsFilter,
	#instVars : [
		'substring'
	],
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #'instance creation' }
GtLSearchStoredObjectSubstringFilter class >> substring: aString [
	^ self new
		substring: aString;
		yourself
]

{ #category : #comparing }
GtLSearchStoredObjectSubstringFilter >> = anObject [
	self == anObject ifTrue: [ ^ true ].
	^ self class = anObject class and: [ self substring = anObject substring ]
]

{ #category : #comparing }
GtLSearchStoredObjectSubstringFilter >> hash [
	^ self class hash bitXor: substring hash
]

{ #category : #testing }
GtLSearchStoredObjectSubstringFilter >> problem [
	substring isString ifFalse: [ ^ 'substring must be a string.' ].
	substring trimBoth ifEmpty: [ ^ 'substring must not be blank.' ].
	^ nil
]

{ #category : #printing }
GtLSearchStoredObjectSubstringFilter >> storeCreationCodeOn: aStream [
	aStream
		nextPutAll: '(';
		nextPutAll: self class name;
		nextPutAll: ' substring: ';
		print: substring;
		nextPutAll: ')'
]

{ #category : #accessing }
GtLSearchStoredObjectSubstringFilter >> substring [
	^ substring
]

{ #category : #accessing }
GtLSearchStoredObjectSubstringFilter >> substring: aString [
	substring := aString
]

{ #category : #magritte }
GtLSearchStoredObjectSubstringFilter >> substringDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Substring';
		accessor: #substring;
		priority: 1;
		comment: 'The text to look for, ignoring case; not blank.';
		beRequired
]
