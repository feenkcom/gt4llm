Class {
	#name : #GtLMessageStyler,
	#superclass : #BlTextStyler,
	#traits : 'TLeAnnotationParseNodeVisitor + (TLeContentNodeVisitor - {#visitAnnotation:})',
	#classTraits : 'TLeAnnotationParseNodeVisitor classTrait + TLeContentNodeVisitor classTrait',
	#instVars : [
		'executionResults',
		'lastId',
		'expanded',
		'elements',
		'objectRegistry',
		'inlineReferenceParser'
	],
	#category : #'Gt4LlmCore-UI'
}

{ #category : #generated }
GtLMessageStyler class >> textLinkButtonPadding: additionalPadding margin: additionalMargin [
	"Answer a button used for in-text links in Lepiter.
	This sets a common font, size, color and style for the button"

	^ self textLinkButtonPadding: additionalPadding margin: additionalMargin valid: true
]

{ #category : #generated }
GtLMessageStyler class >> textLinkButtonPadding: additionalPadding margin: additionalMargin valid: isValid [
	| button aLabelAptitude aLinkTheme |
	button := BrButton new.
	button connector beVisualSource.
	aLabelAptitude := BrGlamorousButtonLabelAptitude new.
	aLinkTheme := button theme link.
	isValid
		ifTrue: [ aLabelAptitude
				defaultColor: aLinkTheme color;
				hoveredColor: aLinkTheme hoveredColor ]
		ifFalse: [ aLabelAptitude
				defaultColor: aLinkTheme errorColor;
				hoveredColor: aLinkTheme hoveredErrorColor ].
	button
		addAptitude: aLabelAptitude;
		placeholderAlignment: #alignBottom;
		padding: (BlInsets
				top: 0
				left: 0
				bottom: -1
				right: 0) + additionalPadding;
		margin: (BlInsets
				top: 0
				left: 0
				bottom: 0
				right: 0) + additionalMargin;
		icon: BrGlamorousVectorIcons inspect;
		beNoneSize;
		layout: BlLinearLayout horizontal;
		constraintsDo: [ :c | 
			c horizontal fitContent.
			c vertical fitContent ].
	^ button
]

{ #category : #styling }
GtLMessageStyler >> coderButtonAttributeWithLabel: aLabelBlock valid: isValid withTool: aBlock [
	^ self
		coderButtonAttributeWithLabel: aLabelBlock
		valid: isValid
		withTool: aBlock
		annotation: nil
]

{ #category : #styling }
GtLMessageStyler >> coderButtonAttributeWithLabel: aLabelBlock valid: isValid withTool: aBlock annotation: anAnnotation [
	| anId |
	anId := LeTextSnippetAttributeLabelElementId indexed: self nextUniqueId.
	^ GtButtonAttribute new
		beAppend;
		stencil: [ | button |
			button := self class
					textLinkButtonPadding: (BlInsets top: 2)
					margin: BlInsets empty
					valid: isValid.
			button aptitude defaultFont: button theme editor defaultCodeFont.
			(anAnnotation notNil
				and: [ (anAnnotation respondsTo: #hasContextMenuModel)
						and: [ anAnnotation hasContextMenuModel ] ])
				ifTrue: [ button
						addAptitude: (BrGlamorousWithExplicitContextMenuAptitude new
								handleSubmenu: [ anAnnotation contextMenuModelForHostElement: button ]) ].
			button
				id: anId;
				label: aLabelBlock value;
				action: [ :aButton | aButton phlow spawnTool: (aBlock cull: aButton) ].	"beSmallSize;"

			button viewModel
				when: BlClickEvent
				do: [ :anEvent | 
					anEvent modifiers isPrimaryModifier
						ifTrue: [ | aTool aSpace |
							aTool := aBlock cull: button.
							aSpace := BlSpace new.
							aSpace title: self gtDisplayString.
							aSpace icon: aTool icon.
							aSpace extent: 1200 @ 600.
							aSpace root background: Color transparent.
							aSpace inPager: aTool.
							aSpace withSceneDriller.
							aSpace showFrom: button ] ].
			button viewModel
				when: BlMouseEnterEvent
				do: [ :anEvent | 
					anEvent consumed: true.
					anEvent modifiers isPrimaryModifier
						ifTrue: [ anEvent target mouseCursor: BlCopyCursor new ]
						ifFalse: [ anEvent target mouseCursor: nil ].
					anEvent target requestFocus ].
			button ]
]

{ #category : #accessing }
GtLMessageStyler >> elements [
	^ elements
]

{ #category : #private }
GtLMessageStyler >> exampleFor: aMethodDefinition [
	"Use the compiled method cache so restyling retains results and a changed method resolves a new example."

	^ aMethodDefinition
		ifNotNil: [ aMethodDefinition compiledMethod
				ifNotNil: [ :aMethod | aMethod gtExample ifNotNil: [ :anExample | anExample asCachedExampleWithResult ] ] ]
]

{ #category : #accessing }
GtLMessageStyler >> executionResults [
	"Keys are {{gtClass:SmaCCToken}} that defines a text that was evaluated.
	Items are objects that describe the evaluation result."

	<return: #Dictionary of: #LeEvaluationResult>
	^ executionResults
]

{ #category : #accessing }
GtLMessageStyler >> executionResults: anObject [
	executionResults := anObject
]

{ #category : #accessing }
GtLMessageStyler >> expanded [
	^ expanded
]

{ #category : #private }
GtLMessageStyler >> fileLineRangeParser [
	^ LeRangedFileLinkResolver parser
]

{ #category : #private }
GtLMessageStyler >> fileReferenceWithLineRangeFor: aUrlString [
	^ LeRangedFileLinkResolver
		fileReferenceFor: aUrlString
		resolveUrl: [ :url | self resolveUrl: url ]
]

{ #category : #generated }
GtLMessageStyler >> fontSizeForHeadingLevel: aHeadingLevel [
	"Compute the relative (em) font size for a text with a given heading level (1-6)"
	<return: #BlFontSize>
	"
	# Heading 1 => font size * 1.5
	# Heading 2 => font size * 1.4
	# Heading 3 => font size * 1.3
	# Heading 4 => font size * 1.2
	# Heading 5 => font size * 1.1
	# Heading 6 => font size * 1.0
	"
	| aFontSizeIncrement aMaxAmountOfHeadingLevels anExtraFontSize |
	
	aFontSizeIncrement := 0.05.
	aMaxAmountOfHeadingLevels := 6.

	anExtraFontSize := (aMaxAmountOfHeadingLevels - aHeadingLevel max: 0) * aFontSizeIncrement.

	^ (1.0 + anExtraFontSize) fontEm
]

{ #category : #accessing }
GtLMessageStyler >> initialize [
	super initialize.
	
	executionResults := Dictionary new.
	lastId := 0.
	elements := Dictionary new.
	expanded := Dictionary new
]

{ #category : #private }
GtLMessageStyler >> inlineReferenceParser [
	^ inlineReferenceParser
		ifNil: [ inlineReferenceParser := (GtLInlineCodeReferenceParser forStyler: self)
					optimize ]
]

{ #category : #generated }
GtLMessageStyler >> isCursorInside: nodeInterval [ 
]

{ #category : #generated }
GtLMessageStyler >> isValidLink: urlString [
	"Answer a boolean indicating whether the supplied string is valid.
	There's no restriction on what schemes are supported as we don't know what schemes the OS supports, so any scheme other than file:// will answer true.
	If the scheme is file:// or no scheme is provided, answer a boolean based on the files existence."
	<return: #Boolean>

	^ (self resolveUrl: urlString) isValid
]

{ #category : #accessing }
GtLMessageStyler >> nextUniqueId [
	lastId := lastId + 1.
	^ lastId
]

{ #category : #accessing }
GtLMessageStyler >> objectRegistry [
	^objectRegistry
]

{ #category : #accessing }
GtLMessageStyler >> objectRegistry: anObjectStorage [
	objectRegistry := anObjectStorage
]

{ #category : #private }
GtLMessageStyler >> pageForAnnotation: aPageAnnotation [
	| database uid |
	database := LeDatabasesRegistry uniqueInstance defaultLogicalDatabase.
	aPageAnnotation dbUuidString
		ifNotNil: [ :databaseId | database := database databaseWithID: databaseId ifNone: [ nil ] ].
	database ifNil: [ ^ nil ].
	aPageAnnotation pageUidString
		ifNotNil: [ :pageId | 
			uid := GtLLepiterSnippetLocator
					pageUuidFrom: pageId
					ifInvalid: [ :aProblem | ^ nil ].
			^ database
				pageWithID: uid
				ifPresent: [ :page | page ]
				ifAbsent: [ nil ] ].
	^ database
		pageNamed: aPageAnnotation pageName
		ifPresent: [ :page | page ]
		ifAbsent: [ nil ]
]

{ #category : #accessing }
GtLMessageStyler >> privateStyle: aText [ 
	<return: #BlText>
	| ast |
	text := aText.
	ast := LeParser parseWithErrors: aText asString.
	self accept: ast.
	^ aText
]

{ #category : #generated }
GtLMessageStyler >> resolveUrl: aUrlString [
	"For file urls, resolve against the database directory or root directory, and allow file urls of the form 'file://path/to/image.png' (the host is missing), with the same resolution"
	<return: #GtUrlStringUtility>
	| rootDir |
	
	rootDir :=  FileLocator workingDirectory resolve.
	^ GtUrlStringUtility new
		rootDirectory: rootDir;
		urlString: aUrlString.
]

{ #category : #private }
GtLMessageStyler >> storedRegistryObjectForId: anIdString ifPresent: aPresentBlock ifAbsent: anAbsentBlock [
	| string36 |
	anIdString ifNil: [ ^anAbsentBlock value ].
	objectRegistry ifNil: [ ^anAbsentBlock value ].
	string36 := (anIdString includes: $-)
				ifTrue: [(UUID fromString: anIdString) asString36]
				ifFalse: [anIdString].
	^objectRegistry
		storedObjectAt: string36
		ifPresent: aPresentBlock
		ifAbsent: anAbsentBlock
]

{ #category : #styling }
GtLMessageStyler >> styleAnnotationWithMarkup: anAnnotation [
	(self text
		from: anAnnotation parent startPosition
		to: anAnnotation parent stopPosition) foreground: self theme markup foreground
]

{ #category : #styling }
GtLMessageStyler >> styleAutoHiding: leftRange and: rightRange whenOutside: nodeInterval [
	| anAttribute marker1 marker2 cursorAttribute |
	marker1 := BrTextInvisibleMarkerAttribute new.
	marker2 := BrTextInvisibleMarkerAttribute new.
	self text
		attribute: marker1
		from: leftRange first
		to: leftRange last.
	self text
		attribute: marker2
		from: rightRange first
		to: rightRange last.
	anAttribute := BrTextAdornmentDynamicAttribute new
			beReplace;
			stencil: [ :aTBrTextEditorTextualPiece :anEditorElement | #() ].
	self text
		attribute: anAttribute
		from: leftRange first
		to: leftRange last.
	self text
		attribute: anAttribute
		from: rightRange first
		to: rightRange last.
	cursorAttribute := BrTextCursorDynamicAttribute new
			enterAction: [ :aTextEditor | 
				| left right |
				aTextEditor text
					findAttribute: marker1
					indicesDo: [ :start :end | left := start ].
				aTextEditor text
					findAttribute: marker2
					indicesDo: [ :start :end | right := end ].
				(left notNil and: [ right notNil ])
					ifTrue: [ | cursorIndex |
						cursorIndex := aTextEditor cursors first position.
						(cursorIndex between: left - 2 and: right)
							ifTrue: [ aTextEditor text
									clearAttributes: left
									to: right
									if: [ :eachAttribute | eachAttribute == anAttribute ] ] ] ];
			leaveAction: [ :aTextEditor | 
				| left right |
				aTextEditor text
					findAttribute: marker1
					indicesDo: [ :start :end | left := start to: end ].
				aTextEditor text
					findAttribute: marker2
					indicesDo: [ :start :end | right := start to: end ].
				(left notNil and: [ right notNil ])
					ifTrue: [ aTextEditor text
							attributes: {anAttribute}
							from: left first
							to: left last.
						aTextEditor text
							attributes: {anAttribute}
							from: right first
							to: right last ] ].
	self text
		attribute: cursorAttribute
		from: nodeInterval first - 1
		to: nodeInterval last
]

{ #category : #generated }
GtLMessageStyler >> styleAutoHiding: anInterval text: aSubText [
	| anAttribute aMarkerAttribute cursorAttribute |
	
	aMarkerAttribute := BrTextInvisibleMarkerAttribute new.

	"so that we will be able to find where to add adornment attribute dynamically"
	aSubText attribute: aMarkerAttribute.

	anAttribute := BrTextAdornmentDynamicAttribute new
		beReplace;
		stencil: [ :aTBrTextEditorTextualPiece :anEditorElement | #() ].

	aSubText attribute: anAttribute.

	cursorAttribute := BrTextCursorDynamicAttribute new
			enterAction: [ :aTextEditor | 
			"we have a reference to the attribute instance. find its interval dynamically"
			aTextEditor text
				findAttribute: aMarkerAttribute
				indicesDo: [ :aStart :anEnd | | cursorIndex |
					cursorIndex := aTextEditor cursors first position.
					"and now that we know valid attribute indices we can work with them"
					(cursorIndex between: aStart-2 and: anEnd) ifTrue:
						[ aTextEditor text
							clearAttributes: aStart
							to: anEnd 
							if: [ :eachAttribute | eachAttribute == anAttribute ] ] ] ];

		leaveAction: [ :aTextEditor |
			aTextEditor text
				findAttribute: aMarkerAttribute
				indicesDo: [ :aStart :anEnd |
					aTextEditor text
						attribute: anAttribute  
						from: aStart
						to: anEnd ] ].
	self text
		attribute: cursorAttribute
		from: anInterval first - 1
		to: anInterval last
]

{ #category : #generated }
GtLMessageStyler >> styleAutoHidingAnnotation: anAnnotation [
	anAnnotation isDefined ifFalse: [ ^ self ].
	self
		styleAutoHidingFrom: anAnnotation parent startPosition
		to: anAnnotation parent stopPosition
]

{ #category : #styling }
GtLMessageStyler >> styleAutoHidingFrom: firstPosition to: lastPosition [
	| hide marker first last markup nearbyText |
	first := firstPosition max: 1.
	last := lastPosition min: self text size.
	markup := self text from: first to: last.
	nearbyText := self text
			from: (first - 2 max: 1)
			to: (last + 1 min: self text size).

	marker := BrTextInvisibleMarkerAttribute new.
	hide := BrTextHideAttribute new.
	markup
		attribute: marker;
		attribute: hide.

	nearbyText
		onCursorEnter: [ :editor | 
			editor text
				findAttribute: marker
				indicesDo: [ :start :end | 
					editor text
						clearAttributes: start
						to: end
						if: [ :attribute | attribute == hide ] ] ]
		leave: [ :editor | 
			editor text
				findAttribute: marker
				indicesDo: [ :start :end | 
					editor text
						attribute: hide
						from: start
						to: end ] ]
]

{ #category : #accessing }
GtLMessageStyler >> styleBold: aBoldNode [
	(self text from: aBoldNode startPosition to: aBoldNode stopPosition)
		attributes: {BlFontWeightAttribute semiBold}.
	self
		styleAutoHiding:
			(aBoldNode leftStars first startPosition to: aBoldNode leftStars last stopPosition)
		and:
			(aBoldNode rightStars first startPosition to: aBoldNode rightStars last stopPosition)
		whenOutside: aBoldNode sourceInterval
]

{ #category : #private }
GtLMessageStyler >> styleButton: anAnnotation for: object defaultLabel: aLabelBlock withTool: aBlock [
	| attribute isValid |
	isValid := anAnnotation nameNode
			ifNil: [ true ]
			ifNotNil: [ :node | node isDefined ].
	attribute := self
			coderButtonAttributeWithLabel: [ object
					ifNil: [ anAnnotation nameNode
							ifNil: [ '' ]
							ifNotNil: [ :name | (name value ifNil: [ name ]) source ] ]
					ifNotNil: [ :obj | 
						anAnnotation labelNode
							ifNil: [ aLabelBlock value: obj ]
							ifNotNil: [ :node | node labelFor: obj ] ] ]
			valid: isValid
			withTool: aBlock
			annotation: anAnnotation.
	self text
		attribute: attribute
		from: anAnnotation parent startPosition
		to: anAnnotation parent stopPosition
]

{ #category : #accessing }
GtLMessageStyler >> styleButton: anAnnotation for: object withTool: aBlock [
	self
		styleButton: anAnnotation
		for: object
		defaultLabel: #gtDisplayString
		withTool: aBlock
]

{ #category : #styling }
GtLMessageStyler >> styleButton: anAnnotation forValuable: aValuable defaultLabel: aLabelBlock withTool: aBlock [
	"Style the buttons for gtClass and gtMethod annotations"

	| attribute anId |
	anAnnotation isDefined ifFalse: [ ^ self ].

	anId := LeTextSnippetAttributeLabelElementId indexed: self nextUniqueId.

	attribute := GtButtonAttribute new
			beAppend;
			stencil: [ | button |
				button := self class
						textLinkButtonPadding: (BlInsets top: 2)
						margin: BlInsets empty.
				button aptitude defaultFont: button theme editor defaultCodeFont.
				button
					id: anId;
					label: '?';
					enabled: false.	"beSmallSize;"

				button
					withAsyncFutureDo: [ :anElementFuture | 
						anElementFuture
							whenPending: [ :theButton | 
								button
									label: '?';
									enabled: false ];
							whenError: [ :theButton :anError | 
								| aLinkTheme |
								aLinkTheme := theButton theme link.
								theButton aptitude
									defaultColor: aLinkTheme errorColor;
									hoveredColor: aLinkTheme hoveredErrorColor.
								theButton
									label: (anError messageText ifEmpty: [ anError printString ]) asRopedText.
								theButton action: [ :aButton | aButton phlow spawnObject: anError ].
								theButton enabled: true ];
							whenSuccess: [ :theButton :anObject | 
								| aLabel |
								aLabel := anObject
										ifNil: [ anAnnotation nameNode
												ifNil: [ '' ]
												ifNotNil: [ :aName | (aName value ifNil: [ aName ]) source ] ]
										ifNotNil: [ :theObject | 
											anAnnotation labelNode
												ifNil: [ aLabelBlock value: theObject ]
												ifNotNil: [ :node | node labelFor: theObject ] ].
								theButton label: aLabel.

								theButton
									action: [ :aButton | aButton phlow spawnTool: (aBlock cull: aButton) ].
								theButton enabled: true ].

						anElementFuture future: aValuable asAsyncFuture flatten ].

				button ].

	self text
		attribute: attribute
		from: anAnnotation parent startPosition
		to: anAnnotation parent stopPosition
]

{ #category : #accessing }
GtLMessageStyler >> styleButton: anAnnotation withTool: aBlock [
	self
		styleButton: anAnnotation
		for: anAnnotation imageObject
		withTool: aBlock
]

{ #category : #generated }
GtLMessageStyler >> styleCodeBlockWithSmalltalkMethod: aCodeNode [
	| smalltalkMethodParser result |
	smalltalkMethodParser := ((#letter asPParser
			, (#letter asPParser / #digit asPParser / '_' asPParser)) star flatten
			, ' class' asPParser optional , '>>' asPParser
			, #endOfInput asPParser negate plus flatten)
			==> [ :t | 
				{t first asString.
					t second notNil.
					t fourth} ].
	result := smalltalkMethodParser parse: aCodeNode code value trim.
	result isPetit2Failure
		ifFalse: [ result first asSymbol
				asClassIfPresent: [ :class | 
					self
						styleAutoHiding: aCodeNode sourceInterval
						text: (self text from: aCodeNode startPosition to: aCodeNode stopPosition).
					(text from: aCodeNode end stopPosition to: aCodeNode end stopPosition)
						attributes: {BrTextAdornmentDynamicAttribute new
									beAppend;
									stencil: [ GtPharoMethodCoder new
											forClass: (result second = true ifTrue: [ class class ] ifFalse: [ class ])
												source: result third;
											subscribeToSystem;
											asExpandedOnlyElement ]} ] ]
]

{ #category : #generated }
GtLMessageStyler >> styleCodeBlockWithSmalltalkSnippet: aCodeNode [
	self
		styleAutoHiding: aCodeNode sourceInterval
		text: (self text from: aCodeNode startPosition to: aCodeNode stopPosition).
	(text from: aCodeNode end stopPosition to: aCodeNode end stopPosition)
		attributes: {BrTextAdornmentDynamicAttribute new
					beAppend;
					stencil: [ GtPharoSnippetCoder new
							forSource: (self text
									from: aCodeNode beginWithLanguageStopPosition + 1
									to: aCodeNode end startPosition - 1) asString trim;
							subscribeToSystem;
							asExpandedOnlyElement ]}
]

{ #category : #styling }
GtLMessageStyler >> styleExpandingExample: anExampleAnnotation [
	| attribute anExample anId |
	anExampleAnnotation isDefined ifFalse: [ ^ self ].

	anExample := anExampleAnnotation imageObject
			ifNotNil: [ :aMethodDefinition | 
				aMethodDefinition compiledMethod
					ifNotNil: [ :aCompiledMethod | 
						aCompiledMethod gtExample
							ifNotNil: [ :anExample | anExample asCachedExampleWithResult ] ] ].

	anId := LeTextSnippetAttributeExampleElementId indexed: self nextUniqueId.

	attribute := GtExamplePreviewAttribute new
			withCache: self elements
				key: {anExampleAnnotation source.
						anExample example method};
			beAppend;
			elementId: anId;
			example: anExample;
			codeExpanded: anExampleAnnotation codeExpanded;
			noCode: anExampleAnnotation noCode;
			previewExpanded: anExampleAnnotation previewExpanded;
			previewShowSelector: (anExampleAnnotation previewShowSelector
					ifNil: [ LepiterConstants defaultShowSelector ]);
			previewSelectSelector: anExampleAnnotation previewSelectSelector;
			previewHeight: (anExampleAnnotation previewHeight
					ifNil: [ LepiterConstants defaultPreviewHeight ]).

	(self text
		from: anExampleAnnotation parent startPosition
		to: anExampleAnnotation parent stopPosition) attribute: attribute
]

{ #category : #styling }
GtLMessageStyler >> styleExpandingObject: anAnnotation for: anObject withDefault: aSymbol [
	| cacheKey attribute |
	anObject ifNil: [ ^ self ].

	cacheKey := anAnnotation source.

	attribute := GtCachedTextExpandButtonAttribute new
			isExpanded: (self expanded at: cacheKey ifAbsentPut: [ anAnnotation expanded ]);
			attributesCreatingBlock: [ GtResizablePreviewAttribute new
					withCache: self elements key: cacheKey;
					result: anObject;
					showSelector: (anAnnotation showSelector ifNil: [ aSymbol ]);
					height: (anAnnotation height ifNil: [ LepiterConstants defaultPreviewHeight ]) ];
			onCachingDo: [ :aBoolean :theAttribute | self expanded at: cacheKey put: aBoolean ].

	self text
		attribute: attribute
		from: anAnnotation parent startPosition
		to: anAnnotation parent stopPosition
]

{ #category : #styling }
GtLMessageStyler >> styleExpandingObject: anAnnotation withDefault: aSymbol [
	anAnnotation isDefined ifFalse: [ ^ self ].
	self
		styleExpandingObject: anAnnotation
		for: anAnnotation imageObject
		withDefault: aSymbol
]

{ #category : #generated }
GtLMessageStyler >> styleExternalLink: anExternalLink [
	| linkText |
	linkText := self text
			from: anExternalLink startPosition
			to: anExternalLink stopPosition.

	(anExternalLink isKindOf: LeExternalUrlLinkNode)
		ifTrue: [ linkText italic foreground: self theme markup foreground.
			^ self ].

	self styleAutoHiding: anExternalLink sourceInterval text: linkText.
	self styleExternalLinkButton: anExternalLink text: linkText
]

{ #category : #generated }
GtLMessageStyler >> styleExternalLinkButton: aLink text: aSubText [
	"Append a button to the supplied link text.
	If the link is defined (not empty), the button opens the link.
	If the link is empty, open a dialog allowing the user to select a file"

	aLink url
		ifEmpty: [ self styleLinkText: aSubText valid: false.
			self styleFileSelection: aLink text: aSubText ]
		ifNotEmpty: [ self styleOpenExternalLinkButton: aLink text: aSubText ]
]

{ #category : #generated }
GtLMessageStyler >> styleFileSelection: aLink text: aSubText [
	"Append a button to the supplied link text that opens the link"

	aSubText appendingAdornment: [ :aTBrTextEditorTextualPiece :anEditorElement | 
		| selectStencil selectDropdown |

		selectStencil := LeFileSelectStencil new 
			label: aLink label;
			tooltip: 'Import file from disk';
			extent: 600@400;
			textEditorPiece: aTBrTextEditorTextualPiece;
			visitor: self;
			subText: aSubText.
		selectDropdown := selectStencil asElement.
		selectDropdown aptitude - BrGlamorousButtonExteriorAptitude.
		selectDropdown ]
]

{ #category : #generated }
GtLMessageStyler >> styleHeader: aHeaderNode [
	aHeaderNode parts isEmpty ifTrue: [ ^ self ].

	(self text from: aHeaderNode startPosition to: aHeaderNode stopPosition)
		bold;
		fontSize: (self fontSizeForHeadingLevel: aHeaderNode headerLevel).
	self
		styleAutoHiding: (aHeaderNode startPosition
				to: (aHeaderNode numberSigns last stopPosition min: aHeaderNode stopPosition))
		text: (self text
				from: aHeaderNode startPosition
				to: (aHeaderNode numberSigns last stopPosition min: aHeaderNode stopPosition)).
	aHeaderNode startPosition > 1
		ifTrue: [ (self text from: aHeaderNode startPosition to: aHeaderNode stopPosition)
				paragraphMargin: (BlInsets
						top: (5 - aHeaderNode numberSigns size max: 1) * 5
						left: 0
						bottom: 5
						right: 0) ]
]

{ #category : #styling }
GtLMessageStyler >> styleInlineReferencesIn: code startingAt: firstPosition buttonAfter: closingBacktick [
	| action codeText |
	code isEmpty ifTrue: [ ^ false ].
	action := self inlineReferenceParser parse: code.
	action ifNil: [ ^ false ].
	codeText := self text from: firstPosition to: firstPosition + code size - 1.
	^ action
		value: codeText
		value: [ :attribute | 
			self text
				attribute: attribute
				from: closingBacktick
				to: closingBacktick.
			true ]
]

{ #category : #styling }
GtLMessageStyler >> styleInlineSmalltalk: aText source: source [
	| ast |
	source trimBoth isEmpty ifTrue: [ ^ self ].
	ast := [ GtPharoParser
			parse: source
			startingAt: GtPharoParser startingStateForMethodSequence ]
			on: SmaCCParserError
			do: [ :error | ^ self ].
	GtPharoStyler new
		coderViewModel: (GtPharoSnippetCoder forSource: source) asCoderViewModel;
		style: aText ast: ast
]

{ #category : #accessing }
GtLMessageStyler >> styleItalic: anItalicNode [
	(self text
		from: anItalicNode startPosition
		to: anItalicNode stopPosition)
			italic.

	self
		styleAutoHiding: anItalicNode leftStar sourceInterval
		and: anItalicNode rightStar sourceInterval
		whenOutside: anItalicNode sourceInterval
]

{ #category : #generated }
GtLMessageStyler >> styleLinkText: aSubText valid: hasValidTarget [
	"Set the colour of the source markup text"

	| aColor |
	aColor := hasValidTarget
			ifTrue: [ self theme markup foreground ]
			ifFalse: [ self theme link errorColor ].

	aSubText foreground: aColor
]

{ #category : #accessing }
GtLMessageStyler >> styleName: anAnnotation [
	| nameNode aLinkColor |
	(nameNode := anAnnotation nameNode) ifNil: [ ^ self ].

	aLinkColor := nameNode isDefined
			ifTrue: [ self theme markup foreground ]
			ifFalse: [ self theme link errorColor ].

	(self text from: nameNode startPosition to: nameNode stopPosition)
		foreground: aLinkColor
]

{ #category : #generated }
GtLMessageStyler >> styleOpenExternalImage: aLink text: aSubText [
	| anImageURL attribute pictureContainer widget |
	anImageURL := (self resolveUrl: aLink url) url asString.

	attribute := BrTextAdornmentDynamicAttribute new
			beAppend;
			withCache: self elements key: anImageURL;
			stencil: [ pictureContainer := BlElement new
						constraintsDo: [ :c | 
							c horizontal matchParent.
							c vertical fitContent ];
						layout: BlLinearLayout vertical;
						padding: (BlInsets
								top: 5
								left: 7
								bottom: 5
								right: 5);
						yourself.

				widget := (BrAsyncFileWidget new url: anImageURL)
						constraintsDo: [ :c | 
							c horizontal matchParent.
							c vertical exact: 300 ].
				pictureContainer addChild: widget as: #imageElement.
				pictureContainer
					addAptitude: (BrGlamorousWithVerticalResizerAptitude new beBottom
							resizerDo: [ :theResizer | 
								theResizer
									when: BlResizerResizedEvent
									do: [ :anEvent | 
										pictureContainer
											childWithId: #imageElement
											ifFound: [ :anImageElement | (BrResizerElementLength exact: anEvent extent y) adjustHeightFor: anImageElement ]
											ifNone: [  ] ] ]) ].

	aSubText attribute: attribute
]

{ #category : #generated }
GtLMessageStyler >> styleOpenExternalLinkButton: aLink text: aSubText [
	"Append a button to the supplied link text that opens the link"

	| url hasLineRange |
	url := aLink url.
	hasLineRange := (self fileReferenceWithLineRangeFor: url) isNotNil.
	self
		styleLinkText: aSubText
		valid: (hasLineRange or: [ self isValidLink: url ]).
	aSubText
		appendingAdornment: [ :aTBrTextEditorTextualPiece :anEditorElement | 
			| button oldLook aLinkLook |
			button := self class
					textLinkButtonPadding: aTBrTextEditorTextualPiece wordPadding
					margin: aTBrTextEditorTextualPiece wordMargin
					valid: (hasLineRange or: [ self isValidLink: url ]).
			oldLook := button aptitude.
			aLinkLook := BrGlamorousButtonLabelAndIconAptitude new
					defaultColor: oldLook defaultColor;
					hoveredColor: oldLook hoveredColor.
			button
				removeAptitude: oldLook;
				addAptitude: aLinkLook;
				addAptitude: (BrGlamorousWithExplicitTooltipAptitude text: url asRopedText);
				icon: BrGlamorousVectorIcons link;
				addAptitude: (BrLazyStyleCommonAptitude new
						@ [ aLinkLook icon ];
						default: [ :aStyle | aStyle background: aLinkLook defaultColor ];
						hovered: [ :aStyle | aStyle background: aLinkLook hoveredColor ]);
				label: aLink displayLabel;
				action: [ :aButton | 
					| rangedFile |
					rangedFile := self fileReferenceWithLineRangeFor: url.
					rangedFile
						ifNotNil: [ aButton phlow spawnObject: rangedFile ]
						ifNil: [ | urlUtility |
							urlUtility := self resolveUrl: url.
							urlUtility isFile
								ifTrue: [ aButton phlow spawnObject: urlUtility asFileReference ]
								ifFalse: [ WebBrowser openOn: urlUtility asString ] ] ].
			button ]
]

{ #category : #generated }
GtLMessageStyler >> styleSmalltalkCodeBlock: aCodeNode [ 
	| aStyler |
	aStyler := BrRBTextStyler new.
	aStyler workspace: self variableBindings.
	aStyler
		style:
			(text
				from: aCodeNode code startPosition
				to: aCodeNode code stopPosition)
]

{ #category : #private }
GtLMessageStyler >> styleSymbolButton: aSymbolAnnotation [
	"Like LeSymbolAnnotationStyler>>#styleButton:, without its context menu"

	| aSymbol attribute |
	aSymbolAnnotation hasSymbolNameSpecified ifFalse: [ ^ self ].
	aSymbol := aSymbolAnnotation symbolValue.
	aSymbol ifNil: [ ^ self ].

	attribute := self
			symbolButtonAttributeFor: aSymbol
			annotation: aSymbolAnnotation.

	self text
		attribute: attribute
		from: aSymbolAnnotation parent startPosition
		to: aSymbolAnnotation parent stopPosition
]

{ #category : #tables }
GtLMessageStyler >> styleTableCellText: aText ast: aCell [
	"Style an already parsed cell, not a new document."
	text := aText.
	self accept: aCell.
	^ aText
]

{ #category : #styling }
GtLMessageStyler >> symbolButtonAttributeFor: aSymbol [
	^ GtButtonAttribute new
		beAppend;
		stencil: [ | button |
			button := self class
					textLinkButtonPadding: (BlInsets top: 2)
					margin: BlInsets empty
					valid: true.
			button aptitude defaultFont: button theme editor defaultCodeFont.
			button
				label: '#' , aSymbol;
				action: [ :aButton | aButton phlow spawnObject: aSymbol gtReferences ].	"beSmallSize;"
			button ]
]

{ #category : #styling }
GtLMessageStyler >> symbolButtonAttributeFor: aSymbol annotation: aSymbolAnnotation [
	^ GtButtonAttribute new
		beAppend;
		stencil: [ | button |
			button := self class
					textLinkButtonPadding: (BlInsets top: 2)
					margin: BlInsets empty
					valid: true.
			button aptitude defaultFont: button theme editor defaultCodeFont.
			LeSnippetStylerVisitor
				textLinkButton: button
				contextMenuTarget: LeSymbolAnnotationActionTarget
				object: aSymbol
				context: (GtPhlowContext new at: #symbolAnnotation put: aSymbolAnnotation)
				valid: true.
			button
				label: '#' , aSymbol;
				action: [ :aButton | aButton phlow spawnObject: aSymbol gtReferences ].	"beSmallSize;"
			button ]
]

{ #category : #tables }
GtLMessageStyler >> tableCellTextFor: aCell [
	"Reuse the grammar-produced AST without reparsing or altering the source
	tree. A fresh visitor preserves this message visitor's current text."
	| source cellText localCell tokens offset first last visitor |
	aCell ifNil: [ ^ '' asRopedText ].
	source := aCell contentSource.
	source trimBoth isEmpty ifTrue: [ ^ '' asRopedText ].
	cellText := source asRopedText.
	localCell := aCell copy.
	localCell parent: nil.
	localCell fixParentPointers.
	offset := aCell startPosition - 1.
	tokens := IdentitySet withAll: localCell allTokens.
	tokens do: [ :token | token startPosition: token startPosition - offset ].
	localCell withAllNodesDo: [ :node |
		node removeAttributeNamed: #startPosition; removeAttributeNamed: #stopPosition ].
	localCell completeSource: source.
	visitor := self class new objectRegistry: self objectRegistry; yourself.
	visitor styleTableCellText: cellText ast: localCell.
	first := 1.
	last := source size.
	[ (source at: first) isSeparator ] whileTrue: [ first := first + 1 ].
	[ (source at: last) isSeparator ] whileTrue: [ last := last - 1 ].
	^ cellText copyFrom: first to: last
]

{ #category : #tables }
GtLMessageStyler >> tableEditorFor: aCell [
	"An editor materializes annotation adornments and wraps long cell content.
	The preview is selectable but editing remains in the original Markdown."
	^ BrEditor new
		id: #tableCellEditor;
		aptitude: BrGlamorousRegularEditorAptitude;
		beReadOnlyWithSelection;
		hMatchParent;
		vFitContentLimited;
		padding: (BlInsets top: 5 bottom: 5);
		text: (self tableCellTextFor: aCell);
		yourself
]

{ #category : #'private - tables' }
GtLMessageStyler >> tableElementFor: aTable [
	"Use native headers with editors that materialize inline adornments.
	Column justification remains in the AST and is not applied here."

	| list |
	list := BrColumnedList new.
	list hMatchParent.
	list vFitContentLimited.
	aTable header cells
		withIndexDo: [ :cell :index | 
			list column
				title: (self tableCellTextFor: cell);
				weight: 1;
				stencil: [ :row | self tableEditorFor: (row cells at: index ifAbsent: [ nil ]) ] ].
	list items: aTable rows.
	list
		withHeadersDo: [ :header | 
			header
				labelStencil: [ :column | 
					BrEditor new
						id: #tableHeaderEditor;
						aptitude: BrGlamorousRegularEditorAptitude;
						beReadOnlyWithSelection;
						hMatchParent;
						vFitContentLimited;
						padding: (BlInsets top: 5 bottom: 5);
						text: column title;
						yourself ] ].
	^ list
]

{ #category : #tables }
GtLMessageStyler >> tableLabelFor: aCell [
	"Compatibility entry point; table cells now use editors."
	^ self tableEditorFor: aCell
]

{ #category : #generated }
GtLMessageStyler >> text [
	^ text
]

{ #category : #generated }
GtLMessageStyler >> variableBindings [
	^ GtSharedVariablesBindings new
]

{ #category : #generated }
GtLMessageStyler >> visitAnnotation: anAnnotation [
	^ self visitAnnotationParse: anAnnotation
]

{ #category : #accessing }
GtLMessageStyler >> visitBold: aBoldNode [
	self styleBold: aBoldNode.
	^ self visitContent: aBoldNode
]

{ #category : #accessing }
GtLMessageStyler >> visitClassAnnotation: aClassAnnotation [
	self visitAnnotation: aClassAnnotation.
	self styleAutoHidingAnnotation: aClassAnnotation.
	self styleName: aClassAnnotation.
	self
		styleButton: aClassAnnotation
		withTool: [ GtClassCoderTool forClass: aClassAnnotation imageObject ].
	self
		styleExpandingObject: aClassAnnotation
		withDefault: LepiterConstants defaultClassShowSelector
]

{ #category : #generated }
GtLMessageStyler >> visitCodeBlock: aCodeNode [
	"(aCodeNode language isNotNil and: [ aCodeNode isForSmalltalk ])
		ifTrue: [ self styleSmalltalkCodeBlock: aCodeNode ]."

	(self text from: aCodeNode startPosition to: aCodeNode stopPosition)
		defaultFont: self theme editor defaultCodeFont.
	(self text
		from: aCodeNode begin startPosition
		to: aCodeNode beginWithLanguageStopPosition)
		attributes: {BlTextForegroundAttribute paint: self theme markup codeFenceForeground}.
	(self text from: aCodeNode end startPosition to: aCodeNode end stopPosition)
		attributes: {BlTextForegroundAttribute paint: self theme markup codeFenceForeground}.
	(self text
		from: aCodeNode beginWithLanguageStopPosition + 1
		to: aCodeNode end startPosition - 1)
		attributes: {BlTextUnderlayAttribute paint: self theme markup background}.
	aCodeNode isForSmalltalk
		ifTrue: [ self styleCodeBlockWithSmalltalkSnippet: aCodeNode ].
	aCodeNode language value = 'smalltalk-method'
		ifTrue: [ self styleCodeBlockWithSmalltalkMethod: aCodeNode ].
	^ self visitContent: aCodeNode
]

{ #category : #visiting }
GtLMessageStyler >> visitDocumenterAnnotation: aDocumenterAnnotation [
	"Style only the annotations I support (see GtLAnnotationVisitorSupport).
	Annotations of grammars I do not know (for example gtPictureReference)
	and unknown or malformed annotations (error nodes) stay plain text, instead of stopping the styling."

	| anAnnotation |
	anAnnotation := aDocumenterAnnotation annotation.
	(GtLAnnotationVisitorSupport visitor: self supports: anAnnotation)
		ifFalse: [ ^ aDocumenterAnnotation ].

	^ anAnnotation acceptVisitor: self

]

{ #category : #visiting }
GtLMessageStyler >> visitExampleAnnotation: anExampleAnnotation [
	| anExample |
	self visitAnnotation: anExampleAnnotation.
	self styleName: anExampleAnnotation.
	anExample := self exampleFor: anExampleAnnotation imageObject.
	anExample ifNil: [ ^ self ].
	self styleAutoHidingAnnotation: anExampleAnnotation.
	anExampleAnnotation hasLabel
		ifTrue: [
			self
				styleButton: anExampleAnnotation
				forValuable: (MessageSend receiver: anExample selector: #returnValue)
				defaultLabel: #printString
				withTool: [ GtInspectorTool new
						valuable: (MessageSend receiver: anExample selector: #returnValue) ] ]
		ifFalse: [ self styleExpandingExample: anExampleAnnotation ]
]

{ #category : #generated }
GtLMessageStyler >> visitExternalImageLink: anExternalLink [ 
	| linkText url validLink |

	linkText := self text
		from: anExternalLink startPosition
		to: anExternalLink stopPosition.
	url := anExternalLink url.
	validLink := self isValidLink: url.
	self styleLinkText: linkText valid: validLink.
	self visitExternalLink: anExternalLink.
	self styleAutoHiding: anExternalLink sourceInterval text: linkText.
	anExternalLink url
		ifEmpty: [ self styleFileSelection: anExternalLink text: linkText ]
		ifNotEmpty: [ self styleOpenExternalImage: anExternalLink text: linkText ].

]

{ #category : #generated }
GtLMessageStyler >> visitExternalLabelUrlLink: anExternalLabelUrlLink [
	self visitExternalLink: anExternalLabelUrlLink.
	self styleExternalLink: anExternalLabelUrlLink
]

{ #category : #generated }
GtLMessageStyler >> visitExternalUrlLink: anExternalUrlLink [
	self visitExternalLink: anExternalUrlLink.
	self styleExternalLink: anExternalUrlLink
]

{ #category : #visiting }
GtLMessageStyler >> visitFileReferenceAnnotation: aFileReferenceAnnotation [
	"Show the annotation in the code font with the markup colour.
	Its nodes belong to the gtFileReference grammar, so I do not descend into them."

	(self text
		from: aFileReferenceAnnotation parent startPosition
		to: aFileReferenceAnnotation parent stopPosition)
		defaultFont: self theme editor defaultCodeFont;
		foreground: self theme markup foreground.

	^ aFileReferenceAnnotation
]

{ #category : #visiting }
GtLMessageStyler >> visitGitCommitAnnotation: anAnnotation [
	| commit color attribute label |
	self styleAnnotationWithMarkup: anAnnotation.
	commit := anAnnotation imageObject.
	color := commit
			ifNil: [ self theme link errorColor ]
			ifNotNil: [ self theme markup foreground ].
	{anAnnotation repository.
		anAnnotation commitNode}
		do: [ :eachNode | 
			eachNode
				ifNotNil: [ (self text from: eachNode startPosition to: eachNode stopPosition)
						foreground: color ] ].
	self styleAutoHidingAnnotation: anAnnotation.
	label := anAnnotation hasLabel
			ifTrue: [ anAnnotation label ]
			ifFalse: [ anAnnotation repositoryName asString , '@'
					, (commit
							ifNil: [ anAnnotation commitId ifNil: [ '?' ] ]
							ifNotNil: [ commit shortId ]) ].
	attribute := GtButtonAttribute new
			beAppend;
			stencil: [ | button |
				button := self class
						textLinkButtonPadding: (BlInsets top: 2)
						margin: BlInsets empty
						valid: commit notNil.
				button aptitude defaultFont: button theme editor defaultCodeFont.
				button
					id: (LeTextSnippetAttributeLabelElementId indexed: self nextUniqueId);
					label: label;
					action: [ :aButton | aButton phlow spawnObject: commit ].
				commit
					ifNil: [ button disable ]
					ifNotNil: [ button
							addAptitude: (BrGlamorousWithExplicitContextMenuAptitude new
									handleSubmenu: [ GtGitCommitAnnotationTarget menuItemsForObject: commit hostElement: button ]) ].
				button ].
	self text
		attribute: attribute
		from: anAnnotation parent startPosition
		to: anAnnotation parent stopPosition
]

{ #category : #visiting }
GtLMessageStyler >> visitGitRepositoryAnnotation: anAnnotation [
	| repository nameNode color attribute |
	self styleAnnotationWithMarkup: anAnnotation.
	repository := anAnnotation imageObject.
	nameNode := anAnnotation repository.
	color := repository
			ifNil: [ self theme link errorColor ]
			ifNotNil: [ self theme markup foreground ].
	nameNode
		ifNotNil: [ (self text from: nameNode startPosition to: nameNode stopPosition)
				foreground: color ].
	self styleAutoHidingAnnotation: anAnnotation.
	attribute := GtButtonAttribute new
			beAppend;
			stencil: [ | button |
				button := self class
						textLinkButtonPadding: (BlInsets top: 2)
						margin: BlInsets empty
						valid: repository notNil.
				button aptitude defaultFont: button theme editor defaultCodeFont.
				button
					id: (LeTextSnippetAttributeLabelElementId indexed: self nextUniqueId);
					label: anAnnotation repositoryName;
					action: [ :aButton | aButton phlow spawnTool: (GtGitPhlowTool new repository: repository) ].
				repository
					ifNil: [ button disable ]
					ifNotNil: [ button
							addAptitude: (BrGlamorousWithExplicitContextMenuAptitude new
									handleSubmenu: [ GtGitRepositoryAnnotationTarget
											menuItemsForObject: repository
											hostElement: button ]) ].
				button ].
	self text
		attribute: attribute
		from: anAnnotation parent startPosition
		to: anAnnotation parent stopPosition
]

{ #category : #generated }
GtLMessageStyler >> visitHeader: aHeader [
	self styleHeader: aHeader.
	^ self visitContent: aHeader
]

{ #category : #generated }
GtLMessageStyler >> visitInlineCode: aCodeNode [
	| source size |
	source := aCodeNode code source.
	size := (source at: 2) = $` ifTrue: [ 2 ] ifFalse: [ 1 ].
	(self text from: aCodeNode startPosition to: aCodeNode stopPosition)
		glamorousCodeFontAndSmallSize;
		highlight: self theme markup background.
	(self
		styleInlineReferencesIn: (source copyFrom: size + 1 to: source size - size)
		startingAt: aCodeNode startPosition + size
		buttonAfter: aCodeNode stopPosition)
		ifTrue: [ self styleAutoHidingFrom: aCodeNode startPosition to: aCodeNode stopPosition ]
		ifFalse: [ self
				styleAutoHiding: (aCodeNode startPosition
						to: aCodeNode startPosition + size - 1)
				and: (aCodeNode stopPosition - size + 1 to: aCodeNode stopPosition)
				whenOutside: aCodeNode sourceInterval ].
	^ self visitContent: aCodeNode
]

{ #category : #accessing }
GtLMessageStyler >> visitItalic: anItalicNode [
	self styleItalic: anItalicNode.
	^ self visitContent: anItalicNode
]

{ #category : #accessing }
GtLMessageStyler >> visitMethodAnnotation: aMethodAnnotation [
	self visitAnnotation: aMethodAnnotation.
	self styleAutoHidingAnnotation: aMethodAnnotation.
	self styleName: aMethodAnnotation.
	self
		styleButton: aMethodAnnotation
		withTool: [ GtMethodCoderTool compiledMethod: aMethodAnnotation imageObject ].
	self
		styleExpandingObject: aMethodAnnotation
		withDefault: LepiterConstants defaultMethodShowSelector
]

{ #category : #visiting }
GtLMessageStyler >> visitObjectReferenceAnnotation: anObjectAnnotation [
	| uuid storedObject object isValid aLinkColor adapter |
	uuid := anObjectAnnotation uuid.
	self
		storedRegistryObjectForId: uuid
		ifPresent: [ :aStoredObject | 
			isValid := true.
			storedObject := aStoredObject.
			object := aStoredObject storedValue ]
		ifAbsent: [ isValid := false.
			storedObject := nil.
			object := nil ].

	aLinkColor := isValid
			ifTrue: [ self theme markup foreground ]
			ifFalse: [ self theme link errorColor ].
	(self text
		from: anObjectAnnotation parent startPosition
		to: anObjectAnnotation parent stopPosition) foreground: aLinkColor.
	uuid ifNotNil: [ self styleAutoHidingAnnotation: anObjectAnnotation ].
	adapter := GtLObjectReferenceAnnotationAdapter
			annotation: anObjectAnnotation
			object: object.
	adapter storedObject: storedObject.
	self styleButton: adapter withTool: [ GtInspectorTool forObject: storedObject ].
	isValid
		ifTrue: [ self
				styleExpandingObject: adapter
				withDefault: LepiterConstants defaultShowSelector ]
]

{ #category : #accessing }
GtLMessageStyler >> visitPackageAnnotation: aMethodAnnotation [
	self visitAnnotation: aMethodAnnotation.
	self styleAutoHidingAnnotation: aMethodAnnotation.
	self styleName: aMethodAnnotation.
	self
		styleButton: aMethodAnnotation
		withTool: [ GtPackageCoderTool package: aMethodAnnotation imageObject ].
	self
		styleExpandingObject: aMethodAnnotation
		withDefault: LepiterConstants defaultPackageShowSelector
]

{ #category : #visiting }
GtLMessageStyler >> visitPageAnnotation: aPageAnnotation [
	| page label attribute anId |
	self visitAnnotation: aPageAnnotation.
	page := self pageForAnnotation: aPageAnnotation.
	label := aPageAnnotation isLinkByLabel
			ifTrue: [ aPageAnnotation labelName ]
			ifFalse: [ page
					ifNotNil: [ page title ]
					ifNil: [ aPageAnnotation pageName
							ifEmpty: [ aPageAnnotation pageUidString ifNil: [ '' ] ] ] ].
	label ifEmpty: [ ^ self ].
	self styleAutoHidingAnnotation: aPageAnnotation.
	anId := LeTextSnippetAttributeLabelElementId indexed: self nextUniqueId.
	attribute := GtButtonAttribute new
			beAppend;
			stencil: [ | button |
				button := self class
						textLinkButtonPadding: (BlInsets top: 2)
						margin: BlInsets empty
						valid: page isNotNil.
				button
					id: anId;
					"beSmallSize;"
					label: label;
					enabled: page isNotNil.
				page
					ifNotNil: [ button
							action: [ :aButton | aButton phlow spawnTool: (LePagePhlowTool page: page) ] ].
				button ].
	self text
		attribute: attribute
		from: aPageAnnotation parent startPosition
		to: aPageAnnotation parent stopPosition.
	self
		styleExpandingObject: aPageAnnotation
		for: page
		withDefault: #gtLiveFor:
]

{ #category : #accessing }
GtLMessageStyler >> visitPragmaAnnotation: aPragmaAnnotation [
"	self visitAnnotation: aPragmaAnnotation.
"	self styleName: aPragmaAnnotation.
	self styleAutoHidingAnnotation: aPragmaAnnotation.
	self
		styleButton: aPragmaAnnotation
		withTool: [ GtInspectorTool
				forObject: (GtPragmaType new keyword: aPragmaAnnotation pragmaName asSymbol) ].
	"self
		styleExpandingObject: aPragmaAnnotation
		withDefault: LepiterConstants defaultClassShowSelector"
]

{ #category : #visiting }
GtLMessageStyler >> visitSymbolAnnotation: aSymbolAnnotation [
	"Style gtSymbol annotations like LeSymbolAnnotationStyler>>#visitSymbolAnnotation: does in Lepiter snippets:
	the markup colour, and a #symbol button that spawns the references of the symbol.
	The annotation text is hidden while the cursor is outside, if the symbol exists."

	(self text
		from: aSymbolAnnotation parent startPosition
		to: aSymbolAnnotation parent stopPosition)
		foreground: self theme markup foreground.

	(aSymbolAnnotation hasSymbolNameSpecified and: [ aSymbolAnnotation isDefined ])
		ifTrue: [ self styleAutoHidingAnnotation: aSymbolAnnotation ].
	self styleSymbolButton: aSymbolAnnotation.

	^ aSymbolAnnotation
]

{ #category : #visiting }
GtLMessageStyler >> visitTable: aTable [
	"Keep editable Markdown and append a native columned-list preview.
	Style inline cell nodes only in the preview's local text coordinates."

	| sourceText |
	sourceText := text from: aTable startPosition to: aTable stopPosition.
	sourceText defaultFont: self theme editor defaultCodeFont.
	self styleAutoHiding: aTable sourceInterval text: sourceText.
	(text from: aTable stopPosition to: aTable stopPosition)
		attribute: (BrTextAdornmentDynamicAttribute new
				beAppend;
				stencil: [ self tableElementFor: aTable ]).
	^ aTable
]
