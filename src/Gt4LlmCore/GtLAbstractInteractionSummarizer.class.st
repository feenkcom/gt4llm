"
I summarize part of an interaction with an LLM agent: a group of tool calls, a reply, or a whole conversation with its turns.

My class side tells which inputs a summarizer accepts (#isApplicableToToolCalls:, #isApplicableToMessages:, #isApplicableToConversation:). Specifications ask it before building a summarizer, so a summarizer is only built for an input it can summarize.
"
Class {
	#name : #GtLAbstractInteractionSummarizer,
	#superclass : #Object,
	#instVars : [
		'summarizerSpecification'
	],
	#category : #'Gt4LlmCore-Summaries'
}

{ #category : #'instance creation' }
GtLAbstractInteractionSummarizer class >> asSpecification [
	^ GtLToolCallSummarizerSpecification forSummarizerClass: self
]

{ #category : #testing }
GtLAbstractInteractionSummarizer class >> isAbstract [
	^ self name = #GtLAbstractInteractionSummarizer
]

{ #category : #testing }
GtLAbstractInteractionSummarizer class >> isActive [
	^ false
]

{ #category : #testing }
GtLAbstractInteractionSummarizer class >> isApplicableToConversation: aSummarizedConversation [
	^ true
]

{ #category : #testing }
GtLAbstractInteractionSummarizer class >> isApplicableToMessages: aMessagesGroup [
	^ false
]

{ #category : #testing }
GtLAbstractInteractionSummarizer class >> isApplicableToToolCalls: aToolCallsGroup [
	^ false
]

{ #category : #printing }
GtLAbstractInteractionSummarizer >> gtDisplayOn: aStream [
	aStream nextPutAll: self title
]

{ #category : #'gt-extensions' }
GtLAbstractInteractionSummarizer >> gtSummaryFor: aView [
	<gtView>
	^ aView textEditor
		title: 'Summary';
		priority: 50;
		text: [ self summaryText asRopedText ]
]

{ #category : #testing }
GtLAbstractInteractionSummarizer >> hasSummaryData [
	^ self subclassResponsibility
]

{ #category : #initialization }
GtLAbstractInteractionSummarizer >> initializeWithConversation: aSummarizedConversation [
	self subclassResponsibility
]

{ #category : #initialization }
GtLAbstractInteractionSummarizer >> initializeWithConversation: aSummarizedConversation specifications: aSpecificationsGroup [
	"aSpecificationsGroup holds the specifications the conversation's summarizers are built from, for a summarizer that builds other summarizers"

	self initializeWithConversation: aSummarizedConversation
]

{ #category : #testing }
GtLAbstractInteractionSummarizer >> isRelevant [
	^ self hasSummaryData
]

{ #category : #accessing }
GtLAbstractInteractionSummarizer >> summarizerSpecification [
	^ summarizerSpecification
]

{ #category : #accessing }
GtLAbstractInteractionSummarizer >> summarizerSpecification: aSpecification [
	summarizerSpecification := aSpecification
]

{ #category : #accessing }
GtLAbstractInteractionSummarizer >> summaryText [
	^ self subclassResponsibility
]

{ #category : #accessing }
GtLAbstractInteractionSummarizer >> title [
	^ self subclassResponsibility
]
