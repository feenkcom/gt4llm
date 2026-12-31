"
I am the sessions a {{gtClass:GtLStoredSessionTool}} moves through when it is expanded in the navigation: those of one store ({{gtClass:GtLSessionStore}}), newest first, or only those of the project folder of the session shown ({{gtMethod:GtLStoredSessionNavigation>>#folderOnly:}}).

I read the store's folder once, when my sessions are first asked for ({{gtMethod:GtLStoredSessionNavigation>>#sessions}}), and the titles of the rows in view; the sidebar and the searches ask from processes of their own, so a read and a list wait for each other. My searches ({{gtPragma:gtSearch}}) never read a conversation, nor does the preview of a session they found ({{gtMethod:GtLStoredSession>>#searchPreviewElement}}):
- Sessions matches the substring of a session's title, project folder, id, last update and agent ({{gtMethod:GtLStoredSession>>#searchText}}), all of them what listing read;
- First prompts matches the first line of a session's first prompt: on its first query it reads the first 64 KB of every session's file, also of a session whose title came from elsewhere, and keeps the lines ({{gtMethod:GtLStoredSession>>#firstPromptLine}}); on a large store that first query takes a while.

{{gtMethod:GtLStoredSessionNavigation class>>#forSession:}} takes the session's own store when it has read its folder; a store made to look up one session (see {{gtMethod:GtLSessionStore>>#hasRead}}) is not a list, so I make a store of my own on the same folder; without a folder there is nothing to move through.

A consumer that prepared the session it opened (ACP hands it the registry its Continue goes through) gives it a block that prepares the others too ({{gtMethod:GtLStoredSession>>#sessionPreparation:}}): each session the viewer shows in its place or opens from it (its parent, a sub-agent) is prepared with it ({{gtMethod:GtLStoredSession>>#prepareOther:}}).

{{gtExample:GtLStoredSessionNavigationExamples>>#navigationListsTheSessionsOfTheStore|codeExpanded=false|previewExpanded=true|previewShow=#gtSessionsFor:|previewHeight=150}}
"
Class {
	#name : #GtLStoredSessionNavigation,
	#superclass : #Object,
	#instVars : [
		'store',
		'session',
		'folderOnly',
		'firstPromptLines',
		'lock'
	],
	#category : #'Gt4Llm-AgentSessions-UI-Tool'
}

{ #category : #'instance creation' }
GtLStoredSessionNavigation class >> forSession: aStoredSession [
	"The sessions of aStoredSession's store, when it has read its folder; else of a store made on its folder; nil when it has no folder."

	| aStore |
	aStore := aStoredSession store ifNil: [ ^ nil ].
	aStore hasRead
		ifFalse: [ aStore rootDirectory ifNil: [ ^ nil ].
			aStore := aStore class on: aStore rootDirectory ].
	^ self store: aStore session: aStoredSession
]

{ #category : #'instance creation' }
GtLStoredSessionNavigation class >> store: aStore session: aStoredSession [
	^ self new setStore: aStore session: aStoredSession
]

{ #category : #accessing }
GtLStoredSessionNavigation >> agentName [
	^ store agentName
]

{ #category : #testing }
GtLStoredSessionNavigation >> canShowFolderOnly [
	^ session directory notNil
]

{ #category : #searching }
GtLStoredSessionNavigation >> firstPromptLineOf: aStoredSession [
	"The first line of aStoredSession's first prompt, read once and kept: a search asks it of every session at each query."

	| aKey aLine |
	aKey := aStoredSession sessionId.
	aLine := lock critical: [ firstPromptLines at: aKey ifAbsent: [ nil ] ].
	aLine ifNotNil: [ ^ aLine ].
	aLine := aStoredSession firstPromptLine.
	lock critical: [ firstPromptLines at: aKey put: aLine ].
	^ aLine
]

{ #category : #accessing }
GtLStoredSessionNavigation >> folderOnly [
	^ folderOnly
]

{ #category : #accessing }
GtLStoredSessionNavigation >> folderOnly: aBoolean [
	folderOnly := aBoolean
]

{ #category : #searching }
GtLStoredSessionNavigation >> gtFirstPromptsSearchFor: aSearch [
	<gtSearch>
	^ aSearch list
		priority: 20;
		title: 'First prompts';
		items: [ self sessions ];
		itemName: [ :aSession | self firstPromptLineOf: aSession ];
		filterBySubstring: [ :aSession | self firstPromptLineOf: aSession ];
		previewElement: [ :aSession | aSession searchPreviewElement ];
		wantsToDisplayOnEmptyQuery: false
]

{ #category : #views }
GtLStoredSessionNavigation >> gtSessionsFor: aView [
	<gtView>
	^ (GtLStoredSession sessionsView: aView items: [ self sessions ])
		question: 'Which sessions does the tool move through, newest first?'
]

{ #category : #searching }
GtLStoredSessionNavigation >> gtSessionsSearchFor: aSearch [
	<gtSearch>
	^ aSearch list
		priority: 10;
		title: 'Sessions';
		items: [ self sessions ];
		itemName: [ :aSession | aSession titleOrId ];
		filterBySubstring: [ :aSession | aSession searchText ];
		previewElement: [ :aSession | aSession searchPreviewElement ];
		wantsToDisplayOnEmptyQuery: true
]

{ #category : #printing }
GtLStoredSessionNavigation >> printOn: aStream [
	aStream
		nextPutAll: 'Navigation of ';
		print: store.
	folderOnly ifTrue: [ aStream nextPutAll: ', this folder only' ]
]

{ #category : #reading }
GtLStoredSessionNavigation >> refresh [
	"Read my store's folder again, and forget the first prompts read; no list is made while it reads."

	lock
		critical: [ store read.
			firstPromptLines removeAll ]
]

{ #category : #accessing }
GtLStoredSessionNavigation >> session [
	"The session the tool shows."

	^ session
]

{ #category : #accessing }
GtLStoredSessionNavigation >> session: aStoredSession [
	session := aStoredSession
]

{ #category : #accessing }
GtLStoredSessionNavigation >> sessions [
	"The sessions of my store, newest first; only those of the session's project folder when I show that folder only. My store reads its folder the first time. The sidebar and the searches ask from processes of their own: one read at a time, and no list while it runs, so that none sees a part of the store."

	^ lock
		critical: [ store hasRead ifFalse: [ store read ].
			(folderOnly and: [ self canShowFolderOnly ])
				ifTrue: [ (store forDirectory: session directory) sessions ]
				ifFalse: [ store sessions ] ]
]

{ #category : #initialization }
GtLStoredSessionNavigation >> setStore: aStore session: aStoredSession [
	store := aStore.
	session := aStoredSession.
	folderOnly := false.
	firstPromptLines := Dictionary new.
	lock := Mutex new
]

{ #category : #accessing }
GtLStoredSessionNavigation >> store [
	^ store
]
