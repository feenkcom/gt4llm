"
I provide two small agent folders, one of Claude Code and one of Codex, for the examples of stores and stored sessions.

I write the folders in a memory file system, in the layout the agents use, so that an example reads a store as it reads a real one without touching the user's sessions:
- {{gtMethod:GtLStoredSessionFixtures>>#claudeRoot}}: a Claude Code folder, `projects/<project folder>/<session id>.jsonl`, with two sessions in two project folders, a sub-agent's file below the first session and a copy Claude Code set aside (an .orphaned- file), which a read must not list as sessions.
- {{gtMethod:GtLStoredSessionFixtures>>#codexRoot}}: a Codex folder with `session_index.jsonl` (the thread names, two for one thread and one for a thread known only from the index), a rollout (a thread's file) in `sessions/YYYY/MM/DD/`, an archived rollout of another project, a compressed rollout and a database file that the store never opens.
- {{gtMethod:GtLStoredSessionFixtures>>#claudeStore}} and {{gtMethod:GtLStoredSessionFixtures>>#codexStore}} answer these folders read by their store; the ids are firstId, secondId and compressedId, and projectDirectory is the project folder the sessions name (a path only, never created).

The helpers: writeRecords:to: writes records as JSON lines, modificationTime:forFile: sets a memory file's modification time, directory:forStoredSession: gives a stored session a project folder through its records, menuLabelsOf:for: answers the labels of the context menu that a list of sessions shows on the row of a session, rowsShownBy: the rows a list view shows once rendered, and {{gtMethod:GtLStoredSessionFixtures>>#assertViewsFor:}} checks the views of an object: every {{gtPragma:gtView}} method of its class, or of a superclass in Gt4Llm-AgentSessions, its viewer Gt4Llm-AgentSessions-UI or Gt4Llm-ACP, renders or is empty, a click on a list's first item gives an object, and a view of the layer or of its viewer says the question it answers.

I have no examples of my own; my subclasses here are {{gtClass:GtLSessionStoreExamples}}, {{gtClass:GtLClaudeCodeStoredSessionExamples}} and {{gtClass:GtLCodexStoredSessionExamples}}. In Gt4Llm-ACP, GtLACPStoredSessionExamples and GtLACPStoredSessionSearchExamples subclass me too, and {{gtClass:GtLSessionRuleExamples}} uses my folders and my check of views. A change to my folders can change what all of them find.

{{gtExample:GtLSessionStoreExamples>>#codexStore|codeExpanded=false|previewExpanded=true|previewShow=#gtSessionsFor:|previewHeight=180}}
"
Class {
	#name : #GtLStoredSessionFixtures,
	#superclass : #Object,
	#category : #'Gt4Llm-AgentSessions-Examples-Support'
}

{ #category : #'gt - views' }
GtLStoredSessionFixtures class >> gtFixtureFoldersFor: aView [
	<gtView>
	<gtClassView>
	^ aView columnedTree
		title: 'Fixture folders';
		priority: 6;
		question: 'Which files do the Claude Code and Codex fixture folders hold, in the layout each agent writes?';
		items: [ | aFixtures |
			aFixtures := self new.
			{aFixtures claudeRoot.
				aFixtures codexRoot} ];
		children: [ :aFile | 
			aFile isDirectory
				ifTrue: [ aFile children sorted: [ :a :b | a basename < b basename ] ]
				ifFalse: [ #() ] ];
		column: 'Name' text: [ :aFile | aFile basename ];
		column: 'Size'
			text: [ :aFile | aFile isDirectory ifTrue: [ '' ] ifFalse: [ aFile size printString , ' bytes' ] ]
			width: 100;
		expandUpTo: 3
]

{ #category : #'gt - views' }
GtLStoredSessionFixtures class >> gtFixtureSessionsFor: aView [
	<gtView>
	<gtClassView>
	^ (GtLStoredSession
		sessionsView: aView
		items: [ | aFixtures |
			aFixtures := self new.
			aFixtures claudeStore sessions , aFixtures codexStore sessions ])
		title: 'Fixture sessions';
		priority: 5;
		question: 'Which sessions do the Claude Code and Codex fixture folders hold, as their stores list them?'
]

{ #category : #assertions }
GtLStoredSessionFixtures >> assertClickOf: aView of: anObject by: aMethod [
	"A list view's send: block, which runs only when an item is clicked, gives the object of its first item without error."

	| theItems |
	((aView respondsTo: #itemsProviderComputation)
		and: [ (aView respondsTo: #transformation)
				and: [ aView transformation isKindOf: GtPhlowSendValuableTransformation ] ]) ifFalse: [ ^ self ].
	theItems := [ aView itemsProviderComputation value ] on: Error do: [ :anError | ^ self ].
	(theItems isCollection and: [ theItems notEmpty ]) ifFalse: [ ^ self ].
	[ aView transformation transformedValueFrom: theItems asArray first selection: #(1) ]
		on: Error
		do: [ :anError |
			self
				assert: false
				description: [ aMethod printString , ' fails on a click on ' , anObject printString , ': ' , anError messageText asString ] ]
]

{ #category : #assertions }
GtLStoredSessionFixtures >> assertView: aView of: anObject renders: aMethod [
	"aView, made by aMethod for anObject, renders without error, and a click on the first item of a list gives its object without error. A view of a class of Gt4Llm-AgentSessions or of its viewer, Gt4Llm-AgentSessions-UI (a consumer's extension too), also says the question it answers, in words. A forward view is rendered as the view it forwards to, as the inspector shows it, which needs no wait for it."

	| aShown aResult |
	aShown := self shownViewOf: aView.
	aResult := GtPhlowViewTester new testView: aShown.
	self
		assert: (aResult isOk or: [ aResult isEmpty ])
		description: [ aMethod printString , ' fails on ' , anObject printString ].
	self
		assertClickOf: aShown
		of: anObject
		by: aMethod.
	(#('Gt4Llm-AgentSessions' 'Gt4Llm-AgentSessions-UI')
		includes: aMethod methodClass package name)
		ifTrue: [ aView
				ifItHasContent: [ self
						assert: (aView questions
								anySatisfy: [ :aQuestion | (aQuestion respondsTo: #string) not or: [ aQuestion string trimBoth notEmpty ] ])
						description: [ aMethod printString , ' has no question' ] ] ]
]

{ #category : #assertions }
GtLStoredSessionFixtures >> assertViewsFor: objects [
	objects
		do: [ :anObject | 
			anObject class allMethods
				do: [ :aMethod | 
					((aMethod hasPragmaNamed: #gtView)
						and: [ #('Gt4Llm-AgentSessions' 'Gt4Llm-AgentSessions-UI' 'Gt4Llm-ACP')
								includes: aMethod methodClass package name ])
						ifTrue: [ self
								assertView: (anObject perform: aMethod selector with: GtPhlowView empty)
								of: anObject
								renders: aMethod ] ] ]
]

{ #category : #fixtures }
GtLStoredSessionFixtures >> claudeRoot [
	| root |
	root := FileSystem memory root / 'claude'.
	root ensureCreateDirectory.
	self
		writeRecords: {{'type' -> 'queue-operation'.
					'sessionId' -> self firstId} asDictionary.
				{'type' -> 'user'.
					'sessionId' -> self firstId.
					'cwd' -> self projectDirectory fullName.
					'timestamp' -> '2026-10-30T13:00:00Z'.
					'slug' -> 'Readme check'.
					'message'
						-> {'content' -> 'Conversation body is not retained'} asDictionary}
					asDictionary}
		to: root / 'projects' / 'lossy-encoded-name' / (self firstId , '.jsonl').
	self
		writeRecords: {{'type' -> 'user'.
					'sessionId' -> self secondId.
					'cwd' -> (self projectDirectory fullName , '-other').
					'timestamp' -> '2026-10-29T13:00:00Z'} asDictionary}
		to: root / 'projects' / 'another-name' / (self secondId , '.jsonl').
	self
		writeRecords: {{'sessionId' -> 'subagent'.
					'cwd' -> self projectDirectory fullName} asDictionary}
		to: root / 'projects' / 'lossy-encoded-name' / self firstId / 'subagents'
				/ 'agent-sub.jsonl'.
	self
		writeRecords: {{'sessionId' -> 'orphan'.
					'cwd' -> self projectDirectory fullName} asDictionary}
		to: root / 'projects' / 'lossy-encoded-name'
				/ 'old.orphaned-123-example.jsonl'.
	^ root
]

{ #category : #fixtures }
GtLStoredSessionFixtures >> claudeStore [
	^ (GtLClaudeCodeSessionStore on: self claudeRoot) read
]

{ #category : #fixtures }
GtLStoredSessionFixtures >> codexRoot [
	| root |
	root := FileSystem memory root / 'codex'.
	root ensureCreateDirectory.
	self
		writeRecords: {{'id' -> self firstId.
					'thread_name' -> 'Current title'.
					'updated_at' -> '2026-10-30T14:00:00Z'} asDictionary.
				{'id' -> self firstId.
					'thread_name' -> 'Older title'.
					'updated_at' -> '2026-10-29T14:00:00Z'} asDictionary.
				{'id' -> self secondId.
					'thread_name' -> 'Index only'.
					'updated_at' -> '2026-10-30T12:00:00Z'} asDictionary}
		to: root / 'session_index.jsonl'.
	self
		writeRecords: {{'type' -> 'session_meta'.
					'payload'
						-> {'id' -> self firstId.
								'cwd' -> self projectDirectory fullName.
								'timestamp' -> '2026-10-30T13:00:00Z'.
								'cli_version' -> 'example'.
								'instructions' -> 'Not discovery metadata'} asDictionary} asDictionary.
				{'type' -> 'response_item'.
					'payload'
						-> {'content' -> 'Conversation body is not retained'} asDictionary}
					asDictionary}
		to: root / 'sessions' / '2026' / '10' / '30'
				/ ('rollout-example-' , self firstId , '.jsonl').
	self
		writeRecords: {{'type' -> 'session_meta'.
					'payload'
						-> {'id' -> 'other-project'.
								'cwd' -> (self projectDirectory fullName , '-other').
								'timestamp' -> '2026-10-30T11:00:00Z'} asDictionary} asDictionary}
		to: root / 'archived_sessions' / 'rollout-other.jsonl'.
	root / 'sessions' / '2026' / '10' / '30'
		/ ('rollout-2026-10-30T13-00-00-' , self compressedId , '.jsonl.zst')
		writeStreamDo: [ :stream | stream nextPutAll: 'Not decoded by the metadata reader' ].
	root / 'state_5.sqlite'
		writeStreamDo: [ :stream | stream nextPutAll: 'Not opened by the metadata reader' ].
	^ root
]

{ #category : #fixtures }
GtLStoredSessionFixtures >> codexStore [
	^ (GtLCodexSessionStore on: self codexRoot) read
]

{ #category : #fixtures }
GtLStoredSessionFixtures >> compressedId [
	^ '33333333-3333-4333-8333-333333333333'
]

{ #category : #fixtures }
GtLStoredSessionFixtures >> directory: aDirectory forStoredSession: aSession [
	"Configure evidence-backed sessions through metadata fixtures."

	(aSession isKindOf: GtLCodexStoredSession)
		ifTrue: [ | metadata |
			metadata := {'id' -> aSession sessionId} asDictionary.
			aDirectory ifNotNil: [ metadata at: 'cwd' put: aDirectory fullName ].
			aSession sources removeAll.
			aSession
				addRecord: (GtLCodexSessionMetaRecord new
						file: FileSystem memory root / 'fixture.jsonl';
						lineNumber: 1;
						rawData: metadata;
						yourself).
			^ self ].
	(aSession isKindOf: GtLClaudeCodeStoredSession)
		ifTrue: [ aSession
				rawData: (STONJSON
						toString: (aDirectory
								ifNil: [ {'type' -> 'user'.
										'sessionId' -> aSession sessionId} asDictionary ]
								ifNotNil: [ {'type' -> 'user'.
										'sessionId' -> aSession sessionId.
										'cwd' -> aDirectory fullName} asDictionary ])).
			^ self ].
	aSession directory: aDirectory
]

{ #category : #fixtures }
GtLStoredSessionFixtures >> firstId [
	^ '11111111-1111-4111-8111-111111111111'
]

{ #category : #assertions }
GtLStoredSessionFixtures >> menuLabelsOf: aList for: aSession [
	"The labels of the context menu that aList shows on the row of aSession; empty when it shows no menu."

	^ (aList contextMenuItemsStencilFromActions value: BlElement new value: aSession value: 1)
		ifNil: [ #() ]
		ifNotNil: [ :aMenu | aMenu items collect: [ :each | each labelModel text asString ] as: Array ]
]

{ #category : #fixtures }
GtLStoredSessionFixtures >> modificationTime: aTimestamp forFile: aFile [
	(aFile fileSystem store nodeAt: aFile path) modificationTime: aTimestamp
]

{ #category : #fixtures }
GtLStoredSessionFixtures >> projectDirectory [
	^ (FileLocator temp / 'gt-acp-query-example-project') asFileReference
		asAbsolute
]

{ #category : #fixtures }
GtLStoredSessionFixtures >> rowsShownBy: aView [
	"The items of the list that aView shows once it is rendered."

	| aScripter |
	aScripter := BlScripter new element: aView asElement; yourself.
	aScripter pulseUntilReady.
	^ ((aScripter element query // BrColumnedList) all first items) asArray
]

{ #category : #fixtures }
GtLStoredSessionFixtures >> secondId [
	^ '22222222-2222-4222-8222-222222222222'
]

{ #category : #assertions }
GtLStoredSessionFixtures >> shownViewOf: aView [
	"The view the inspector shows for aView: a forward view shows the view it forwards to."

	^ (aView respondsTo: #computeForwardedView)
		ifTrue: [ aView computeForwardedView ]
		ifFalse: [ aView ]
]

{ #category : #fixtures }
GtLStoredSessionFixtures >> writeRecords: records to: aFile [
	aFile parent ensureCreateDirectory.
	aFile
		writeStreamDo: [ :stream | 
			records
				do: [ :record | 
					stream
						nextPutAll: (STONJSON toString: record);
						lf ] ]
]
