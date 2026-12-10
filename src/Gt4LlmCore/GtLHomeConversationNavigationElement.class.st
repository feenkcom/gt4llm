Class {
	#name : #GtLHomeConversationNavigationElement,
	#superclass : #BlElement,
	#instVars : [
		'worldElement'
	],
	#category : #'Gt4LlmCore-UI - Registry'
}

{ #category : #tasks }
GtLHomeConversationNavigationElement >> enqueueTask: aTask [
	^ worldElement enqueueTask: aTask
]

{ #category : #initialization }
GtLHomeConversationNavigationElement >> initialize [
	super initialize.
	self
		when: GtPhlowObjectToSpawn
		do: [ :anEvent | self onGtPhlowObjectToSpawn: anEvent ]
]

{ #category : #'event handling' }
GtLHomeConversationNavigationElement >> onGtPhlowObjectToSpawn: anEvent [
	| tool |
	anEvent isConsumed ifTrue: [ ^ self ].
	anEvent consumed: true.
	tool := anEvent tool.
	BlSpace new
		withCommonSettings;
		host: worldElement space host;
		addChild: (GtPagerSettings usedPager createWrappedOn: tool);
		withTitleAndIconOfTool: tool;
		showFrom: worldElement
]

{ #category : #accessing }
GtLHomeConversationNavigationElement >> worldElement [
	^ worldElement
]

{ #category : #accessing }
GtLHomeConversationNavigationElement >> worldElement: anElement [
	worldElement := anElement
]
