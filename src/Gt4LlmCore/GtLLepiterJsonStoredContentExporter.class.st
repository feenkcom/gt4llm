"
I export a Lepiter page from its stored JSON, with the same result as GtLLepiterStoredContentExporter on the loaded page, but faster.
I write text, Pharo and GemStone snippets straight from the JSON, without creating Lepiter objects, parsing their text or building their coders; every other snippet is loaded with LeJsonV4 and written by GtLLepiterStoredContentExporter.
Set the JSON with pageJson:, then send export, or exportOn: with a stream.
"
Class {
	#name : #GtLLepiterJsonStoredContentExporter,
	#superclass : #Object,
	#instVars : [
		'stream',
		'pageJson',
		'codeSnippetLabels',
		'separatorIsDue'
	],
	#category : #'Gt4LlmCore-Exporter'
}

{ #category : #exporting }
GtLLepiterJsonStoredContentExporter >> export [
	| aStream |
	aStream := WriteStream on: ''.
	self exportOn: aStream.
	^aStream contents
]

{ #category : #exporting }
GtLLepiterJsonStoredContentExporter >> exportOn: aStream [
	stream := aStream.
	separatorIsDue := false.
	self writeChildrenOf: (NeoJSONReader fromString: pageJson)
]

{ #category : #initialization }
GtLLepiterJsonStoredContentExporter >> initialize [
	super initialize.
	codeSnippetLabels := (Dictionary new)
				at: LePharoSnippet leJsonV4Name put: 'pharo';
				at: LeGemStoneSnippet leJsonV4Name put: 'gemstone';
				yourself
]

{ #category : #private }
GtLLepiterJsonStoredContentExporter >> linebreaks [
	stream
		nextPut: Character linefeed;
		nextPut: Character linefeed
]

{ #category : #accessing }
GtLLepiterJsonStoredContentExporter >> pageJson: aString [
	pageJson := aString
]

{ #category : #private }
GtLLepiterJsonStoredContentExporter >> writeChildrenAfterParent: aDictionary [
	separatorIsDue := true.
	self writeChildrenOf: aDictionary
]

{ #category : #private }
GtLLepiterJsonStoredContentExporter >> writeChildrenOf: aDictionary [
	"One separator between two snippets, whatever their depth, as GtLAbstractLepiterContentExporter>>#visitInReadingOrder: writes them."

	((aDictionary at: 'children') at: 'items')
		do: [ :each | 
			separatorIsDue ifTrue: [ self linebreaks ].
			self writeSnippet: each.
			separatorIsDue := true ]
]

{ #category : #private }
GtLLepiterJsonStoredContentExporter >> writeCodeSnippet: aDictionary labelled: aLabel [
	stream
		nextPutAll: '```' , aLabel;
		cr;
		nextPutAll: (aDictionary at: 'code' ifAbsent: ['']);
		cr;
		nextPutAll: '```'.
	self writeChildrenAfterParent: aDictionary
]

{ #category : #private }
GtLLepiterJsonStoredContentExporter >> writeOtherSnippet: aDictionary [
	(GtLLepiterStoredContentExporter new)
		content: (LeJsonV4 uniqueInstance
					deserialize: (NeoJSONWriter toString: aDictionary) readStream);
		exportOn: stream
]

{ #category : #private }
GtLLepiterJsonStoredContentExporter >> writeSnippet: aDictionary [
	| aType |
	aType := aDictionary at: '__type'.
	aType = LeTextSnippet leJsonV4Name
		ifTrue: [^self writeTextSnippet: aDictionary].
	codeSnippetLabels
		at: aType
		ifPresent: [:aLabel | self writeCodeSnippet: aDictionary labelled: aLabel]
		ifAbsent: [self writeOtherSnippet: aDictionary]
]

{ #category : #private }
GtLLepiterJsonStoredContentExporter >> writeTextSnippet: aDictionary [
	stream nextPutAll: (aDictionary at: 'string' ifAbsent: ['']).
	self writeChildrenAfterParent: aDictionary
]
