"
I export Lepiter pages and snippets to markdown for LLMs.
I expand the annotations of text snippets, such as `{{gtMethod:...}}` and `{{gtClass:...}}`, into the code they refer to, and inline the source of example snippets, so I read the current code of the image.
I need text snippets that were parsed, as loaded pages are.
"
Class {
	#name : #GtLLepiterContentExporter,
	#superclass : #GtLAbstractLepiterContentExporter,
	#category : #'Gt4LlmCore-Exporter'
}

{ #category : #'as yet unclassified' }
GtLLepiterContentExporter >> visitExampleSnippet: aLeExampleSnippet [
	self
		codeSnippet: (aLeExampleSnippet exampleMethod
				ifNil: [ aLeExampleSnippet contentAsString ]
				ifNotNil: [ aLeExampleSnippet inlinedSnippetSource ])
		labelled: 'pharo'.

	self visitChildren: aLeExampleSnippet
]

{ #category : #'as yet unclassified' }
GtLLepiterContentExporter >> visitTextSnippet: aLeTextSnippet [
	stream nextPutAll: ([ GtLTextSnippetExporter new
		startHeaderLevel: startHeaderLevel;
		exportAst: aLeTextSnippet ast ]
			on: Error
			do: [ :ex |
				strictMode ifTrue:
					[ ex pass ]
				ifFalse:
					[ aLeTextSnippet contentAsString ] ]).

	self visitChildren: aLeTextSnippet
]
