"
I am the text of a one-line label of the Chat view ({{gtClass:GtLSessionChatEllipsisLabelAptitude}}): when my text is wider than the width I am given, I show as much of it as fits, followed by an ellipsis, so that a narrow pane cuts no text without saying so. My text itself stays whole ({{gtMethod:GtLSessionChatEllipsisTextElement>>#fullText}}).

{{gtExample:GtLSessionChatElementExamples>>#aNarrowChatCutsNoneOfItsParts|codeExpanded=false|previewExpanded=false}}
"
Class {
	#name : #GtLSessionChatEllipsisTextElement,
	#superclass : #BlAttributedTextElement,
	#instVars : [
		'fullText'
	],
	#category : #'Gt4Llm-AgentSessions-UI-Chat'
}

{ #category : #accessing }
GtLSessionChatEllipsisTextElement >> fullText [
	"My whole text, of which I may show only the start and an ellipsis."

	^ fullText ifNil: [ text ]
]

{ #category : #layout }
GtLSessionChatEllipsisTextElement >> measureParagraph: anExtentMeasurementSpec [
	"Measures my whole text; when it is wider than I may be, the longest start of it that fits with an ellipsis after it."

	| aMaxWidth aShortest aLongest |
	fullText ifNil: [ fullText := text ].
	text := fullText.
	super measureParagraph: anExtentMeasurementSpec.
	aMaxWidth := self computeMaxWidth: anExtentMeasurementSpec.
	(fullText size < 2 or: [ self measuredTextWidth <= (aMaxWidth + 0.5) ])
		ifTrue: [ ^ self ].
	aShortest := 0.
	aLongest := fullText size - 1.
	[ aShortest < aLongest ]
		whileTrue: [ | aMiddle |
			aMiddle := (aShortest + aLongest + 1) // 2.
			text := self startOf: aMiddle.
			super measureParagraph: anExtentMeasurementSpec.
			self measuredTextWidth <= (aMaxWidth + 0.5)
				ifTrue: [ aShortest := aMiddle ]
				ifFalse: [ aLongest := aMiddle - 1 ] ].
	text := self startOf: aShortest.
	super measureParagraph: anExtentMeasurementSpec
]

{ #category : #private }
GtLSessionChatEllipsisTextElement >> measuredTextWidth [
	^ (measurement boundsOf: paragraph) width
]

{ #category : #private }
GtLSessionChatEllipsisTextElement >> startOf: aCount [
	"The first aCount characters of my text, without the spaces at their end, and an ellipsis in their style."

	| aStart anEnd |
	anEnd := aCount.
	[ anEnd > 0 and: [ (fullText at: anEnd) isSeparator ] ]
		whileTrue: [ anEnd := anEnd - 1 ].
	anEnd = 0
		ifTrue: [ ^ '…' asRopedText
				attributes: (fullText attributesAt: 1);
				yourself ].
	aStart := fullText copyFrom: 1 to: anEnd.
	^ aStart
		append: ('…' asRopedText
				attributes: (fullText attributesAt: anEnd);
				yourself);
		yourself
]

{ #category : #accessing }
GtLSessionChatEllipsisTextElement >> text: aText [
	fullText := nil.
	super text: aText
]
