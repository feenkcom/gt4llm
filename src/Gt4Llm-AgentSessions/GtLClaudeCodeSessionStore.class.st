"
I am the store of Claude Code's sessions under a root folder (the user's own: `~/.claude`, or the folder CLAUDE_CONFIG_DIR names).

Claude Code writes each session as one transcript file, `<root>/projects/<project folder>/<session id>.jsonl` ({{gtMethod:GtLClaudeCodeSessionStore class>>#isSessionFileName:}}; the copies it sets aside, named `.orphaned-` or `.superseded-`, are not sessions). The file name gives the session's id. The project the session worked in is the cwd its records give, never guessed back from the folder name, which loses characters ({{gtMethod:GtLClaudeCodeSessionStore class>>#slugOfPath:}} makes that name from a path as Claude Code does).

When the transcript of one id is in several project folders (a moved project), the file modified last is the session and the others are its copies ({{gtMethod:GtLClaudeCodeStoredSession>>#copies}}).

Lookups that do not read the whole store:
- {{gtMethod:GtLClaudeCodeSessionStore>>#storedSessionWithId:ifAbsent:}} and {{gtMethod:GtLClaudeCodeSessionStore>>#copiesOfSessionId:}}: the files of an id, its name compared exactly, also on a disk that ignores case;
- {{gtMethod:GtLClaudeCodeSessionStore>>#sessionFileOf:inProjectOf:}}: the file Claude Code writes for a conversation started in a folder, which may not exist yet;
- {{gtMethod:GtLClaudeCodeSessionStore class>>#onFileOf:}}: the store a session file is in, found from where the file is; for a file outside any store, a store without a root, which refuses to read or look up sessions.

Each session I find is a {{gtClass:GtLClaudeCodeStoredSession}}.
"
Class {
	#name : #GtLClaudeCodeSessionStore,
	#superclass : #GtLSessionStore,
	#category : #'Gt4Llm-AgentSessions-Claude Code'
}

{ #category : #testing }
GtLClaudeCodeSessionStore class >> isSessionFileName: aString [
	"Whether a file of that name in a project folder is a session's transcript, as Claude Code leaves them: <id>.jsonl, not a copy it set aside (.orphaned-, .superseded-)."

	^ (aString endsWith: '.jsonl')
		and: [ (aString includesSubstring: '.orphaned-') not
				and: [ (aString includesSubstring: '.superseded-') not ] ]
]

{ #category : #testing }
GtLClaudeCodeSessionStore class >> isSessionId: aString [
	"An id Claude Code writes as a file name: letters, digits, - and _ only (no path, no ..)."
	^ aString isString and: [ aString notEmpty and: [ aString allSatisfy: [ :each | each isAlphaNumeric or: [ each = $- or: [ each = $_ ] ] ] ] ]
]

{ #category : #'instance creation' }
GtLClaudeCodeSessionStore class >> onFileOf: aFile [
	"The store of a session file at <root>/projects/<folder>/<id>.jsonl, or a store without a root for a file elsewhere. The root is found from the file's place, so it is read but not named to clients."

	^ (aFile notNil and: [ aFile parent parent basename = 'projects' ])
		ifTrue: [ (self on: nil)
				rootFoundFromFile: aFile parent parent parent;
				yourself ]
		ifFalse: [ self on: nil ]
]

{ #category : #'file names' }
GtLClaudeCodeSessionStore class >> slugOfPath: aString [
	"Claude Code's project folder name: every character but an ASCII letter or digit becomes -, as it named the project of a folder with a space, +, é and parentheses (claude 2.1.345)."

	^ aString
		collect: [ :each | 
			(each isAlphaNumeric and: [ each asInteger < 128 ])
				ifTrue: [ each ]
				ifFalse: [ $- ] ]
]

{ #category : #reading }
GtLClaudeCodeSessionStore >> addTranscript: aFile [
	"A transcript file joins my sessions; its content is read only when asked. Two projects can hold the same id (a moved project): the file modified last is the session's, the others are its copies."
	| aSession |
	aSession := self sessionAt: aFile basenameWithoutExtension.
	aSession file
		ifNil: [ ^ aSession file: aFile ].
	(self modificationTimeOf: aFile) > (self modificationTimeOf: aSession file)
		ifTrue: [ aSession addCopy: aSession file.
			aSession file: aFile ]
		ifFalse: [ aSession addCopy: aFile ]
]

{ #category : #accessing }
GtLClaudeCodeSessionStore >> agentName [
 ^ 'Claude Code'
]

{ #category : #lookup }
GtLClaudeCodeSessionStore >> copiesOfSessionId: anId [
	"Every file of the id in my projects, the one modified last first (a targeted look: one name per project folder). The name is compared exactly: a disk that ignores case (macOS) also finds a file for the id in other letters, which is not the conversation; an id that is no file name (a path, ..) finds nothing. A file that is gone before its time is read is left out."

	| projects theName theFiles |
	projects := self rootDirectoryToRead / 'projects'.
	(self class isSessionId: anId) ifFalse: [ ^ #() ].
	projects isDirectory ifFalse: [ ^ #() ].
	theName := anId , '.jsonl'.
	theFiles := OrderedCollection new.
	projects directories
		do: [ :each |
			| aFile |
			aFile := each / theName.
			(aFile isFile and: [ each childNames includes: theName ])
				ifTrue: [ [ theFiles add: aFile -> aFile modificationTime ]
						on: FileDoesNotExistException
						do: [ :anError | nil ] ] ].
	^ (theFiles asArray sort: [ :a :b | a value >= b value ])
		collect: [ :each | each key ]
]

{ #category : #defaults }
GtLClaudeCodeSessionStore >> defaultDirectoryInHome [
	^ (FileLocator home / '.claude') asFileReference
]

{ #category : #private }
GtLClaudeCodeSessionStore >> modificationTimeOf: anEntryOrFile [
	^ [ anEntryOrFile modificationTime ifNil: [ DateAndTime epoch ] ]
		on: Error
		do: [ :error | DateAndTime epoch ]
]

{ #category : #reading }
GtLClaudeCodeSessionStore >> readSessions [
	self transcriptEntriesDo: [ :entry | self addTranscript: entry reference ]
]

{ #category : #private }
GtLClaudeCodeSessionStore >> readSessionsSince: cutoff [
	self
		transcriptEntriesDo: [ :entry |
			(self entry: entry modifiedSince: cutoff)
				ifTrue: [ self addTranscript: entry reference ] ]
]

{ #category : #defaults }
GtLClaudeCodeSessionStore >> rootVariableName [
	^ 'CLAUDE_CONFIG_DIR'
]

{ #category : #lookup }
GtLClaudeCodeSessionStore >> sessionFileOf: anId inProjectOf: aFolder [
	"The file Claude Code writes for a conversation started in aFolder; it may not exist yet."
	^ self rootDirectoryToRead / 'projects' / (self class slugOfPath: aFolder fullName) / (anId , '.jsonl')
]

{ #category : #private }
GtLClaudeCodeSessionStore >> storedSessionClass [
	^ GtLClaudeCodeStoredSession
]

{ #category : #lookup }
GtLClaudeCodeSessionStore >> storedSessionOn: aFile [
	"A stored session of a file I know of, without reading the store (for a client that follows one conversation: its file, maybe not written yet)."

	^ self storedSessionClass new
		store: self;
		sessionId: aFile basenameWithoutExtension;
		file: aFile;
		yourself
]

{ #category : #lookup }
GtLClaudeCodeSessionStore >> storedSessionWithId: anId ifAbsent: aBlock [
	"Targeted: no store read. The latest copy is the session, the others its copies."
	| theFiles aSession |
	theFiles := self copiesOfSessionId: anId.
	theFiles ifEmpty: [ ^ aBlock value ].
	aSession := self storedSessionOn: theFiles first.
	theFiles allButFirst do: [ :each | aSession addCopy: each ].
	^ aSession
]

{ #category : #private }
GtLClaudeCodeSessionStore >> transcriptEntriesDo: aBlock [
	| projects |
	projects := rootDirectory / 'projects'.
	projects isDirectory ifFalse: [ ^ self ].
	projects directories
		do: [ :project | 
			project entries
				do: [ :entry | 
					(entry isFile and: [ self class isSessionFileName: entry reference basename ])
						ifTrue: [ aBlock value: entry ] ] ]
]
