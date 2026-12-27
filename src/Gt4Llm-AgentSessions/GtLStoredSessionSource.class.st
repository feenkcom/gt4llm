"
I am where a stored session was found: a file, or one record of a file, with its format and the few fields read from it.

A session's {{gtMethod:GtLStoredSession>>#sources}} let the values of the list be traced back to where they were read. A Claude Code session has one source, its transcript (format #claudeTranscript, with its id and the fields of the record that gave its folder; its title is explained by its Title evidence view instead). A Codex session has one per record it was found from: {{gtClass:GtLCodexSessionRecord}} and its subclasses are sources too. I keep only the selected fields, never the conversation. My Metadata view shows them; my File view, the file.
"
Class {
	#name : #GtLStoredSessionSource,
	#superclass : #Object,
	#instVars : [
		'file',
		'format',
		'metadata'
	],
	#category : #'Gt4Llm-AgentSessions-Stored sessions'
}

{ #category : #accessing }
GtLStoredSessionSource >> file [
 ^ file
]

{ #category : #accessing }
GtLStoredSessionSource >> file: anObject [
 file := anObject
]

{ #category : #accessing }
GtLStoredSessionSource >> format [
 ^ format
]

{ #category : #accessing }
GtLStoredSessionSource >> format: anObject [
 format := anObject
]

{ #category : #views }
GtLStoredSessionSource >> gtFileJsonFor: aView [
	<gtView>
	^ aView forward
		title: 'File';
		question: 'What does the file this source was read from hold?';
		object: [ file ];
		view: #gtContentsFor:
]

{ #category : #views }
GtLStoredSessionSource >> gtMetadataFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Metadata';
		priority: 0;
		question: 'Which fields did this source keep from its file, with which values?';
		items: [ metadata associations sorted: [ :a :b | a key <= b key ] ];
		column: 'Field' text: [ :aField | aField key ];
		column: 'Value' text: [ :aField | aField value printString ];
		send: [ :aField | aField value ]
]

{ #category : #accessing }
GtLStoredSessionSource >> metadata [
 ^ metadata
]

{ #category : #accessing }
GtLStoredSessionSource >> metadata: anObject [
 metadata := anObject
]

{ #category : #printing }
GtLStoredSessionSource >> printOn: aStream [
 aStream nextPutAll: format asString; nextPutAll: ': '; nextPutAll: file fullName
]
