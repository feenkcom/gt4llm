Extension { #name : #GtLClaudeCodeStoredSession }

{ #category : #'*Gt4Llm-ACP' }
GtLClaudeCodeStoredSession >> lookupScript [
	"A root found only from where my file is is not named to my client (GtLSessionStore>>#clientEnvironment), and a file outside any store has no root: then the script reads me from my file, as Continue does."
	(file notNil and: [ store isNil or: [ store rootDirectory isNil or: [ store isRootFoundFromFile ] ] ])
		ifFalse: [ ^ super lookupScript ].
	^ String
		streamContents: [ :aStream | 
			aStream
				nextPutAll: 'stored := ';
				nextPutAll: self class name;
				nextPutAll: ' on: ';
				print: file fullName;
				nextPutAll: ' asFileReference.' ]
]

{ #category : #'*Gt4Llm-ACP' }
GtLClaudeCodeStoredSession >> newClient [
	"A client that knows me, so that a loaded session takes my title, and that gets my store's root."

	^ (store
		ifNil: [ GtLACPClaudeCodeClient new ]
		ifNotNil: [ :aStore | aStore newClient ])
		storedSession: self;
		yourself
]

{ #category : #'*Gt4Llm-ACP' }
GtLClaudeCodeStoredSession >> printClientConfigurationScriptOn: aStream [
	"Also hand the client this stored session, as newClient does, so that the loaded session gets the stored title, also for the user's default store, whose root is not named."

	super printClientConfigurationScriptOn: aStream.
	file ifNil: [ ^ self ].
	aStream
		nextPutAll: 'client storedSession: (';
		nextPutAll: self class name;
		nextPutAll: ' on: ';
		nextPutAll: file fullName printString;
		nextPutAll: ' asFileReference).';
		cr
]
