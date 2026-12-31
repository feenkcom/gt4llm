"
'I am the line a collapsed prompt or answer shows, as the ACP chat''s preview: the beginning of the text the open section shows, with its styling, its adornments and its hidden markers ({{gtMethod:GtLSessionChatPreviewElement class>>#previewOf:}}), in a read-only editor like the open one, so that I agree with the open text by construction. I am one line high and keep the editor''s first line where the open editor has it, so that a section keeps its height and its text its place when it collapses. When my text does not fit on my line, I show the longest beginning of it that does, followed by an ellipsis ({{gtMethod:GtLSessionChatPreviewElement>>#fitToOneLine}}).

{{gtExample:GtLSessionChatElementExamples>>#aCollapsedSectionShowsTheBeginningOfItsOpenText|codeExpanded=false|previewExpanded=true|previewHeight=300}}'
"
Class {
	#name : #GtLSessionChatPreviewElement,
	#superclass : #BlElement,
	#instVars : [
		'editor',
		'previewText',
		'shownSize',
		'longestFitting',
		'shortestWrapping',
		'fittedWidth'
	],
	#category : #'Gt4Llm-AgentSessions-UI-Chat'
}

{ #category : #previews }
GtLSessionChatPreviewElement class >> blockIntervalsOf: aText [
	"The blocks of aText that its open editor shows as elements of their own, a table or a code block: the runs of characters hidden as markup that hold a line break, from the styling of GtLSessionChatElement class>>#styledTextOf:."

	| isHidden theIntervals anIndex |
	isHidden := [ :anIndexInText | 
		(aText attributesAt: anIndexInText)
			anySatisfy: [ :each | each isKindOf: BrTextInvisibleMarkerAttribute ] ].
	theIntervals := OrderedCollection new.
	anIndex := 1.
	[ anIndex <= aText size ]
		whileTrue: [ (isHidden value: anIndex)
				ifTrue: [ | aStart hasLineBreak |
					aStart := anIndex.
					hasLineBreak := false.
					[ anIndex <= aText size and: [ isHidden value: anIndex ] ]
						whileTrue: [ (aText at: anIndex) isLineBreak ifTrue: [ hasLineBreak := true ].
							anIndex := anIndex + 1 ].
					hasLineBreak ifTrue: [ theIntervals add: (aStart to: anIndex - 1) ] ]
				ifFalse: [ anIndex := anIndex + 1 ] ].
	^ theIntervals asArray
]

{ #category : #accessing }
GtLSessionChatPreviewElement class >> fenceLineIntervalsOf: aText in: anInterval [
	"The lines of aText within anInterval that open or close a code block (a line that starts with three backticks or three tildes, with its info string), each with its line break."

	| theIntervals aStart aString |
	theIntervals := OrderedCollection new.
	aString := aText asString.
	aStart := anInterval first.
	anInterval first
		to: anInterval last
		do: [ :anIndex | 
			((aString at: anIndex) isLineBreak or: [ anIndex = anInterval last ])
				ifTrue: [ | aLine |
					aLine := (aString copyFrom: aStart to: anIndex) trimBoth.
					((aLine beginsWith: '```') or: [ aLine beginsWith: '~~~' ])
						ifTrue: [ theIntervals add: (aStart to: anIndex) ].
					aStart := anIndex + 1 ] ].
	^ theIntervals asArray
]

{ #category : #previews }
GtLSessionChatPreviewElement class >> previewLimit [
	"The most characters a collapsed section's line takes of its text, as the ACP chat's preview."

	^ 180
]

{ #category : #accessing }
GtLSessionChatPreviewElement class >> previewOf: aText [
	"The beginning of aText, a prompt or an answer as its open section shows it (styled, with its adornments and hidden markers), for the line of its collapsed section, as the ACP chat's preview: its first previewLimit characters with their attributes, line breaks as spaces, and an ellipsis when it goes on. A block that the open text shows as an element of its own, which no line can hold (blockIntervalsOf:), shows its characters, as the ACP chat's preview shows them: a table's rows keep their bars between them. The fence lines of a code block are hidden (fenceLineIntervalsOf:in:), so that its code shows without its markup."

	| aPreview |
	aPreview := aText asRopedText size > self previewLimit
			ifTrue: [ (aText asRopedText copyFrom: 1 to: self previewLimit)
					append: '…' asRopedText;
					yourself ]
			ifFalse: [ aText asRopedText copy ].
	(self blockIntervalsOf: aPreview)
		do: [ :anInterval | 
			(aPreview from: anInterval first to: anInterval last)
				clearAttributes: [ :each | 
					(each isKindOf: BrTextInvisibleMarkerAttribute)
						or: [ (each isKindOf: BrTextAdornmentAttribute)
								or: [ (each isKindOf: BrTextHideAttribute)
										or: [ each isKindOf: BrTextCursorAttribute ] ] ] ].
			(self fenceLineIntervalsOf: aPreview in: anInterval)
				do: [ :aFence | (aPreview from: aFence first to: aFence last) attribute: BrTextHideAttribute new ] ].
	aPreview asString
		withIndexDo: [ :aCharacter :anIndex | 
			aCharacter isLineBreak
				ifTrue: [ aPreview
						replace: anIndex
						to: anIndex
						withString: ' ' ] ].
	^ aPreview
]

{ #category : #previews }
GtLSessionChatPreviewElement class >> previewStringOf: aString [
	"The characters of the line a collapsed section shows of aString (previewOf:)."

	^ (self previewOf: aString asRopedText) asString
]

{ #category : #accessing }
GtLSessionChatPreviewElement >> editor [
	^ editor
]

{ #category : #layout }
GtLSessionChatPreviewElement >> fitToOneLine [
	"One step of a binary search, a layout each, for the longest beginning of my text that my editor shows on one line: the beginning shown fits or wraps, and the next one is halfway between the longest that fits and the shortest that wraps. My width when the search ends is kept; a new width starts it again."

	(fittedWidth notNil and: [ fittedWidth ~= self width ])
		ifTrue: [ fittedWidth := nil.
			^ self startFitting ].
	self isWrapping
		ifTrue: [ shortestWrapping := shownSize ]
		ifFalse: [ longestFitting := shownSize ].
	shortestWrapping - longestFitting > 1
		ifTrue: [ ^ self showFirst: (longestFitting + shortestWrapping) // 2 ].
	fittedWidth := self width.
	shownSize = longestFitting ifFalse: [ self showFirst: longestFitting ]
]

{ #category : #initialization }
GtLSessionChatPreviewElement >> initialize [
	super initialize.
	self
		layout: BlLinearLayout vertical;
		clipChildren: true;
		constraintsDo: [ :c | 
			c horizontal matchParent.
			c vertical
				exact: GtLSessionChatTurnElement editorPadding height
						+ GtLSessionChatTurnElement textLineHeight ].
	editor := BrEditor new
			aptitude: BrGlamorousRegularEditorAptitude new;
			beReadOnlyWithSelection;
			hMatchParent;
			vFitContent;
			padding: GtLSessionChatTurnElement editorPadding;
			id: #'session-chat-preview-editor';
			preventMeAndChildrenMouseEvents;
			yourself.
	self addChild: editor.
	previewText := '' asRopedText.
	shownSize := 0
]

{ #category : #testing }
GtLSessionChatPreviewElement >> isWrapping [
	"Whether my editor needs a second line for what it shows. A line with an adornment taller than the text (a button of a class) is still one line."

	^ editor height - editor padding height
		> (1.5 * GtLSessionChatTurnElement textLineHeight)
]

{ #category : #layout }
GtLSessionChatPreviewElement >> onLayoutDone [
	super onLayoutDone.
	self width > 0 ifFalse: [ ^ self ].
	fittedWidth = self width ifTrue: [ ^ self ].
	self fitToOneLine
]

{ #category : #private }
GtLSessionChatPreviewElement >> showFirst: aCount [
	"Shows the first aCount characters of my text with their attributes, followed by an ellipsis when they are not all of it."

	shownSize := aCount.
	editor
		text: (aCount >= previewText size
				ifTrue: [ previewText ]
				ifFalse: [ (previewText copyFrom: 1 to: aCount)
						append: '…' asRopedText;
						yourself ])
]

{ #category : #accessing }
GtLSessionChatPreviewElement >> shownText [
	"What my editor shows: my text, or its longest beginning that fits on my line with an ellipsis."

	^ editor text
]

{ #category : #private }
GtLSessionChatPreviewElement >> startFitting [
	longestFitting := 0.
	shortestWrapping := previewText size + 1.
	self showFirst: previewText size
]

{ #category : #accessing }
GtLSessionChatPreviewElement >> text [
	"The whole text I show the beginning of."

	^ previewText
]

{ #category : #accessing }
GtLSessionChatPreviewElement >> text: aText [
	"Shows aText, the beginning of an open section's text (GtLSessionChatPreviewElement class>>#previewOf:), as much of it as fits on my line."

	previewText := aText.
	fittedWidth := nil.
	self startFitting
]
