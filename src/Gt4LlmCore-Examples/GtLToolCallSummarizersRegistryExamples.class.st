"
Examples for tool call summarizers registry and specifications.
"
Class {
	#name : #GtLToolCallSummarizersRegistryExamples,
	#superclass : #GtLToolCallsSummarizerExamplesBase,
	#category : #'Gt4LlmCore-Examples-Summarizers'
}

{ #category : #examples }
GtLToolCallSummarizersRegistryExamples >> copiedRegistry [
	<gtExample>
	| registry copy |
	registry := self defaultSpecifications.
	copy := registry copy.
	self assert: copy ~~ registry.
	self assert: copy specifications ~~ registry specifications.
	self assert: copy specifications size equals: registry specifications size.
	self assert: copy currentSummarizers isEmpty.
	self assert: copy announcer ~~ registry announcer.
	^ copy
]

{ #category : #examples }
GtLToolCallSummarizersRegistryExamples >> customSpecificationIsUsed [
	<gtExample>
	| registry specification summarizers |
	registry := GtLToolCallSummarizersRegistry new.
	registry addSpecifications: GtLToolCallSummarizersRegistry defaultSpecifications.
	specification := GtLToolCallSummarizerSpecification forSummarizerClass: GtLOverallExampleExecutionsSummarizer.
	summarizers := registry
		addSpecification: specification;
		summarizersForMessages: self messagesGroupWithToolAndExampleSummaries.
	self assert: (summarizers anySatisfy: [ :each | each class = GtLOverallExampleExecutionsSummarizer ]).
	self assert: (summarizers anySatisfy: [ :each | each class = GtLToolCallsByTypeSummarizer ]).
	^ registry
]

{ #category : #examples }
GtLToolCallSummarizersRegistryExamples >> defaultSpecifications [
	<gtExample>
	| registry |
	registry := GtLToolCallSummarizersRegistry new.
	registry addSpecifications: GtLToolCallSummarizersRegistry defaultSpecifications.
	self assert: registry specifications size > 0.
	self assert: registry currentSummarizers isEmpty.
	^ registry
]

{ #category : #examples }
GtLToolCallSummarizersRegistryExamples >> defaultSpecificationsBuildOnlyApplicableSummarizers [
	"A group of specifications builds, for messages or tool calls, only the summarizers that apply to them: never the code changes per turn"

	<gtExample>
	| specifications forMessages forToolCalls |
	specifications := GtLToolCallSummarizersRegistry defaultSpecifications.
	forMessages := specifications buildForMessages: GtLMessagesGroup new.
	forToolCalls := specifications buildForToolCalls: GtLFunctionToolCallGroup new.
	self assert: forMessages notEmpty.
	self assert: forToolCalls size equals: forMessages size.
	self
		assert: (forMessages asArray , forToolCalls asArray
				noneSatisfy: [ :each | each class = GtLCodeChangesPerTurnSummarizer ]).
	^ forMessages
]

{ #category : #examples }
GtLToolCallSummarizersRegistryExamples >> defaultSummarizerClassesAreConcreteSummarizers [
	<gtExample>
	| classes |
	classes := GtLToolCallSummarizersRegistry defaultSummarizerClasses.
	self assert: (classes includes: GtLCodeChangesPerTurnSummarizer).
	self assert: (classes includes: GtLCodeChangesToolCallsSummarizer).
	self assert: (classes includes: GtLAbstractInteractionSummarizer) not.
	self assert: (classes includes: GtLToolCallsSummarizer) not.
	^ classes
]

{ #category : #private }
GtLToolCallSummarizersRegistryExamples >> messagesGroupWithToolAndExampleSummaries [
	^ GtLToolCallsSummarizerExamples new messagesGroupWithToolAndExampleSummaries
]

{ #category : #examples }
GtLToolCallSummarizersRegistryExamples >> relevantSummarizersForMessages [
	<gtExample>
	| registry messages summarizers |
	registry := self defaultSpecifications.
	messages := self messagesGroupWithToolAndExampleSummaries.
	summarizers := registry relevantSummarizersForMessages: messages.
	self assert: summarizers notEmpty.
	self assert: registry currentSummarizers size > 0.
	^ registry
]
