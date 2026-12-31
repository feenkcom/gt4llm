"
I am the store of the sessions one coding agent (Claude Code, Codex) keeps on disk, under one root folder.

A consumer (a package that shows or continues these sessions) uses me to find them. I find the sessions by reading the agent's files only: reading never starts, resumes or changes an agent, and the conversation of a session is not read until it is asked for. My subclasses know where and how each agent writes its files: {{gtClass:GtLClaudeCodeSessionStore}} and {{gtClass:GtLCodexSessionStore}}. Each session I find is a {{gtClass:GtLStoredSession}}; reading its conversation into entries starts at {{gtMethod:GtLFileStoredSession>>#readEntries}}, as in `(GtLClaudeCodeSessionStore on: aFolder) read sessions first readEntries`.

How to use me:
- {{gtMethod:GtLSessionStore class>>#on:}}, sent to a subclass, gives the store of a root folder. {{gtMethod:GtLSessionStore class>>#forUser}} gives the user's own store: the root the agent's environment variable names, else the agent's folder in the home. `new` gives a store without a root: it refuses a read and every lookup that goes to disk, with a message that says what to send instead ({{gtMethod:GtLSessionStore>>#rootDirectoryToRead}}), and among the sessions read it has none. Examples and tests always give their own root, and fail if they reach the user's store ({{gtMethod:GtLSessionStore>>#defaultDirectory}}).
- {{gtMethod:GtLSessionStore>>#read}} finds the sessions (readSince: only those whose files changed in a recent time); {{gtMethod:GtLSessionStore>>#sessions}} answers them, the latest first, and sessionWithId:ifAbsent: looks one up among them; allSessions also keeps those a subclass leaves out of the list (Codex's sub-agents).
- {{gtMethod:GtLSessionStore>>#hasRead}} tells whether I have read my folder. A store made for one session that was looked up (a Claude Code session `on:` its file, a Codex thread found by storedSessionWithId:ifAbsent:) has not: its sessions are not a list to browse.
- {{gtMethod:GtLSessionStore>>#storedSessionWithId:ifAbsent:}} finds one session by its id without reading the whole store, for a consumer that follows one conversation.
- {{gtMethod:GtLSessionStore>>#forDirectory:}} selects the sessions of one project folder; nil is refused, since a session whose records name no folder belongs to none.

Whatever cannot be read (a root folder that does not exist, a bad line, an invalid time) is an issue of its file and line ({{gtClass:GtLStoredSessionProblem}}), never a failed read. My {{gtMethod:GtLSessionStore>>#issues}}, which my Read problems view lists, are only what I met while I read my folder and listed my sessions, so they cost no more than the listing. A session's own issues are in its Read problems view. The Check every session action of my Read problems view opens, in the next pane, a check of all my sessions ({{gtMethod:GtLSessionStore>>#checkSessions}}, a {{gtClass:GtLSessionStoreCheck}}) with their issues ({{gtMethod:GtLSessionStore>>#sessionIssues}}). It keeps nothing of their files; for Claude Code it reads each transcript whole, while a Codex thread's issues come from what listing it read.

My Sessions view lists what I found. A consumer adds an item to the context menu of that list with a `<gtAction>` method of the stored session whose target is {{gtClass:GtLStoredSessionsListTarget}}.

{{gtExample:GtLSessionStoreExamples>>#claudeStore|codeExpanded=false|previewExpanded=true|previewShow=#gtSessionsFor:|previewHeight=150}}
"
Class {
	#name : #GtLSessionStore,
	#superclass : #Object,
	#instVars : [
		'rootDirectory',
		'sessions',
		'issues',
		'rootFromFile',
		'hasRead'
	],
	#category : #'Gt4Llm-AgentSessions-Stores'
}

{ #category : #'instance creation' }
GtLSessionStore class >> forUser [
	"The user's own store: the root the environment names (CLAUDE_CONFIG_DIR, CODEX_HOME), else the agent's default folder in the home."

	| aStore |
	aStore := self on: nil.
	^ aStore
		rootDirectory: aStore defaultDirectory;
		yourself
]

{ #category : #'instance creation' }
GtLSessionStore class >> on: aDirectory [
	"The store of the root folder aDirectory; on: nil gives a store without a root, as new does. My factories build on me, and I start from basicNew rather than new, so that they give the store they say even in a subclass whose new means something else."

	^ self basicNew
		initialize;
		rootDirectory: aDirectory;
		yourself
]

{ #category : #accessing }
GtLSessionStore >> agentName [
 self subclassResponsibility
]

{ #category : #accessing }
GtLSessionStore >> allSessions [
	^ self sessions
]

{ #category : #querying }
GtLSessionStore >> checkSessions [
	"The check of the files of every one of my sessions, made now: their issues (sessionIssues) and how many sessions were checked. My Read problems view opens it with its Check every session action."

	^ GtLSessionStoreCheck ofStore: self
]

{ #category : #defaults }
GtLSessionStore >> defaultDirectory [
	"The root the environment names, else the agent's folder in the home. Examples and tests never get it (they run in a test environment, and so do the processes they fork): they give a store its root with on:."

	| configured |
	CurrentExecutionEnvironment value isTest
		ifTrue: [ ^ self
				error: 'an example or a test reached the user''s own ' , self agentName
						, ' sessions: give the store a root with on:' ].
	configured := OSEnvironment current at: self rootVariableName ifAbsent: [ nil ].
	^ configured isEmptyOrNil
		ifTrue: [ self defaultDirectoryInHome ]
		ifFalse: [ configured asFileReference ]
]

{ #category : #defaults }
GtLSessionStore >> defaultDirectoryInHome [
	"The agent's own folder when no variable names a root."

	^ self subclassResponsibility
]

{ #category : #private }
GtLSessionStore >> entry: entry modifiedSince: cutoff [
	cutoff ifNil: [ ^ true ].
	^ [ entry modificationTime
		ifNotNil: [ :time | time >= cutoff ]
		ifNil: [ self
				issueFor: entry reference
				line: nil
				description: 'File modification time is unavailable'.
			false ] ]
		on: Error
		do: [ :error | 
			self
				issueFor: entry reference
				line: nil
				description: error messageText.
			false ]
]

{ #category : #querying }
GtLSessionStore >> forDirectory: aDirectory [
	"The sessions of the project folder aDirectory. A session whose records name no folder has a nil directory and belongs to no folder, so nil is refused rather than answered as a folder without sessions."

	aDirectory
		ifNil: [ self
				error: 'forDirectory: needs a project folder, and got nil. A session whose records name no project folder has a nil directory; such sessions are the unresolvedSessions of a query of any folder.' ].
	^ self queryClass new
		store: self;
		directory: aDirectory asFileReference asAbsolute;
		yourself
]

{ #category : #views }
GtLSessionStore >> gtIssuesFor: aView [
	<gtView>
	| aQuestion aCheckAction |
	aQuestion := 'What could this store not read or not use in its folder while it listed its sessions: which file, which line, and why? The sessions'' own problems are checked on demand, with Check every session.'.
	aCheckAction := [ :anAction | 
		anAction
			id: #'gtl-check-every-session';
			icon: BrGlamorousVectorIcons search;
			label: 'Check every session';
			tooltip: 'Check the files of all my sessions and show their problems in the next pane; for Claude Code this reads each transcript whole, and nothing of it is kept';
			action: [ :aButton | aButton phlow spawnObject: self checkSessions ] ].
	self issues isEmpty
		ifTrue: [ ^ aView textEditor
				title: 'Read problems';
				priority: 10;
				question: aQuestion;
				text: [ 'Nothing went wrong while this store listed its sessions. The problems of the sessions'' own files are checked on demand, with Check every session.' ];
				actionButtonDo: aCheckAction ].
	^ (GtLStoredSessionProblem problemsView: aView items: [ self issues ])
		priority: 10;
		question: aQuestion;
		actionButtonDo: aCheckAction
]

{ #category : #'gt-extensions' }
GtLSessionStore >> gtSessionsByIdFor: aSearch [
	<gtSearch>
	^ aSearch list
		priority: 20;
		title: 'Sessions by ID';
		items: [ self sessions ];
		itemName: [ :aSession | aSession sessionId ];
		filterBySubstring;
		wantsToDisplayOnEmptyQuery: true
]

{ #category : #'gt-extensions' }
GtLSessionStore >> gtSessionsByNameFor: aSearch [
	<gtSearch>
	^ aSearch list
		priority: 10;
		title: 'Sessions by name';
		items: [ self sessions reject: [ :aSession | aSession title isEmptyOrNil ] ];
		itemName: [ :aSession | aSession title ];
		filterBySubstring;
		wantsToDisplayOnEmptyQuery: true
]

{ #category : #views }
GtLSessionStore >> gtSessionsFor: aView [
	<gtView>
	^ (GtLStoredSession sessionsView: aView items: [ self sessions ])
		question: 'Which sessions does this store list, newest first, with their agent, title, project folder, id and last update?'
]

{ #category : #testing }
GtLSessionStore >> hasRead [
	"Whether a read of my folder (read, readSince:) is done, so that my sessions are the list of what it holds; a missing folder counts as read. A store made to look up one session has not read."

	^ hasRead
]

{ #category : #initialization }
GtLSessionStore >> initialize [
	super initialize.
	sessions := Dictionary new.
	issues := OrderedCollection new.
	hasRead := false
]

{ #category : #testing }
GtLSessionStore >> isRootFoundFromFile [
	"Whether my root was only found from where a session file is (onFileOf:): it is read, but not named to clients."
	^ rootFromFile == true
]

{ #category : #reading }
GtLSessionStore >> issueFor: aFile line: aLine description: aString [
	issues
		add: (self problemClass new
				file: aFile;
				lineNumber: aLine;
				description: aString;
				yourself)
]

{ #category : #accessing }
GtLSessionStore >> issues [
	"What I met while I read my root folder and my index and listed my session files. The problems of each session's own file are read on demand: sessionIssues, or a session's issues."

	^ issues
]

{ #category : #printing }
GtLSessionStore >> printOn: aStream [
	aStream
		nextPutAll: self agentName;
		nextPutAll: ' sessions at ';
		nextPutAll: (rootDirectory ifNil: [ '(no root)' ] ifNotNil: [ :aRoot | aRoot fullName ])
]

{ #category : #classes }
GtLSessionStore >> problemClass [
	"The class of my read problems. A deprecated subclass answers its old name, so that released code that checks the class keeps working."

	^ GtLStoredSessionProblem
]

{ #category : #classes }
GtLSessionStore >> queryClass [
	"The class of my queries (forDirectory:). A deprecated subclass answers its old name, so that released code that checks the class keeps working."

	^ GtLStoredSessionQuery
]

{ #category : #reading }
GtLSessionStore >> read [
	^ self readSinceCutoff: nil
]

{ #category : #reading }
GtLSessionStore >> readJsonLines: aFile limit: aLimit do: aBlock [
	"Read at most aLimit lines of aFile, each parsed on its own by GtLJsonLinesReader class>>#batchOfLine:. A true result of aBlock stops before the next line is read, so a rollout's conversation body remains untouched. A bad line is an issue of its line, and a file that cannot be read an issue of the file."

	| theLines lineNumber |
	theLines := GtLByteLines onFile: aFile.
	lineNumber := 0.
	theLines
		do: [ :aLine |
			| aBatch |
			lineNumber := lineNumber + 1.
			aBatch := GtLJsonLinesReader batchOfLine: aLine asByteArray.
			aBatch problems
				do: [ :aProblem |
					self
						issueFor: aFile
						line: lineNumber
						description: aProblem description ].
			aBatch
				recordsDo: [ :aRecord :aBatchLine :anOffset |
					([ aBlock value: aRecord value: lineNumber ]
						on: Error
						do: [ :anError |
							self
								issueFor: aFile
								line: lineNumber
								description: anError messageText.
							false ]) ifTrue: [ theLines stop ] ].
			lineNumber >= aLimit ifTrue: [ theLines stop ] ].
	theLines readError
		ifNotNil: [ :anError |
			self
				issueFor: aFile
				line: nil
				description: anError messageText ]
]

{ #category : #reading }
GtLSessionStore >> readSessions [
 self subclassResponsibility
]

{ #category : #private }
GtLSessionStore >> readSessionsSince: cutoff [
	self subclassResponsibility
]

{ #category : #reading }
GtLSessionStore >> readSince: aDuration [
	"Discover sessions from transcript files modified at or after the cutoff."

	^ self readSinceCutoff: DateAndTime now - aDuration
]

{ #category : #private }
GtLSessionStore >> readSinceCutoff: cutoff [
	| aRoot |
	sessions removeAll.
	issues removeAll.
	aRoot := self rootDirectoryToRead.
	aRoot isDirectory
		ifFalse: [ self
				issueFor: aRoot
				line: nil
				description: 'Storage directory is absent'.
			hasRead := true.
			^ self ].
	[ cutoff
		ifNil: [ self readSessions ]
		ifNotNil: [ self readSessionsSince: cutoff ] ]
		on: Error
		do: [ :error |
			self
				issueFor: aRoot
				line: nil
				description: error messageText ].
	hasRead := true
]

{ #category : #accessing }
GtLSessionStore >> rootDirectory [
 ^ rootDirectory
]

{ #category : #accessing }
GtLSessionStore >> rootDirectory: aDirectory [
	rootDirectory := aDirectory ifNotNil: [ aDirectory asFileReference ]
]

{ #category : #private }
GtLSessionStore >> rootDirectoryToRead [
	"My root, for a read or a lookup that goes to disk. A store without a root (new, on: nil, or onFileOf: a file outside any store) refuses both, rather than answer nothing; a lookup among the sessions already read (sessionWithId:ifAbsent:, sessions) needs no root and finds none."

	^ rootDirectory
		ifNil: [ self
				error: 'This store has no root folder, so it cannot read or look up sessions. Make it with on: aFolder, or with forUser for the user''s own store' ]
]

{ #category : #accessing }
GtLSessionStore >> rootFoundFromFile: aDirectory [
	"My root, found from where a session file is rather than given: I read it, but I do not name it to clients."

	self rootDirectory: aDirectory.
	rootFromFile := true
]

{ #category : #defaults }
GtLSessionStore >> rootVariableName [
	"The environment variable that names my root to the agent and to forUser."

	^ self subclassResponsibility
]

{ #category : #private }
GtLSessionStore >> sessionAt: anId [
	self validateSessionId: anId.
	^ sessions
		at: anId
		ifAbsentPut: [ self storedSessionClass new
				store: self;
				sessionId: anId;
				yourself ]
]

{ #category : #accessing }
GtLSessionStore >> sessionIssues [
	"The issues of each of my sessions, nothing of their files kept. A Claude Code session reads its transcript whole for them; a Codex thread's come from what listing it read."

	^ self allSessions flatCollect: [ :aSession | aSession issues ]
]

{ #category : #querying }
GtLSessionStore >> sessionWithId: anId [
	^ self
		sessionWithId: anId
		ifAbsent: [ self
				error: 'Session not found in ' , self agentName , ' store: ' , anId asString ]
]

{ #category : #querying }
GtLSessionStore >> sessionWithId: anId ifAbsent: aBlock [
	"Look up discovered metadata without creating a session entry. Send read first."

	^ sessions at: anId ifAbsent: aBlock
]

{ #category : #querying }
GtLSessionStore >> sessionWithId: anId ifPresent: aBlock [
	^ self
		sessionWithId: anId
		ifPresent: aBlock
		ifAbsent: [ nil ]
]

{ #category : #querying }
GtLSessionStore >> sessionWithId: anId ifPresent: aPresentBlock ifAbsent: anAbsentBlock [
	"Look up discovered metadata without creating an entry. Send read first."

	^ sessions
		at: anId
		ifPresent: aPresentBlock
		ifAbsent: anAbsentBlock
]

{ #category : #accessing }
GtLSessionStore >> sessions [
 ^ sessions values sorted: [ :a :b |
  a sortKey = b sortKey ifTrue: [ a sessionId <= b sessionId ]
   ifFalse: [ a sortKey > b sortKey ] ]
]

{ #category : #classes }
GtLSessionStore >> sourceClass [
	"The class of my sessions' sources. A deprecated subclass answers its old name, so that released code that checks the class keeps working."

	^ GtLStoredSessionSource
]

{ #category : #private }
GtLSessionStore >> storedSessionClass [
	^ self subclassResponsibility
]

{ #category : #querying }
GtLSessionStore >> storedSessionWithId: anId ifAbsent: aBlock [
	"The stored session of the id, found without a read of the whole store, or aBlock's value."
	^ self subclassResponsibility
]

{ #category : #private }
GtLSessionStore >> validateSessionId: anId [
	(anId isString and: [ anId notEmpty ])
		ifFalse: [ self error: 'Session ID must be a nonempty string' ]
]
