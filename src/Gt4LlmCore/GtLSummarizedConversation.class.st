"
I am the input of the summarizers of a conversation: a chat, an ACP session, or the part of one that starts at a message.

messages are what the summarizers of tool calls get, as the chat or the session gives them: for a chat its messages, for an ACP session the MCP tool messages of its tool calls. turns group the messages that hold the tool calls by the turn (a reply or an assistant message) they belong to: a chat turn holds its reply, an ACP turn its MCP tool messages. A message is in one turn only: the first turn that reaches it keeps it.

objectStorage is the object storage of the chat or the session, which the object links in the texts of the turns refer to.
"
Class {
	#name : #GtLSummarizedConversation,
	#superclass : #Object,
	#instVars : [
		'messages',
		'turns',
		'objectStorage'
	],
	#category : #'Gt4LlmCore-Summaries'
}

{ #category : #'instance creation' }
GtLSummarizedConversation class >> messages: aMessagesGroup turns: aCollectionOfSummarizedTurns objectStorage: anObjectStorage [
	^ self new
		initializeWithMessages: aMessagesGroup
			turns: aCollectionOfSummarizedTurns
			objectStorage: anObjectStorage;
		yourself
]

{ #category : #'gt-extensions' }
GtLSummarizedConversation >> gtMessagesFor: aView [
	<gtView>
	^ aView forward
		title: 'Messages';
		priority: 20;
		object: [ self messages ];
		view: #gtMessagesFor:
]

{ #category : #'gt-extensions' }
GtLSummarizedConversation >> gtTurnsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Turns';
		priority: 10;
		items: [ self turns ];
		column: 'Turn' text: [ :each | each label ];
		column: 'Messages'
			text: [ :each | each messages size ]
			width: 80
]

{ #category : #initialization }
GtLSummarizedConversation >> initializeWithMessages: aMessagesGroup turns: aCollectionOfSummarizedTurns objectStorage: anObjectStorage [
	| seenMessages |
	messages := aMessagesGroup.
	objectStorage := anObjectStorage.
	seenMessages := IdentitySet new.
	turns := aCollectionOfSummarizedTurns asArray
			collect: [ :each | 
				| turn |
				turn := each withoutMessagesIn: seenMessages.
				seenMessages addAll: turn messages.
				turn ]
]

{ #category : #accessing }
GtLSummarizedConversation >> messages [
	^ messages
]

{ #category : #accessing }
GtLSummarizedConversation >> objectStorage [
	^ objectStorage
]

{ #category : #accessing }
GtLSummarizedConversation >> turns [
	^ turns
]
