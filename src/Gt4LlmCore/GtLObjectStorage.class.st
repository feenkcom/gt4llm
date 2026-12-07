"
I keep the objects that the tools answer, so that later calls can refer to them by id. Each one is a {{gtClass:GtLStoredObject}}: the value, its reason, and a sequence number that orders the objects ({{gtMethod:GtLObjectStorage>>#storedObjectsMostRecentFirst}}). Changes happen inside my mutex.

I also keep track of the paginated results ({{gtClass:GtLPaginationIterator}}):
- I keep at most {{gtMethod:GtLObjectStorage class>>#maximumIteratorCount}} iterators ({{gtMethod:GtLObjectStorage>>#addIterator:reason:}}); the least recently used goes first, and serving a page counts as a use ({{gtMethod:GtLObjectStorage>>#touchIteratorId:}});
- I remember the ids of the last {{gtMethod:GtLObjectStorage class>>#maximumExpiredIteratorIdCount}} iterators that went away, also through {{gtMethod:GtLObjectStorage>>#clearCache}}, so that asking for one says that it expired ({{gtMethod:GtLObjectStorage>>#knownIteratorToolNameAt:ifAbsent:}}).
"
Class {
	#name : #GtLObjectStorage,
	#superclass : #Object,
	#instVars : [
		'objectsByUUID',
		'announcer',
		'mutex',
		'lastSequenceNumber',
		'iteratorIds',
		'expiredIteratorIds'
	],
	#category : #'Gt4LlmCore-Object Storage'
}

{ #category : #accessing }
GtLObjectStorage class >> maximumExpiredIteratorIdCount [
	"How many ids of removed iterators a storage remembers, to answer that they expired"

	^ 500
]

{ #category : #accessing }
GtLObjectStorage class >> maximumIteratorCount [
	"A storage keeps at most this many iterators: storing one more removes the least recently used one"

	^ 100
]

{ #category : #'accessing - iterators' }
GtLObjectStorage >> addIterator: anIterator reason: anIteratorReason [
	"Store anIterator and return its id. The least recently used iterators beyond #maximumIteratorCount are removed; their ids are remembered as expired"

	| newId expired |
	newId := self addNewObject: anIterator reason: anIteratorReason.
	expired := self mutex
			critical: [ self privateRememberIteratorId: newId toolName: anIteratorReason toolName ].
	expired ifNotEmpty: [ self notifyStorageContentChanges ].
	^ newId
]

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
	self mutex
		critical: [ 
			storedObject sequenceNumber: self nextSequenceNumber.
			objectsByUUID at: newUUID put: storedObject ].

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
	"The ids of the iterators are remembered, so that they answer that they expired"

	self mutex
		critical: [ (iteratorIds ifNil: [ #() ]) do: [ :each | self privateRememberExpired: each ].
			iteratorIds := OrderedCollection new.
			objectsByUUID := Dictionary new ].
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

{ #category : #'accessing - iterators' }
GtLObjectStorage >> iteratorCount [
	^ self mutex
		critical: [ (iteratorIds ifNil: [ #() ])
				count: [ :each | self privateIncludesId: each key ] ]
]

{ #category : #'accessing - iterators' }
GtLObjectStorage >> knownIteratorToolNameAt: anId ifAbsent: aBlock [
	"Return the name of the tool that made the iterator anId, whether I still hold it or it was removed: expired, cleared, or removed by hand. The last #maximumExpiredIteratorIdCount removed ones are remembered. anId is read as storedObjectAt: reads it, so that the same strings name the same iterator"

	| anIdString |
	anIdString := [ (self convertToInternalId: anId) asString36 ]
			on: Error
			do: [ :anError | ^ aBlock value ].
	^ self mutex
		critical: [ (iteratorIds ifNil: [ #() ]) , (expiredIteratorIds ifNil: [ #() ])
				detect: [ :each | each key = anIdString ]
				ifFound: [ :each | each value ]
				ifNone: aBlock ]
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

{ #category : #private }
GtLObjectStorage >> nextSequenceNumber [
	"Send me inside my mutex"

	lastSequenceNumber := (lastSequenceNumber ifNil: [ 0 ]) + 1.
	^ lastSequenceNumber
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
GtLObjectStorage >> privateIncludesId: anId [
	"Send me inside my mutex"

	^ objectsByUUID includesKey: (self convertToInternalId: anId)
]

{ #category : #private }
GtLObjectStorage >> privateRememberExpired: anIdToToolNameAssociation [
	"Send me inside my mutex"

	expiredIteratorIds ifNil: [ expiredIteratorIds := OrderedCollection new ].
	expiredIteratorIds addLast: anIdToToolNameAssociation.
	[ expiredIteratorIds size > self class maximumExpiredIteratorIdCount ]
		whileTrue: [ expiredIteratorIds removeFirst ]
]

{ #category : #private }
GtLObjectStorage >> privateRememberIteratorId: anId toolName: aToolName [
	"Send me inside my mutex. Return the ids of the iterators removed. Iterators removed another way since are remembered as expired too"

	| expired |
	iteratorIds ifNil: [ iteratorIds := OrderedCollection new ].
	(iteratorIds reject: [ :each | self privateIncludesId: each key ])
		do: [ :anAssociation | 
			iteratorIds remove: anAssociation.
			self privateRememberExpired: anAssociation ].
	iteratorIds addLast: anId -> aToolName.
	expired := OrderedCollection new.
	[ iteratorIds size > self class maximumIteratorCount ]
		whileTrue: [ | anAssociation |
			anAssociation := iteratorIds removeFirst.
			objectsByUUID
				removeKey: (self convertToInternalId: anAssociation key)
				ifAbsent: [  ].
			self privateRememberExpired: anAssociation.
			expired add: anAssociation key ].
	^ expired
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
GtLObjectStorage >> storedObjectsMostRecentFirst [
	"My stored objects, copied inside my mutex, the most recent first. Objects stored before I numbered them come last"

	^ self storedObjectsSnapshot asArray
		sort: [ :a :b | (a sequenceNumber ifNil: [ 0 ]) >= (b sequenceNumber ifNil: [ 0 ]) ]
]

{ #category : #accessing }
GtLObjectStorage >> storedObjectsSnapshot [
	"My stored objects (GtLStoredObject)"

	^ self mutex critical: [ objectsByUUID values ]
]

{ #category : #'accessing - iterators' }
GtLObjectStorage >> touchIteratorId: anId [
	"anId was used: it becomes the most recently used iterator"

	self mutex
		critical: [ (iteratorIds ifNil: [ #() ])
				detect: [ :each | each key = anId ]
				ifFound: [ :anAssociation | 
					iteratorIds remove: anAssociation.
					iteratorIds addLast: anAssociation ] ]
]
