"
Deprecated: use GtLFileStoredSession. I am the earlier name of GtLFileStoredSession in gt4llm, kept as its subclass so that code that names me keeps working; I will be removed in a later release.
"
Class {
	#name : #GtLACPFileStoredSession,
	#superclass : #GtLFileStoredSession,
	#category : #'Gt4Llm-ACP-Deprecated'
}

{ #category : #testing }
GtLACPFileStoredSession class >> isDeprecated [
	^ true
]

{ #category : #'gt - views' }
GtLACPFileStoredSession >> gtDetailsFor: aView [
	| valueText |
	valueText := [ :value | value ifNil: [ '(unknown)' ] ifNotNil: [ :aValue | aValue asString ] ].
	^ (super gtDetailsFor: aView)
		question: 'Which identity, project metadata and already parsed token usage describe this stored session?';
		row: 'Total token usage'
			value: [ self hasParsedRecords
					ifTrue: [ self totalTokenUsage
							ifNotNil: [ :value | value humanReadableSISizeString allButLast ] ] ]
			text: valueText
]

{ #category : #classes }
GtLACPFileStoredSession >> problemClass [
	"My old name's class, as before the move."

	^ GtLACPStoredSessionReadIssue
]

{ #category : #accessing }
GtLACPFileStoredSession >> totalTokenUsage [
	| records index record payload usage |
	records := self allRecords.
	index := records
			reverseDetectIndex: [ :each | each kind = 'token_usage_record' ]
			ifNone: [ ^ nil ].
	record := records at: index.
	payload := record rawData at: 'payload' ifAbsent: [ ^ nil ].
	payload ifNil: [ ^ nil ].
	usage := payload at: 'thread_token_usage' ifAbsent: [ ^ nil ].
	usage ifNil: [ ^ nil ].
	^ usage at: 'total_tokens' ifAbsent: [ nil ]
]
