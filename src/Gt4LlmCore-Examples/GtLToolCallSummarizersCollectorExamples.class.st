"
I show how {{gtClass:GtLToolCallSummarizersCollector}} answers the default summarizer specifications and how {{gtClass:GtLToolCallSummarizersCollectorClassAnnotation}} chooses the collector of the image. My examples also pass in an image where another collector wins.
"
Class {
	#name : #GtLToolCallSummarizersCollectorExamples,
	#superclass : #GtLToolCallsSummarizerExamplesBase,
	#category : #'Gt4LlmCore-Examples-Summarizers'
}

{ #category : #private }
GtLToolCallSummarizersCollectorExamples >> collectorAnnotationFor: aCollectorClass priority: aNumber [
	^ (GtLToolCallSummarizersCollectorClassAnnotation
		withAnnotatedClass: aCollectorClass)
		priority: aNumber;
		yourself
]

{ #category : #examples }
GtLToolCallSummarizersCollectorExamples >> collectorWithoutASummarizer [
	<gtExample>
	| specifications names gtNames |
	specifications := GtLExampleToolCallSummarizersCollector new specifications.
	names := (specifications collect: [ :each | each summarizerClassName ]) asArray.
	gtNames := (GtLToolCallSummarizersCollector new specifications
			collect: [ :each | each summarizerClassName ]) asArray.
	self assert: (gtNames includes: GtLToolCallsByTypeSummarizer name).
	self
		assert: names
		equals: (gtNames copyWithout: GtLToolCallsByTypeSummarizer name).
	^ specifications
]

{ #category : #examples }
GtLToolCallSummarizersCollectorExamples >> defaultCollectorSpecifications [
	<gtExample>
	| collector specifications names |
	collector := GtLToolCallSummarizersCollector new.
	specifications := collector specifications.
	names := (specifications collect: [ :each | each summarizerClassName ]) asArray.
	self assert: (names includes: GtLCodeChangesToolCallsSummarizer name).
	self assert: (names includes: GtLCodeChangesPerTurnSummarizer name).
	self assert: (names includes: GtLToolCallsByTypeSummarizer name).
	self assert: names asSet size equals: names size.
	specifications
		do: [ :each | 
			self assert: each summarizerClass isAbstract not.
			self assert: each isActive equals: each summarizerClass isActive ].
	self assert: collector specifications ~~ specifications.
	^ specifications
]

{ #category : #examples }
GtLToolCallSummarizersCollectorExamples >> defaultSpecificationsUseTheCurrentCollector [
	"A registry with the default specifications has the summarizers of the collector that wins in this image"

	<gtExample>
	| specifications |
	specifications := GtLToolCallSummarizersRegistry new
			addDefaultSpecifications;
			specifications.
	self
		assert: (specifications collect: [ :each | each summarizerClassName ]) asArray
		equals: (GtLToolCallSummarizersCollectorClassAnnotation currentCollectorClass new
				specifications collect: [ :each | each summarizerClassName ]) asArray.
	^ specifications
]

{ #category : #examples }
GtLToolCallSummarizersCollectorExamples >> disabledAnnotationIsForbidden [
	<gtExample>
	| annotation |
	annotation := (self
			collectorAnnotationFor: GtLToolCallSummarizersCollector
			priority: 10)
			declarationSelector: #toolCallSummarizersCollectorAnnotation;
			yourself.
	self assert: annotation isForbidden not.
	annotation disableAnnotation.
	self assert: annotation isForbidden.
	^ annotation
]

{ #category : #examples }
GtLToolCallSummarizersCollectorExamples >> equalPrioritiesAreDeterministic [
	"On equal priorities, the collector whose class name sorts first wins"

	<gtExample>
	| annotations winner |
	annotations := {self
				collectorAnnotationFor: GtLToolCallSummarizersCollector
				priority: 50.
			self
				collectorAnnotationFor: GtLExampleToolCallSummarizersCollector
				priority: 50}.
	winner := GtLToolCallSummarizersCollectorClassAnnotation
			collectorClassAmong: annotations.
	self assert: winner equals: GtLExampleToolCallSummarizersCollector.
	self
		assert: (GtLToolCallSummarizersCollectorClassAnnotation
				collectorClassAmong: annotations reversed)
		equals: winner.
	^ winner
]

{ #category : #examples }
GtLToolCallSummarizersCollectorExamples >> gtCollectorIsAnnotated [
	<gtExample>
	| annotation |
	annotation := GtLToolCallSummarizersCollectorClassAnnotation
			registeredInstances
			detect: [ :each | each annotatedClass = GtLToolCallSummarizersCollector ].
	self assert: annotation priority equals: 50.
	self
		assert: annotation declarationSelector
		equals: #toolCallSummarizersCollectorAnnotation.
	^ annotation
]

{ #category : #examples }
GtLToolCallSummarizersCollectorExamples >> inheritedDeclarationIsForbidden [
	"The class annotation registry evaluates the declaration of GT's collector for its subclasses too"

	<gtExample>
	| pragma inherited own |
	pragma := GtLToolCallSummarizersCollector class
			>> #toolCallSummarizersCollectorAnnotation pragmaAt: #classAnnotation.
	inherited := ClassAnnotationRegistry default
			createAnnotationFor: GtLExampleToolCallSummarizersCollector
			fromPragma: pragma.
	own := ClassAnnotationRegistry default
			createAnnotationFor: GtLToolCallSummarizersCollector
			fromPragma: pragma.
	self assert: (inherited isKindOf: ForbiddenClassAnnotation).
	self assert: (own isKindOf: GtLToolCallSummarizersCollectorClassAnnotation).
	self
		assert: (GtLToolCallSummarizersCollectorClassAnnotation registeredInstances
				noneSatisfy: [ :each | each annotatedClass = GtLExampleToolCallSummarizersCollector ]).
	^ inherited
]

{ #category : #examples }
GtLToolCallSummarizersCollectorExamples >> lowestPriorityCollectorWins [
	"The winner has the lowest priority, although its class name sorts last"

	<gtExample>
	| annotations winner |
	annotations := {self
				collectorAnnotationFor: GtLToolCallSummarizersCollector
				priority: 10.
			self
				collectorAnnotationFor: GtLExampleToolCallSummarizersCollector
				priority: 50}.
	winner := GtLToolCallSummarizersCollectorClassAnnotation
			collectorClassAmong: annotations.
	self assert: winner equals: GtLToolCallSummarizersCollector.
	self
		assert: (GtLToolCallSummarizersCollectorClassAnnotation
				collectorClassAmong: annotations reversed)
		equals: winner.
	^ winner
]

{ #category : #examples }
GtLToolCallSummarizersCollectorExamples >> noCollectorFallsBackToGt [
	<gtExample>
	| collectorClass |
	collectorClass := GtLToolCallSummarizersCollectorClassAnnotation
			collectorClassAmong: #().
	self assert: collectorClass equals: GtLToolCallSummarizersCollector.
	^ collectorClass
]

{ #category : #examples }
GtLToolCallSummarizersCollectorExamples >> specificationKindOfFindsASubclass [
	<gtExample>
	| specifications specification |
	specifications := GtLToolCallSummarizersCollector new specifications.
	specification := specifications
			specificationKindOf: GtLToolCallsSummarizer
			ifNone: [ nil ].
	self assert: specification notNil.
	self assert: (specifications includes: specification).
	self assert: specification summarizerClass ~~ GtLToolCallsSummarizer.
	self
		assert: (specifications
				specificationKindOf: GtLToolCallSummarizersCollector
				ifNone: [ #none ])
		equals: #none.
	^ specification
]

{ #category : #examples }
GtLToolCallSummarizersCollectorExamples >> specificationsWithoutSummarizerClass [
	<gtExample>
	| specifications withoutByType |
	specifications := GtLToolCallSummarizersCollector new specifications.
	withoutByType := specifications
			withoutSummarizerClass: GtLToolCallsByTypeSummarizer.
	self
		assert: withoutByType class
		equals: GtLToolCallSummarizerSpecificationsGroup.
	self assert: withoutByType size equals: specifications size - 1.
	self
		assert: (withoutByType
				anySatisfy: [ :each | each summarizerClassName = GtLToolCallsByTypeSummarizer name ])
				not.
	self
		assert: (specifications withoutSummarizerClass: GtLToolCallsSummarizer) size
		equals: specifications size.
	^ withoutByType
]

{ #category : #examples }
GtLToolCallSummarizersCollectorExamples >> summarizerKindOfFindsTheCodeChangesSummarizer [
	<gtExample>
	| summarizer |
	summarizer := GtLCodeChangesToolCallsSummarizerModelExamples new
			messagesGroupWithCodeChangesSummary toolCallsSummarizers
			summarizerKindOf: GtLCodeChangesToolCallsSummarizer.
	self assert: summarizer codeChanges size equals: 2.
	^ summarizer
]

{ #category : #examples }
GtLToolCallSummarizersCollectorExamples >> summarizerKindOfWithoutMatchRaisesNotFound [
	<gtExample>
	| error |
	error := [ GtLToolCallsSummarizerGroup new
			summarizerKindOf: GtLCodeChangesToolCallsSummarizer.
		nil ] on: NotFound do: [ :anError | anError ].
	self assert: error notNil.
	self assert: error object equals: GtLCodeChangesToolCallsSummarizer.
	^ error
]
