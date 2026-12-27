"
I am one line of Codex's `session_index.jsonl`: a thread's name and its update time.

A thread can have several such lines. The one updated last gives the session its title and update time ({{gtMethod:GtLCodexStoredSession>>#titleRecord}}); {{gtMethod:GtLCodexIndexRecord>>#selectionReason}} says why the others were not taken, as the session's Title evidence view shows.
"
Class {
	#name : #GtLCodexIndexRecord,
	#superclass : #GtLCodexSessionRecord,
	#category : #'Gt4Llm-AgentSessions-Codex'
}

{ #category : #metadata }
GtLCodexIndexRecord >> dateKeys [
	^ #('updated_at')
]

{ #category : #initialization }
GtLCodexIndexRecord >> initialize [
	super initialize.
	format := #codexIndex
]

{ #category : #testing }
GtLCodexIndexRecord >> isIndexRecord [
	^ true
]

{ #category : #metadata }
GtLCodexIndexRecord >> metadataKeys [
	^ #('id' 'thread_name' 'name' 'updated_at')
]

{ #category : #accessing }
GtLCodexIndexRecord >> selectionReason [
	self == session titleRecord ifTrue: [ ^ 'Selected title' ].
	self updatedAt ifNil: [ ^ 'No valid update time' ].
	^ 'Older or superseded index record'
]

{ #category : #accessing }
GtLCodexIndexRecord >> title [
	^ metadata at: 'thread_name' ifAbsent: [ metadata at: 'name' ifAbsent: [ '' ] ]
]

{ #category : #accessing }
GtLCodexIndexRecord >> updatedAt [
	^ self dateAt: 'updated_at'
]
