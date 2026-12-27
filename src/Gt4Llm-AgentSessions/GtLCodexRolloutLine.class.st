"
I am one line of a Codex rollout as the file has it, for the detail views of its session.

My session's Rollout lines view lists its lines as me, and its Record kinds view counts us by kind ({{gtMethod:GtLFileStoredSession>>#allRecords}}), read only when such a view is opened; my Fields and Payload views show the line. I am not an entry: entries are what a decoder makes of the records ({{gtClass:GtLSessionEntry}}).
"
Class {
	#name : #GtLCodexRolloutLine,
	#superclass : #Object,
	#instVars : [
		'rawData',
		'session',
		'file',
		'lineNumber'
	],
	#category : #'Gt4Llm-AgentSessions-Codex'
}

{ #category : #accessing }
GtLCodexRolloutLine >> file [
	^ file
]

{ #category : #accessing }
GtLCodexRolloutLine >> file: anObject [
	file := anObject
]

{ #category : #views }
GtLCodexRolloutLine >> gtFieldsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Fields';
		priority: 0;
		question: 'Which fields does this rollout line have, with which values?';
		items: [ rawData associations ];
		column: 'Field' text: [ :aField | aField key ];
		column: 'Value' text: [ :aField | aField value printString ];
		send: [ :aField | aField value ]
]

{ #category : #views }
GtLCodexRolloutLine >> gtFileFor: aView [
	<gtView>
	^ aView forward
		title: 'File';
		priority: 10;
		question: 'What does the rollout file of this line hold?';
		object: [ file ];
		view: #gtContentsFor:
]

{ #category : #views }
GtLCodexRolloutLine >> gtPayloadFor: aView [
	<gtView>
	^ aView forward
		title: 'Payload';
		priority: -5;
		question: 'What did Codex record in the payload of this line?';
		object: [ self payload ];
		view: #gtItemsFor:
]

{ #category : #accessing }
GtLCodexRolloutLine >> kind [
	^ rawData at: 'type' ifAbsent: [ 'untyped' ]
]

{ #category : #accessing }
GtLCodexRolloutLine >> lineNumber [
	^ lineNumber
]

{ #category : #accessing }
GtLCodexRolloutLine >> lineNumber: anObject [
	lineNumber := anObject
]

{ #category : #accessing }
GtLCodexRolloutLine >> payload [
	^ rawData at: 'payload' ifAbsent: [ Dictionary new ]
]

{ #category : #printing }
GtLCodexRolloutLine >> printOn: aStream [
	aStream
		nextPutAll: self kind asString;
		nextPutAll: ' at ';
		print: lineNumber
]

{ #category : #accessing }
GtLCodexRolloutLine >> rawData [
	^ rawData
]

{ #category : #accessing }
GtLCodexRolloutLine >> rawData: anObject [
	rawData := anObject
]

{ #category : #accessing }
GtLCodexRolloutLine >> session [
	^ session
]

{ #category : #accessing }
GtLCodexRolloutLine >> session: anObject [
	session := anObject
]

{ #category : #accessing }
GtLCodexRolloutLine >> timestamp [
	^ rawData at: 'timestamp' ifAbsent: [ '' ]
]
