"
I am an issue a store or a stored session met while reading its files: the file, the line when known, and why.

Finding and listing sessions never fails on a bad file. A missing root folder, a line that is not JSON, an invalid time, a record of another session, a conflicting project folder or a compressed rollout that is not decoded each becomes one of me, and the reading goes on. A stored session answers its own issues with issues, and a store those it met while it read its folder ({{gtMethod:GtLSessionStore>>#issues}}; {{gtMethod:GtLSessionStore>>#sessionIssues}} gathers those of all its sessions). Both list them in a Read problems view, the one list {{gtMethod:GtLStoredSessionProblem class>>#problemsView:items:}} builds; the store's has a Check every session action, which opens the issues of all its sessions in the next pane ({{gtClass:GtLSessionStoreCheck}}).

A problem of reading a conversation into entries is a {{gtClass:GtLReadProblem}} instead.
"
Class {
	#name : #GtLStoredSessionProblem,
	#superclass : #Object,
	#instVars : [
		'file',
		'lineNumber',
		'description',
		'offset'
	],
	#category : #'Gt4Llm-AgentSessions-Stored sessions'
}

{ #category : #views }
GtLStoredSessionProblem class >> problemsView: aView items: aBlock [
	"The list of read problems that a store and its stored sessions share; each caller gives it its priority and question."

	^ aView columnedList
		title: 'Read problems';
		items: aBlock;
		column: 'File' text: [ :anIssue | anIssue file fullName ];
		column: 'Line' text: [ :anIssue | anIssue lineNumber ifNil: [ '' ] ] width: 60;
		column: 'Reason' text: [ :anIssue | anIssue description ]
]

{ #category : #accessing }
GtLStoredSessionProblem >> description [
 ^ description
]

{ #category : #accessing }
GtLStoredSessionProblem >> description: anObject [
 description := anObject
]

{ #category : #accessing }
GtLStoredSessionProblem >> file [
 ^ file
]

{ #category : #accessing }
GtLStoredSessionProblem >> file: anObject [
 file := anObject
]

{ #category : #views }
GtLStoredSessionProblem >> gtDetailsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Read problem';
		priority: 0;
		question: 'Which file and line does this issue concern, and why could it not be read or used?';
		items: [ {'File' -> file.
				'Line' -> lineNumber.
				'Byte offset' -> offset.
				'Reason' -> description} ];
		column: 'Property' text: [ :aRow | aRow key ];
		column: 'Value' text: [ :aRow | aRow value ifNil: [ '' ] ifNotNil: [ :aValue | aValue gtDisplayString ] ];
		send: [ :aRow | aRow value ]
]

{ #category : #accessing }
GtLStoredSessionProblem >> lineNumber [
 ^ lineNumber
]

{ #category : #accessing }
GtLStoredSessionProblem >> lineNumber: anObject [
 lineNumber := anObject
]

{ #category : #accessing }
GtLStoredSessionProblem >> offset [
	"The byte offset of the line in its file, when known."
	^ offset
]

{ #category : #accessing }
GtLStoredSessionProblem >> offset: anInteger [
	offset := anInteger
]

{ #category : #printing }
GtLStoredSessionProblem >> printOn: aStream [
 aStream nextPutAll: description; nextPutAll: ' — '; nextPutAll: file fullName
]
