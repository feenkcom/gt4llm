"
Examples for tool call summarizers.
"
Class {
	#name : #GtLToolCallsSummarizerExamples,
	#superclass : #GtLToolCallsSummarizerExamplesBase,
	#category : #'Gt4LlmCore-Examples-Summarizers'
}

{ #category : #examples }
GtLToolCallsSummarizerExamples >> exampleStatusSuccess [
	<gtExample>
	^ 42
]

{ #category : #examples }
GtLToolCallsSummarizerExamples >> messagesGroupWithToolAndExampleSummaries [
	<gtExample>
	| group toolCall toolMessage exampleWithResult singleStatus wrappedSingle exampleMethod |
	group := GtLMessagesGroup new.
	exampleMethod := self class >> #exampleStatusSuccess.

	toolCall := GtLFunctionToolCall new
		name: 'exampleMethodRun';
		arguments: (Dictionary new
			at: 'exampleReference' put: (GtLExampleReference fromString: 'GtLToolCallsSummarizerExamples>>#exampleStatusSuccess');
			yourself);
		yourself.

	exampleWithResult := exampleMethod gtExample asExampleWithResult.

	singleStatus := GtLExampleWithResultStatus new.
	singleStatus
		instVarNamed: 'exampleWithResult' put: exampleWithResult;
		objectId: nil.

	wrappedSingle := GtLWrappedObjectModel new
		name: 'example';
		model: singleStatus;
		yourself.

	toolCall result: wrappedSingle.
	toolMessage := GtLToolMessage new
		toolCall: toolCall;
		output: wrappedSingle;
		yourself.

	group add: toolMessage.
	group add: (GtLToolMessage new
		toolCall: (GtLFunctionToolCall new
			name: 'lookupClass';
			arguments: (Dictionary new at: 'className' put: 'Object'; yourself);
			yourself);
		output: wrappedSingle;
		yourself).

	self assert: group relevantToolCallsSummarizers size equals: 2.
	self assert: (group toolCallsSummarizers allSatisfy: [ :each | each class inheritsFrom: GtLToolCallsSummarizer ]).
	^ group
]

{ #category : #examples }
GtLToolCallsSummarizerExamples >> overallExampleSummarizerKeyedByExample [
	"The overall example summarizer keys the runs by their example reference, a value: two runs of one example are one example, and an example reference parsed from a string finds them"

	<gtExample>
	| aGroup aSummarizer |
	aGroup := GtLMessagesGroup new.
	2
		timesRepeat: [ | aToolCall |
			aToolCall := GtLFunctionToolCall new
					name: 'exampleMethodRun';
					arguments: (Dictionary new
							at: 'exampleReference'
								put: (GtLExampleReference
										fromString: 'GtLToolCallsSummarizerExamples>>#exampleStatusSuccess');
							yourself);
					yourself.
			aToolCall
				result: (GtLWrappedObjectModel new
						name: 'example';
						model: (GtLExampleWithResult new
								exampleWithResult: (self class >> #exampleStatusSuccess) gtExample asExampleWithResult;
								yourself);
						yourself).
			aGroup
				add: (GtLToolMessage new
						toolCall: aToolCall;
						output: aToolCall result;
						yourself) ].
	aSummarizer := aGroup toolCallsSummarizers
			detect: [ :each | each class = GtLOverallExampleExecutionsSummarizer ].
	self assert: aSummarizer numberOfExamples equals: 1.
	self assert: aSummarizer totalRuns equals: 2.
	self
		assert: (aSummarizer
				runsOf: (GtLExampleReference
						fromString: 'GtLToolCallsSummarizerExamples>>#exampleStatusSuccess')) size
		equals: 2.
	^ aSummarizer
]
