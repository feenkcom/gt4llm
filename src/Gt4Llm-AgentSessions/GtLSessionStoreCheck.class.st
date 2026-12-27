"
I am the check of the files of every session of one store: what could not be read or used in them, and how many sessions were checked.

A store's own issues are only what it met while it listed its sessions, so that its Read problems view stays cheap. The problems of the sessions' own files are found only when asked: {{gtMethod:GtLSessionStore>>#checkSessions}} makes me, and the Check every session action of the store's Read problems view opens me in the next pane. I am made at that moment, from {{gtMethod:GtLSessionStore>>#sessionIssues}}, and I keep the problems, not the files: a Claude Code session reads its transcript whole for them, while a Codex thread's come from what listing it read.

My print string names the store and what was found. My Session problems view lists the problems, one row each, or says that every session was checked and none has a problem.

{{gtExample:GtLSessionStoreExamples>>#checkingEverySessionListsTheirProblems|codeExpanded=false|previewExpanded=true|previewShow=#gtProblemsFor:|previewHeight=150}}
"
Class {
	#name : #GtLSessionStoreCheck,
	#superclass : #Object,
	#instVars : [
		'store',
		'sessionCount',
		'problems'
	],
	#category : #'Gt4Llm-AgentSessions-Stores'
}

{ #category : #'instance creation' }
GtLSessionStoreCheck class >> ofStore: aStore [
	"The check of the files of every session of aStore, made now."

	^ self new setStore: aStore
]

{ #category : #views }
GtLSessionStoreCheck >> gtProblemsFor: aView [
	<gtView>
	| aQuestion |
	aQuestion := 'What could not be read or used in the files of this store''s sessions: which file, which line, and why?'.
	problems isEmpty
		ifTrue: [ ^ aView textEditor
				title: 'Session problems';
				priority: 1;
				question: aQuestion;
				text: [ self summary ] ].
	^ (GtLStoredSessionProblem problemsView: aView items: [ problems ])
		title: 'Session problems';
		priority: 1;
		question: aQuestion
]

{ #category : #printing }
GtLSessionStoreCheck >> printOn: aStream [
	aStream
		nextPutAll: 'Session problems of ';
		print: store;
		nextPutAll: ': ';
		print: sessionCount;
		nextPutAll: (sessionCount = 1 ifTrue: [ ' session checked, ' ] ifFalse: [ ' sessions checked, ' ]);
		nextPutAll: (problems isEmpty
				ifTrue: [ 'no problem' ]
				ifFalse: [ problems size printString , (problems size = 1 ifTrue: [ ' problem' ] ifFalse: [ ' problems' ]) ])
]

{ #category : #accessing }
GtLSessionStoreCheck >> problems [
	^ problems
]

{ #category : #accessing }
GtLSessionStoreCheck >> sessionCount [
	^ sessionCount
]

{ #category : #initialization }
GtLSessionStoreCheck >> setStore: aStore [
	store := aStore.
	sessionCount := aStore allSessions size.
	problems := aStore sessionIssues asArray
]

{ #category : #accessing }
GtLSessionStoreCheck >> store [
	^ store
]

{ #category : #accessing }
GtLSessionStoreCheck >> summary [
	"What the check found, in one sentence."

	sessionCount = 0 ifTrue: [ ^ 'The store has no sessions to check.' ].
	problems isEmpty
		ifTrue: [ ^ sessionCount = 1
				ifTrue: [ 'The one session was checked, and it has no problem.' ]
				ifFalse: [ 'All ' , sessionCount printString , ' sessions were checked, and none has a problem.' ] ].
	^ (sessionCount = 1 ifTrue: [ 'The one session was checked; it has ' ] ifFalse: [ sessionCount printString , ' sessions were checked; they have ' ])
		, problems size printString , (problems size = 1 ifTrue: [ ' problem.' ] ifFalse: [ ' problems.' ])
]
