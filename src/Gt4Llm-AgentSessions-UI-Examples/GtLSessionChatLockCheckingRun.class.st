"
I am the run of a chat for examples that notes each of my reads made while the chat's lock is not held by the reading process ({{gtMethod:GtLSessionChatLockCheckingRun>>#unlockedReads}}), with a {{gtClass:GtLSessionChatCountingLock}}. The element reads me where it reads the model, in each part it builds, also lazily (a row's extras, a turn's state, what a click opens), so that an example shows that every such read takes the lock ({{gtMethod:GtLSessionChatElementExamples>>#readsTheChatUnderItsLock}}).
"
Class {
	#name : #GtLSessionChatLockCheckingRun,
	#superclass : #GtLSessionChatRun,
	#instVars : [
		'lock',
		'reads',
		'unlockedReads'
	],
	#category : #'Gt4Llm-AgentSessions-UI-Examples-Support'
}

{ #category : #accessing }
GtLSessionChatLockCheckingRun >> extrasOfToolCall: aToolCall [
	self noteRead: #extrasOfToolCall:.
	^ super extrasOfToolCall: aToolCall
]

{ #category : #initialization }
GtLSessionChatLockCheckingRun >> initialize [
	super initialize.
	reads := 0.
	unlockedReads := OrderedCollection new
]

{ #category : #accessing }
GtLSessionChatLockCheckingRun >> lock: aLock [
	lock := aLock
]

{ #category : #private }
GtLSessionChatLockCheckingRun >> noteRead: aSelector [
	reads := reads + 1.
	(lock notNil and: [ lock isHeldByTheActiveProcess ])
		ifFalse: [ unlockedReads add: aSelector ]
]

{ #category : #accessing }
GtLSessionChatLockCheckingRun >> noticeIn: aChat [
	self noteRead: #noticeIn:.
	^ super noticeIn: aChat
]

{ #category : #accessing }
GtLSessionChatLockCheckingRun >> pendingTurnIn: aChat [
	self noteRead: #pendingTurnIn:.
	^ super pendingTurnIn: aChat
]

{ #category : #accessing }
GtLSessionChatLockCheckingRun >> reads [
	"How often I was read."

	^ reads
]

{ #category : #accessing }
GtLSessionChatLockCheckingRun >> stateOf: aTurn in: aChat [
	self noteRead: #stateOf:in:.
	^ super stateOf: aTurn in: aChat
]

{ #category : #accessing }
GtLSessionChatLockCheckingRun >> toolCallToOpen: aToolCall [
	self noteRead: #toolCallToOpen:.
	^ super toolCallToOpen: aToolCall
]

{ #category : #accessing }
GtLSessionChatLockCheckingRun >> unlockedReads [
	"What was read of me while the chat's lock was not held by the reading process."

	^ unlockedReads
]
