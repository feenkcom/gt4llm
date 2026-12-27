"
I am one record a Codex session was found from, with its file and line: what an index line, a rollout header and a compressed rollout share.

I am a {{gtClass:GtLStoredSessionSource}} of my session and keep only the fields of my kind ({{gtMethod:GtLCodexSessionRecord>>#metadataKeys}}), never the conversation. My subclasses say which values I give my session (title, update time, project folder, start time) and why it took or left them ({{gtMethod:GtLCodexSessionRecord>>#selectionReason}}, my Provenance view). An invalid time in my fields is an issue of my line ({{gtMethod:GtLCodexSessionRecord>>#issues}}).
"
Class {
	#name : #GtLCodexSessionRecord,
	#superclass : #GtLStoredSessionSource,
	#instVars : [
		'session',
		'lineNumber'
	],
	#category : #'Gt4Llm-AgentSessions-Codex'
}

{ #category : #classes }
GtLCodexSessionRecord class >> problemClass [
	"The class of my problems. A deprecated subclass answers its old name, so that released code that checks the class keeps working."

	^ GtLStoredSessionProblem
]

{ #category : #accessing }
GtLCodexSessionRecord >> createdAt [
	^ nil
]

{ #category : #accessing }
GtLCodexSessionRecord >> dateAt: aKey [
	^ (metadata at: aKey ifAbsent: [ nil ])
		ifNotNil: [ :value | [ (DateAndTime fromString: value) asUTC ] on: Error do: [ :error | nil ] ]
]

{ #category : #metadata }
GtLCodexSessionRecord >> dateKeys [
	^ #()
]

{ #category : #accessing }
GtLCodexSessionRecord >> directory [
	^ nil
]

{ #category : #views }
GtLCodexSessionRecord >> gtProvenanceFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Provenance';
		priority: -5;
		question: 'Where was this record found (file, line, format), which session does it describe, and did that session take its values?';
		items: [ {'Session' -> session.
				'File' -> file.
				'Line' -> lineNumber.
				'Format' -> format.
				'Selection' -> self selectionReason} ];
		column: 'Property' text: [ :aRow | aRow key ];
		column: 'Value' text: [ :aRow | aRow value asString ];
		send: [ :aRow | aRow value ]
]

{ #category : #testing }
GtLCodexSessionRecord >> isIndexRecord [
	^ false
]

{ #category : #testing }
GtLCodexSessionRecord >> isRolloutRecord [
	^ false
]

{ #category : #accessing }
GtLCodexSessionRecord >> issues [
	| result |
	result := OrderedCollection new.
	self dateKeys
		do: [ :key | 
			metadata
				at: key
				ifPresent: [ :value | 
					value
						ifNotNil: [ (self dateAt: key)
								ifNil: [ result add: (self newIssue: 'Invalid timestamp: ' , value printString) ] ] ] ].
	^ result
]

{ #category : #accessing }
GtLCodexSessionRecord >> lineNumber [
	^ lineNumber
]

{ #category : #accessing }
GtLCodexSessionRecord >> lineNumber: anObject [
	lineNumber := anObject
]

{ #category : #metadata }
GtLCodexSessionRecord >> metadataKeys [
	^ #()
]

{ #category : #private }
GtLCodexSessionRecord >> newIssue: aString [
	^ self class problemClass new
		file: file;
		lineNumber: lineNumber;
		description: aString;
		yourself
]

{ #category : #accessing }
GtLCodexSessionRecord >> rawData [
	^ metadata
]

{ #category : #accessing }
GtLCodexSessionRecord >> rawData: aDictionary [
	(aDictionary isDictionary)
		ifFalse: [ self error: 'Expected metadata dictionary' ].
	metadata := (aDictionary associations
			select: [ :entry | self metadataKeys includes: entry key ]) asDictionary
]

{ #category : #accessing }
GtLCodexSessionRecord >> recordedDirectoryPath [
	^ nil
]

{ #category : #accessing }
GtLCodexSessionRecord >> selectionReason [
	^ 'Source evidence'
]

{ #category : #accessing }
GtLCodexSessionRecord >> session [
	^ session
]

{ #category : #accessing }
GtLCodexSessionRecord >> session: anObject [
	session := anObject
]

{ #category : #accessing }
GtLCodexSessionRecord >> sessionId [
	^ metadata at: 'id'
]

{ #category : #accessing }
GtLCodexSessionRecord >> title [
	^ ''
]

{ #category : #accessing }
GtLCodexSessionRecord >> updatedAt [
	^ nil
]
