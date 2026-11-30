Class {
	#name : #GtLObjectStorage,
	#superclass : #Object,
	#instVars : [
		'objectsByUUID',
		'announcer',
		'mutex'
	],
	#category : #'Gt4LlmCore-Object Storage'
}

{ #category : #accessing }
GtLObjectStorage >> addNewObject: anObject [
	^ self addNewObject: anObject reason: (GtLStoredObjectStringReason text: '')
]

{ #category : #accessing }
GtLObjectStorage >> addNewObject: anObject reason: aReason [
	"Add an object without checking if it already exists. Return the id of the object"

	| newUUID storedObject |
	newUUID := self generateNewUUID.
	storedObject := GtLStoredObject
			id: newUUID
			value: anObject
			reason: aReason.
	storedObject objectStorage: self.
	self mutex critical: [ objectsByUUID at: newUUID put: storedObject ].

	self notifyObjectAdded: storedObject.

	^ newUUID asString36
]

{ #category : #accessing }
GtLObjectStorage >> addNewObject: anObject reasonString: aString [
	"Add an object without checking if it already exists. Return the id of the object"

	^ self addNewObject: anObject reason:
		(GtLStoredObjectStringReason text: aString asString).
]

{ #category : #accessing }
GtLObjectStorage >> announcer [
	^announcer
]

{ #category : #'api - cleaning' }
GtLObjectStorage >> clearCache [
	self mutex critical: [ objectsByUUID := Dictionary new ].
	self notifyStorageContentChanges
]

{ #category : #utils }
GtLObjectStorage >> convertToInternalId: anObjectId [
	^ UUID fromString36: anObjectId
]

{ #category : #utils }
GtLObjectStorage >> generateNewUUID [
	"TODO: extend to check that the UUID does not exist"
	^ UUID new
]

{ #category : #'gt views' }
GtLObjectStorage >> gtObjectsByUUIDFor: aView [
	<gtView>
	objectsByUUID ifNil: [ ^ aView empty ].
	^ aView columnedList
		title: 'Objects by UUID';
		items: [ self storedObjectsSnapshot ];
		column: 'ID'
			text: [ :each | each id asString36 ]
			width: 200;
		column: 'Value' text: [ :each | each storedValue ];
		column: 'Reason' text: [ :each | each reason asReasonString ];
		updateWhen: GtLObjectStorageContentChangeAnnouncement in: self announcer;
		send: [ :each | each objectStorage: self ];
		contextItemLabel: 'Copy ID'
			action: [ :anElement :each | Clipboard clipboardText: each id asString36 ];
		contextItemLabel: 'Inspect ID'
			action: [ :anElement :each | anElement phlow spawnObject: each id ];
		contextItemLabel: 'Inspect value'
			action: [ :anElement :each | anElement phlow spawnObject: each storedValue ];
		contextItemLabel: 'Inspect reason'
			action: [ :anElement :each | anElement phlow spawnObject: each reason ];
		contextItemLabel: 'Remove item'
			action: [ :anElement :each | self privateRemoveObjectAt: each id ifAbsent: [  ] ]
]

{ #category : #'api - testing' }
GtLObjectStorage >> includesObjectWithId: anObjectId [
	| internalId |
	internalId := self convertToInternalId: anObjectId.
	^ self mutex critical: [ objectsByUUID includesKey: internalId ]
]

{ #category : #initialization }
GtLObjectStorage >> initialize [
	super initialize.

	announcer := Announcer new.
	mutex := Mutex new.
	self clearCache
]

{ #category : #accessing }
GtLObjectStorage >> locateIdByIdentityForObject: anObject [
	self mutex
		critical: [ objectsByUUID
				associationsDo: [ :anAssociation | 
					anAssociation value storedValue == anObject
						ifTrue: [ ^ anAssociation key asString36 ] ] ].

	NotFound signal: 'Could not find object'
]

{ #category : #private }
GtLObjectStorage >> mutex [
	"Guards my objects, which tool calls running in parallel add and read. Created lazily for storages created before it existed"

	^ mutex ifNil: [ mutex := Mutex new ]
]

{ #category : #notifications }
GtLObjectStorage >> notifyObjectAdded: aStoredObject [
	announcer announce: (GtLObjectStorageObjectAddedAnnouncement new
		objectStorage: self;
		storedObject: aStoredObject).
]

{ #category : #notifications }
GtLObjectStorage >> notifyStorageContentChanges [
	announcer announce: (GtLObjectStorageContentChangeAnnouncement new
		objectStorage: self).
]

{ #category : #accessing }
GtLObjectStorage >> objectAt: anObjectId [
	^ (self storedObjectAt: anObjectId) storedValue
]

{ #category : #accessing }
GtLObjectStorage >> objectAt: anObjectId ifPresent: aPresentBlock ifAbsent: anAbsentBlock [
	^ self
		storedObjectAt: anObjectId
		ifPresent: [ :aStoredObject | aPresentBlock value: aStoredObject storedValue ]
		ifAbsent: anAbsentBlock
]

{ #category : #'api - accessing' }
GtLObjectStorage >> objectCount [
	^ self mutex critical: [ objectsByUUID size ]
]

{ #category : #'utils - accessing' }
GtLObjectStorage >> objectIds [
	^ (self mutex critical: [ objectsByUUID keys ])
		collect: [ :each | each asString36 ]
]

{ #category : #printing }
GtLObjectStorage >> printOn: aStream [
	super printOn: aStream.

	aStream 
		<< ' [';
		print: self objectCount;
		<< ' ';
		<< ('object' asPluralBasedOn: self objectCount);
		<< ']'
]

{ #category : #private }
GtLObjectStorage >> privateRemoveObjectAt: aKey ifAbsent: anAbsentBlock [
	| aResult |
	aResult := self mutex
			critical: [ objectsByUUID removeKey: aKey ifAbsent: [ nil ] ].
	aResult ifNil: [ aResult := anAbsentBlock value ].
	self notifyStorageContentChanges.
	^ aResult
]

{ #category : #'api - cleaning' }
GtLObjectStorage >> purgeRedundantObjectsForChat: aGtLChat [
	"This is currently only called when compaction has been performed.
	Assume that the summary doesn't reference objects, so all can be discarded."

	self clearCache.
]

{ #category : #'api - accessing' }
GtLObjectStorage >> size [
	^ self objectCount
]

{ #category : #accessing }
GtLObjectStorage >> storedObjectAt: anObjectId [
	| internalId aStoredObject |
	internalId := self convertToInternalId: anObjectId.
	aStoredObject := self mutex critical: [ objectsByUUID at: internalId ].
	^ aStoredObject objectStorage: self
]

{ #category : #accessing }
GtLObjectStorage >> storedObjectAt: anObjectId ifPresent: aPresentBlock ifAbsent: anAbsentBlock [
	| internalId aStoredObject |
	internalId := [ self convertToInternalId: anObjectId ]
			on: Error
			do: [ :anError | ^ anAbsentBlock value ].
	aStoredObject := self mutex
			critical: [ objectsByUUID at: internalId ifAbsent: [ nil ] ].
	^ aStoredObject
		ifNil: [ anAbsentBlock value ]
		ifNotNil: [ aPresentBlock value: (aStoredObject objectStorage: self) ]
]

{ #category : #accessing }
GtLObjectStorage >> storedObjectsSnapshot [
	"My stored objects (GtLStoredObject)"

	^ self mutex critical: [ objectsByUUID values ]
]
