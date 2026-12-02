"
Examples for GtLObjectCache
"
Class {
	#name : #GtLObjectStorageExamples,
	#superclass : #Object,
	#traits : 'TAssertable',
	#classTraits : 'TAssertable classTrait',
	#category : #'Gt4LlmCore-Examples-Object Storage'
}

{ #category : #examples }
GtLObjectStorageExamples >> accessingObjectReturnsStoredObject [
	<gtExample>
	<return: #GtLStoredObject>
	| objectStorage object objectId presentObject storedObject reason |
	reason := GtLStoredObjectStringReason text: 'for retrieval'.
	objectStorage := self newObjectStorage.
	object := Object new.
	objectId := objectStorage addNewObject: object reason: reason.

	self assert: (objectStorage objectAt: objectId) == object.
	presentObject := objectStorage
			objectAt: objectId
			ifPresent: [ :found | found ]
			ifAbsent: [ nil ].
	self assert: presentObject == object.
	storedObject := objectStorage storedObjectAt: objectId.
	self assert: storedObject storedValue == object.
	self assert: storedObject id equals: (UUID fromString36: objectId).
	self assert: storedObject reason == reason.
	self assert: storedObject reason asReasonString equals: 'for retrieval'.

	^ storedObject
]

{ #category : #examples }
GtLObjectStorageExamples >> accessingObjectThatIsMissingReturnsMissing [
	<gtExample>
	<return: #String>
	| objectStorage absentResult |
	
	objectStorage := self newObjectStorage.
	absentResult := objectStorage
		objectAt: UUID new asString36
		ifPresent: [ 'present' ]
		ifAbsent: [ 'missing' ].
	self assert: absentResult equals: 'missing'.
	
	^ absentResult
]

{ #category : #examples }
GtLObjectStorageExamples >> addObjectAnswersId [
	<gtExample>
	<return: #GtLObjectStorage>
	| objectStorage objectId storedObject reason |
	
	reason := GtLStoredObjectStringReason text: 'test object'.
	objectStorage := self newObjectStorage.
	objectId := objectStorage addNewObject: Object new reason: reason.
	storedObject := objectStorage storedObjectAt: objectId.
	self assert: objectId isString.
	self assert: (objectStorage includesObjectWithId: objectId).
	self assert: storedObject id equals: (UUID fromString36: objectId).
	self assert: storedObject reason == reason.
	self assert: storedObject reason asReasonString equals: 'test object'.
	
	^ objectStorage
]

{ #category : #examples }
GtLObjectStorageExamples >> addingSameObjectTwiceAddsTwoObjects [
	<gtExample>
	<return: #GtLObjectStorage>
	| objectStorage object objectIdOne objectIdTwo firstReason secondReason |
	
	firstReason := GtLStoredObjectStringReason text: 'first'.
	secondReason := GtLStoredObjectStringReason text: 'second'.
	objectStorage := self newObjectStorage.
	object := Object new.
	objectIdOne := objectStorage addNewObject: object reason: firstReason.
	objectIdTwo := objectStorage addNewObject: object reason: secondReason.
	
	self assert: objectStorage objectCount equals: 2.
	self assert: (objectStorage objectAt: objectIdOne) == object.
	self assert: (objectStorage objectAt: objectIdTwo) == object.
	self assert: (objectStorage storedObjectAt: objectIdOne) reason == firstReason.
	self assert: (objectStorage storedObjectAt: objectIdTwo) reason == secondReason.
	^ objectStorage
]

{ #category : #examples }
GtLObjectStorageExamples >> clearStorageRemovesObjects [
	<gtExample>
	<return: #GtLObjectStorage>
	| objectStorage objectId |
	
	objectStorage := self newObjectStorage.
	objectId := objectStorage addNewObject: Object new reason: (GtLStoredObjectStringReason text: 'temporary').
	self assert: (objectStorage includesObjectWithId: objectId).
	
	objectStorage clearCache.
	self assert: objectStorage objectCount equals: 0.
	self assert: (objectStorage includesObjectWithId: objectId) not.
	
	^ objectStorage
]

{ #category : #examples }
GtLObjectStorageExamples >> locatingIdByIdentity [
	"An object is found by identity: an equal copy is not found. The lookup returns from inside the storage's lock and releases it: another process can add an object afterwards"

	<gtExample>
	| storage anObject anId added |
	storage := GtLObjectStorage new.
	anObject := 'stored' copy.
	anId := storage addNewObject: anObject.
	self assert: (storage locateIdByIdentityForObject: anObject) equals: anId.
	self
		assert: ([ storage locateIdByIdentityForObject: anObject copy.
			false ] on: NotFound do: [ :anError | anError return: true ]).
	added := Semaphore new.
	[ storage addNewObject: 42.
	added signal ] fork.
	self assert: (added waitTimeoutMilliseconds: 5000) not.
	self assert: storage objectCount equals: 2.
	^ storage
]

{ #category : #examples }
GtLObjectStorageExamples >> newObjectStorage [
	<gtExample>
	<return: #GtLObjectStorage>
	| objectStorage |
	
	objectStorage := GtLObjectStorage new.
	self assert: objectStorage objectCount equals: 0.
	
	^ objectStorage
]

{ #category : #examples }
GtLObjectStorageExamples >> objectCountTracksAddedObjects [
	<gtExample>
	<return: #GtLObjectStorage>
	| objectStorage |
	objectStorage := self newObjectStorage.
	
	objectStorage addNewObject: Object new reason: (GtLStoredObjectStringReason text: 'first object').
	objectStorage addNewObject: Object new reason: (GtLStoredObjectStringReason text: 'second object').
	self assert: objectStorage objectCount equals: 2.
	
	^ objectStorage
]

{ #category : #examples }
GtLObjectStorageExamples >> objectStorageChangesWaitForItsLock [
	"Tool calls running in parallel add objects to the same storage: while one process holds the storage's lock, an addition from another process waits for it"

	<gtExample>
	| storage entered release added |
	storage := GtLObjectStorage new.
	entered := Semaphore new.
	release := Semaphore new.
	added := Semaphore new.
	[ storage mutex
		critical: [ entered signal.
			release waitTimeoutMilliseconds: 10000 ] ] fork.
	[ self assert: (entered waitTimeoutMilliseconds: 5000) not.
	[ storage addNewObject: 42.
	added signal ] fork.
	self assert: (added waitTimeoutMilliseconds: 100) ] ensure: [ release signal ].
	self assert: (added waitTimeoutMilliseconds: 5000) not.
	self assert: storage objectCount equals: 1.
	^ storage
]

{ #category : #examples }
GtLObjectStorageExamples >> purgingRedundantObjectsRemovesAllObjects [
	<gtExample>
	<return: #GtLObjectStorage>
	| objectStorage chat firstId secondId |

	objectStorage := self newObjectStorage.
	chat := GtLChat new.
	firstId := objectStorage addNewObject: Object new.
	secondId := objectStorage addNewObject: Object new.

	self assert: objectStorage objectCount equals: 2.

	objectStorage purgeRedundantObjectsForChat: chat.

	self assert: objectStorage objectCount equals: 0.
	self deny: (objectStorage includesObjectWithId: firstId).
	self deny: (objectStorage includesObjectWithId: secondId).

	^ objectStorage
]

{ #category : #examples }
GtLObjectStorageExamples >> storedObjectIncludesIdValueAndReason [
	<gtExample>
	<return: #GtLStoredObject>
	| objectStorage value objectId storedObject reason |
	reason := GtLStoredObjectStringReason text: 'kept for later use'.
	objectStorage := self newObjectStorage.
	value := Object new.
	objectId := objectStorage addNewObject: value reason: reason.
	storedObject := objectStorage storedObjectAt: objectId.

	self assert: storedObject id equals: (UUID fromString36: objectId).
	self assert: storedObject storedValue == value.
	self assert: storedObject reason == reason.
	self assert: storedObject reason asReasonString equals: 'kept for later use'.

	^ storedObject
]

{ #category : #examples }
GtLObjectStorageExamples >> storedObjectWithoutProducingToolCall [
	<gtExample>
	| storage storedObject |
	storage := self newObjectStorage.
	self
		should: [ storage addNewObject: 42 reason: 'plain reason' ]
		raise: AssertionFailure.
	self should: [ storage addNewObject: 42 reason: nil ] raise: AssertionFailure.
	self assert: storage objectCount equals: 0.

	storedObject := storage
			storedObjectAt: (storage addNewObject: 42 reasonString: 'plain reason').
	self assert: storedObject reason class equals: GtLStoredObjectStringReason.
	self assert: storedObject reason asReasonString equals: 'plain reason'.
	self assert: storedObject provenanceTree children isEmpty.
	self assert: storedObject provenanceScript isEmpty.
	^ storedObject
]
