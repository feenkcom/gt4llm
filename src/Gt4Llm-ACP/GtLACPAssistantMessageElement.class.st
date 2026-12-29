"
I coordinate the header, work and final-reply elements of an assistant response. {{gtClass:GtLACPAssistantWorkElement}} owns work composition, summary and delegated-agent refresh. {{gtClass:GtLACPAssistantFinalMessageElement}} owns final-reply presentation. I retain cached comment elements shared across the two sections, preserving their editors when a comment becomes the final reply.
"
Class {
	#name : #GtLACPAssistantMessageElement,
	#superclass : #GtLACPChatMessageElement,
	#instVars : [
		'commentElements',
		'structuralSnapshot',
		'renderedVersion',
		'finalMessageElement',
		'workElement',
		'errorElement',
		'renderedError'
	],
	#category : #'Gt4Llm-ACP-UI'
}

{ #category : #updating }
GtLACPAssistantMessageElement >> build [
	super build.
	structuralSnapshot := self presentationStructure.
	renderedVersion := viewModel renderingVersion
]

{ #category : #building }
GtLACPAssistantMessageElement >> buildContent [
	finalMessageElement
		ifNotNil: [ finalMessageElement removeFromParent.
			finalMessageElement := nil ].
	self buildWorkSection.
	self buildFinalReplySection.
	self buildErrorContent
]

{ #category : #building }
GtLACPAssistantMessageElement >> buildErrorContent [
	| error |
	error := viewModel turn error.
	error = renderedError ifTrue: [ ^ self ].
	renderedError := error.
	errorElement ifNotNil: [ errorElement removeFromParent ].
	errorElement := error
			ifNotNil: [ :anError | self textElementFor: anError printString ].
	errorElement ifNotNil: [ self addChild: errorElement ]
]

{ #category : #building }
GtLACPAssistantMessageElement >> buildFinalReplySection [
	| sectionIndex |
	viewModel replyMessages ifEmpty: [ ^ self ].
	finalMessageElement := GtLACPAssistantFinalMessageElement new
			commentElement: (self commentElementFor: viewModel replyMessages first);
			messageViewModel: viewModel;
			yourself.
	sectionIndex := (workElement notNil and: [ workElement parent == self ])
			ifTrue: [ 3 ]
			ifFalse: [ 2 ].
	self addChild: finalMessageElement at: sectionIndex
]

{ #category : #building }
GtLACPAssistantMessageElement >> buildHeader [
	| header |
	header := super buildHeader.
	header margin: (BlInsets bottom: 2).
	header
		addChild: (GtLACPInputNeededElement new
				id: viewModel inputNeededId;
				forTurn: viewModel turn;
				yourself)
		at: 2.
	self updateWorkIndicatorIn: header.
	^ header
]

{ #category : #building }
GtLACPAssistantMessageElement >> buildWorkSection [
	viewModel message hasWork
		ifFalse: [ workElement ifNotNil: [ workElement removeFromParent ].
			^ self ].
	workElement
		ifNil: [ workElement := GtLACPAssistantWorkElement new
					commentElementProvider: [ :message | self commentElementFor: message ];
					messageViewModel: viewModel;
					yourself ]
		ifNotNil: [ workElement rebuild ].
	workElement parent == self ifFalse: [ self addChild: workElement at: 2 ]
]

{ #category : #building }
GtLACPAssistantMessageElement >> commentElementFor: aMessage [
	| element |
	element := self commentElements
			at: aMessage
			ifAbsentPut: [ GtLACPAssistantCommentElement new
					phlowContext: viewModel phlowContext;
					message: aMessage;
					yourself ].
	element refresh.
	^ element
]

{ #category : #accessing }
GtLACPAssistantMessageElement >> commentElements [
	^ commentElements ifNil: [ commentElements := IdentityDictionary new ]
]

{ #category : #initialization }
GtLACPAssistantMessageElement >> initialize [
	super initialize.
	self layout cellSpacing: 0.
]

{ #category : #building }
GtLACPAssistantMessageElement >> presentationStructure [
	^ GtLACPAssistantMessageStructure forViewModel: viewModel
]

{ #category : #updating }
GtLACPAssistantMessageElement >> refresh [
	| snapshot version |
	version := viewModel renderingVersion.
	renderedVersion = version ifTrue: [ ^ self ].
	self commentElements valuesDo: [ :element | element refresh ].
	self updateWorkIndicatorIn: (self childNamed: #'acp-message-header').
	snapshot := self presentationStructure.
	snapshot = structuralSnapshot
		ifFalse: [ self buildContent.
			structuralSnapshot := snapshot ].
	self updateExpansion.
	renderedVersion := version
]

{ #category : #updating }
GtLACPAssistantMessageElement >> updateExpansion [
	(workElement notNil and: [ workElement parent == self ])
		ifTrue: [ workElement refresh ].
	finalMessageElement ifNotNil: [ finalMessageElement refresh ]
]

{ #category : #updating }
GtLACPAssistantMessageElement >> updateWorkIndicatorIn: aHeader [
	| turn indicator text |
	turn := viewModel turn.
	indicator := aHeader
			childNamed: #'acp-work-indicator'
			ifFound: #yourself
			ifNone: [ nil ].
	turn isActive
		ifFalse: [ indicator ifNotNil: [ indicator removeFromParent ].
			^ self ].
	indicator
		ifNil: [ aHeader
				addChild: (self workIndicatorFor: turn id: #'acp-work-indicator')
				at: 3.
			^ self ].
	text := turn isCancelling ifTrue: [ 'Stopping…' ] ifFalse: [ 'Working…' ].
	indicator text asString = text ifFalse: [ indicator text: text ]
]

{ #category : #accessing }
GtLACPAssistantMessageElement >> workElement [
	^ workElement
]

{ #category : #building }
GtLACPAssistantMessageElement >> workIndicatorFor: aTurn id: anId [
	^ BrLabel new
		id: anId;
		aptitude: BrGlamorousMetadataLabelAptitude;
		text: (aTurn isCancelling ifTrue: [ 'Stopping…' ] ifFalse: [ 'Working…' ]);
		margin: (BlInsets left: 8);
		constraintsDo: [ :c | c linear vertical alignCenter ];
		yourself
]
