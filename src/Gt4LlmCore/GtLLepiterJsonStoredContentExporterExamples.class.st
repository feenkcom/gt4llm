"
I show that GtLLepiterJsonStoredContentExporter exports a page from its JSON exactly as GtLLepiterStoredContentExporter exports the page loaded from the same JSON.
everyPageOfTheGlamorousToolkitBookIsExportedAsByTheStoredContentExporter compares the two on every page of the Glamorous Toolkit Book.
everyPageIsExportedAsByTheStoredContentExporter compares them on every page of every database of the image; it takes longer and is not run as a test.
"
Class {
	#name : #GtLLepiterJsonStoredContentExporterExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples'
}

{ #category : #private }
GtLLepiterJsonStoredContentExporterExamples >> assertEveryPageIsExportedAsByTheStoredContentExporterIn: aCollectionOfDatabases [
	| comparedPages differentPages |
	comparedPages := OrderedCollection new.
	differentPages := OrderedCollection new.
	aCollectionOfDatabases do: 
			[:aDatabase |
			aDatabase pagesDo: 
					[:aPage |
					| aJsonString |
					aJsonString := LeJsonV4 uniqueInstance serialize: aPage.
					comparedPages add: aPage.
					(self jsonExportOf: aJsonString) = (self storedExportOf: aJsonString)
						ifFalse: [differentPages add: aPage]]].
	self assert: comparedPages notEmpty.
	self assert: differentPages isEmpty.
	^comparedPages
]

{ #category : #examples }
GtLLepiterJsonStoredContentExporterExamples >> everyPageIsExportedAsByTheStoredContentExporter [
	<gtExample>
	<noTest>
	<return: #OrderedCollection>
	^self
		assertEveryPageIsExportedAsByTheStoredContentExporterIn: LeDatabasesRegistry
				defaultLogicalDatabase databases
]

{ #category : #examples }
GtLLepiterJsonStoredContentExporterExamples >> everyPageOfTheGlamorousToolkitBookIsExportedAsByTheStoredContentExporter [
	<gtExample>
	<return: #OrderedCollection>
	^self assertEveryPageIsExportedAsByTheStoredContentExporterIn: 
			{LeDatabase databaseNamed: 'Glamorous Toolkit Book'}
]

{ #category : #private }
GtLLepiterJsonStoredContentExporterExamples >> jsonExportOf: aJsonString [
	^
	[(GtLLepiterJsonStoredContentExporter new)
		pageJson: aJsonString;
		export]
			on: Error
			do: [:anError | anError class name]
]

{ #category : #examples }
GtLLepiterJsonStoredContentExporterExamples >> pageWithEveryKindOfSnippet [
	<gtExample>
	<return: #LePage>
	| aPage aParent aPharoSnippet |
	aPage := LePage named: 'Every kind of snippet'.
	aParent := LeTextSnippet
				string: '# Title
See {{gtMethod:Object>>printString|expanded}}.'.
	aPage addSnippet: aParent.
	aParent addFirstSnippet: (LeTextSnippet string: 'Nested text').
	aPharoSnippet := LePharoSnippet code: '3 + 4'.
	aPage addSnippet: aPharoSnippet.
	aPharoSnippet addFirstSnippet: (LeTextSnippet string: 'Text under code').
	aPage addSnippet: (LeGemStoneSnippet code: 'System session').
	aPage addSnippet: ((LeExampleSnippet empty)
				exampleBehaviorName: #GtLLepiterContentExporterExamples;
				exampleSelector: #exportOnWithoutContent;
				yourself).
	aPage addSnippet: ((LePictureSnippet new)
				urlString: 'https://example.com/picture.png';
				caption: 'A picture';
				yourself).
	^aPage
]

{ #category : #examples }
GtLLepiterJsonStoredContentExporterExamples >> pageWithEveryKindOfSnippetIsExportedAsByTheStoredContentExporter [
	<gtExample>
	<return: #ByteString>
	| aJsonString result |
	aJsonString := LeJsonV4 uniqueInstance
				serialize: self pageWithEveryKindOfSnippet.
	result := (GtLLepiterJsonStoredContentExporter new)
				pageJson: aJsonString;
				export.
	self assert: result equals: (self storedExportOf: aJsonString).
	self assert: (result
				includesSubstring: '{{gtMethod:Object>>printString|expanded}}').
	self assert: (result includesSubstring: 'Nested text').
	self assert: (result includesSubstring: '```pharo').
	self assert: (result includesSubstring: 'Text under code').
	self assert: (result includesSubstring: '```gemstone').
	self assert: (result
				includesSubstring: '{{gtExample:GtLLepiterContentExporterExamples >> #exportOnWithoutContent}}').
	self assert: (result
				includesSubstring: '![A picture](<https://example.com/picture.png>)').
	^result
]

{ #category : #private }
GtLLepiterJsonStoredContentExporterExamples >> storedExportOf: aJsonString [
	^
	[(GtLLepiterStoredContentExporter new)
		page: (LeJsonV4 uniqueInstance deserialize: aJsonString readStream);
		export]
			on: Error
			do: [:anError | anError class name]
]
