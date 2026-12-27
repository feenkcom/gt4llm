"
I am the sessions of a store that were recorded in one project folder.

{{gtMethod:GtLSessionStore>>#forDirectory:}} makes me for an exact folder. I read nothing myself: I select among the sessions the store has read, so send {{gtMethod:GtLSessionStore>>#read}} first. {{gtMethod:GtLStoredSessionQuery>>#sessions}} are those whose records name that folder. {{gtMethod:GtLStoredSessionQuery>>#unresolvedSessions}} are those whose records name no folder, so they may or may not belong to it: my Unknown directory view lists them apart rather than guess. My Read problems view is the store's.
"
Class {
	#name : #GtLStoredSessionQuery,
	#superclass : #Object,
	#instVars : [
		'store',
		'directory'
	],
	#category : #'Gt4Llm-AgentSessions-Stored sessions'
}

{ #category : #accessing }
GtLStoredSessionQuery >> directory [
 ^ directory
]

{ #category : #accessing }
GtLStoredSessionQuery >> directory: anObject [
 directory := anObject
]

{ #category : #views }
GtLStoredSessionQuery >> gtIssuesFor: aView [
	<gtView>
	^ aView forward
		title: 'Read problems';
		priority: 10;
		question: 'What could the store of this query not read or not use: which file, which line, and why?';
		object: [ store ];
		view: #gtIssuesFor:
]

{ #category : #views }
GtLStoredSessionQuery >> gtUnresolvedFor: aView [
	<gtView>
	^ (GtLStoredSession sessionsView: aView items: [ self unresolvedSessions ])
		title: 'Unknown directory';
		priority: 5;
		question: 'Which sessions of the store name no project folder, so that they may or may not belong to this folder?'
]

{ #category : #printing }
GtLStoredSessionQuery >> printOn: aStream [
 aStream nextPutAll: store agentName; nextPutAll: ' sessions in '; nextPutAll: directory fullName
]

{ #category : #querying }
GtLStoredSessionQuery >> sessions [
 ^ store sessions select: [ :session | session directory = directory ]
]

{ #category : #accessing }
GtLStoredSessionQuery >> store [
 ^ store
]

{ #category : #accessing }
GtLStoredSessionQuery >> store: anObject [
 store := anObject
]

{ #category : #querying }
GtLStoredSessionQuery >> unresolvedSessions [
 ^ store sessions select: [ :session | session directory isNil ]
]
