"
I export Lepiter pages and snippets as they are stored, without reading the code of the image.
I write text snippets with their annotations unexpanded and their headers at their own level, and example snippets as their `{{gtExample:...}}` annotation; the other snippets are written as GtLLepiterContentExporter writes them.
Use me to detect changes in the content of a page, for example to compare two versions of it.
"
Class {
	#name : #GtLLepiterStoredContentExporter,
	#superclass : #GtLAbstractLepiterContentExporter,
	#category : #'Gt4LlmCore-Exporter'
}

{ #category : #'as yet unclassified' }
GtLLepiterStoredContentExporter >> visitExampleSnippet: aLeExampleSnippet [
	stream nextPutAll: aLeExampleSnippet contentAsString.
	self visitChildren: aLeExampleSnippet
]

{ #category : #'as yet unclassified' }
GtLLepiterStoredContentExporter >> visitTextSnippet: aLeTextSnippet [
	stream nextPutAll: aLeTextSnippet string.
	self visitChildren: aLeTextSnippet
]
