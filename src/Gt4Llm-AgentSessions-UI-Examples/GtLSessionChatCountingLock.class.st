"
I am a lock for the chat of examples ({{gtMethod:GtLSessionChat>>#lock:}}) that counts how often it is taken, so that an example shows that what reads the chat, the sections built only when expanded too, takes the chat's lock. I know which process holds me ({{gtMethod:GtLSessionChatCountingLock>>#isHeldByTheActiveProcess}}), so that a run can note a read made without the lock ({{gtClass:GtLSessionChatLockCheckingRun}}).
"
Class {
	#name : #GtLSessionChatCountingLock,
	#superclass : #Object,
	#instVars : [
		'mutex',
		'count',
		'owner'
	],
	#category : #'Gt4Llm-AgentSessions-UI-Examples-Support'
}

{ #category : #accessing }
GtLSessionChatCountingLock >> count [
	"How often I was taken."

	^ count
]

{ #category : #locking }
GtLSessionChatCountingLock >> critical: aBlock [
	^ mutex
		critical: [ | anOwner |
			count := count + 1.
			anOwner := owner.
			owner := Processor activeProcess.
			[ aBlock value ] ensure: [ owner := anOwner ] ]
]

{ #category : #initialization }
GtLSessionChatCountingLock >> initialize [
	super initialize.
	mutex := Mutex new.
	count := 0
]

{ #category : #testing }
GtLSessionChatCountingLock >> isHeldByTheActiveProcess [
	"Whether the process that asks holds me."

	^ owner == Processor activeProcess
]
