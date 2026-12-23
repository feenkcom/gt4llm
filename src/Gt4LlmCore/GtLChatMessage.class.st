Class {
	#name : #GtLChatMessage,
	#superclass : #GtLBasicMessage,
	#instVars : [
		'id',
		'createdAt',
		'chat',
		'instructions',
		'tools',
		'announcer',
		'formatDescriptions',
		'forkingMessages'
	],
	#category : #'Gt4LlmCore-Core'
}

{ #category : #'as yet unclassified' }
GtLChatMessage >> addForkingMessage: aMessage [ 
	self forkingMessages add: aMessage
]

{ #category : #accessing }
GtLChatMessage >> addResponseFormat: aFormatDescription [
	formatDescriptions addResponseFormat: aFormatDescription
]

{ #category : #accessing }
GtLChatMessage >> addResponseFormatForMagritte: aClass named: aString [
	self
		addResponseFormat: (GtLResponseMagritteFormat new
				name: aString;
				modelClass: aClass)
]

{ #category : #accessing }
GtLChatMessage >> ancestor [
	^ self chat ancestorOf: self
]

{ #category : #announcer }
GtLChatMessage >> announce: anAnnouncement [
	^ self announcer announce: anAnnouncement
]

{ #category : #announcer }
GtLChatMessage >> announcer [
	<return: #Announcer>
	^ announcer ifNil: [announcer := Announcer new]
]

{ #category : #accessing }
GtLChatMessage >> asTokenizableString [
	^ '<|im_start|>' , 
	self role , 
	'<|im_sep|>' , 
	self contentText , 
	'<|im_end|>'
]

{ #category : #accessing }
GtLChatMessage >> chat [
	^ chat
]

{ #category : #accessing }
GtLChatMessage >> chat: aChat [
	chat := aChat
]

{ #category : #private }
GtLChatMessage >> completeInstructionString [
	^ self instructions 
		ifNil: [''] 
		ifNotNil: [ :anInstructions |
			anInstructions instructionString ]
]

{ #category : #'api - ui' }
GtLChatMessage >> contentOneLineMultiLabelSummaryWith: aBuilder [
	"Build a content one line summary widget."

	aBuilder newWithText: self contentOneLineSummary
]

{ #category : #'api - ui' }
GtLChatMessage >> contentOneLineSummary [
	<return: #String>
	^ self contentText copyReplaceAll: String lf with: String space
]

{ #category : #accessing }
GtLChatMessage >> contentText [
	^ self subclassResponsibility
]

{ #category : #copying }
GtLChatMessage >> copyForIndependentRequestInChat: aChat [
	| newCopy |
	
	newCopy := self copy.
	newCopy postCopyForIndependentRequestInChat: aChat.
	
	^ newCopy
]

{ #category : #accessing }
GtLChatMessage >> createdAt [
	^ createdAt
]

{ #category : #accessing }
GtLChatMessage >> createdAt: anObject [
	createdAt := self deserializeTime: anObject
]

{ #category : #'api - message' }
GtLChatMessage >> currentMessage [
	"Return a last message that should be used
	to receive a LLM server response."

	<return: #GtLChatMessage>
	^ self
]

{ #category : #accessing }
GtLChatMessage >> dateString [
	"Return a string that represents a human readable date and time, e.g., creation time."

	<return: #String>
	| aDateAndTime |
	aDateAndTime := self createdAt asLocal.

	^ String
		streamContents: [ :aStream | 
			aDateAndTime asDate printOn: aStream format: #(2 1 3 $  3 1 1).
			aStream space.
			aDateAndTime hour
				printOn: aStream
				base: 10
				length: 2
				padded: true.
			aStream nextPut: $:.
			aDateAndTime minute
				printOn: aStream
				base: 10
				length: 2
				padded: true ]
]

{ #category : #accessing }
GtLChatMessage >> descendant [
	^ self chat descendantOf: self
]

{ #category : #accessing }
GtLChatMessage >> deserializeTime: anObject [ 
	^ (anObject isNil or: [ anObject isKindOf: DateAndTime ])
		ifTrue: [ anObject ]
		ifFalse: [ DateAndTime fromUnixTime: anObject ]
]

{ #category : #accessing }
GtLChatMessage >> executionStrategy [
	^nil
]

{ #category : #'as yet unclassified' }
GtLChatMessage >> forkingMessages [
	^ forkingMessages ifNil: [ forkingMessages := OrderedCollection new ]
]

{ #category : #accessing }
GtLChatMessage >> formatDescriptions [
	^ formatDescriptions
]

{ #category : #accessing }
GtLChatMessage >> formatDescriptions: aCollection [ 
	formatDescriptions := aCollection 
]

{ #category : #accessing }
GtLChatMessage >> formatDescriptionsJsonSchema [
	^ formatDescriptions asJsonSchemaDictionary
]

{ #category : #accessing }
GtLChatMessage >> formatDescriptionsJsonSchemaWithAllRequired [
	^ formatDescriptions asJsonSchemaDictionaryWithAllRequired
]

{ #category : #'gt - extensions' }
GtLChatMessage >> gtActionInspectFor: anAction [
	<gtAction>
	<gtLlmAction>
	^ super gtActionInspectFor: anAction
]

{ #category : #'as yet unclassified' }
GtLChatMessage >> gtDisplayOn: stream [
	stream nextPutAll: 'Message: '.
	stream nextPutAll: self contentOneLineSummary
]

{ #category : #ui }
GtLChatMessage >> gtFormatFor: aView [
	<gtView>
	formatDescriptions ifNil: [ ^ aView empty ].
	(self gtDo: [ formatDescriptions hasMagritteDescription ] gemstoneDo: [ false ])
		ifFalse: [ ^ aView empty ].

	^ aView textEditor
		title: 'Format JSON';
		priority: 21;
		text: [ NeoJSONWriter toStringPretty: formatDescriptions asJsonSchemaDictionary ];
		styler: JSONParser gtStyler;
		actionButtonIcon: BrGlamorousVectorIcons playinspect
			tooltip: 'Inspect Format'
			action: [ :aButton | aButton phlow spawnObject: formatDescriptions ]
]

{ #category : #'gt - inspector' }
GtLChatMessage >> gtInspectorTargetModels [
	^ #()
]

{ #category : #'gt - extensions' }
GtLChatMessage >> gtMessageActionsDropdownFor: anAction [
	<gtLlmAction>
	(GtLChatMessageActionTarget actionsForObject: self)
		ifEmpty: [ ^ anAction noAction ].
	^ anAction dropdown
		tooltip: 'Message actions';
		icon: BrGlamorousVectorIcons hamburger;
		id: #'chat--message-actions';
		priority: 100;
		menuItemsForObject: self fromTarget: GtLChatMessageActionTarget
]

{ #category : #'gt - extensions' }
GtLChatMessage >> gtSummarizeFromMessageFor: anAction [
	<gtAction>
	self chat ifNil: [ ^ anAction noAction ].
	^ anAction button
		id: #'chat--message-summarize-from';
		label: 'Summarize from this message';
		tooltip: 'Summarize this message and all the messages below it';
		icon: BrGlamorousVectorIcons inspect;
		priority: 10;
		target: GtLChatMessageActionTarget;
		menuItemGroup: BrMenuItemGroupConfiguration inspection;
		action: [ :anElement | anElement phlow spawnObject: (self chat summaryFromMessage: self) ]
]

{ #category : #ui }
GtLChatMessage >> gtViewSchemaDescriptionsFor: aView [
	<gtView>
	<gtLlmView>
	formatDescriptions ifNil: [ ^ aView empty ].
	formatDescriptions hasSchemaDescriptors ifFalse: [ ^ aView empty ].

	^ aView forward
		title: 'Output formats';
		priority: 30; 
		object: [ formatDescriptions ];
		view: #gtViewSchemaDescriptionsFor:;
		actionButtonIcon: BrGlamorousVectorIcons playinspect
			tooltip: 'Inspect Format'
			action: [ :aButton | aButton phlow spawnObject: formatDescriptions ]
]

{ #category : #'gt - inspector' }
GtLChatMessage >> gtViewsInContext: aPhlowContext [
	| collectedViews |
	collectedViews := Array
			streamContents: [ :aStream | 
				aStream nextPutAll: (super gtViewsInContext: aPhlowContext).
				self gtInspectorTargetModels
					do: [ :eachTargetModel | 
						aStream
							nextPutAll: (GtPhlowViewsCollector new
									fromObject: eachTargetModel;
									pragmaNames: GtLSettings messageViewPragmaNames;
									context: (GtPhlowContext new 
											objectRegistry: self chat objectStorage);
									collect) ] ].

	GtPhlowUtility sortByPriority: collectedViews.

	^ collectedViews
]

{ #category : #testing }
GtLChatMessage >> hasCompactionResponse [
	"Answer a boolean indicating whether the receiver includes a compaction response.
	For assistant messages with some providers this may be true or false."
	
	^false
]

{ #category : #testing }
GtLChatMessage >> hasFormats [
	^ formatDescriptions notNil and: [formatDescriptions hasSchemaDescriptors]
]

{ #category : #testing }
GtLChatMessage >> hasResponse [
	^ true
]

{ #category : #announcer }
GtLChatMessage >> hasSubscriber: anObject [
	^ self announcer hasSubscriber: anObject
]

{ #category : #accessing }
GtLChatMessage >> id [
	^ id
]

{ #category : #accessing }
GtLChatMessage >> id: anId [
	id := anId
]

{ #category : #initialization }
GtLChatMessage >> initialize [
	super initialize.

	id := UUID new.
	createdAt := DateAndTime now.

	formatDescriptions := GtLResponseCompositeFormat new.
	tools := GtLTools new.
	instructions := GtLInstructionComposite new.
	self initializeForkingMessages
]

{ #category : #initialization }
GtLChatMessage >> initializeForkingMessages [
	forkingMessages := OrderedCollection new
]

{ #category : #accessing }
GtLChatMessage >> instructions [
	^ instructions
]

{ #category : #accessing }
GtLChatMessage >> instructions: anObject [
	instructions := anObject
]

{ #category : #'api - testing' }
GtLChatMessage >> isAssistantRole [
	"Return true if the message is produced by an assistant, 
	being a final answer to a previous user message."

	<return: #Boolean>
	^ self role = 'assistant'
]

{ #category : #testing }
GtLChatMessage >> isCompactionMessage [
	"Answer a boolean indicating whether the receiver is a compaction response."
	
	^false
]

{ #category : #testing }
GtLChatMessage >> isCompactionRequest [
	^false
]

{ #category : #'api - execution' }
GtLChatMessage >> isExecutionStateFinished [
	^ false
]

{ #category : #'api - testing' }
GtLChatMessage >> isFailure [
	"Return true if the message is a result of an error, while receiving a message."

	<return: #Boolean>
	^ false
]

{ #category : #'api - testing' }
GtLChatMessage >> isReady [
	"Return true if a message is ready, e.g., fully initialized."

	<return: #Boolean>
	^ true
]

{ #category : #testing }
GtLChatMessage >> isReplyMessage [
	^ false
]

{ #category : #testing }
GtLChatMessage >> isSystemRole [
	^ self role = 'system'
]

{ #category : #testing }
GtLChatMessage >> isToolMessage [

	^ false
]

{ #category : #testing }
GtLChatMessage >> isToolRole [
	"Return true if the message is produced by an assistant, 
	being a tool used by the assistant, e.g., quering a system code."

	<return: #Boolean>
	^ self role = 'tool'
]

{ #category : #testing }
GtLChatMessage >> isUserMessage [
	"Return true if I am a message written by a user."

	^ self isUserRole
]

{ #category : #testing }
GtLChatMessage >> isUserRole [
	^ self role = 'user'
]

{ #category : #'api - execution' }
GtLChatMessage >> messageExecutionStateLabel [
	^ ''
]

{ #category : #'api - message' }
GtLChatMessage >> messagesDo: aBlock [
	"Evaluate do block on all messages.
	Note that some messages may be a composition of other messages"

	aBlock value: self
]

{ #category : #'api - message' }
GtLChatMessage >> messagesReverseDo: aBlock [
	"Evaluate do block on all messages.
	Note that some messages may be a composition of other messages"

	aBlock value: self
]

{ #category : #copying }
GtLChatMessage >> postCopyForIndependentRequestInChat: aChat [
	announcer := Announcer new.
	aChat ifNotNil: [
		chat := aChat ].
	formatDescriptions := formatDescriptions copy.
	tools := tools copy.
	self initializeForkingMessages
]

{ #category : #accessing }
GtLChatMessage >> promptText [
	"The text of my content as the user wrote it"

	^ self contentText
]

{ #category : #accessing }
GtLChatMessage >> provider [

	^ self chat provider
]

{ #category : #accessing }
GtLChatMessage >> role [
	"Answer the receiver's role, as expected by the LLM"
	
	^ self subclassResponsibility
]

{ #category : #accessing }
GtLChatMessage >> role: aString [
	"do nothing because subclasses already know. have it here only for making the automatic serialization happy"
]

{ #category : #accessing }
GtLChatMessage >> roleLabel [
	"Answer a short label describing the receiver's role"
	
	^ self role
]

{ #category : #accessing }
GtLChatMessage >> senderText [
	self isSystemRole ifTrue: [ ^ 'System' ].
	self isToolRole ifTrue: [ ^ 'Tool' ].
	^ 'You'
]

{ #category : #accessing }
GtLChatMessage >> senderText2 [
	"Sender name for the new message UI"

	^ self senderText
]

{ #category : #accessing }
GtLChatMessage >> tools [
	^ tools
]

{ #category : #accessing }
GtLChatMessage >> tools: aGtLTools [

	tools := aGtLTools
]

{ #category : #'announcer - subscription' }
GtLChatMessage >> unsubscribe: anObject [
	^ self announcer unsubscribe: anObject
]

{ #category : #updating }
GtLChatMessage >> updateDataFromChat: aChat [ 
	(instructions isNil or: [ instructions isEmpty ]) ifTrue: [ instructions := aChat instructions copy ].
	formatDescriptions hasSchemaDescriptors ifFalse: [
		formatDescriptions addCompositeFormat: aChat currentFormat ].
	tools isEmpty ifTrue: [ tools addAll: aChat currentTools ]
]

{ #category : #accessing }
GtLChatMessage >> updateDataFromMessage: aPreviousMessage [ 
	instructions isEmpty ifTrue: [ instructions := aPreviousMessage instructions copy ].
	formatDescriptions hasSchemaDescriptors ifFalse: [
		formatDescriptions addCompositeFormat: aPreviousMessage formatDescriptions ].
	(tools isNil or: [tools isEmpty]) ifTrue: [ tools := aPreviousMessage tools ]
]

{ #category : #'api - converting' }
GtLChatMessage >> viewModelClass [
	^ GtLMessageViewModel
]

{ #category : #'announcer - subscription' }
GtLChatMessage >> when: anAnnouncementClass send: aSelector to: anObject [
	"Declare that when anAnnouncementClass is raised, anObject should receive the message aSelector.
    When the message expects one argument (eg #fooAnnouncement:) the announcement is passed as argument.
    When the message expects two arguments (eg #fooAnnouncement:announcer:) both the announcement and the announcer 
    are passed as argument"
		^ self announcer when: anAnnouncementClass send: aSelector to: anObject
]
