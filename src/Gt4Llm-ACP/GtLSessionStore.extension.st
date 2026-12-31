Extension { #name : #GtLSessionStore }

{ #category : #'*Gt4Llm-ACP' }
GtLSessionStore >> clientEnvironment [
	"What a client of my sessions needs in its environment: my root, when it was given to me (on:, forUser) and is not the agent's default folder. The agent finds its default folder itself, and naming Claude Code's would move where it keeps its settings and login. A root found from where a session file is (onFileOf:) is only a guess, so it is not named: a folder that merely holds a projects folder has no login."

	(rootDirectory isNil
		or: [ self isRootFoundFromFile or: [ rootDirectory = self defaultDirectoryInHome ] ])
		ifTrue: [ ^ Dictionary new ].
	^ Dictionary new
		at: self rootVariableName put: rootDirectory fullName;
		yourself
]

{ #category : #'*Gt4Llm-ACP' }
GtLSessionStore >> configureClient: aClient [
	self clientEnvironment
		keysAndValuesDo: [ :aName :aValue | aClient configuration environment at: aName put: aValue ].
	^ aClient
]

{ #category : #'*Gt4Llm-ACP' }
GtLSessionStore >> loadSession: anId [
	"Kept from the earlier load API; see GtLStoredSession>>#acpSessionOrContinueExecution for Continue."

	^ self loadSession: anId configureClient: [ :aClient |  ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLSessionStore >> loadSession: anId configureClient: aBlock [
	"the stored session of the id, loaded (loadConfigureClient:)."
	^ (self sessionWithId: anId) loadConfigureClient: aBlock
]

{ #category : #'*Gt4Llm-ACP' }
GtLSessionStore >> newClient [
	"Create the client that understands this store's native sessions."

	^ self subclassResponsibility
]
