"
I am a small badge of the chat of a stored session, in the look of the badges of the ACP chat: a small label on the neutral background with round corners. The work's line of a turn has one per part of its summary ({{gtMethod:GtLSessionChatTurn>>#workParts}}), the calls that failed on the colour of a failure, and a step of the work has one with its tool's name, on the colour of how the call ended ({{gtMethod:GtLSessionChatWorkElement>>#badgeKindOf:}}). One rule gives the colour of every badge ({{gtMethod:GtLSessionChatBadgeElement class>>#colorOf:}}): a failed, a done and a running call on a light colour of its own, any other badge on the neutral grey, which shows on a white and on a grey card. A badge wider than its place ends with an ellipsis.

{{gtExample:GtLSessionChatElementExamples>>#workSummaryShowsBadgesOfToolsAndFailures|codeExpanded=false|previewExpanded=true|previewHeight=250}}
"
Class {
	#name : #GtLSessionChatBadgeElement,
	#superclass : #BrLabel,
	#category : #'Gt4Llm-AgentSessions-UI-Chat'
}

{ #category : #accessing }
GtLSessionChatBadgeElement class >> colorOf: aKind [
	"The background of a badge of aKind: a failed call (#failed), one that ended (#done) or that runs (#running) on the colour of a failure, a success or a primary action, light; any other on the neutral grey of the ACP chat's badges, which a white or a grey card shows."

	aKind = #failed
		ifTrue: [ ^ BrGlamorousColors errorBackgroundColor alpha: 0.35 ].
	aKind = #done
		ifTrue: [ ^ BrGlamorousColors successBackgroundColor alpha: 0.35 ].
	aKind = #running ifTrue: [ ^ BrGlamorousColors primaryBorderColor alpha: 0.35 ].
	^ BrGlamorousColors neutralBackgroundColor
]

{ #category : #initialization }
GtLSessionChatBadgeElement >> initialize [
	super initialize.
	self
		aptitude: GtLSessionChatEllipsisLabelAptitude new;
		beSmallSize;
		hFitContentLimited;
		kind: #neutral;
		geometry: (BlRoundedRectangleGeometry cornerRadius: 2);
		padding: (BlInsets left: 2 right: 2);
		margin: (BlInsets right: 4);
		constraintsDo: [ :c | c linear vertical alignCenter ]
]

{ #category : #accessing }
GtLSessionChatBadgeElement >> kind: aKind [
	"I am on the colour of aKind (GtLSessionChatBadgeElement class>>#colorOf:)."

	self background: (self class colorOf: aKind)
]
