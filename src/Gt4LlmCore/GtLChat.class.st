Class {
	#name : #GtLChat,
	#superclass : #Object,
	#traits : 'TGtLWithInstructionSectionAPI',
	#classTraits : 'TGtLWithInstructionSectionAPI classTrait',
	#instVars : [
		'announcer',
		'lastUpdate',
		'provider',
		'messages',
		'tools',
		'instructions',
		'userMessageClass',
		'responseFormat',
		'objectStorage',
		'reasoningEffort',
		'summarizersRegistry'
	],
	#classVars : [
		'StartSessionWriter'
	],
	#category : #'Gt4LlmCore-Core'
}

{ #category : #accessing }
GtLChat class >> leJsonV4AttributeMapping [
	"Answer the Array of attribute to store keys.
	The provider should be stored, but isn't coded yet."

	^ super leJsonV4AttributeMapping
	"{ #lastUpdate -> #lastUpdate.
		#messages -> #messages.
		#tools -> #tools.
		#instructions -> #instructions.
		#format -> #format }"
]

{ #category : #accessing }
GtLChat class >> startSessionWriter [
	"Whether newly created chats automatically attach a session writer."

	^ self
		gtDo: [ StartSessionWriter ifNil: [ StartSessionWriter := false ] ]
		gemstoneDo: [ SessionTemps current at: #GtLChat_StartSessionWriter ifAbsentPut: [ false ] ]
]

{ #category : #accessing }
GtLChat class >> startSessionWriter: aBoolean [
	self assert: (aBoolean == true or: [ aBoolean == false ]).
	
	self
		gtDo: [ StartSessionWriter := aBoolean ]
		gemstoneDo: [ SessionTemps current at: #GtLChat_StartSessionWriter put: aBoolean ]
]

{ #category : #visiting }
GtLChat >> acceptVisitor: aVisitor [

	^ aVisitor visitGtLlmChat: self
]

{ #category : #'api - message' }
GtLChat >> addAssistantMessage: aMessage [
	"Add assistant message.
	Assistant messages are held in a reply message."

	| aReplyMessage |
	self updateLastUpdate.

	aMessage chat: self.
	aReplyMessage := self ensureReplyMessage.
	aReplyMessage finalMessage: aMessage
]

{ #category : #'api - message' }
GtLChat >> addCompactionMessage: aMessage [
	"Add a compaction message.
	Compaction messages are held in a reply message."

	| aReplyMessage |
	self updateLastUpdate.

	aMessage chat: self.
	aReplyMessage := self ensureReplyMessage.
	aReplyMessage addCompactionMessage: aMessage.
	objectStorage purgeRedundantObjectsForChat: self.
]

{ #category : #initialization }
GtLChat >> addDefaultSummarizerSpecifications [
	summarizersRegistry addDefaultSpecifications
]

{ #category : #'api - message' }
GtLChat >> addErrorMessage: anErrorMessage [
	"Add error message.
	Error messages are held in a reply message."

	self updateLastUpdate.

	self
		lastReplyMessageDo: [ :aReplyMessage | 
			anErrorMessage chat: self.
			aReplyMessage finalMessage: anErrorMessage ]
		ifAbsent: [ self addMessage: anErrorMessage ]
]

{ #category : #'api - message' }
GtLChat >> addMessage: aMessage [
	self assert: [ (messages includes: aMessage) not ].

	self updateLastUpdate.

	aMessage chat: self.
	messages add: aMessage.
	self notifyMessageAdded: aMessage
]

{ #category : #adding }
GtLChat >> addNewObject: anObject reasonString: aString [ 
	^ self objectStorage addNewObject: anObject reason: (GtLStoredObjectStringReason text: aString)
]

{ #category : #adding }
GtLChat >> addPostExecutionMessage: aMessage [
	"Add a message that occurred after the final assistant message."

	| replyMessage |
	self updateLastUpdate.
	aMessage chat: self.
	replyMessage := self ensureReplyMessage.
	replyMessage addPostExecutionMessage: aMessage
]

{ #category : #adding }
GtLChat >> addResponseFormat: aResponseFormat [
	responseFormat addResponseFormat: aResponseFormat
]

{ #category : #adding }
GtLChat >> addResponseFormatForMagrite: aClass named: aString [
	self deprecated: 'use addResponseFormatForMagritte:named:' transformWith: '`@rcv addResponseFormatForMagrite: `@arg1 named: `@arg2' -> '`@rcv addResponseFormatForMagritte: `@arg1 named: `@arg2'.
	^ self addResponseFormatForMagritte: aClass named: aString.
]

{ #category : #adding }
GtLChat >> addResponseFormatForMagritte: aClass named: aString [
	self
		addResponseFormat: (GtLResponseMagritteFormat new
				name: aString;
				modelClass: aClass)
]

{ #category : #'api - tool' }
GtLChat >> addTool: aTool [ 
	tools add: aTool
]

{ #category : #'api - message' }
GtLChat >> addToolMessage: aMessage [
	"Add tool message.
	Tool messages are held in a reply message."

	| aReplyMessage |
	self updateLastUpdate.

	aMessage chat: self.
	aReplyMessage := self ensureReplyMessage.
	aReplyMessage addToolMessage: aMessage
]

{ #category : #'api - tool' }
GtLChat >> addTools: aCollection [ 
	tools addAll: aCollection
]

{ #category : #'api - message' }
GtLChat >> addUserMessage: aMessage [
	self addMessage: aMessage.
	self ensureReplyMessage.
]

{ #category : #'api - message' }
GtLChat >> allMessages [
	^ Array
		streamContents: [ :aStream | self messages messagesDo: [ :eachMessage | aStream nextPut: eachMessage ] ]
]

{ #category : #accessing }
GtLChat >> ancestorOf: aMessage [
	^self 
		ancestorOf: aMessage 
		ifPresent: [ :anAncestorMessage | anAncestorMessage] 
		ifNone: [ self error: 'Message not found' ]
]

{ #category : #accessing }
GtLChat >> ancestorOf: aMessage ifPresent: aPresentBlock ifNone: aMissingBlock [
	messages
		withIndexDo: [ :possibleAncestor :index | 
			possibleAncestor id = aMessage id
				ifTrue: [ index = 1
						ifTrue: [ ^ aMissingBlock value ]
						ifFalse: [ 
							| actualIndex |
							actualIndex := index.
							[ 
									(messages at: actualIndex - 1) isToolRole 
							]	whileTrue: [ actualIndex := actualIndex - 1 ].
							
							^ aPresentBlock cull: (messages at: actualIndex - 1) ] ] ].

	^ aMissingBlock value
]

{ #category : #announcer }
GtLChat >> announce: anAnnouncement [
	^ self announcer announce: anAnnouncement
]

{ #category : #accessing }
GtLChat >> announcer [
	^ announcer ifNil: [ announcer := Announcer new ]
]

{ #category : #ui }
GtLChat >> asElement [
	^ GtLChatElement new chatViewModel: self asViewModel
]

{ #category : #ui }
GtLChat >> asViewModel [
	^ GtLChatViewModel new chat: self
]

{ #category : #accessing }
GtLChat >> buildDefaultProvider [
	^ GtLConnectionRegistry uniqueInstance hasConnectableDefaultConnection
		ifTrue: [ provider := GtLConnectionRegistry uniqueInstance defaultConnection
					buildProvider chat: self ]
		ifFalse: [ nil ]
]

{ #category : #'api - communication' }
GtLChat >> codeTransformationsResponse [
	self addResponseFormatForMagritte: GtLCodeTransformations named: 'CodeTransformations'
]

{ #category : #actions }
GtLChat >> compact [
	self provider sendPromptCompactionMessage
]

{ #category : #actions }
GtLChat >> copyForIndependentRequest [
	^ self copyForIndependentRequestAtMessage: (self messages  isEmpty
			ifTrue: [nil] 
			ifFalse: [self messages lastMessage ])
]

{ #category : #actions }
GtLChat >> copyForIndependentRequestAtMessage: aMessage [
	| newCopy |
	newCopy := self copy.
	newCopy postCopyForIndependentRequestAt: aMessage.
	aMessage addForkingMessage: newCopy messages last.
	^ newCopy
]

{ #category : #accessing }
GtLChat >> createUserMessage [
	^ self userMessageClass new
]

{ #category : #accessing }
GtLChat >> currentFormat [
	^ responseFormat 
]

{ #category : #accessing }
GtLChat >> currentInstructions [
	^ instructions
]

{ #category : #'api - message' }
GtLChat >> currentMessage [
	"Return a last message that should be used
	to receive a LLM server response."

	<return: #GtLChatMessage>
	| aMessage |
	aMessage := self messages last currentMessage.
	^ aMessage
]

{ #category : #accessing }
GtLChat >> currentTools [
	^ tools
]

{ #category : #'api - message' }
GtLChat >> ensureReplyMessage [
	| aReplyMessage |
	
	messages
		reverseDo: [ :eachMessage | 
			eachMessage isReplyMessage ifTrue: [
				^ eachMessage ].

			eachMessage isUserMessage ifTrue: [ 
				aReplyMessage := GtLReplyMessage new
					summarizersRegistry: self summarizersRegistry copy;
					userMessage: eachMessage.
				self addMessage: aReplyMessage.
				^ aReplyMessage ] ].

	aReplyMessage := GtLReplyMessage new.
	aReplyMessage summarizersRegistry: self summarizersRegistry copy.
	self addMessage: aReplyMessage.
	
	^ aReplyMessage
]

{ #category : #'api - message' }
GtLChat >> firstMessage [
	^ self messages
		ifNotNil: [ :aCollection | aCollection ifNotEmpty: #first ifEmpty: [ nil ] ]
		ifNil: [ nil ]
]

{ #category : #actions }
GtLChat >> forkAtMessage: aMessage [
	^ self copyForIndependentRequestAtMessage:aMessage
]

{ #category : #accessing }
GtLChat >> format [
	^ responseFormat 
]

{ #category : #accessing }
GtLChat >> format: anObject [
	responseFormat := anObject
]

{ #category : #'gt - extensions' }
GtLChat >> gtCopySnippetSerialisationFor: anAction [
	"Copy the serialisation of the receiver's Lepiter snippet to the clipboard.
	This can then be pasted as a snippet from a lepiter page."

	<gtAction>
	(LePasteSnippetCommandItem respondsTo: #enabled)
		ifFalse: [ ^ anAction noAction ].
	LePasteSnippetCommandItem enabled ifFalse: [ ^ anAction noAction ].
	^ anAction button
		icon: (GtPhlowGlamorousVectorIconNameStencil new iconName: #copyToClipboard);
		tooltip: 'Copy the snippet definition to the clipboard';
		action: [ :button | self copyLepiterSerialisationToClipboard ]
]

{ #category : #'gt-inspector' }
GtLChat >> gtDefaultInspectorTool [
	^ GtPhlowCompositeTool new
		addTool: (GtPhlowChatTool forChat: self);
		addTool: (super gtDefaultInspectorTool);
		name: 'Chat: ', self gtDisplayString
]

{ #category : #printing }
GtLChat >> gtDisplayOn: stream [
	stream nextPutAll: 'Chat'.
	messages isEmpty
		ifFalse: [ stream
				nextPutAll: ': ';
				nextPutAll: messages first gtDisplayString ]
]

{ #category : #views }
GtLChat >> gtFormatFor: aView [
	<gtView>
	responseFormat ifNil: [ ^ aView empty ].
	responseFormat hasSchemaDescriptors ifFalse: [ ^ aView empty ].
	
	^ aView textEditor
		title: 'Output format JSON schema';
		priority: 45; 
		text: [ NeoJSONWriter toStringPretty: self currentFormat  asJsonSchemaDictionary ];
		aptitude: BrGlamorousCodeEditorAptitude;
		styler: JSONParser gtStyler;
		actionButtonIcon: BrGlamorousVectorIcons playinspect
			tooltip: 'Inspect format'
			action: [ :aButton | aButton phlow spawnObject: self format ]
]

{ #category : #inspecting }
GtLChat >> gtInspectorTargetModels [
	^ self summarizersRegistry relevantCurrentSummarizers
]

{ #category : #views }
GtLChat >> gtInstructionsFor: aView [
	<gtView>
	<gtLlmView>
	instructions ifNil: [ ^ aView empty].
	^ aView forward
		title: 'Instructions';
		priority: 40;
		object: [ instructions ];
		view: #gtInstructionFor:
]

{ #category : #printing }
GtLChat >> gtLimitedDisplayString [
	^ String
		streamContents: [ :aStream | 
			self firstMessage
				ifNotNil: [ :aMessage | aMessage gtDisplayOn: aStream ]
				ifNil: [ self gtDisplayOn: aStream ] ]
		limitedTo: 60
]

{ #category : #'gt - extensions' }
GtLChat >> gtLiveChatFor: aView [
	"cannot be a forward because the update wouldn’t work"

	"GemStone cannot build the GT chat element, so omit this local UI view."

	<gtView>
	<gtLlmView>
	self provider ifNil: [ ^ aView empty ].
	^ self
		gtDo: [ aView explicit
				title: 'Live';
				priority: 0;
				stencil: [ self asElement ];
				actionButtonIcon: BrGlamorousVectorIcons bin
					tooltip: 'Delete history'
					action: [ self reset ] ]
		gemstoneDo: [ aView empty ]
]

{ #category : #ui }
GtLChat >> gtMessagesFor: aView [
	"cannot be a forward because the update wouldn’t work"

	<gtView>
	<gtLlmView>
	| messagesView |
	messagesView := aView columnedTree
			title: 'Messages';
			priority: 3;
			items: [ self messages ];
			children: [ :eachMessage | 
				Array
					streamContents: [ :aStream | 
						eachMessage
							messagesDo: [ :otherMessage | eachMessage == otherMessage ifFalse: [ aStream nextPut: otherMessage ] ] ] ];
			column: 'Role'
				text: [ :item | item roleLabel ]
				width: 70;
			column: 'Content' text: [ :item | item contentOneLineSummary ];
			column: 'Forks'
				text: [ :item | 
					item forkingMessages isEmpty
						ifTrue: [ '' ]
						ifFalse: [ item forkingMessages size ] ]
				width: 50;
			column: 'Created'
				text: [ :item | item createdAt asStringYMDHMS ]
				width: 120;
			contextItemLabel: 'Fork at this message'
				action: [ :anElement :aNode | 
					anElement phlow
						spawnObject: (self forkAtMessage: aNode value);
						fireViewUpdateWish ];
			contextItemLabel: 'Summarize from this message'
				action: [ :anElement :aNode | anElement phlow spawnObject: (self summaryFromMessage: aNode value) ].
	self
		gtDo: [ messagesView
				contextItemLabel: 'Browse forks'
				action: [ :anElement :aNode | 
					anElement phlow
						spawnObject: (aNode value forkingMessages collect: [ :each | each chat ]) ]
				if: [ :aNode | aNode value forkingMessages notEmpty ] ]
		gemstoneDo: [  "Remote Phlow supports contextItemLabel:action: but not its conditional variant."messagesView
				contextItemLabel: 'Browse forks'
				action: [ :anElement :aNode | 
					anElement phlow
						spawnObject: (aNode value forkingMessages collect: [ :each | each chat ]) ] ].
	^ messagesView
		updateWhen: GtLThreadRunAnnouncement in: self announcer;
		expandAll
]

{ #category : #views }
GtLChat >> gtProviderFor: anAction [
	<gtAction>
	^ anAction button
		icon: (GtPhlowGlamorousVectorIconNameStencil new iconName: #inspect);
		label: 'Provider';
		tooltip: 'Spawn the provider';
		action: [ :button | button phlow spawnObject: provider ]
]

{ #category : #'gt - extensions' }
GtLChat >> gtRegistryInspectChatActionFor: anAction context: aPhlowContext [
	<gtAction>
	^ anAction button
		id: #'chat--inspect';
		target: GtLChatRegistryActionTarget;
		icon: (GtPhlowGlamorousVectorIconNameStencil new iconName: #inspect);
		tooltip: 'Inspect';
		menuItemPreview: [ self gtLimitedDisplayString ];
		menuItemGroup: GtRemotePhlowMenuItemGroupConfiguration navigation;
		action: [ :aButton | aButton phlow spawnObject: self ]
]

{ #category : #'gt - extensions' }
GtLChat >> gtRegistryRemoveChatActionFor: anAction context: aPhlowContext [
	<gtAction>
	| aRegistry |
	aRegistry := aPhlowContext at: #chatRegistry ifAbsent: [ ^ anAction noAction ].

	^ anAction button
		id: #'chat--remove';
		target: GtLChatRegistryActionTarget;
		icon: (GtPhlowGlamorousVectorIconNameStencil new iconName: #bin);
		tooltip: 'Remove';
		menuItemPreview: [ self gtLimitedDisplayString ];
		menuItemGroup: GtRemotePhlowMenuItemGroupConfiguration removal;
		action: [ :aButton | aRegistry removeChat: self ]
]

{ #category : #views }
GtLChat >> gtSummarizersRegistryFor: aView [
	<gtView>
	<gtLlmView>
	^ aView forward
		title: 'Summarizers';
		priority: 42;
		object: [ summarizersRegistry ];
		view: #gtCurrentSummarizersFor:
]

{ #category : #views }
GtLChat >> gtToolsFor: aView [
	<gtView>
	^ aView forward
		title: 'Defined tools';
		priority: 41;
		object: [ tools ];
		view: #gtItemsFor:
]

{ #category : #views }
GtLChat >> gtViewObjectStorageFor: aView [
	<gtView>
	<gtLlmView>
	^ aView forward
		title: 'Object storage';
		priority: 40;
		object: [ objectStorage ];
		view: #gtObjectsByUUIDFor:;
		actionButtonIcon: (GtPhlowGlamorousVectorIconNameStencil new
				iconName: #inspect) 
			tooltip: 'Inspect storage'
			action: [ :aButton |
				aButton phlow spawnObject: objectStorage ]
]

{ #category : #'gt - extensions' }
GtLChat >> gtViewsInContext: aPhlowContext [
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
									context: aPhlowContext;
									collect) ] ].

	GtPhlowUtility sortByPriority: collectedViews.

	^ collectedViews
]

{ #category : #initialization }
GtLChat >> initialize [
	super initialize.

	self initializeMessages.
	self initializeTools.

	responseFormat := GtLResponseCompositeFormat new.
	objectStorage := GtLObjectStorage new.
	instructions := GtLInstructionComposite new.
	summarizersRegistry := GtLToolCallSummarizersRegistry new.

	self updateLastUpdate.
	self class startSessionWriter ifTrue: [ self startSessionWriter ]
]

{ #category : #accessing }
GtLChat >> initializeMessages [
	messages := GtLMessagesGroup new.
]

{ #category : #accessing }
GtLChat >> initializeTools [
	tools := GtLTools new.
]

{ #category : #'api - instructions' }
GtLChat >> instruction: instructionString titled: title [
	| explanationSection |
	
	explanationSection := self instructions ensureSectionNamed: 'Explanations'.
	explanationSection body
		addItem: (GtLInstructionSection new
				title: title;
				body: instructionString)
]

{ #category : #accessing }
GtLChat >> instructions [
	^ instructions
]

{ #category : #accessing }
GtLChat >> instructions: anObject [
	instructions := anObject
]

{ #category : #testing }
GtLChat >> isFinishedSuccesss [
	^ self messages last isReplyMessage and: [ self messages last isSuccess ]
]

{ #category : #'api - message' }
GtLChat >> lastReplyMessageDo: aDoBlock ifAbsent: anAbsentBlock [
	messages
		reverseDo: [ :eachMessage | 
			eachMessage isReplyMessage ifTrue: [
				^ aDoBlock value: eachMessage ].

			eachMessage isUserMessage ifTrue: [ 
				^ anAbsentBlock value ] ].

	^ anAbsentBlock value
]

{ #category : #accessing }
GtLChat >> lastUpdate [
	^ lastUpdate
]

{ #category : #accessing }
GtLChat >> lastUpdate: anObject [
	lastUpdate := anObject
]

{ #category : #'api - communication' }
GtLChat >> m: aString [ 
	self sendMarkdown: aString.
]

{ #category : #'api - communication' }
GtLChat >> markdownResponse [
	(responseFormat hasFormatNamed: 'Markdown') ifTrue: [ ^ self ].
	self addResponseFormatForMagritte: GtLMarkdown named: 'Markdown'
]

{ #category : #'api - message' }
GtLChat >> messages [
	^ messages
]

{ #category : #accessing }
GtLChat >> messages: anObject [
	messages := anObject.

	messages do: [ :aMessage | aMessage chat: self ]
]

{ #category : #actions }
GtLChat >> messagesFrom: aMessage [
	^ GtLMessagesGroup
		withAll: (Array
				streamContents: [ :aStream | 
					| isStarted |
					isStarted := false.
					self messages items copy
						do: [ :eachTopMessage | 
							eachTopMessage == aMessage ifTrue: [ isStarted := true ].
							isStarted
								ifTrue: [ aStream nextPut: eachTopMessage ]
								ifFalse: [ eachTopMessage
										messagesDo: [ :each | 
											each == aMessage ifTrue: [ isStarted := true ].
											isStarted ifTrue: [ aStream nextPut: each ] ] ] ] ])
]

{ #category : #accessing }
GtLChat >> model [
	"Answer the receiver's model.
	This is currently only valid when the provider also uses a GtLLlmModel."

	^ provider model
]

{ #category : #announcing }
GtLChat >> notifyExecutionStateChanged [
	self updateToolSummarizers.
	
	self signalExecutionStateChanged
]

{ #category : #'private - notifying' }
GtLChat >> notifyMessageAdded: aMessage [
	self
		announce: (GtLChatMessageAdded new
				chat: self;
				messages: self messages;
				message: aMessage)
]

{ #category : #accessing }
GtLChat >> objectStorage [
	^ objectStorage
]

{ #category : #summaries }
GtLChat >> partialTurnFrom: aMessage in: aMessagesGroup [
	"A summary that starts inside a reply holds the rest of that reply as a partial turn"

	| topMessages innerMessages |
	topMessages := self messages items copy.
	innerMessages := aMessagesGroup items
			reject: [ :each | topMessages identityIncludes: each ].
	innerMessages ifEmpty: [ ^ nil ].
	^ GtLSummarizedTurn
		source: (topMessages
				detect: [ :each | each isReplyMessage and: [ each includesMessage: aMessage ] ])
		messages: (GtLMessagesGroup withAll: innerMessages)
		isPartial: true
]

{ #category : #'api - communication' }
GtLChat >> plainStringResponse [
	self addResponseFormat: (GtLResponsePlainStringFormat new
			name: 'String')
]

{ #category : #copying }
GtLChat >> postCopyForIndependentRequestAt: aMessage [
	announcer := Announcer new.
	
	messages := messages 
		copyForIndependentRequestInChat: self upTo: aMessage.
	provider := provider copyForIndependentRequest.
	provider chat: self.
	
	instructions := instructions copy.
	objectStorage := objectStorage copy.
	responseFormat := responseFormat copy.
	tools := tools copy.
	summarizersRegistry := summarizersRegistry copy
]

{ #category : #accessing }
GtLChat >> previousUserMessageIfPresent: aPresentBlock ifAbsent: anAbsentBlock [
	^ messages lastUserMessageIfPresent: aPresentBlock ifAbsent: anAbsentBlock
]

{ #category : #accessing }
GtLChat >> provider [
	^ provider ifNil: [ self buildDefaultProvider ]
]

{ #category : #accessing }
GtLChat >> provider: aGtLProvider [

	provider := aGtLProvider.
	provider chat: self
]

{ #category : #'api - communication' }
GtLChat >> queryMarkdown: aString withRag: aGtRag [

	self assert: aString isString
		description: [ 'aString must be a string, not a ', aString class name ].
	^ self sendWith: [ :message |
		message 
			markdown: aString;
			addContextFromRag: aGtRag;
			yourself ].
]

{ #category : #accessing }
GtLChat >> reasoningEffort [
	^ reasoningEffort
]

{ #category : #accessing }
GtLChat >> reasoningEffort: aValue [

	self model ifNotNil: [ :model |
		model userMessageEndpoint validateReasoning: aValue ].
	reasoningEffort := aValue.
]

{ #category : #accessing }
GtLChat >> removeFormatNamed: formatName [
	self currentFormat removeFormatNamed: formatName
]

{ #category : #accessing }
GtLChat >> removeMarkdownResponse [
	"Workaround to remove structured markdown response for modeled that don't support structured (JSON-wrapped) markdown responses."

	self removeFormatNamed: 'Markdown'.
	^ self
]

{ #category : #actions }
GtLChat >> reset [
	self buildDefaultProvider.
	self resetMessages
]

{ #category : #accessing }
GtLChat >> resetMessages [
	self initializeMessages.
	self signalRunIsDone
]

{ #category : #persistence }
GtLChat >> saveToTimestampFile [
	"Convenience method to save the chat to a timestamped file including its uid."

	| filename |
	filename := GtLChatSessionWriter defaultFileReferenceForUid: self uid.
	GtLDataSourceEncoderDecoder
		saveClientHistory: provider client history
		to: filename.
	^ filename
]

{ #category : #'api - sending' }
GtLChat >> sendFiles: aCollectionOfFiles withMessage: aMessageContent [
	| wrappedFiles |
	wrappedFiles := aCollectionOfFiles collect: [ :aFile |
		| mimeType wrapperClass |
		mimeType := ZnMimeType
			forFilenameExtension: aFile extension asLowercase
			ifAbsent: [ self error: 'Unsupported file type: ', aFile basename ].
		wrapperClass := mimeType main = 'image'
			ifTrue: [ GtLImageFile ]
			ifFalse: [
				(mimeType matches: ZnMimeType applicationPdf)
					ifTrue: [ GtLPdfFile ]
					ifFalse: [
						mimeType isBinary
							ifTrue: [ self error: 'Unsupported file type: ', aFile basename ]
							ifFalse: [ GtLTextFile ] ] ].
		wrapperClass fileReference: aFile ].
	self sendWith: [ :message |
		message
			markdown: aMessageContent;
			addWrappedObjects: wrappedFiles ]
]

{ #category : #'api - communication' }
GtLChat >> sendMarkdown: aString [
	| newMessage |
	self assert: aString isString.
	newMessage := self createUserMessage.
	newMessage markdown: aString.
	self sendMessage: newMessage
]

{ #category : #'api - communication' }
GtLChat >> sendMessage: aMessage [
	aMessage chat: self.
	self addUserMessage: aMessage.
	self provider sendMessage: aMessage
]

{ #category : #'api - communication' }
GtLChat >> sendString: aString [
	| newMessage |
	self assert: aString isString.
	newMessage := self createUserMessage.
	newMessage string: aString.
	self sendMessage: newMessage
]

{ #category : #'api - communication' }
GtLChat >> sendWith: aBlock [
	| newMessage |
	newMessage := self createUserMessage.
	aBlock value: newMessage.
	self sendMessage: newMessage
]

{ #category : #convenience }
GtLChat >> sessionWriters [

	^ self announcer subscriptions subscriptions 
		select: [ :each | 
			each subscriber class name = #GtLChatSessionWriter ]
		thenCollect: [ :each | each subscriber ]
]

{ #category : #announcing }
GtLChat >> signalExecutionStateChanged [
	self announcer
		announce: (GtLChatExecutionStateChanged new
				chat: self;
				state: self state)
]

{ #category : #announcing }
GtLChat >> signalRunHasStarted [
	self deprecated: 'Change provider state instead'.
	self announcer announce: GtLThreadRunStartedAnnouncement new
]

{ #category : #announcing }
GtLChat >> signalRunHasUpdated [
	self
		deprecated: 'Change provider state instead or other update announcements, e.g., message announcements'.

	self announcer announce: GtLThreadRunUpdatedAnnouncement new
]

{ #category : #announcing }
GtLChat >> signalRunIsDone [
	self deprecated: 'Change provider state instead'.
	self announcer announce: GtLThreadRunIsDoneAnnouncement new
]

{ #category : #announcing }
GtLChat >> signalToolCalled [
	"Announce that a tool call has been processed"
	
	self announcer announce: GtLToolCalledAnnouncement new
]

{ #category : #convenience }
GtLChat >> startSessionWriter [
	"Start a writer that saves each message to disk as the provider goes idle."

	^ GtLChatSessionWriter forChat: self.
]

{ #category : #'api - execution' }
GtLChat >> state [
	<return: #GtLProviderState>
	^ self provider state
]

{ #category : #'api - execution' }
GtLChat >> status [
	self
		deprecated: 'Please use #state instead.'
		transformWith: '`@receiver status' -> '`@receiver state'.

	^ self state
]

{ #category : #convenience }
GtLChat >> stopAllSessionWriters [
	| writers |
	
	writers := self sessionWriters.
	writers do: [ :sessionWriter |
		sessionWriter unsubscribe ].
	^ writers.
]

{ #category : #'api - execution' }
GtLChat >> stopOngoingExecution [
	self provider stopOngoingMessageExecution
]

{ #category : #'api - communication' }
GtLChat >> stringResponse [
	self addResponseFormat: (GtLResponseStringFormat new
			name: 'String')
]

{ #category : #summarizers }
GtLChat >> summarizedConversation [
	^ GtLSummarizedConversation
		messages: self messages
		turns: (self messages items copy
				select: [ :each | each isReplyMessage ]
				thenCollect: [ :each | each asSummarizedTurn ])
		objectStorage: self objectStorage
]

{ #category : #summarizers }
GtLChat >> summarizedConversationFrom: aMessage [
	| selectedMessages turns |
	selectedMessages := self messagesFrom: aMessage.
	turns := OrderedCollection new.
	(self partialTurnFrom: aMessage in: selectedMessages)
		ifNotNil: [ :aTurn | turns add: aTurn ].
	turns
		addAll: (selectedMessages items
				select: [ :each | each isReplyMessage ]
				thenCollect: [ :each | each asSummarizedTurn ]).
	^ GtLSummarizedConversation
		messages: selectedMessages
		turns: turns
		objectStorage: self objectStorage
]

{ #category : #accessing }
GtLChat >> summarizersRegistry [
	^ summarizersRegistry
]

{ #category : #accessing }
GtLChat >> summarizersRegistry: aRegistry [
	summarizersRegistry := aRegistry
]

{ #category : #actions }
GtLChat >> summaryFromMessage: aMessage [
	| conversation |
	conversation := self summarizedConversationFrom: aMessage.
	^ GtLMessagesSummary new
		startItem: aMessage;
		messages: conversation messages;
		summarizers: (summarizersRegistry copy summarizersForConversation: conversation);
		objectStorage: conversation objectStorage;
		yourself
]

{ #category : #accessing }
GtLChat >> tools [
	^ tools
]

{ #category : #accessing }
GtLChat >> tools: anObject [
	tools := anObject
]

{ #category : #accessing }
GtLChat >> uid [
	"Answer the id of the first message, or nil for an empty chat."

	^ self firstMessage ifNotNil: [ :aMessage | aMessage id ]
]

{ #category : #accessing }
GtLChat >> updateLastUpdate [
	lastUpdate := DateAndTime now
]

{ #category : #updating }
GtLChat >> updateToolSummarizers [
	self provider state = GtLProviderState idle
		ifTrue: [ summarizersRegistry
				updateSummarizersForConversation: self summarizedConversation ]
]

{ #category : #accessing }
GtLChat >> userMessageClass [
	^ userMessageClass ifNil: [ userMessageClass := self provider defaultUserMessageClass ]
]

{ #category : #accessing }
GtLChat >> userMessageClass: anObject [
	userMessageClass := anObject
]

{ #category : #'announcer - subscription' }
GtLChat >> weak [
	"announcer weak subscribe: foo"
	^ self announcer weak
]

{ #category : #'announcer - subscription' }
GtLChat >> when: anAnnouncementClass send: aSelector to: anObject [
	"Declare that when anAnnouncementClass is raised, anObject should receive the message aSelector.
    When the message expects one argument (eg #fooAnnouncement:) the announcement is passed as argument.
    When the message expects two arguments (eg #fooAnnouncement:announcer:) both the announcement and the announcer 
    are passed as argument"
		^ self announcer when: anAnnouncementClass send: aSelector to: anObject
]

{ #category : #configuring }
GtLChat >> withDefaultSummarizers [
	self addDefaultSummarizerSpecifications.
	summarizersRegistry
		updateSummarizersForConversation: self summarizedConversation
]
