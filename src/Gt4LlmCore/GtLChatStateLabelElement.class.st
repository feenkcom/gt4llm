Class {
	#name : #GtLChatStateLabelElement,
	#superclass : #GtLChatBasicElement,
	#instVars : [
		'labelElement'
	],
	#category : #'Gt4LlmCore-UI - Elements'
}

{ #category : #initialization }
GtLChatStateLabelElement >> defaultLayout [
	^ BlFrameLayout new
]

{ #category : #initialization }
GtLChatStateLabelElement >> initialize [
	super initialize.
	self initializeLabelElement.
	self addChild: labelElement.
	self fitContent.
	self state: GtLProviderState idle
]

{ #category : #initialization }
GtLChatStateLabelElement >> initializeLabelElement [
	labelElement := BrLabel new
			id: #'internal-chat-state-badge';
			aptitude: (BrGlamorousLabelAptitude new glamorousRegularFont fontSize: 11);
			geometry: (BlRoundedRectangleGeometry cornerRadius: 4);
			padding: (BlInsets
					top: 1
					left: 6
					bottom: 1
					right: 6);
			fitContent;
			yourself
]

{ #category : #'private - hooks' }
GtLChatStateLabelElement >> onChatExecutionStateChanged: anAnnouncement [
	anAnnouncement chat = self chat ifFalse: [ ^ self ].

	BlTaskAction enqueueElement: self action: [ self updateElement ]
]

{ #category : #'private - hooks' }
GtLChatStateLabelElement >> onChatViewModelChanged [
	super onChatViewModelChanged.

	self updateElement
]

{ #category : #updating }
GtLChatStateLabelElement >> state: aState [
	| status color |
	status := self theme status.
	color := aState isActive
			ifTrue: [ status activityBackgroundColor ]
			ifFalse: [ status neutralBackgroundColor ].
	labelElement
		background: color;
		border: (BlBorder paint: color width: 1);
		text: aState label
]

{ #category : #'private - hooks' }
GtLChatStateLabelElement >> subscribeToChatViewModel [
	super subscribeToChatViewModel.

	self chat weak
		when: GtLChatExecutionStateChanged
		send: #onChatExecutionStateChanged:
		to: self
]

{ #category : #'private - hooks' }
GtLChatStateLabelElement >> unsubscribeFromChatViewModel [
	super unsubscribeFromChatViewModel.
	self chatViewModel announcer unsubscribe: self.
	self chat announcer unsubscribe: self
]

{ #category : #'private - updating' }
GtLChatStateLabelElement >> updateElement [
	self state: self chat state
]
