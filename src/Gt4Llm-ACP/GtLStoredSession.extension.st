Extension { #name : #GtLStoredSession }

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> acpRegistry [
	"The registry Continue goes through: the one of the overview that opened me (it hands me its own, acpRegistry:), else the image's."
	^ (self propertyAt: #acpRegistry ifAbsent: [ nil ]) ifNil: [ GtLACPSessionRegistry current ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> acpRegistry: aRegistry [
	self propertyAt: #acpRegistry put: aRegistry
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> acpSessionIn: aRegistry [
	^ self acpSessionIn: aRegistry configureClient: [ :aClient | ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> acpSessionIn: aRegistry configureClient: aBlock [
	"Continue, through aRegistry: my one live session there if there is one (aBlock is then not run), else mine continued and registered, so that two Continues never start two adapters on my file. aBlock gets my new client before it starts the adapter."

	^ aRegistry sessionForStoredSession: self configureClient: aBlock
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> canContinue [
	^ self directory notNil and: [ self sessionId notNil ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> checkedDirectory [
	"My folder, absolute; an error before any adapter starts when it is unknown or gone."
	self directory ifNil: [ ^ self error: 'Session found, but its project directory is unknown: ' , self sessionId asString ].
	self directory isDirectory ifFalse: [ ^ self error: 'The recorded project directory no longer exists: ' , self directory fullName ].
	^ self directory asFileReference asAbsolute
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> continueAcpSession [
	^ self continueAcpSessionConfiguringClient: [ :aClient | ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> continueAcpSessionBuiltBy: aBlock with: aClient [
	"Go on with the agent, on one connection: the adapter starts once, and its capabilities choose. With session/resume, the session built from my file (aBlock, run only then) becomes aClient's own session and goes live without a replay, keeping its turns. Without it, the adapter loads me on the same connection (session/load replays into a new session; both adapters then append records to my file), and the session says so in its note when my kind would rather resume (noteOfLoadWithoutResume). When either fails, aClient keeps no session of it and the connection is stopped."

	| aDirectory aConnection aSession |
	aDirectory := self checkedDirectory.
	aConnection := aClient connectionIn: aDirectory.
	^ [ (aConnection capabilities notNil
		and: [ aConnection capabilities supportsResume ])
		ifTrue: [ aSession := aBlock value.
			aClient
				adoptSession: aSession
				in: aDirectory
				connection: aConnection.
			aSession remoteSessionId: self sessionId.
			aSession
				reopen;
				yourself ]
		ifFalse: [ aSession := aClient
					loadSession: self sessionId
					in: aDirectory
					connection: aConnection.
			aSession note: self noteOfLoadWithoutResume.
			aSession ] ]
		on: Error
		do: [ :anError | 
			aClient sessions
				removeAllSuchThat: [ :each | each == aSession or: [ each connection == aConnection ] ].
			aConnection stop.
			anError pass ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> continueAcpSessionConfiguringClient: aBlock [
	"My ACP session, live: built from my file and resumed when the agent can, else loaded, with a note for a kind that would rather resume (noteOfLoadWithoutResume). aBlock gets my new client before it starts the adapter."

	| aClient |
	aClient := self newClient.
	aBlock value: aClient.
	^ self continueAcpSessionBuiltBy: [ self newAcpSession ] with: aClient
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> continueFrom: anElement [
	^ self
		continueFrom: anElement
		thenDo: [ :aSession | anElement phlow spawnObject: aSession ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> continueFrom: anElement thenDo: aBlock [
	"Continue from a view: in a process of its own (starting the adapter and resuming never block the UI), through my acpRegistry; aBlock gets the session in the UI process of anElement, a failure is a notification there. Answers the process."

	| aRegistry |
	aRegistry := self acpRegistry.
	^ [ [ | aSession |
	aSession := self acpSessionIn: aRegistry.
	BlTaskAction enqueueElement: anElement action: [ aBlock value: aSession ] ]
		on: Error
		do: [ :anError | 
			self
				notifyContinueFailure: 'Could not continue the session: ' , anError messageText asString
				in: anElement ] ] forkNamed: 'Continue a stored session'
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> continueScript [
	"The script that continues me: it finds me again as Continue does (lookupScript), so its client reaches the same store; build source only."
	(self directory isNil or: [ self sessionId isNil ]) ifTrue: [ ^ nil ].
	^ self lookupScript
		ifNotNil: [ :aLookup | aLookup , String cr , 'session := stored acpSessionIn: GtLACPSessionRegistry current' ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> gtContinueFor: anAction [
	"Also in the context menu of a list of sessions (GtLStoredSessionsListTarget). There I continue from the row's element, the host, since the menu item leaves the scene before the chat opens; a button without a host continues from itself."

	<gtAction>
	self canContinue ifFalse: [ ^ anAction noAction ].
	^ anAction button
		id: #'acp-continue-stored-session';
		label: 'Continue';
		tooltip: 'Go on with the agent: resume this session (or load it, when the agent cannot resume)';
		icon: BrGlamorousVectorIcons play;
		priority: 10;
		addTarget: GtLStoredSessionsListTarget;
		action: [ :aButton :aHostElement | self continueFrom: (aHostElement ifNil: [ aButton ]) ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> gtContinueScriptFor: aView [
	<gtView>
	| aScript |
	aScript := self continueScript.
	aScript ifNil: [ ^ aView empty ].
	^ aView explicit
		title: 'Continue script';
		priority: 15;
		question: 'Which Smalltalk script continues this stored session in a live ACP session, to run or adapt it?';
		stencil: [ (GtPharoSnippetCoder new forSource: aScript; subscribeToSystem; asExpandedOnlyElement) vFitContentLimited ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> gtLoadFor: anAction [
	"The Load action, beside Continue: loads by replay and registers the session in my acpRegistry (the image's unless an overview handed me its own). Not shown, as Continue is not, without the folder or the id Load needs; the read problems say why."

	<gtAction>
	(self directory isNil or: [ self sessionId isNil ])
		ifTrue: [ ^ anAction noAction ].
	^ anAction button
		id: #'acp-load-stored-session';
		label: 'Load session';
		icon: BrGlamorousVectorIcons play;
		priority: 11;
		action: [ :anElement | 
			| aSession |
			aSession := self load.
			self acpRegistry registerSession: aSession.
			anElement phlow spawnObject: aSession ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> gtLoadScriptFor: aView [
	"The Load script view."
	<gtView>
	| aScript |
	aScript := self loadSessionScript.
	aScript ifNil: [ ^ aView empty ].
	^ aView explicit
		title: 'Load script';
		priority: 16;
		question: 'Which Smalltalk script loads this stored session by a replay into a new ACP session, to run or adapt it?';
		stencil: [ (GtPharoSnippetCoder new forSource: aScript; subscribeToSystem; asExpandedOnlyElement) vFitContentLimited ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> load [
	"Load (session/load, a replay into a new session; both adapters append to my file then), for Codex too. Continue (continueAcpSession, acpSessionIn:) resumes instead when the agent can."

	^ self loadConfigureClient: [ :aClient |  ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> loadConfigureClient: aBlock [
	"my folder checked (before any client is made), my new client configured by aBlock, then its loadSession:in:."
	| aDirectory aClient |
	aDirectory := self checkedDirectory.
	aClient := self newClient.
	aBlock value: aClient.
	^ aClient loadSession: self sessionId in: aDirectory
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> loadSessionScript [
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
				cr.
			self printClientConfigurationScriptOn: stream.
			stream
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

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> lookupScript [
	"The statement that finds me again, assigning stored: a lookup of my id in my store's root; nil when my store has no root."
	(store isNil or: [ store rootDirectory isNil ]) ifTrue: [ ^ nil ].
	^ String
		streamContents: [ :aStream | 
			aStream
				nextPutAll: 'stored := (';
				nextPutAll: store class name;
				nextPutAll: ' on: ';
				print: store rootDirectory fullName;
				nextPutAll: ' asFileReference) storedSessionWithId: ';
				print: self sessionId;
				nextPutAll: ' ifAbsent: [ nil ].' ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> newAcpSession [
	"A GtLACPSession built from my file, without an adapter; Continue resumes it (continueAcpSessionBuiltBy:with:)."

	^ GtLACPStoredSessionBuilder sessionFromStoredSession: self
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> newClient [
	^ self subclassResponsibility
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> noteOfLoadWithoutResume [
	"The note of the session a Continue loads by replay because the adapter cannot resume (continueAcpSessionBuiltBy:with:), or nil when loading is how my kind continues then."

	^ nil
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> notifyContinueFailure: aString in: anElement [
	BlTaskAction
		enqueueElement: anElement
		action: [ anElement showNotification: (GtNotificationMessage new showNotifications; message: aString) ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLStoredSession >> printClientConfigurationScriptOn: aStream [
	"The lines of the Load script that configure its client as my newClient is: my store's root, when it is named to clients."

	| clientEnvironment |
	clientEnvironment := store
			ifNil: [ Dictionary new ]
			ifNotNil: [ :aStore | aStore clientEnvironment ].
	clientEnvironment keys sorted
		do: [ :aName | 
			aStream
				nextPutAll: 'client configuration environment at: ';
				nextPutAll: aName printString;
				nextPutAll: ' put: ';
				nextPutAll: (clientEnvironment at: aName) printString;
				nextPutAll: '.';
				cr ]
]
