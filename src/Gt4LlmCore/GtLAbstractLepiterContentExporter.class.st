"
I am the abstract exporter of Lepiter pages and snippets to markdown text.
I write every snippet type; my subclasses decide how text snippets and example snippets are written.
I write the snippets in reading order, a parent before its children, with one blank line between two of them at any depth and none after the last ({{gtMethod:GtLAbstractLepiterContentExporter>>#visitInReadingOrder:}}), so a page whose snippets are nested reads as one markdown document; pages given one by one are separated the same way, once, and an empty page adds nothing.
Add the content with page: or content:, then send export, or exportOn: with a stream.
"
Class {
	#name : #GtLAbstractLepiterContentExporter,
	#superclass : #Object,
	#instVars : [
		'stream',
		'strictMode',
		'startHeaderLevel',
		'toExport',
		'level',
		'errorPages',
		'separatorIsDue'
	],
	#category : #'Gt4LlmCore-Exporter'
}

{ #category : #testing }
GtLAbstractLepiterContentExporter class >> isAbstract [
	^self name = #GtLAbstractLepiterContentExporter
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> childrenOf: aContent [
	toExport addAll: aContent children
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> codeSnippet: aString labelled: aName [
	stream
		nextPutAll: '```' , aName
				, '
' , (aString ifNil: [ '' ])
				, '
```'
]

{ #category : #accessing }
GtLAbstractLepiterContentExporter >> content: aLepiterContent [
	toExport add: aLepiterContent
]

{ #category : #accessing }
GtLAbstractLepiterContentExporter >> errorPages [
	^ errorPages ifNil: [ errorPages := OrderedCollection new ].
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> export [
	| aStream |
	aStream := WriteStream on: ''.
	self exportOn: aStream.
	^ aStream contents
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> exportOn: aStream [
	stream := aStream.
	level := 0.
	separatorIsDue := false.
	toExport
		do: [ :each | 
			[ self visitInReadingOrder: each ]
				on: Error
				do: [ :ex | 
					strictMode
						ifTrue: [ ex pass ]
						ifFalse: [ self errorPages add: each -> ex freeze ] ] ]
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> heading: aString level: anInteger [
	^ ('#' repeat: anInteger) , ' ' , aString
]

{ #category : #private }
GtLAbstractLepiterContentExporter >> imageDestinationFrom: anUrlStringOrNil [
	"Return the URL as the destination of a markdown image between angle brackets, which allow spaces and parentheses: the angle brackets of the URL are percent-encoded"

	^ ((anUrlStringOrNil ifNil: [ '' ]) asString trimBoth
		copyReplaceAll: '<'
		with: '%3C') copyReplaceAll: '>' with: '%3E'
]

{ #category : #private }
GtLAbstractLepiterContentExporter >> imageLabelFrom: aCaptionOrNil [
	"Return the caption as the label of a markdown image: on one line, with the backslashes and brackets that would end the label escaped"

	| aLabel |
	aLabel := (aCaptionOrNil ifNil: [ '' ]) asString trimBoth.
	#('\' '[' ']')
		do: [ :each | aLabel := aLabel copyReplaceAll: each with: '\' , each ].
	^ ' ' join: aLabel lines
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> indent: aString [
	^ aString"
	level = 0 ifTrue: [ ^ aString ].
	^ ('    ' repeat: level) , '- ' , aString"
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> initialize [
	super initialize.
	toExport := OrderedCollection new.
	startHeaderLevel := 1.
	strictMode := true.
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> linebreaks [
	stream
		nextPut: Character linefeed;
		nextPut: Character linefeed
]

{ #category : #accessing }
GtLAbstractLepiterContentExporter >> page: aLepiterContent [
	toExport add: aLepiterContent
]

{ #category : #accessing }
GtLAbstractLepiterContentExporter >> startHeaderLevel [
	^ startHeaderLevel
]

{ #category : #accessing }
GtLAbstractLepiterContentExporter >> startHeaderLevel: anObject [
	startHeaderLevel := anObject
]

{ #category : #accessing }
GtLAbstractLepiterContentExporter >> strictMode [
	^ strictMode
]

{ #category : #accessing }
GtLAbstractLepiterContentExporter >> strictMode: anObject [
	strictMode := anObject
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visit: each [
	"we use it to preserve the pattern we use throughout GT"
	^ each acceptVisitor: self
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitBlockQuoteSnippet: aTextualSnippet [
	self codeSnippet: aTextualSnippet text asString labelled: ''.

	self visitChildren: aTextualSnippet
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitChangesSnippet: aLeChangesSnippet [
	self codeSnippet: aLeChangesSnippet contentAsString labelled: 'changes'.

	self visitChildren: aLeChangesSnippet
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitChildren: aSnippet [
	"Called once the snippet's own content is written: its children follow it after a separator, as any next snippet does."

	separatorIsDue := true.
	level := level + 1.
	aSnippet childrenDo: [ :aChild | self visitInReadingOrder: aChild ].
	level := level - 1
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitElementSnippet: aLeElementSnippet [
	self codeSnippet: aLeElementSnippet code labelled: 'element'.

	self visitChildren: aLeElementSnippet
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitExampleSnippet: aLeExampleSnippet [
	^self subclassResponsibility
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitGQLSnippet: aGtGQLSnippet [
	self codeSnippet: aGtGQLSnippet contentAsString labelled: 'graphql'.

	self visitChildren: aGtGQLSnippet
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitGemStoneSnippet: aLeGemStoneSnippet [ 
	self codeSnippet: aLeGemStoneSnippet code labelled: 'gemstone'.

	self visitChildren: aLeGemStoneSnippet
]

{ #category : #visiting }
GtLAbstractLepiterContentExporter >> visitInReadingOrder: aContent [
	"One separator between two snippets, whatever their depth, and none before the first or after the last: a nested page reads as one markdown document. A page is no snippet: it adds no separator of its own, so pages given one by one are separated once, and an empty page not at all."

	aContent isPage ifTrue: [ ^ aContent acceptVisitor: self ].
	separatorIsDue ifTrue: [ self linebreaks ].
	aContent acceptVisitor: self.
	separatorIsDue := true
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitJavaScriptSnippet: aLeJavaScriptSnippet [
	self codeSnippet: aLeJavaScriptSnippet code labelled: 'javascript'.

	self visitChildren: aLeJavaScriptSnippet
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitLlmChatMessageSnippet: aChatMessageSnippet [

	stream nextPutAll: aChatMessageSnippet contentAsString.
	self visitChildren: aChatMessageSnippet.
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitPage: aLePage [
	"stream nextPutAll: (self heading: aLePage title level: startHeaderLevel).

	self linebreaks.
"

	aLePage childrenDo: [ :aChild | self visitInReadingOrder: aChild ]
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitPharoLinkSnippet: aLePharoLinkSnippet [ 
	self codeSnippet: aLePharoLinkSnippet code labelled: 'remote-pharo'.

	self visitChildren: aLePharoLinkSnippet
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitPharoRewriteSnippet: aLePharoRewriteSnippet [
	self
		codeSnippet: aLePharoRewriteSnippet contentAsString
		labelled: 'pharo-rewrite'.

	self visitChildren: aLePharoRewriteSnippet
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitPharoSnippet: aLePharoSnippet [
	self codeSnippet: aLePharoSnippet code labelled: 'pharo'.

	self visitChildren: aLePharoSnippet
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitPictureSnippet: aLePictureSnippet [
	"Write the picture as a markdown image with its caption as the label, as LeMarkdownVisitor does, but keep the URL of the snippet: nothing is downloaded or exported"

	stream
		nextPutAll: '![';
		nextPutAll: (self imageLabelFrom: aLePictureSnippet caption);
		nextPutAll: '](<';
		nextPutAll: (self imageDestinationFrom: aLePictureSnippet urlString);
		nextPutAll: '>)'.
	self visitChildren: aLePictureSnippet
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitPythonSnippet: aLePythonSnippet [ 
	self codeSnippet: aLePythonSnippet code labelled: 'python'.

	self visitChildren: aLePythonSnippet
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitSnippet: aSnippet [
	stream nextPutAll: aSnippet contentAsString.

	self visitChildren: aSnippet
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitTextSnippet: aLeTextSnippet [
	^self subclassResponsibility
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitTextualSnippet: aTextualSnippet [
	stream nextPutAll: aTextualSnippet text.

	self visitChildren: aTextualSnippet
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitUnknownSnippet: aLeUnknownSnippet [ 
	self codeSnippet: aLeUnknownSnippet jsonString labelled: 'unknown'.

	self visitChildren: aLeUnknownSnippet
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitWardleyMapSnippet: aLeWardleyMapSnippet [
	self
		codeSnippet: aLeWardleyMapSnippet wardleyMap asWardleyMapScript
		labelled: 'wardley-map'.

	self visitChildren: aLeWardleyMapSnippet
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitWordSnippet: aLeWordSnippet [
	| explanation |
	explanation := aLeWordSnippet explanation.
	stream
		nextPutAll: '**' , explanation word , '**';
		nextPut: Character linefeed.
	explanation meanings
		do: [ :aMeaning | 
			stream
				nextPutAll: '*' , aMeaning partOfSpeech , '*';
				nextPut: Character linefeed.
			aMeaning definitions
				do: [ :aDefinition | 
					stream
						nextPutAll: aDefinition definition;
						nextPut: Character linefeed.
					aDefinition exampleSentence
						ifNotNil: [ :aSentence | 
							stream
								nextPutAll: '*' , aSentence , '*';
								nextPut: Character linefeed ] ] ]
]

{ #category : #'as yet unclassified' }
GtLAbstractLepiterContentExporter >> visitYoutubeReferenceSnippet: aLeYoutubeReferenceSnippet [
	stream
		nextPutAll: '[youtube link](' , aLeYoutubeReferenceSnippet urlString , ')'.

	self visitChildren: aLeYoutubeReferenceSnippet
]
