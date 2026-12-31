"
I am a Claude Code decoder for examples that tells my {{gtClass:GtLCountingClaudeCodeStoredSession}} each record I decode, so that an example shows how many records a step decodes ({{gtMethod:GtLCountingClaudeCodeStoredSession>>#recordsDecoded}}).
"
Class {
	#name : #GtLCountingClaudeCodeDecoder,
	#superclass : #GtLClaudeCodeDecoder,
	#instVars : [
		'session'
	],
	#category : #'Gt4Llm-AgentSessions-Examples-Support'
}

{ #category : #decoding }
GtLCountingClaudeCodeDecoder >> decode: aDictionary line: aLine offset: anOffset into: aBatch [
	session noteRecordDecoded.
	^ super
		decode: aDictionary
		line: aLine
		offset: anOffset
		into: aBatch
]

{ #category : #accessing }
GtLCountingClaudeCodeDecoder >> session: aCountingSession [
	session := aCountingSession
]
