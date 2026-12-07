"
I describe a filter whose class we do not describe with Magritte, such as a GT search filter: I am given the descriptions of its parameters, a block that makes the filter from their values (#creator:) and, optionally, one that says why the filter cannot be used (#problem:). The accessors of the descriptions must read the values from the filter. An example: {{gtMethod:GtLPaginationIteratorExamples>>#pluggableDescriptorDescribesAFilterWeDoNotOwn}}.
"
Class {
	#name : #GtLPluggableSearchFilterDescriptor,
	#superclass : #GtLSearchFilterDescriptor,
	#instVars : [
		'parameterDescriptions',
		'creator',
		'problemBlock'
	],
	#category : #'Gt4LlmCore-Filters'
}

{ #category : #'instance creation' }
GtLPluggableSearchFilterDescriptor class >> type: aType comment: aComment parameters: someDescriptions creator: aBlock [
	"aBlock answers the filter for a dictionary of the parameter values, defaults included. The accessors of someDescriptions read the values back from that filter, for the pages"

	^ self new
		type: aType;
		comment: aComment;
		parameterDescriptions: someDescriptions;
		creator: aBlock;
		yourself
]

{ #category : #accessing }
GtLPluggableSearchFilterDescriptor >> creator: aBlock [
	creator := aBlock
]

{ #category : #reading }
GtLPluggableSearchFilterDescriptor >> filterFor: aDictionary [
	^ creator value: aDictionary
]

{ #category : #accessing }
GtLPluggableSearchFilterDescriptor >> parameterDescriptions [
	^ parameterDescriptions ifNil: [ #() ]
]

{ #category : #accessing }
GtLPluggableSearchFilterDescriptor >> parameterDescriptions: someDescriptions [
	parameterDescriptions := someDescriptions asArray
]

{ #category : #accessing }
GtLPluggableSearchFilterDescriptor >> problem: aBlock [
	"aBlock answers why the filter that I made cannot be used, such as an unknown class name, or nil"

	problemBlock := aBlock
]

{ #category : #reading }
GtLPluggableSearchFilterDescriptor >> problemOf: aFilter [
	^ problemBlock ifNotNil: [ problemBlock value: aFilter ]
]
