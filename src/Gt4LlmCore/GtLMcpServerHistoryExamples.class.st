"
I show {{gtClass:GtLMcpServerHistory}} on its own, without a server: the tool messages it keeps, its index by tool call id, its removal of all messages, a history of messages that were already in a lock, and messages added while that lock is held.
"
Class {
	#name : #GtLMcpServerHistoryExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #examples }
GtLMcpServerHistoryExamples >> emptyHistory [
	"A new history has no messages and finds no tool call id"

	<gtExample>
	| history |
	history := GtLMcpServerHistory new.
	self assert: history snapshot isEmpty.
	self assert: (history toolMessageWithToolCallId: 'call-1') isNil.
	self assert: (history toolMessageWithToolCallId: nil) isNil.
	self assert: history removeAll isEmpty.
	^ history
]

{ #category : #examples }
GtLMcpServerHistoryExamples >> historyAddWaitsForItsLock [
	"Messages added from other processes while the lock of a history is held wait for it; once it is released, they are all kept and found by their ids"

	<gtExample>
	| lock history done |
	lock := AsyncMutex for: OrderedCollection new.
	history := GtLMcpServerHistory onMessages: lock.
	done := Semaphore new.
	lock
		lock: [ :aCollection | 
			1
				to: 5
				do: [ :index | 
					[ [ history add: (self toolMessageWithId: 'call-' , index printString) ]
						ensure: [ done signal ] ] fork ].
			3 timesRepeat: [ Processor yield ].
			self assert: aCollection isEmpty ].
	5 timesRepeat: [ self assert: (done waitTimeoutSeconds: 10) not ].
	self assert: history snapshot size equals: 5.
	self
		assert: (history snapshot
				allSatisfy: [ :each | (history toolMessageWithToolCallId: each toolCall id) == each ]).
	^ history
]

{ #category : #examples }
GtLMcpServerHistoryExamples >> historyFindsTheFirstToolMessageOfAnId [
	"A history finds a tool message by the id of its tool call; of two messages with the same id, the first one; a message without an id, or without a tool call, is kept, but not found"

	<gtExample>
	| history first withoutId withoutToolCall |
	history := self emptyHistory.
	first := self toolMessageWithId: 'call-1'.
	withoutId := self toolMessageWithId: nil.
	withoutToolCall := GtLToolMessage new.
	self assert: (history add: withoutId) == withoutId.
	history
		add: withoutToolCall;
		add: first;
		add: (self toolMessageWithId: 'call-1');
		add: (self toolMessageWithId: 'call-2').
	self assert: (history toolMessageWithToolCallId: 'call-1') == first.
	self
		assert: (history toolMessageWithToolCallId: 'call-2') toolCall id
		equals: 'call-2'.
	self assert: (history toolMessageWithToolCallId: 'call-3') isNil.
	self assert: (history toolMessageWithToolCallId: nil) isNil.
	self
		assert: (history snapshot first: 2)
		equals: {withoutId.
				withoutToolCall}.
	self assert: history snapshot size equals: 5.
	^ history
]

{ #category : #examples }
GtLMcpServerHistoryExamples >> historyOnMessagesInALockKeepsTheLock [
	"A history of messages that are already in a lock, as a server created before GtLMcpServerHistory has them, indexes them when first needed and adds to the same collection, in the same lock"

	<gtExample>
	| first lock history |
	first := self toolMessageWithId: 'call-1'.
	lock := AsyncMutex
			for: (OrderedCollection with: first with: (self toolMessageWithId: 'call-1')).
	history := GtLMcpServerHistory onMessages: lock.
	self assert: (history toolMessageWithToolCallId: 'call-1') == first.
	history add: (self toolMessageWithId: 'call-2').
	self
		assert: (history toolMessageWithToolCallId: 'call-2') toolCall id
		equals: 'call-2'.
	self
		assert: (lock lock: [ :aCollection | aCollection asArray ])
		equals: history snapshot.
	self assert: history snapshot size equals: 3.
	^ history
]

{ #category : #examples }
GtLMcpServerHistoryExamples >> historyRemoveAllForgetsTheIds [
	"removeAll answers the removed messages and forgets their ids, so that a later message with one of them is found"

	<gtExample>
	| history messages removedMessages message |
	history := self historyFindsTheFirstToolMessageOfAnId.
	messages := history snapshot.
	removedMessages := history removeAll.
	self assert: removedMessages equals: messages.
	self assert: history snapshot isEmpty.
	self assert: (history toolMessageWithToolCallId: 'call-1') isNil.
	message := self toolMessageWithId: 'call-1'.
	history add: message.
	self assert: (history toolMessageWithToolCallId: 'call-1') == message.
	^ history
]

{ #category : #examples }
GtLMcpServerHistoryExamples >> historySnapshotIsACopy [
	"A snapshot keeps the messages it was taken with when more are added"

	<gtExample>
	| history snapshot |
	history := self emptyHistory.
	history add: (self toolMessageWithId: 'call-1').
	snapshot := history snapshot.
	history add: (self toolMessageWithId: 'call-2').
	self assert: snapshot size equals: 1.
	self assert: history snapshot size equals: 2.
	^ history
]

{ #category : #private }
GtLMcpServerHistoryExamples >> toolMessageWithId: aToolCallId [
	^ GtLMcpServerExamples new toolMessageWithId: aToolCallId
]
