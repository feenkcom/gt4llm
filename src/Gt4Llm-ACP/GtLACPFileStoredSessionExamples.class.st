Class {
	#name : #GtLACPFileStoredSessionExamples,
	#superclass : #GtLACPStoredSessionFixtures,
	#category : #'Gt4Llm-ACP-Examples'
}

{ #category : #examples }
GtLACPFileStoredSessionExamples >> emptySession [
	<gtExample>
	| session |
	session := self sessionWithRawData: ''.
	self assert: session totalTokenUsage isNil.
	^ session
]

{ #category : #examples }
GtLACPFileStoredSessionExamples >> lastThreadTokenUsage [
	<gtExample>
	| session |
	session := self
			sessionWithRawData: '{"type":"token_usage_record","timestamp":"2026-12-23T12:00:00Z","payload":{"thread_token_usage":{"total_tokens":100}}}
{"type":"token_usage_record","timestamp":"2026-12-23T11:00:00Z","payload":{"thread_token_usage":{"total_tokens":250},"usage":{"total_tokens":5},"turn_token_usage":{"total_tokens":20}}}
{"type":"response_item","payload":{"total_tokens":999}}'.
	self assert: session totalTokenUsage equals: 250.
	^ session
]

{ #category : #examples }
GtLACPFileStoredSessionExamples >> missingTokenUsageFields [
	<gtExample>
	| sessions |
	sessions := #('{"type":"token_usage_record"}' '{"type":"token_usage_record","payload":null}' '{"type":"token_usage_record","payload":{}}' '{"type":"token_usage_record","payload":{"thread_token_usage":null}}' '{"type":"token_usage_record","payload":{"thread_token_usage":{}}}' '{"type":"token_usage_record","payload":{"thread_token_usage":{"total_tokens":null}}}')
			collect: [ :line | 
				| session |
				session := self
						sessionWithRawData: '{"type":"token_usage_record","payload":{"thread_token_usage":{"total_tokens":100}}}'
								, String lf , line.
				self assert: session totalTokenUsage isNil.
				session ].
	^ sessions
]

{ #category : #examples }
GtLACPFileStoredSessionExamples >> rawDataRefreshesTokenUsage [
	<gtExample>
	| session |
	session := self lastThreadTokenUsage.
	session
		rawData: '{"type":"token_usage_record","payload":{"thread_token_usage":{"total_tokens":0}}}'.
	self assert: session totalTokenUsage equals: 0.
	session rawData: ''.
	self assert: session totalTokenUsage isNil.
	^ session
]

{ #category : #private }
GtLACPFileStoredSessionExamples >> sessionWithRawData: aString [
	^ (self codexStore sessionWithId: self firstId)
		rawData: aString;
		yourself
]

{ #category : #examples }
GtLACPFileStoredSessionExamples >> sessionWithoutTokenUsage [
	<gtExample>
	| session |
	session := self
			sessionWithRawData: '{"type":"event_msg","payload":{"type":"token_count","info":{"total_token_usage":{"total_tokens":999}}}}
{"type":"assistant","usage":{"total_tokens":888}}'.
	self assert: session totalTokenUsage isNil.
	^ session
]
