"
I am what a chat's run adds to the row of a tool call (GtLSessionChatRun>>#extrasOfToolCall:), as data: a flag (a label in a colour) or a button (an icon, its label as the tooltip, and an action on the button). The chat's element renders me as it renders its badges and buttons (GtLSessionChatWorkElement>>#newExtraElementOf:): a flag is cut with an ellipsis when its place is narrow, so the tool's name and input keep theirs.
"
Class {
	#name : #GtLSessionChatToolCallExtra,
	#superclass : #Object,
	#instVars : [
		'label',
		'color',
		'icon',
		'action',
		'id'
	],
	#category : #'Gt4Llm-AgentSessions-UI-Chat'
}

{ #category : #'instance creation' }
GtLSessionChatToolCallExtra class >> button: aString icon: anIcon action: aBlock [
	"A button with anIcon, aString as its tooltip, that runs aBlock with the button."

	^ self new
		setLabel: aString
		color: nil
		icon: anIcon
		action: aBlock
]

{ #category : #'instance creation' }
GtLSessionChatToolCallExtra class >> flag: aString color: aColor [
	^ self new
		setLabel: aString
		color: aColor
		icon: nil
		action: nil
]

{ #category : #accessing }
GtLSessionChatToolCallExtra >> action [
	^ action
]

{ #category : #accessing }
GtLSessionChatToolCallExtra >> color [
	^ color
]

{ #category : #accessing }
GtLSessionChatToolCallExtra >> icon [
	^ icon
]

{ #category : #accessing }
GtLSessionChatToolCallExtra >> id [
	^ id
]

{ #category : #accessing }
GtLSessionChatToolCallExtra >> id: aSymbol [
	"The id of the element that shows me."

	id := aSymbol
]

{ #category : #testing }
GtLSessionChatToolCallExtra >> isButton [
	^ icon notNil
]

{ #category : #accessing }
GtLSessionChatToolCallExtra >> label [
	^ label
]

{ #category : #printing }
GtLSessionChatToolCallExtra >> printOn: aStream [
	aStream
		nextPutAll: (self isButton ifTrue: [ 'Button ' ] ifFalse: [ 'Flag ' ]);
		print: label
]

{ #category : #initialization }
GtLSessionChatToolCallExtra >> setLabel: aString color: aColor icon: anIcon action: aBlock [
	label := aString.
	color := aColor.
	icon := anIcon.
	action := aBlock
]
