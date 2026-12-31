Class {
	#name : #GtLLepiterContentExporterExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples'
}

{ #category : #examples }
GtLLepiterContentExporterExamples >> exportOnExistingStream [
	<gtExample>
	| exporter stream |
	exporter := GtLLepiterContentExporter new
			content: (LeTextSnippet string: 'Exported text');
			yourself.
	stream := WriteStream on: ''.
	stream nextPutAll: 'Prefix: '.
	exporter exportOn: stream.
	self assert: stream contents equals: 'Prefix: Exported text'.
	stream nextPutAll: ' suffix'.
	self assert: stream contents equals: 'Prefix: Exported text suffix'.
	^ stream
]

{ #category : #examples }
GtLLepiterContentExporterExamples >> exportOnMatchesExport [
	<gtExample>
	| page exporter stream expected |
	page := LePage named: 'Export example'.
	page addSnippet: (LeTextSnippet string: 'First paragraph').
	page addSnippet: (LeTextSnippet string: 'Second paragraph').
	exporter := GtLLepiterContentExporter new
			page: page;
			yourself.
	expected := exporter export.
	self
		assert: expected
		equals: 'First paragraph' , String lf , String lf , 'Second paragraph'.
	stream := WriteStream on: ''.
	exporter exportOn: stream.
	self assert: stream contents equals: expected.
	^ stream
]

{ #category : #examples }
GtLLepiterContentExporterExamples >> exportOnWithoutContent [
	<gtExample>
	| exporter stream |
	exporter := GtLLepiterContentExporter new.
	stream := WriteStream on: ''.
	stream nextPutAll: 'Unchanged'.
	exporter exportOn: stream.
	self assert: stream contents equals: 'Unchanged'.
	self assert: exporter export equals: ''.
	^ stream
]

{ #category : #examples }
GtLLepiterContentExporterExamples >> nestedSnippetsAreSeparatedOnceAtAnyDepth [
	"Children follow their parent, and the snippet after a nested section follows its last child, after one blank line each: no blank lines pile up at the end of a section, and none trail the last snippet"

	<gtExample>
	<return: #ByteString>
	| page rules waiting result |
	page := LePage named: 'Nested example'.
	page addSnippet: (LeTextSnippet string: 'Introduction').
	rules := page addSnippet: (LeTextSnippet string: '# Rules').
	rules addSnippet: (LeTextSnippet string: 'Ask first').
	waiting := rules addSnippet: (LeTextSnippet string: '## Waiting').
	waiting addSnippet: (LePharoSnippet code: '1 + 2').
	page addSnippet: (LeTextSnippet string: '# More').
	result := (GtLLepiterContentExporter new
			startHeaderLevel: 0;
			page: page;
			export) withUnixLineEndings.
	self
		assert: result
		equals: (String lf
				join: #('Introduction' '' '# Rules' '' 'Ask first' '' '## Waiting' '' '```pharo' '1 + 2' '```' '' '# More')).
	^ result
]

{ #category : #examples }
GtLLepiterContentExporterExamples >> pagesGivenOneByOneAreSeparatedOnce [
	"Pages given one by one are separated as their snippets are, once, and an empty page adds no separator, before, between or after them"

	<gtExample>
	<return: #ByteString>
	| first empty second result |
	first := LePage named: 'First'.
	first addSnippet: (LeTextSnippet string: 'A').
	(first addSnippet: (LeTextSnippet string: 'B'))
		addSnippet: (LeTextSnippet string: 'B1').
	empty := LePage named: 'Empty'.
	second := LePage named: 'Second'.
	second addSnippet: (LeTextSnippet string: 'C').
	result := GtLLepiterContentExporter new
			page: empty;
			page: first;
			page: empty;
			page: second;
			page: empty;
			export.
	self assert: result equals: (String lf join: #('A' '' 'B' '' 'B1' '' 'C')).
	^ result
]

{ #category : #examples }
GtLLepiterContentExporterExamples >> snippetsGivenAsContentAreSeparated [
	"Snippets given one by one with content: are separated as the snippets of a page are"

	<gtExample>
	<return: #ByteString>
	| result |
	result := GtLLepiterContentExporter new
			content: (LeTextSnippet string: 'One');
			content: (LeTextSnippet string: 'Two');
			export.
	self assert: result equals: 'One' , String lf , String lf , 'Two'.
	^ result
]
