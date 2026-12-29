"
I am the client side of the Agent Client Protocol for one agent: I start the agent's ACP adapter and open {{gtClass:GtLACPSession}} objects on it.

Each session I start ({{gtMethod:GtLACPClient>>#startSessionIn:}}) or load ({{gtMethod:GtLACPClient>>#loadSession:in:}}) gets a {{gtClass:GtLACPConnection}} of its own, over a transport that my {{gtMethod:GtLACPClient>>#transportFactory}} makes: by default a {{gtClass:GtLACPStdioTransport}} on a {{gtClass:GtLACPProcess}} of my configuration. Subagent sessions share the connection of their parent. The session's directory must exist; when starting fails, I stop the connection and the error reaches the caller. {{gtMethod:GtLACPClient>>#stop}} stops all my connections. A subclass names its agent ({{gtMethod:GtLACPClaudeCodeClient>>#displayName}}, {{gtMethod:GtLACPCodexClient>>#displayName}}) and its configuration ({{gtMethod:GtLACPClient>>#defaultConfiguration}}). {{gtClass:GtLACPExamples}} shows how to use me.
"
Class {
	#name : #GtLACPClient,
	#superclass : #GtLACPObject,
	#instVars : [
		'configuration',
		'sessions',
		'connections',
		'transportFactory'
	],
	#classInstVars : [
		'lastSessionDirectory'
	],
	#category : #'Gt4Llm-ACP-Core'
}

{ #category : #accessing }
GtLACPClient class >> lastSessionDirectory [
	^ lastSessionDirectory
]

{ #category : #accessing }
GtLACPClient class >> lastSessionDirectory: aDirectory [
	lastSessionDirectory := aDirectory
]

{ #category : #accessing }
GtLACPClient class >> sessionPickerDirectory [
	self lastSessionDirectory
		ifNotNil: [ :aDirectory | aDirectory isDirectory ifTrue: [ ^ aDirectory ] ].
	^ FileLocator imageDirectory
]

{ #category : #sessions }
GtLACPClient >> adoptSession: aSession in: aDirectory connection: aConnection [
	"A session built elsewhere, such as from a stored session's file, becomes mine, as one I make with newSessionIn:connection: is: it gets me, the folder made absolute, the connection and my system prompt (session/resume sends it), and it is one of my sessions."

	aSession
		client: self;
		directory: aDirectory asFileReference asAbsolute;
		connection: aConnection;
		systemPrompt: configuration systemPrompt.
	sessions add: aSession.
	^ aSession
]

{ #category : #sessions }
GtLACPClient >> applyPreferencesTo: aSession [
 configuration mode ifNotNil: [ :value | aSession setMode: value ].
 configuration model ifNotNil: [ :value | aSession setModel: value ]
]

{ #category : #commands }
GtLACPClient >> commandClassFor: aDictionary [
	^ GtLACPCommand
]

{ #category : #commands }
GtLACPClient >> commandFrom: aDictionary for: aSession [
	^ (self commandClassFor: aDictionary) new
		session: aSession;
		data: aDictionary;
		yourself
]

{ #category : #accessing }
GtLACPClient >> configuration [
 ^ configuration
]

{ #category : #accessing }
GtLACPClient >> configuration: anObject [
 configuration := anObject
]

{ #category : #sessions }
GtLACPClient >> connectionIn: aDirectory [
 | aConnection |
 configuration validate.
 aConnection := GtLACPConnection new
  requestTimeout: configuration requestTimeout;
  transport: (transportFactory value: configuration value: aDirectory);
  yourself.
 connections add: aConnection.
 [ aConnection start.
 configuration authenticationMethod ifNotNil: [ :method | aConnection authenticate: method ] ]
  on: Error do: [ :ex | aConnection stop. ex pass ].
 ^ aConnection
]

{ #category : #accessing }
GtLACPClient >> connections [
 ^ connections
]

{ #category : #accessing }
GtLACPClient >> connections: anObject [
 connections := anObject
]

{ #category : #accessing }
GtLACPClient >> defaultConfiguration [
 ^ self subclassResponsibility
]

{ #category : #views }
GtLACPClient >> gtConfigurationFor: aView [
 <gtView>
 ^ aView forward title: 'Launch'; priority: 5;
  object: [ configuration ]; view: #gtLaunchFor:
]

{ #category : #views }
GtLACPClient >> gtConnectionsFor: aView [
 <gtView>
 ^ aView list title: 'Connections'; priority: 20; items: [ connections ]; itemText: #yourself; actionUpdateButtonTooltip: 'Refresh connections'
]

{ #category : #views }
GtLACPClient >> gtSessionsFor: aView [
 <gtView>
 ^ aView list title: 'Sessions'; priority: 20; items: [ sessions ]; itemText: #yourself; actionUpdateButtonTooltip: 'Refresh sessions'
]

{ #category : #'gt - extensions' }
GtLACPClient >> gtStartSessionFor: anAction [
	<gtAction>
	^ anAction dropdown
		label: 'Start session in directory';
		priority: 1;
		content: [ :aDropdown | 
			self
				newSessionDirectorySelectorFor: aDropdown
				registry: GtLACPSessionRegistry current ]
]

{ #category : #actions }
GtLACPClient >> gtStopFor: anAction [
	<gtAction>
	^ anAction button
		label: 'Stop all';
		priority: 50;
		action: [ self stop ]
]

{ #category : #accessing }
GtLACPClient >> initialize [
	super initialize.
	configuration := self defaultConfiguration.
	sessions := OrderedCollection new.
	connections := OrderedCollection new.
	transportFactory := [ :aConfiguration :aDirectory | 
		GtLACPStdioTransport new
			agentProcess: (GtLACPProcess new
					configuration: aConfiguration;
					directory: aDirectory;
					yourself);
			yourself ]
]

{ #category : #sessions }
GtLACPClient >> loadSession: anId in: aDirectory [
	| aConnection |
	aDirectory asFileReference isDirectory
		ifFalse: [ self error: 'Session directory must exist' ].
	aConnection := self connectionIn: aDirectory asFileReference asAbsolute.
	^ [ self
		loadSession: anId
		in: aDirectory
		connection: aConnection ]
		on: Error
		do: [ :ex | 
			aConnection stop.
			ex pass ]
]

{ #category : #sessions }
GtLACPClient >> loadSession: anId in: aDirectory connection: aConnection [
	"session/load of anId on a connection already started: the agent replays the session into a new session of mine."

	^ (self newSessionIn: aDirectory connection: aConnection)
		load: anId;
		yourself
]

{ #category : #'gt - actions' }
GtLACPClient >> newSessionDirectorySelectorFor: aDropdown registry: aRegistry [
	"Share the resizable directory picker between the client and registry actions."

	^ BrFileSelector new
		folder: self class sessionPickerDirectory;
		hExact: 464;
		vExact: 400;
		addAptitude: BrGlamorousPopoverResizableAptitude new;
		padding: (BlInsets all: 10);
		buttonLabel: 'Start session';
		buttonId: #'acp-start-session-button';
		fileFilterBlock: [ :aFile | aFile isDirectory ];
		okAction: [ :aDirectory :anOkButton | 
			self class lastSessionDirectory: aDirectory.
			anOkButton fireEvent: BrDropdownHideWish new.
			[ aRegistry
				newSessionWithClient: self
				in: aDirectory
				onCreated: [ :aNewSession | 
					aDropdown
						enqueueTask: (BlTaskAction new action: [ aDropdown phlow spawnObject: aNewSession ]) ] ]
				fork ]
]

{ #category : #sessions }
GtLACPClient >> newSessionIn: aDirectory connection: aConnection [
	| aSession |
	aSession := GtLACPSession new
			client: self;
			directory: aDirectory asFileReference asAbsolute;
			connection: aConnection;
			systemPrompt: configuration systemPrompt;
			yourself.
	sessions add: aSession.
	^ aSession
]

{ #category : #'private - lifecycle' }
GtLACPClient >> restartConnection: aConnection in: aDirectory [
	"Keep the connection and its subscribers; replace only the stopped transport."

	aConnection isStopped
		ifFalse: [ self error: 'Only a stopped connection can be restarted' ].
	configuration validate.
	aConnection
		requestTimeout: configuration requestTimeout;
		transport: (transportFactory value: configuration value: aDirectory);
		lastError: nil.
	[ aConnection start.
	configuration authenticationMethod
		ifNotNil: [ :method | aConnection authenticate: method ] ]
		on: Error
		do: [ :error | 
			aConnection stop.
			error pass ].
	^ aConnection
]

{ #category : #accessing }
GtLACPClient >> sessionCreationMetadataFor: aConnection [
	^ Dictionary new
]

{ #category : #accessing }
GtLACPClient >> sessions [
 ^ sessions
]

{ #category : #accessing }
GtLACPClient >> sessions: anObject [
 sessions := anObject
]

{ #category : #sessions }
GtLACPClient >> startSessionIn: aDirectory [
	^ self startSessionIn: aDirectory onCreated: [ :aSession |  ]
]

{ #category : #sessions }
GtLACPClient >> startSessionIn: aDirectory onCreated: aBlock [
	"Expose the local session before waiting for session/new and preferences."

	| aReference aConnection aSession |
	aReference := aDirectory asFileReference asAbsolute.
	aReference isDirectory ifFalse: [ self error: 'Session directory must exist' ].
	aConnection := self connectionIn: aReference.
	[ aSession := self newSessionIn: aReference connection: aConnection.
	aBlock value: aSession.
	aSession create.
	self applyPreferencesTo: aSession ]
		on: Error
		do: [ :ex | 
			aConnection stop.
			ex pass ].
	^ aSession
]

{ #category : #lifecycle }
GtLACPClient >> stop [
 connections do: #stop
]

{ #category : #accessing }
GtLACPClient >> transportFactory [
 ^ transportFactory
]

{ #category : #accessing }
GtLACPClient >> transportFactory: anObject [
 transportFactory := anObject
]
