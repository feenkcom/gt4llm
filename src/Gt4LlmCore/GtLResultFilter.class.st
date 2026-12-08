"
I am the filter of a paginated tool, as its page builder applies it. I am abstract: subclasses, such as {{gtClass:GtLAgentFilter}}, describe what they choose; an agent filter is made from the filter argument by its specification ({{gtClass:GtLAgentFilterSpecification}}), which Magritte reads from JSON and which answers the errors.

Every page repeats me as normalized JSON ({{gtMethod:GtLResultFilter>>#jsonObject}}); my words form ({{gtMethod:GtLResultFilter>>#echoString}}) is for print strings, views and the summary of an iterator.
"
Class {
	#name : #GtLResultFilter,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Pagination'
}

{ #category : #printing }
GtLResultFilter >> echoString [
	"Me in words, for the pages"

	^ 'none'
]

{ #category : #converting }
GtLResultFilter >> jsonObject [
	"Me as normalized JSON, for the pages; nil when I filter nothing"

	^ nil
]

{ #category : #printing }
GtLResultFilter >> printOn: aStream [
	aStream
		nextPutAll: 'Filter (';
		nextPutAll: self echoString;
		nextPut: $)
]
