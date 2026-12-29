Class {
	#name : #GtLPackageDependencyChangesExamples,
	#superclass : #GtLToolCallsSummarizerExamplesBase,
	#category : #'Gt4LlmCore-Examples-Summarizers'
}

{ #category : #examples }
GtLPackageDependencyChangesExamples >> acpSessionWithDependencyChanges [
	<gtExample>
	| change call helper session message summarizer |
	change := self dependencyChangesForMethodCompilation.
	call := change toolCall.
	call id: 'dependency-example'.
	helper := GtLACPCodeChangesPerTurnExamples new.
	session := helper summarizerExamples session.
	message := self toolMessageFrom: call.
	message beFinishedExecutionState.
	helper
		prompt: 'Add a method'
		calls: {message}
		in: session.
	summarizer := session summarizersRegistry currentSummarizers
			detect: [ :each | each class = GtLPackageDependencyChangesSummarizer ].
	self assert: summarizer dependencyChanges size equals: 1.
	self
		assert: (session turns first assistantMessage relevantToolCallsSummarizers
				anySatisfy: [ :each | each class = GtLPackageDependencyChangesSummarizer ]).
	^ session
]

{ #category : #examples }
GtLPackageDependencyChangesExamples >> aggregateViewsAcrossPackages [
	<gtExample>
	| firstSelector secondSelector secondClass firstCall secondCall summarizer |
	firstSelector := #llmTemporaryDependencyAggregateOne.
	secondSelector := #llmTemporaryDependencyAggregateTwo.
	secondClass := GtLACPCodeChangesPerTurnExamples.
	[ firstCall := self
			performMethodCompilationFor: self class
			selector: firstSelector
			source: 'llmTemporaryDependencyAggregateOne ^ BlElement new'
			protocol: 'examples-temp'.
	secondCall := self
			performMethodCompilationFor: secondClass
			selector: secondSelector
			source: 'llmTemporaryDependencyAggregateTwo ^ BlElement new'
			protocol: 'examples-temp'.
	summarizer := GtLPackageDependencyChangesSummarizer new
			initializeWithToolCalls: {firstCall.
					secondCall};
			yourself.
	self assert: summarizer aggregateComparisons size equals: 2.
	self assert: summarizer aggregateRows size equals: 2.
	self
		assert: (summarizer flowElementShowingUnchanged: false) children size
		equals: 4.
	^ summarizer ]
		ensure: [ self removeSelector: firstSelector fromClass: self class.
			self removeSelector: secondSelector fromClass: secondClass ]
]

{ #category : #examples }
GtLPackageDependencyChangesExamples >> aggregateViewsOmitCancelledChange [
	<gtExample>
	| selector firstCall secondCall summarizer |
	selector := #llmTemporaryDependencyAggregateCancellation.
	[ firstCall := self
			performMethodCompilationFor: self class
			selector: selector
			source: 'llmTemporaryDependencyAggregateCancellation ^ BlElement new'
			protocol: 'examples-temp'.
	secondCall := self
			performMethodCompilationFor: self class
			selector: selector
			source: 'llmTemporaryDependencyAggregateCancellation ^ 42'
			protocol: 'examples-temp'.
	summarizer := GtLPackageDependencyChangesSummarizer new
			initializeWithToolCalls: {firstCall.
					secondCall};
			yourself.
	self assert: summarizer dependencyChanges size equals: 2.
	self assert: summarizer aggregateComparisons isEmpty.
	self assert: summarizer aggregateRows isEmpty.
	^ summarizer ] ensure: [ self removeSelector: selector fromClass: self class ]
]

{ #category : #examples }
GtLPackageDependencyChangesExamples >> chatWithDependencyChanges [
	<gtExample>
	| change call chat userMessage replyMessage summarizer |
	change := self dependencyChangesForMethodCompilation.
	call := change toolCall.
	chat := GtLChat new.
	chat addDefaultSummarizerSpecifications.
	userMessage := GtLModelUserMessage new.
	userMessage
		addInputMagritteObject: (GtLMarkdown new content: 'Add a method')
		named: 'Markdown'.
	chat addMessage: userMessage.
	replyMessage := GtLReplyMessage new
			summarizersRegistry: chat summarizersRegistry copy;
			userMessage: userMessage;
			yourself.
	replyMessage addToolMessage: (self toolMessageFrom: call).
	chat addMessage: replyMessage.
	chat updateToolSummarizers.
	summarizer := chat summarizersRegistry currentSummarizers
			detect: [ :each | each class = GtLPackageDependencyChangesSummarizer ].
	self assert: summarizer dependencyChanges size equals: 1.
	self
		assert: (replyMessage relevantToolCallsSummarizers
				anySatisfy: [ :each | each class = GtLPackageDependencyChangesSummarizer ]).
	^ chat
]

{ #category : #examples }
GtLPackageDependencyChangesExamples >> dependencyCaptureUsesRuntimeValuesUntilResult [
	<gtExample>
	| call capture result |
	call := GtLFunctionToolCall new
			name: 'compileMethod';
			rawArguments: Dictionary new;
			yourself.
	call markAsStartedByTool: GtLMagritteToolForMethodCompilation new.
	capture := call runtimeValueAt: #packageDependencyChanges ifAbsent: [ nil ].
	self assert: capture notNil.
	self assert: call packageDependencyChanges == capture.
	result := GtLWrappedObjectModel new
			model: nil;
			yourself.
	call updateResult: result.
	self
		assert: (call runtimeValueAt: #packageDependencyChanges ifAbsent: [ nil ]) isNil.
	self assert: result packageDependencyChanges == capture.
	self assert: call packageDependencyChanges == capture.
	^ call
]

{ #category : #examples }
GtLPackageDependencyChangesExamples >> dependencyChangeHasFlowView [
	<gtExample>
	| change |
	change := self dependencyChangesForMethodCompilation.
	self
		assert: ((change gtViewsInContext: GtPhlowContext new)
				anySatisfy: [ :each | each title = 'Flow' ]).
	^ change
]

{ #category : #examples }
GtLPackageDependencyChangesExamples >> dependencyChangesForAppliedRefactoring [
	<gtExample>
	^ self
		withRefactoringContextDo: [ :rootClass :leafClass :context | 
			| previewCall applyCall record |
			previewCall := self
					performPreviewRefactoring: {self
								addMethodTransformationIn: leafClass
								source: 'summarizedDependencyMethod ^ BlElement new'}
					inContext: context.
			applyCall := self performApplyRefactoringOf: previewCall inContext: context.
			record := applyCall result packageDependencyChanges.
			self assert: record notNil.
			self assert: record changes size equals: 1.
			self
				assert: (record changes first differences
						anySatisfy: [ :each | each packageName asString = 'Bloc' ]).
			record changes first ]
]

{ #category : #examples }
GtLPackageDependencyChangesExamples >> dependencyChangesForMethodCompilation [
	<gtExample>
	| selector call record change |
	selector := #llmTemporaryDependencyMethod.
	[ call := self
			performMethodCompilationFor: self class
			selector: selector
			source: 'llmTemporaryDependencyMethod ^ BlElement new'
			protocol: 'examples-temp'.
	record := call packageDependencyChanges.
	self assert: record notNil.
	self assert: record changes size equals: 1.
	change := record changes first.
	self assert: change packageName equals: self class package name asString.
	self
		assert: (change differences anySatisfy: [ :each | each packageName asString = 'Bloc' ]).
	^ change ] ensure: [ self removeSelector: selector fromClass: self class ]
]

{ #category : #examples }
GtLPackageDependencyChangesExamples >> summarizerAndPackageHistoryForMethodCompilation [
	<gtExample>
	| change call summarizer codeSummarizer history |
	change := self dependencyChangesForMethodCompilation.
	call := change toolCall.
	summarizer := GtLPackageDependencyChangesSummarizer new
			initializeWithToolCalls: {call};
			yourself.
	self assert: summarizer dependencyChanges size equals: 1.
	self assert: summarizer dependencyChanges first == change.
	codeSummarizer := GtLCodeChangesToolCallsSummarizer new
			initializeWithToolCalls: {call};
			yourself.
	history := codeSummarizer packageChangeHistories first.
	self assert: history dependencyChanges size equals: 1.
	^ summarizer
]
