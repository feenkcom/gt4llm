"
I describe one native conversation discovered on disk, distinct from a live ACP session. My Sources view preserves provenance. Missing directory metadata stays unknown; discovery does not imply that an adapter can resume me.
"
Class {
	#name : #GtLACPStoredSession,
	#superclass : #GtLACPObject,
	#instVars : [
		'store',
		'sessionId',
		'directory',
		'title',
		'createdAt',
		'updatedAt',
		'sources'
	],
	#category : #'Gt4Llm-ACP-Session discovery'
}

{ #category : #views }
GtLACPStoredSession class >> sessionsView: aView items: aBlock [
	^ aView columnedList
		title: 'Sessions';
		priority: 0;
		items: aBlock;
		column: 'Agent'
			text: #agentName
			width: 50;
		column: 'Title' text: #title;
		column: 'Project directory'
			text: [ :each | 
				each directory
					ifNil: [ '?' ]
					ifNotNil: [ :aDirectory | aDirectory fullName ] ];
		column: 'Session ID'
			text: [ :each | 
				each sessionId asRopedText
					glamorousCodeFont;
					glamorousCodeTinySize ];
		column: 'Time'
			text: [ :each | 
				(each updatedAt ifNil: [ each createdAt ])
					ifNil: [ '?' ]
					ifNotNil: [ :aTime | aTime printToMinute ] ]
			width: 110;
		actionUpdateButtonTooltip: 'Refresh session list'
]

{ #category : #reading }
GtLACPStoredSession >> addSource: aSource [
 sources add: aSource
]

{ #category : #accessing }
GtLACPStoredSession >> agentName [
 ^ store agentName
]

{ #category : #accessing }
GtLACPStoredSession >> createdAt [
 ^ createdAt
]

{ #category : #accessing }
GtLACPStoredSession >> createdAt: anObject [
 createdAt := anObject
]

{ #category : #accessing }
GtLACPStoredSession >> directory [
 ^ directory
]

{ #category : #accessing }
GtLACPStoredSession >> directory: anObject [
 directory := anObject
]

{ #category : #'gt - views' }
GtLACPStoredSession >> gtDetailsFor: aView [
	"Which identity and project metadata describe this stored session?"

	<gtView>
	| valueText |
	valueText := [ :value | value ifNil: [ '(unknown)' ] ifNotNil: [ :aValue | aValue asString ] ].
	^ aView details
		title: 'Details';
		priority: 5;
		row: 'Agent'
			value: [ self agentName ]
			text: valueText;
		row: 'Session ID'
			value: [ self sessionId ]
			text: valueText;
		row: 'Project directory'
			value: [ self directory ]
			text: valueText;
		row: 'Title'
			value: [ self title ]
			text: valueText;
		row: 'Created'
			value: [ self createdAt ]
			text: valueText;
		row: 'Updated'
			value: [ self updatedAt ]
			text: valueText
]

{ #category : #'gt - actions' }
GtLACPStoredSession >> gtLoadFor: anAction [
	<gtAction>
	^ anAction button
		id: #'acp-load-stored-session';
		label: 'Load session';
		icon: BrGlamorousVectorIcons play;
		priority: 10;
		action: [ :anElement | 
			| session |
			session := self load.
			GtLACPSessionRegistry current registerSession: session.
			anElement phlow spawnObject: session ]
]

{ #category : #'gt - extensions' }
GtLACPStoredSession >> gtLoadScriptFor: aView [
	"What script can I edit and run to load this session with its client and project directory?"

	<gtView>
	| script |
	script := self loadSessionScript.
	script ifNil: [ ^ aView empty ].
	^ aView explicit
		title: 'Load script';
		priority: 15;
		stencil: [ (GtPharoSnippetCoder new
				forSource: script;
				subscribeToSystem;
				asExpandedOnlyElement) vFitContentLimited ]
]

{ #category : #'gt - views' }
GtLACPStoredSession >> gtSourcesFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Sources';
		priority: 0;
		items: [ self sources ];
		column: 'Format'
			text: #format
			width: 130;
		column: 'File' text: [ :source | source file fullName ]
]

{ #category : #initialization }
GtLACPStoredSession >> initialize [
 super initialize.
 sources := OrderedCollection new.
 title := ''
]

{ #category : #loading }
GtLACPStoredSession >> load [
	^ self loadConfigureClient: [ :client |  ]
]

{ #category : #accessing }
GtLACPStoredSession >> loadConfigureClient: aBlock [
	| client |
	self directory
		ifNil: [ self
				error: 'Session found, but its project directory is unknown: '
						, self sessionId asString ].
	self directory isDirectory
		ifFalse: [ self
				error: 'The recorded project directory no longer exists: ' , self directory fullName ].
	client := self newClient.
	aBlock value: client.
	^ client loadSession: self sessionId in: self directory
]

{ #category : #accessing }
GtLACPStoredSession >> loadSessionScript [
	"Build source only; do not connect to an agent or load the session."

	| clientClassName |
	(self directory isNil or: [ self sessionId isNil ]) ifTrue: [ ^ nil ].
	clientClassName := self newClient class name.
	^ String
		streamContents: [ :stream | 
			stream
				nextPutAll: 'client := ';
				nextPutAll: clientClassName;
				nextPutAll: ' new.';
				cr;
				nextPutAll: 'client configuration requestTimeout: 6000.';
				cr;
				nextPutAll: 'session := client';
				cr;
				tab;
				nextPutAll: 'loadSession: ';
				nextPutAll: self sessionId printString;
				cr;
				tab;
				nextPutAll: 'in: ';
				nextPutAll: self directory fullName printString;
				nextPutAll: ' asFileReference.';
				cr;
				nextPutAll: 'GtLACPSessionRegistry current registerSession: session' ]
]

{ #category : #loading }
GtLACPStoredSession >> newClient [
	^ self subclassResponsibility
]

{ #category : #printing }
GtLACPStoredSession >> printOn: aStream [
 aStream nextPutAll: self agentName; nextPutAll: ' session '; nextPutAll: sessionId.
 directory ifNotNil: [ aStream nextPutAll: ' in '; nextPutAll: directory fullName ]
]

{ #category : #accessing }
GtLACPStoredSession >> sessionId [
 ^ sessionId
]

{ #category : #accessing }
GtLACPStoredSession >> sessionId: anObject [
 sessionId := anObject
]

{ #category : #accessing }
GtLACPStoredSession >> sortKey [
	^ self updatedAt
		ifNil: [ self createdAt ifNil: [ '' ] ifNotNil: [ :date | date asString ] ]
		ifNotNil: [ :date | date asString ]
]

{ #category : #accessing }
GtLACPStoredSession >> sources [
 ^ sources
]

{ #category : #accessing }
GtLACPStoredSession >> store [
 ^ store
]

{ #category : #accessing }
GtLACPStoredSession >> store: anObject [
 store := anObject
]

{ #category : #accessing }
GtLACPStoredSession >> title [
 ^ title
]

{ #category : #accessing }
GtLACPStoredSession >> title: anObject [
 title := anObject
]

{ #category : #accessing }
GtLACPStoredSession >> updatedAt [
 ^ updatedAt
]

{ #category : #accessing }
GtLACPStoredSession >> updatedAt: anObject [
 updatedAt := anObject
]
