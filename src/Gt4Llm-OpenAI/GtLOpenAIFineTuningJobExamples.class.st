"
I show OpenAI fine-tuning jobs read from the JSON that OpenAI answers, through a client whose responses are stubbed.
"
Class {
	#name : #GtLOpenAIFineTuningJobExamples,
	#superclass : #Object,
	#category : #'Gt4Llm-OpenAI-Examples'
}

{ #category : #support }
GtLOpenAIFineTuningJobExamples >> clientAnsweringQueuedThenSucceededJob [
	^ GtLOpenAIClient new
		clientBuilder: (GtLOpenAIClientStubBuilder new
				responses: (OrderedCollection
						with: (ZnResponse ok: (ZnEntity json: self queuedJobJson))
						with: (ZnResponse ok: (ZnEntity json: self succeededJobJson))));
		yourself
]

{ #category : #support }
GtLOpenAIFineTuningJobExamples >> queuedJobJson [
	^ '{"object":"fine_tuning.job","id":"ftjob-abc","model":"gpt-4o-mini","created_at":1700000000,"finished_at":null,"fine_tuned_model":null,"organization_id":"org-1","result_files":[],"status":"queued","validation_file":null,"training_file":"file-1","estimated_finish":null}'
]

{ #category : #examples }
GtLOpenAIFineTuningJobExamples >> refreshedJobHasTheNewState [
	"The Update job action refreshes the job: it shows the state that OpenAI answers now"

	<gtExample>
	<return: #GtLOpenAIFineTuningJob>
	| job |
	job := self clientAnsweringQueuedThenSucceededJob getFineTuningJob: 'ftjob-abc'.
	self assert: job status equals: 'queued'.
	self assert: job fineTunedModel isNil.
	job refresh.
	self assert: job status equals: 'succeeded'.
	self assert: job fineTunedModel equals: 'ft:gpt-4o-mini:org-1::xyz'.
	self assert: job finishedAt equals: (DateAndTime fromUnixTime: 1700000500).
	self assert: job resultFiles asArray equals: #('file-2').
	^ job
]

{ #category : #support }
GtLOpenAIFineTuningJobExamples >> succeededJobJson [
	^ '{"object":"fine_tuning.job","id":"ftjob-abc","model":"gpt-4o-mini","created_at":1700000000,"finished_at":1700000500,"fine_tuned_model":"ft:gpt-4o-mini:org-1::xyz","organization_id":"org-1","result_files":["file-2"],"status":"succeeded","validation_file":null,"training_file":"file-1","estimated_finish":null}'
]
