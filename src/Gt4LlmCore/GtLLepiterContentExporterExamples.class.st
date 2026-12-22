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
		equals: 'First paragraph' , String lf , String lf , 'Second paragraph' , String lf
				, String lf.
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
