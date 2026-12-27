"
I answer the specifications of the default summarizers of an image: one per concrete summarizer class, also of the summarizer subclasses of other packages. {{gtMethod:GtLToolCallSummarizersRegistry class>>#defaultSpecifications}} uses the collector chosen by {{gtClass:GtLToolCallSummarizersCollectorClassAnnotation}}.

To replace a summarizer by a subclass, a downstream package declares its own collector with a class-side `<classAnnotation>` method answering a {{gtClass:GtLToolCallSummarizersCollectorClassAnnotation}} with a lower priority than mine (50). As my list already has its subclass, its `specifications` only removes the replaced class, for example `GtLToolCallSummarizersCollector new specifications withoutSummarizerClass: GtLCodeChangesToolCallsSummarizer`.

My subclasses do not inherit my declaration: a collector competes only through its own.
"
Class {
	#name : #GtLToolCallSummarizersCollector,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Summaries'
}

{ #category : #'class annotations' }
GtLToolCallSummarizersCollector class >> toolCallSummarizersCollectorAnnotation [
	<classAnnotation>
	^ GtLToolCallSummarizersCollectorClassAnnotation new priority: 50
]

{ #category : #accessing }
GtLToolCallSummarizersCollector >> specifications [
	^ GtLToolCallSummarizerSpecificationsGroup
		withAll: (self summarizerClasses collect: [ :each | each asSpecification ])
]

{ #category : #private }
GtLToolCallSummarizersCollector >> summarizerClasses [
	^ GtLAbstractInteractionSummarizer allSubclasses
		reject: [ :each | each isAbstract ]
]
