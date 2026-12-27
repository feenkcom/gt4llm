Class {
	#name : #GtLConnectionRegistry,
	#superclass : #Object,
	#instVars : [
		'connections',
		'defaultConnection',
		'announcer'
	],
	#classInstVars : [
		'uniqueInstance'
	],
	#category : #'Gt4LlmCore-Core'
}

{ #category : #accessing }
GtLConnectionRegistry class >> cleanUniqueInstance [
	uniqueInstance ifNotNil: [ :anInstance | 
		self onRemoveUniqueInstance: anInstance ].
	uniqueInstance := nil.
]

{ #category : #cleaning }
GtLConnectionRegistry class >> cleanUp [
	self cleanUniqueInstance
]

{ #category : #accessing }
GtLConnectionRegistry class >> default [
	^ self uniqueInstance
]

{ #category : #'gt - extensions' }
GtLConnectionRegistry class >> gtConnectionsFor: aView [
	<gtClassView>
	^ aView forward
		title: 'Connections';
		priority: 10;
		object: [ self uniqueInstance ];
		view: #gtConnectionsFor:
]

{ #category : #'gt - extensions' }
GtLConnectionRegistry class >> gtInstanceButtonFor: anAction [
	<gtClassAction>
	^ anAction button
		tooltip: 'Inspect unique instance';
		priority: 10;
		icon: BrGlamorousVectorIcons playinspect;
		action: [ :aButton | aButton phlow spawnObject: self uniqueInstance]
]

{ #category : #testing }
GtLConnectionRegistry class >> hasUniqueInstance [

	^ uniqueInstance isNotNil
]

{ #category : #'class initialization' }
GtLConnectionRegistry class >> initialize [
	SessionManager default
		registerUserClassNamed: self name
]

{ #category : #accessing }
GtLConnectionRegistry class >> instance [
	<gtExample>
	^ self uniqueInstance
]

{ #category : #'private - hooks' }
GtLConnectionRegistry class >> onRemoveUniqueInstance: anInstance [
	"Classes may perform some activities on a singleton that is about to be released"

	anInstance onRemovedAsUniqueInstance
]

{ #category : #'system startup' }
GtLConnectionRegistry class >> startUp: resuming [
	resuming ifFalse: [ ^ self ].

	self cleanUniqueInstance
]

{ #category : #accessing }
GtLConnectionRegistry class >> uniqueInstance [
	^ uniqueInstance
		ifNil: [ uniqueInstance := self new
					subscribeToSystem;
					yourself ]
]

{ #category : #adding }
GtLConnectionRegistry >> addConnection: aConnection [
	| allConnections |
	connections
		lock: [ :aCollection | 
			(aCollection includes: aConnection) ifTrue: [ ^ self ].
			aCollection add: aConnection.
			allConnections := aCollection copy ].

	announcer
		announce: (GtLConnectionRegistryConnectionAdded new
				connectionRegistry: self;
				connection: aConnection;
				connections: allConnections)
]

{ #category : #accessing }
GtLConnectionRegistry >> announcer [
	^ announcer ifNil: [ announcer := Announcer new ]
]

{ #category : #cleanup }
GtLConnectionRegistry >> clearConnections [
	connections
		lock: [ :aCollection | 
			aCollection removeAll.
			defaultConnection := nil ].

	announcer
		announce: (GtLConnectionRegistryConnectionsChanged new
				connectionRegistry: self;
				connections: #())
]

{ #category : #accessing }
GtLConnectionRegistry >> connectableConnections [
	^ self connections select: [ :aConnection | aConnection isConnectable ]
]

{ #category : #utils }
GtLConnectionRegistry >> connectionFor: aProvider [
	^ connections
		lock: [ :aCollection | 
			aCollection
				detect: [ :aConnection | 
					aConnection providerClass = aProvider class
						and: [ aConnection model = aProvider modelName ] ]
				ifNone: [ nil ] ]
]

{ #category : #accessing }
GtLConnectionRegistry >> connectionWithLabel: aString [

	^ self connections detect: [ :connection |
		connection label = aString ]
]

{ #category : #accessing }
GtLConnectionRegistry >> connectionWithModelName: aString [

	^ self connections detect: [ :connection |
		connection modelName = aString ]
]

{ #category : #accessing }
GtLConnectionRegistry >> connections [
	^ connections value
]

{ #category : #accessing }
GtLConnectionRegistry >> defaultConnection [
	^ (defaultConnection isNil or: [ defaultConnection isConnectable not ])
		ifTrue: [ self connectableConnections
				ifEmpty: [ nil ]
				ifNotEmpty: [ :aConnectionsList | aConnectionsList first ] ]
		ifFalse: [ defaultConnection ]
]

{ #category : #accessing }
GtLConnectionRegistry >> defaultConnection: aConnection [
	connections
		lock: [ :aCollection | 
			defaultConnection := aConnection.
			self addConnection: aConnection ]
]

{ #category : #accessing }
GtLConnectionRegistry >> defaultConnectionWithModelName: aModelName [
	self defaultConnection: (self connectionWithModelName: aModelName)
]

{ #category : #'gt - extensions' }
GtLConnectionRegistry >> gtConnectionsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Connections';
		priority: 1;
		items: [ connections ifNotNil: [ :anObject | anObject value ] ];
		column: 'Label' text: #label;
		column: 'Provider' text: #providerName;
		column: 'Model' text: #model;
		column: 'Default'
			icon: [ :aConnection | 
				aConnection = self defaultConnection
					ifTrue: [ BrGlamorousVectorIcons accept ]
					ifFalse: [ BrGlamorousVectorIcons noIcon ] ]
			width: 60;
		column: 'Connectable'
			icon: [ :aConnection | 
				aConnection isConnectable
					ifTrue: [ BrGlamorousVectorIcons accept ]
					ifFalse: [ BrGlamorousVectorIcons noIcon ] ]
			width: 90;
		contextItemLabel: 'Make default'
			action: [ :anItem :aConnection | 
				self defaultConnection: aConnection.
				anItem anchor phlow fireViewUpdateWish ];
		updateWhen: GtLConnectionRegistryAnnouncement in: [ announcer ]
]

{ #category : #testing }
GtLConnectionRegistry >> hasConnectableConnection [
	^ self connectableConnections isNotEmpty
]

{ #category : #testing }
GtLConnectionRegistry >> hasConnectableDefaultConnection [
	^ self defaultConnection isNotNil and: [ self defaultConnection isConnectable ]
]

{ #category : #initialization }
GtLConnectionRegistry >> initialize [
	super initialize.
	
	announcer := Announcer new.
	connections := AsyncMutex for: OrderedCollection new.
	
	self updateConnections.
]

{ #category : #'private - connectors' }
GtLConnectionRegistry >> knownAnthropicConnectors [
	^ {
		GtLConnection new
			providerClass: GtLAnthropicProvider;
			label: 'Claude Opus 4.5';
			model: 'claude-opus-4-5'.
		GtLConnection new
			providerClass: GtLAnthropicProvider;
			label: 'Claude Opus 4.6';
			model: 'claude-opus-4-6'.
		GtLConnection new
			providerClass: GtLAnthropicProvider;
			label: 'Claude Opus 4.7';
			model: 'claude-opus-4-7'.
		GtLConnection new
			providerClass: GtLAnthropicProvider;
			label: 'Claude Opus 4.8';
			model: 'claude-opus-4-8'.
		GtLConnection new
			providerClass: GtLAnthropicProvider;
			label: 'Claude Fable 5';
			model: 'claude-fable-5'.
		}
]

{ #category : #'private - connectors' }
GtLConnectionRegistry >> knownCodexConnectors [
	GtLOpenAiCodexProvider isConnectable ifFalse: [ ^ #() ].

	^ {
		GtLConnection new
			providerClass: GtLOpenAiCodexProvider;
			label: 'GPT-6.3-ASTRA (Codex)';
			model: 'gpt-6.3-astra'.
		GtLConnection new
			providerClass: GtLOpenAiCodexProvider;
			label: 'GPT-6.2-SOL (Codex)';
			model: 'gpt-6.2-sol'.
		GtLConnection new
			providerClass: GtLOpenAiCodexProvider;
			label: 'GPT-6.2-ASTRA (Codex)';
			model: 'gpt-6.2-astra'.
		GtLConnection new
			providerClass: GtLOpenAiCodexProvider;
			label: 'GPT-6.1-TERRA (Codex)';
			model: 'gpt-6.1-terra'.
		GtLConnection new
			providerClass: GtLOpenAiCodexProvider;
			label: 'GPT-6.1-SOL (Codex)';
			model: 'gpt-6.1-sol'.
		GtLConnection new
			providerClass: GtLOpenAiCodexProvider;
			label: 'GPT-6-LUNA (Codex)';
			model: 'gpt-6-luna'.
		GtLConnection new
			providerClass: GtLOpenAiCodexProvider;
			label: 'GPT-6-SOL (Codex)';
			model: 'gpt-6-sol'.
		GtLConnection new
			providerClass: GtLOpenAiCodexProvider;
			label: 'GPT-6-ASTRA (Codex)';
			model: 'gpt-6-astra'.
	}
]

{ #category : #'private - connectors' }
GtLConnectionRegistry >> knownConnectors [
	^ self knownAnthropicConnectors,
		self knownOpenAiResponsesConnectors,
		self knownCodexConnectors,
		self knownOllamaConnectors
]

{ #category : #'private - accessing' }
GtLConnectionRegistry >> knownOllamaConnectors [
	"If enabled, answer the list of known Ollama connectors.
	This makes a request to the Ollama server to retrieve the list of available models."
	| provider names |

	GtLOllamaProvider isConnectable ifFalse: [ ^ #() ].

	provider := GtLOllamaProvider new.
	names := [ provider availableModels keys ]
		on: ConnectionClosed
		do: [ :ex | #() ].
	^ names sorted collect: [ :name |
		GtLConnection new
			providerClass: GtLOllamaProvider;
			label: name;
			modelName: name. ]
]

{ #category : #'private - connectors' }
GtLConnectionRegistry >> knownOpenAiResponsesConnectors [
	^ {
		GtLConnection new
			providerClass: GtLOpenAiResponsesProvider;
			label: 'GPT-6.3-ASTRA';
			model: 'gpt-6.3-astra'.
		GtLConnection new
			providerClass: GtLOpenAiResponsesProvider;
			label: 'GPT-6.2-SOL';
			model: 'gpt-6.2-sol'.
		GtLConnection new
			providerClass: GtLOpenAiResponsesProvider;
			label: 'GPT-6.2-ASTRA';
			model: 'gpt-6.2-astra'.
		GtLConnection new
			providerClass: GtLOpenAiResponsesProvider;
			label: 'GPT-6.1-TERRA';
			model: 'gpt-6.1-terra'.
		GtLConnection new
			providerClass: GtLOpenAiResponsesProvider;
			label: 'GPT-6.1-SOL';
			model: 'gpt-6.1-sol'.
		GtLConnection new
			providerClass: GtLOpenAiResponsesProvider;
			label: 'GPT-6-LUNA';
			model: 'gpt-6-luna'.
		GtLConnection new
			providerClass: GtLOpenAiResponsesProvider;
			label: 'GPT-6-SOL';
			model: 'gpt-6-sol'.
		GtLConnection new
			providerClass: GtLOpenAiResponsesProvider;
			label: 'GPT-6-ASTRA';
			model: 'gpt-6-astra'.
	}
]

{ #category : #utils }
GtLConnectionRegistry >> labelForModel: aModel [
	^ connections
		lock: [ :aCollection | 
			aCollection
				detect: [ :aConnection | aConnection model = aModel ]
				ifFound: [ :aConnection | aConnection label ifNil: [ aModel ] ]
				ifNone: [ aModel ] ]
]

{ #category : #subscriptions }
GtLConnectionRegistry >> onGtLProviderFactoryConnectabilityChanged: anAnnouncement [
	self updateConnections
]

{ #category : #'api - hooks' }
GtLConnectionRegistry >> onRemovedAsUniqueInstance [
	self unsubscribeFromSystem.

	announcer
		announce: (GtLConnectionRegistryUniqueInstanceRemoved new
				connectionRegistry: self;
				newConnectionRegistry: self class uniqueInstance)
]

{ #category : #private }
GtLConnectionRegistry >> standardDefaultConnection [
	^ GtLConnection new
		providerClass: GtLOpenAiResponsesProvider;
		label: 'GPT-6.3-ASTRA';
		model: 'gpt-6.3-astra'.
]

{ #category : #subscriptions }
GtLConnectionRegistry >> subscribeToSystem [
	SystemAnnouncer uniqueInstance weak
		when: GtLProviderFactoryConnectabilityChanged
		send: #onGtLProviderFactoryConnectabilityChanged:
		to: self
]

{ #category : #subscriptions }
GtLConnectionRegistry >> unsubscribeFromSystem [
	SystemAnnouncer uniqueInstance unsubscribe: self
]

{ #category : #initialization }
GtLConnectionRegistry >> updateConnections [
	"Update the list of connections"

	| newConnections |
	newConnections := #().
	connections
		lock: [ :aCollection | 
			aCollection
				removeAll;
				addAll: self knownConnectors.
			self defaultConnection: self standardDefaultConnection.

			newConnections := aCollection copy ].

	announcer
		announce: (GtLConnectionRegistryConnectionsChanged new
				connectionRegistry: self;
				connections: newConnections)
]
