"
I show how GtLLepiterStoredContentExporter exports Lepiter content as it is stored, and how this differs from GtLLepiterContentExporter.
"
Class {
	#name : #GtLLepiterStoredContentExporterExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples'
}

{ #category : #examples }
GtLLepiterStoredContentExporterExamples >> childSnippetsAreExportedAfterTheirParent [
	<gtExample>
	<return: #ByteString>
	| aPage aParent result |
	aPage := LePage named: 'Nested content'.
	aParent := LeTextSnippet string: 'Parent'.
	aPage addSnippet: aParent.
	aParent
		addFirstSnippet: (LeTextSnippet string: 'Child with {{gtClass:Object}}').
	result := (GtLLepiterStoredContentExporter new)
				page: aPage;
				export.
	self assert: result
		equals: 'Parent' , String lf , String lf , 'Child with {{gtClass:Object}}'
				, String lf , String lf
				, String lf , String lf.
	^result
]

{ #category : #examples }
GtLLepiterStoredContentExporterExamples >> codeSnippetIsExportedAsByTheContentExporter [
	<gtExample>
	<return: #ByteString>
	| aPage result |
	aPage := LePage named: 'Code content'.
	aPage addSnippet: (LePharoSnippet code: '3 + 4').
	result := (GtLLepiterStoredContentExporter new)
				page: aPage;
				export.
	self assert: result
		equals: ((GtLLepiterContentExporter new)
				page: aPage;
				export).
	self assert: (result beginsWith: '```pharo').
	self assert: (result includesSubstring: '3 + 4').
	^result
]

{ #category : #examples }
GtLLepiterStoredContentExporterExamples >> contentExporterExpandsWhatIsExportedAsStored [
	<gtExample>
	<return: #ByteString>
	| result |
	result := (GtLLepiterContentExporter new)
				startHeaderLevel: 2;
				page: self pageWithAnnotationsAndHeader;
				export.
	self assert: (result beginsWith: '### Title').
	self assert: (result includesSubstring: 'printStringLimitedTo:').
	self assert: (result includesSubstring: '{{gtMethod:') not.
	^result
]

{ #category : #examples }
GtLLepiterStoredContentExporterExamples >> exampleSnippetIsExportedAsItsAnnotation [
	<gtExample>
	<return: #ByteString>
	| aSnippet result |
	aSnippet := (LeExampleSnippet empty)
				exampleBehaviorName: #GtLLepiterContentExporterExamples;
				exampleSelector: #exportOnWithoutContent;
				yourself.
	result := (GtLLepiterStoredContentExporter new)
				content: aSnippet;
				export.
	self assert: result
		equals: '{{gtExample:GtLLepiterContentExporterExamples >> #exportOnWithoutContent}}'.
	^result
]

{ #category : #examples }
GtLLepiterStoredContentExporterExamples >> pageWithAnnotationsAndHeader [
	<gtExample>
	<return: #LePage>
	| aPage |
	aPage := LePage named: 'Stored content'.
	aPage addSnippet: (LeTextSnippet
				string: '# Title
See {{gtMethod:Object>>printString|expanded}} and {{gtClass:Object}}.').
	^aPage
]

{ #category : #examples }
GtLLepiterStoredContentExporterExamples >> textSnippetIsExportedAsStored [
	<gtExample>
	<return: #ByteString>
	| aPage result |
	aPage := self pageWithAnnotationsAndHeader.
	result := (GtLLepiterStoredContentExporter new)
				startHeaderLevel: 2;
				page: aPage;
				export.
	self assert: result
		equals: aPage children first string , String lf , String lf.
	^result
]
