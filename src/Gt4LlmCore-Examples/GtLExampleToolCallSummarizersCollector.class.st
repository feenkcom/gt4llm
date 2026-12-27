"
I am a collector used by {{gtClass:GtLToolCallSummarizersCollectorExamples}}: I drop {{gtClass:GtLToolCallsByTypeSummarizer}} from the default list. I have no declaration of my own, so I never compete with the collectors of the image.
"
Class {
	#name : #GtLExampleToolCallSummarizersCollector,
	#superclass : #GtLToolCallSummarizersCollector,
	#category : #'Gt4LlmCore-Examples-Summarizers'
}

{ #category : #accessing }
GtLExampleToolCallSummarizersCollector >> specifications [
	^ super specifications withoutSummarizerClass: GtLToolCallsByTypeSummarizer
]
