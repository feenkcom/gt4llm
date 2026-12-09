"
I show a session's presentation state in a colored rounded badge. Pending input anywhere in the session's delegated work appears as amber input needed, including the pending count when there are multiple requests. I update independently of execution-state changes. The session tool header and registry share this element; clicking an input-needed badge opens the relevant interaction.
"
Class {
	#name : #GtLACPSessionStateElement,
	#superclass : #BrHorizontalPane,
	#instVars : [
		'session',
		'presentedState',
		'marker',
		'label',
		'updater',
		'appearance'
	],
	#category : #'Gt4Llm-ACP-UI'
}

{ #category : #initialization }
GtLACPSessionStateElement >> initialize [
	super initialize.
	label := BrLabel new
			id: #'acp-session-state-label';
			aptitude: (BrGlamorousLabelAptitude new glamorousRegularFont fontSize: 11);
			yourself.
	marker := BrFrame new
			id: #'acp-session-state-marker';
			fitContent;
			geometry: (BlRoundedRectangleGeometry cornerRadius: 4);
			padding: (BlInsets
					top: 1
					left: 6
					bottom: 1
					right: 6);
			addChild: label;
			yourself.
	updater := BrElementUpdater new
			element: self selector: #updateState;
			postponedDuration: 150 milliseconds;
			yourself.
	self
		fitContent;
		alignCenterLeft;
		addChild: marker.
	marker
		addAptitude: (GtLACPInputNeededNavigationAptitude new
				pendingBlock: [ session
						ifNil: [ #() ]
						ifNotNil: [ session presentationState pendingInteractions ] ];
				yourself).
	marker when: BlClickEvent do: [ :event | event consumed: true ]
]

{ #category : #events }
GtLACPSessionStateElement >> onSessionChanged: anAnnouncement [
	BlTaskAction enqueueElement: self action: [ updater requestUpdate ]
]

{ #category : #accessing }
GtLACPSessionStateElement >> session: aSession [
	session ifNotNil: [ session announcer unsubscribe: self ].
	session := aSession.
	session
		ifNotNil: [ session announcer weak
				when: GtLACPSessionChanged
				send: #onSessionChanged:
				to: self ].
	self updateState
]

{ #category : #accessing }
GtLACPSessionStateElement >> stateColor [
	^ presentedState
		ifNil: [ self theme status neutralBackgroundColor ]
		ifNotNil: [ :aState | aState badgeColorIn: self theme status ]
]

{ #category : #updating }
GtLACPSessionStateElement >> updateState [
	| borderColor backgroundColor text newAppearance |
	presentedState := session ifNotNil: [ :aSession | aSession presentationState ].
	borderColor := self stateColor.
	backgroundColor := presentedState
			ifNil: [ borderColor ]
			ifNotNil: [ :aState | aState badgeBackgroundColorIn: self theme status ].
	text := presentedState ifNil: [ '' ] ifNotNil: [ :aState | aState asString ].
	newAppearance := {borderColor.
			backgroundColor.
			text}.
	appearance = newAppearance ifTrue: [ ^ self ].
	appearance := newAppearance.
	marker
		background: backgroundColor;
		border: (BlBorder paint: borderColor width: 1).
	label text: text
]
