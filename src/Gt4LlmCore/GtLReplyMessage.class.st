Class {
	#name : #GtLReplyMessage,
	#superclass : #GtLChatMessage,
	#instVars : [
		'userMessage',
		'finalMessage',
		'executionMessages',
		'finishedAt',
		'executionState',
		'summarizersRegistry',
		'postExecutionMessages'
	],
	#category : #'Gt4LlmCore-Core'
}

{ #category : #'api - message' }
GtLReplyMessage >> addCompactionMessage: aCompactionMessage [
	self addExecutionMessage: aCompactionMessage
]

{ #category : #'api - message' }
GtLReplyMessage >> addExecutionMessage: aMessage [
	self executionMessages: (self executionMessages copyWith: aMessage)
]

{ #category : #'as yet unclassified' }
GtLReplyMessage >> addForkedChat: aGtLChat [ 
	self shouldBeImplemented.
]

{ #category : #adding }
GtLReplyMessage >> addPostExecutionMessage: aMessage [
	self postExecutionMessages: (self postExecutionMessages copyWith: aMessage)
]

{ #category : #'api - message' }
GtLReplyMessage >> addToolMessage: aToolMessage [
	self addExecutionMessage: aToolMessage
]

{ #category : #converting }
GtLReplyMessage >> asSummarizedTurn [
	^ GtLSummarizedTurn
		source: self
		messages: (GtLMessagesGroup withAll: {self})
		isPartial: false
]

{ #category : #accessing }
GtLReplyMessage >> assistantMessage [
	^ self finalMessage
]

{ #category : #accessing }
GtLReplyMessage >> assistantMessage: aMessage [
	self finalMessage: aMessage
]

{ #category : #accessing }
GtLReplyMessage >> content [
	^ self currentMessageDo: #content ifAbsent: [ '' ]
]

{ #category : #'api - ui' }
GtLReplyMessage >> contentOneLineMultiLabelSummaryWith: aBuilder [
	"Build a content one line summary widget."

	^ self
		currentMessageDo: [ :aMessage | aMessage contentOneLineMultiLabelSummaryWith: aBuilder ]
		ifAbsent: [ super contentOneLineMultiLabelSummaryWith: aBuilder ]
]

{ #category : #'api - ui' }
GtLReplyMessage >> contentOneLineSummary [
	<return: #String>
	^ self
		currentMessageDo: #contentOneLineSummary
		ifAbsent: [ super contentOneLineSummary ]
]

{ #category : #accessing }
GtLReplyMessage >> contentText [
	^ self currentMessageDo: #contentText ifAbsent: [ '' ]
]

{ #category : #copying }
GtLReplyMessage >> copyForIndependentRequestInChat: aChat [
	| lastMessage |
	lastMessage := self postExecutionMessages
		ifEmpty: [ finalMessage ifNil: [
			self executionMessages
				ifEmpty: [ nil ]
				ifNotEmpty: [ :messages | messages last ] ] ]
		ifNotEmpty: [ :messages | messages last ].
	^ self
		copyForIndependentRequestInChat: aChat
		withUserMessage: (userMessage copyForIndependentRequestInChat: aChat)
		upTo: lastMessage
]

{ #category : #copying }
GtLReplyMessage >> copyForIndependentRequestInChat: aChat withUserMessage: aUserMessage upTo: aLastMessage [
	| newCopy indexOfMessage messagesToCopy postMessagesToCopy |

	newCopy := self copy.
	newCopy postCopyForIndependentRequestInChat: aChat.
	newCopy userMessage: aUserMessage.

	summarizersRegistry ifNotNil: [
		newCopy summarizersRegistry: summarizersRegistry copy ].

	indexOfMessage := self executionMessages
		indexOf: aLastMessage
		ifAbsent: [ nil ].
	messagesToCopy := indexOfMessage
		ifNil: [ self executionMessages copy ]
		ifNotNil: [ self executionMessages first: indexOfMessage ].
	newCopy executionMessages: (messagesToCopy collect: [ :each |
		each copyForIndependentRequestInChat: aChat ]).
	indexOfMessage ifNotNil: [ ^ newCopy ].

	finalMessage ifNotNil: [
		newCopy finalMessage: (finalMessage copyForIndependentRequestInChat: aChat).
		newCopy finishedAt: self finishedAt ].
	finalMessage = aLastMessage ifTrue: [ ^ newCopy ].

	indexOfMessage := self postExecutionMessages
		indexOf: aLastMessage
		ifAbsent: [ nil ].
	postMessagesToCopy := indexOfMessage
		ifNil: [ self postExecutionMessages copy ]
		ifNotNil: [ self postExecutionMessages first: indexOfMessage ].
	newCopy postExecutionMessages: (postMessagesToCopy collect: [ :each |
		each copyForIndependentRequestInChat: aChat ]).
	^ newCopy
]

{ #category : #'api - message' }
GtLReplyMessage >> currentMessage [
	"Return a last message that should be used
	to receive a LLM server response."

	<return: #GtLChatMessage>
	^ self currentMessageDo: [ :aMessage | aMessage ] ifAbsent: [ self ]
]

{ #category : #accessing }
GtLReplyMessage >> currentMessageDo: aBlock ifAbsent: anAbsentBlock [
	"Return the last message that should be used to receive an LLM server response."

	<return: #GtLChatMessage>
	finalMessage ifNotNil: [ ^ aBlock value: finalMessage ].
	self postExecutionMessages
		ifNotEmpty: [ :messages | ^ aBlock value: messages last ].
	executionMessages value
		ifNotEmpty: [ :messages | ^ aBlock value: messages last ].
	^ anAbsentBlock value
]

{ #category : #'api - ui' }
GtLReplyMessage >> dateString [
	"Return a string that represents a human readable date and time, e.g., creation time."

	<return: #String>
	| creationDateAndTime finishedDateAndTime |
	creationDateAndTime := self userMessageCreatedAt asLocal.
	finishedDateAndTime := self finishedAt
			ifNotNil: [ :anObject | anObject asLocal ].

	^ String
		streamContents: [ :aStream | 
			finishedDateAndTime
				ifNotNil: [ finishedDateAndTime asDate printOn: aStream format: #(2 1 3 $  3 1 1).
					aStream space.
					finishedDateAndTime hour
						printOn: aStream
						base: 10
						length: 2
						padded: true.
					aStream nextPut: $:.
					finishedDateAndTime minute
						printOn: aStream
						base: 10
						length: 2
						padded: true.
					aStream nextPutAll: ' (duration '.
					aStream
						nextPutAll: (finishedDateAndTime - creationDateAndTime) gtHumanReadableString.
					aStream nextPut: $) ]
				ifNil: [ aStream nextPutAll: 'running' ] ]
]

{ #category : #accessing }
GtLReplyMessage >> executionMessages [
	^ executionMessages value
]

{ #category : #accessing }
GtLReplyMessage >> executionMessages: newCollection [
	| oldCollection removedMessages addedMessages |
	executionMessages lock: [ :theCollection | 
		theCollection = newCollection ifTrue: [ ^ self ].
		
		oldCollection := theCollection.
		executionMessages value: newCollection ].
	
	removedMessages := oldCollection difference: newCollection.
	addedMessages := newCollection difference: oldCollection.
	self updateSubscriptionsFrom: removedMessages to: addedMessages.
	self notifyExecutionMessagesRemoved: removedMessages added: addedMessages.
	self notifyReplyMessageChanged
]

{ #category : #accessing }
GtLReplyMessage >> executionMessagesLock: aBlock [
	"TODO: do not use this method, to be removed."

	^ executionMessages lock: aBlock
]

{ #category : #accessing }
GtLReplyMessage >> executionMessagesStream [
	^ GtLAsyncExecutionMessageStream forReplyMessage: self
]

{ #category : #accessing }
GtLReplyMessage >> executionState [
	<return: #GtLMessageState>
	^ executionState ifNil: [ executionState := GtLMessageState finished ]
]

{ #category : #accessing }
GtLReplyMessage >> executionState: aState [
	executionState = aState ifTrue: [ ^ self ].
	
	executionState := aState.
	self notifyExecutionStateChanged.
]

{ #category : #accessing }
GtLReplyMessage >> finalMessage [
	"Return a final message that can be either an assistant message or an error message."

	^ finalMessage
]

{ #category : #accessing }
GtLReplyMessage >> finalMessage: aMessage [
	"Set a final message that can be either an assistant message or an error message."

	finalMessage = aMessage ifTrue: [ ^ self ].

	finalMessage ifNotNil: [ :oldMessage | oldMessage unsubscribe: self ].
	finalMessage := aMessage.
	self finishedAt: DateAndTime now.

	aMessage
				when: GtLMessageAnnouncement
				send: #onInnerMessageAnnouncement:
				to: self.
	
	self executionState: GtLMessageState finished.
	
	self notifyReplyMessageChanged
]

{ #category : #accessing }
GtLReplyMessage >> finishedAt [
	<return: #DateAndTime or: nil>
	^ finishedAt
]

{ #category : #accessing }
GtLReplyMessage >> finishedAt: aDateAndTime [
	finishedAt := aDateAndTime
]

{ #category : #'gt - extensions' }
GtLReplyMessage >> gToolCallsSummariesFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Tool summarizers';
		priority: 30;
		items: [ self toolCallsSummarizers ];
		column: 'Summary' 
			text: [ :each | each title ];
		column: 'Details' text: [ :each | 
			each summaryText ];
		column: 'Has data' 
			text: [ :each | 
				each hasSummaryData ifTrue: [ 'yes' ] ifFalse: [ 'no' ] ]
			width: 100
]

{ #category : #'gt - extensions' }
GtLReplyMessage >> gtActionStopFor: anAction [
	<gtAction>
	<gtLlmAction>
	self chat ifNil: [ ^ anAction noAction ].
	self chat messages last == self ifFalse: [ ^ anAction noAction ].
	self
		currentMessageDo: [ :aMessage | aMessage isToolMessage ifFalse: [ ^ anAction noAction ] ]
		ifAbsent: [  ].

	^ self chat state
		ifCanStop: [ anAction button
				icon: BrGlamorousVectorIcons stop;
				tooltip: 'Stop current execution';
				id: #'chat--message-stop';
				action: [ :aButton | 
					aButton disable.
					self chat stopOngoingExecution ] ]
		ifStopping: [ anAction noAction ]
		ifIdle: [ anAction noAction ]
]

{ #category : #'gt - inspector' }
GtLReplyMessage >> gtInspectorTargetModels [
	^(self
			currentMessageDo: [ :aMessage | aMessage gtInspectorTargetModels ]
			ifAbsent: [ super gtInspectorTargetModels ]), self relevantToolCallsSummarizers
]

{ #category : #'gt - extensions' }
GtLReplyMessage >> gtJsonFor: aView [
	^ aView empty
]

{ #category : #'gt - extensions' }
GtLReplyMessage >> gtToolViewMessagesFor: aView [
	<gtView>

	self executionMessages ifEmpty: [ ^ aView empty ].

	^ aView columnedList
		title: 'Executed tools';
		priority: 10;
		items: [ self executionMessages select: [:each |
			each isToolMessage ] ];
		column: 'Tool' text: #toolName;
		column: 'Arguments'
			text: [ :each | 
				String
					streamContents: [ :aStream | 
						each toolArguments
							do: [ :anAssoc | 
								aStream
									nextPutAll: anAssoc key asString;
									nextPut: $:;
									nextPutAll: anAssoc value asString ]
							separatedBy: [ aStream nextPutAll: ', ' ] ] ]
			weight: 3;
"		column: 'Description'
			text: #toolDescription
			weight: 3;
"		column: 'State' text: #messageExecutionStateLabel width: 60
]

{ #category : #'gt - inspector' }
GtLReplyMessage >> gtViewsInContext: aPhlowContext [
	| collectedViews |
	collectedViews := Array
			streamContents: [ :aStream | 
				aStream nextPutAll: (super gtViewsInContext: aPhlowContext).
				self
					currentMessageDo: [ :aMessage | 
						aStream
							nextPutAll: (GtPhlowViewsCollector new
									fromObject: aMessage;
									pragmaNames: GtLSettings messageViewPragmaNames;
									context: (GtPhlowContext new 
											objectRegistry: self chat objectStorage);
									collect) ]
					ifAbsent: [  ] ].

	GtPhlowUtility sortByPriority: collectedViews.

	^ collectedViews
]

{ #category : #testing }
GtLReplyMessage >> hasResponse [
	^ false
]

{ #category : #testing }
GtLReplyMessage >> includesMessage: aMessage [
	^ (self executionMessages anySatisfy: [ :each | each = aMessage ])
		or: [ finalMessage = aMessage
			or: [ self postExecutionMessages anySatisfy: [ :each | each = aMessage ] ] ]
]

{ #category : #initialization }
GtLReplyMessage >> initialize [
	super initialize.
	executionMessages := AsyncMutex for: #().
	postExecutionMessages := Array new.
	executionState := GtLMessageState created
]

{ #category : #'api - testing' }
GtLReplyMessage >> isAssistantRole [
	^ self currentMessageDo: #isAssistantRole ifAbsent: [ false ]
]

{ #category : #testing }
GtLReplyMessage >> isExecutionStateFinished [
	^ self executionState isFinished
]

{ #category : #testing }
GtLReplyMessage >> isReplyMessage [
	^ true
]

{ #category : #'api - testing' }
GtLReplyMessage >> isSuccess [
	^ finalMessage notNil
]

{ #category : #accessing }
GtLReplyMessage >> messageExecutionStateLabel [
	^ self executionState messageExecutionStateLabel
]

{ #category : #'api - message' }
GtLReplyMessage >> messagesDo: aBlock [
	"Evaluate do block on all messages.
	Note that some messages may be a composition of other messages.
	
	In this case, user message is ignored since 
	it is a standalone message in the chat messages collection."

	self executionMessages do: aBlock.
	self finalMessage ifNotNil: aBlock.
	self postExecutionMessages do: aBlock.
]

{ #category : #'api - message' }
GtLReplyMessage >> messagesReverseDo: aBlock [
	"Evaluate do block on all messages in reverse messages.
	Note that some messages may be a composition of other messages.
	
	In this case, user message is ignored since 
	it is a standalone message in the chat messages collection."
	self postExecutionMessages reverseDo: aBlock.
	self finalMessage ifNotNil: aBlock.
	self executionMessages reverseDo: aBlock.
]

{ #category : #'private - notifying' }
GtLReplyMessage >> notifyExecutionMessagesRemoved: removedMessages added: addedMessages [
	self announcer
		announce: (GtLMessageExecutionMessagesChanged new
				message: self;
				removedExecutionMessages: removedMessages;
				addedExecutionMessages: addedMessages)
]

{ #category : #'private - notifying' }
GtLReplyMessage >> notifyExecutionStateChanged [
	self announce: (GtLMessageExecutionStateChanged new
		message: self;
		executionState: executionState)
]

{ #category : #'private - notifying' }
GtLReplyMessage >> notifyReplyMessageChanged [
	self announcer announce: (GtLMessageContentsChanged new message: self)
]

{ #category : #'private - event handling' }
GtLReplyMessage >> onInnerMessageAnnouncement: anAnnouncement [
	self announce: (anAnnouncement copy message: self)
]

{ #category : #copying }
GtLReplyMessage >> postCopyForIndependentRequestInChat: aChat [
	super postCopyForIndependentRequestInChat: aChat.
	
	executionMessages := AsyncMutex for: self executionMessages.
	postExecutionMessages := postExecutionMessages copy.
	finalMessage := nil.
	finishedAt := nil.
]

{ #category : #accessing }
GtLReplyMessage >> postExecutionMessages [
	^ postExecutionMessages
]

{ #category : #accessing }
GtLReplyMessage >> postExecutionMessages: newCollection [
	| oldCollection removedMessages addedMessages |
	postExecutionMessages = newCollection ifTrue: [ ^ self ].

	oldCollection := postExecutionMessages.
	postExecutionMessages := newCollection.
	removedMessages := oldCollection difference: newCollection.
	addedMessages := newCollection difference: oldCollection.
	self updateSubscriptionsFrom: removedMessages to: addedMessages.
	self notifyExecutionMessagesRemoved: removedMessages added: addedMessages.
	self notifyReplyMessageChanged
]

{ #category : #accessing }
GtLReplyMessage >> relevantToolCallsSummarizers [
	^ self toolCallsSummarizers select: [ :each | each isRelevant ]
]

{ #category : #accessing }
GtLReplyMessage >> role [
	^ self currentMessageDo: #role ifAbsent: [ #waiting ]
]

{ #category : #accessing }
GtLReplyMessage >> roleLabel [
	^ self currentMessageDo: #roleLabel ifAbsent: [ #waiting ]
]

{ #category : #accessing }
GtLReplyMessage >> senderText [
	^ self currentMessageDo: #senderText ifAbsent: [ 'Waiting' ]
]

{ #category : #accessing }
GtLReplyMessage >> senderText2 [
	^ self chat
		ifNotNil: [ :aChat | 
			aChat provider
				ifNotNil: [ :aProvider | 
					aProvider modelName
						ifNil: [ 'Assistant' ]
						ifNotNil: [ :aModel | GtLConnectionRegistry uniqueInstance labelForModel: aModel ] ]
				ifNil: [ 'Assistant' ] ]
		ifNil: [ 'Assistant' ]
]

{ #category : #accessing }
GtLReplyMessage >> summarizedTurnAgentLabel [
	^ 'Assistant'
]

{ #category : #accessing }
GtLReplyMessage >> summarizedTurnDescription [
	| text |
	text := self userMessage
			ifNil: [ self contentOneLineSummary ]
			ifNotNil: [ :aUserMessage | aUserMessage promptText ].
	^ (text lines
		detect: [ :each | each trimBoth notEmpty ]
		ifNone: [ self summarizedTurnAgentLabel ]) trimBoth
]

{ #category : #accessing }
GtLReplyMessage >> summarizedTurnPromptText [
	^ self userMessage
		ifNil: [ '' ]
		ifNotNil: [ :aUserMessage | aUserMessage promptText ]
]

{ #category : #accessing }
GtLReplyMessage >> summarizedTurnReplyText [
	^ self finalMessage
		ifNil: [ '' ]
		ifNotNil: [ :aMessage | aMessage contentText ]
]

{ #category : #accessing }
GtLReplyMessage >> summarizersRegistry [
	^ summarizersRegistry
]

{ #category : #accessing }
GtLReplyMessage >> summarizersRegistry: anObject [
	summarizersRegistry := anObject
]

{ #category : #accessing }
GtLReplyMessage >> toolCallsSummarizers [
	^ self summarizersRegistry summarizersForMessages: {self}
]

{ #category : #'private - updating' }
GtLReplyMessage >> updateSubscriptionsFrom: removedMessages to: addedMessages [
	removedMessages do: [ :eachMessage | eachMessage unsubscribe: self ].
	addedMessages
		do: [ :eachMessage | 
			eachMessage
				when: GtLMessageAnnouncement
				send: #onInnerMessageAnnouncement:
				to: self ]
]

{ #category : #accessing }
GtLReplyMessage >> userMessage [
	^ userMessage
]

{ #category : #accessing }
GtLReplyMessage >> userMessage: aMessage [
	userMessage := aMessage.
	
	self executionState: GtLMessageState running
]

{ #category : #accessing }
GtLReplyMessage >> userMessageCreatedAt [
	<return: #DateAndTime>
	^ self userMessage ifNotNil: [ :msg | msg createdAt ] ifNil: [ self createdAt ]
]

{ #category : #'api - converting' }
GtLReplyMessage >> viewModelClass [
	^ GtLReplyMessageViewModel
]
