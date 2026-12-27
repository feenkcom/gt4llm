"
I am one Claude Code session: its transcript file, read without starting Claude Code.

Listing me reads little. My project folder and creation time come from the first record of my session that has a cwd, my update time from the file's modification time. My title ({{gtMethod:GtLClaudeCodeStoredSession>>#title}}) follows my title rule ({{gtClass:GtLClaudeCodeTitleRule}}), the same for the list and for the plain view of the conversation ({{gtMethod:GtLSessionEntries>>#title}}). Like Claude Code's own list, it reads only the last and the first 64 KB of the file and `custom-title.json` in the folder named after the session (next to my file), and takes the first it finds of:
- the latest custom title (in the last 64 KB, then custom-title.json, then the first 64 KB);
- the latest AI title, then the latest summary, then the latest slug, a short name Claude Code generates for a session (each in the last 64 KB, then the first);
- the first line of the first prompt (in the first 64 KB).

Records of another session in my file are skipped. My Title rule view shows what each step of the rule finds; my Title evidence view, each title candidate ({{gtClass:GtLClaudeCodeTitleRecord}}), the step that reads it and why it was taken or not; my Metadata records view, which line gave my project folder.

My sub-agents:
- those with a file of their own (a sidecar, under `<session id>/subagents/`), nested and workflow ones too, are {{gtMethod:GtLClaudeCodeStoredSession>>#subagentSessions}}, each a {{gtClass:GtLClaudeCodeSubagentSession}}; {{gtMethod:GtLClaudeCodeStoredSession>>#subagentSessionsOfCall:}} finds those one call started;
- those kept inline in my file, as side chains (records marked isSidechain), are read as entries of mine.

{{gtMethod:GtLClaudeCodeStoredSession>>#tokenCountsByModelWithSubagents}} counts my tokens and my sub-agents' per model, as Claude Code's /usage does. Claude Code deletes old sidecars: the calls whose sidecar is gone are {{gtMethod:GtLClaudeCodeStoredSession>>#subagentCallsWithoutSidecar}}, and their tokens are not counted.

{{gtMethod:GtLClaudeCodeStoredSession class>>#on:}} gives the session of a transcript file found anywhere. {{gtMethod:GtLClaudeCodeStoredSession>>#copies}} are the older files of my id in other project folders.

{{gtExample:GtLClaudeCodeStoredSessionExamples>>#titleEvidenceFollowsTheTitleRule|codeExpanded=false|previewExpanded=true|previewShow=#gtTitlesFor:|previewHeight=150}}
"
Class {
	#name : #GtLClaudeCodeStoredSession,
	#superclass : #GtLFileStoredSession,
	#instVars : [
		'file',
		'sidecarRecords',
		'metadataRecords',
		'directoryRecordSelection',
		'copies',
		'titleWindows',
		'modificationTime'
	],
	#category : #'Gt4Llm-AgentSessions-Claude Code'
}

{ #category : #'instance creation' }
GtLClaudeCodeStoredSession class >> on: aFile [
	^ self new
		store: (self storeClass onFileOf: aFile);
		sessionId: aFile basenameWithoutExtension;
		file: aFile;
		yourself
]

{ #category : #'instance creation' }
GtLClaudeCodeStoredSession class >> storeClass [
	^ GtLClaudeCodeSessionStore
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> addCopy: aFile [
	(self copies includes: aFile) ifFalse: [ self copies add: aFile ]
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> allSubagentSessions [
	"Every sub-agent below me, nested ones too, each once: my sidecars, which subagentSessions lists all of."
	^ self subagentSessions
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> copies [
	"The other files of my id (other project folders), older than mine."
	^ copies ifNil: [ copies := OrderedCollection new ]
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> createdAt [
	file ifNil: [ ^ super createdAt ].
	^ createdAt
		ifNil: [ createdAt := self directoryRecord
					ifNotNil: [ :record | 
						(record rawData at: 'timestamp' ifAbsent: [ nil ])
							ifNotNil: [ :timestamp | [ (DateAndTime fromString: timestamp) asUTC ] on: Error do: [ :error | nil ] ] ] ]
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> directory [
	file ifNil: [ ^ super directory ].
	^ directory
		ifNil: [ directory := self directoryRecord
					ifNotNil: [ :record | [ self directoryFromRecord: record ] on: Error do: [ :error | nil ] ] ]
]

{ #category : #private }
GtLClaudeCodeStoredSession >> directoryFromRecord: aRecord [
	| path |
	path := aRecord directory.
	path isString ifFalse: [ self error: 'Project directory must be a string' ].
	path ifEmpty: [ self error: 'Project directory must not be empty' ].
	path := path asFileReference.
	path isAbsolute
		ifFalse: [ self error: 'Recorded project directory must be absolute' ].
	^ path
]

{ #category : #private }
GtLClaudeCodeStoredSession >> directoryPathInRecords [
	^ file
		ifNotNil: [ self directoryRecord ifNotNil: [ :aRecord | aRecord directory ] ]
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> directoryRecord [
	"An array also caches a missing directory record."

	directoryRecordSelection
		ifNil: [ directoryRecordSelection := {self findDirectoryRecord} ].
	^ directoryRecordSelection first
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> file [
	^ file
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> file: aFile [
	file := aFile.
	self forgetWhatWasRead
]

{ #category : #private }
GtLClaudeCodeStoredSession >> findDirectoryRecord [
	| matches |
	matches := [ :record | record hasDirectory and: [ record belongsToSession ] ].
	metadataRecords ifNotNil: [ ^ metadataRecords detect: matches ifNone: [ nil ] ].
	self
		metadataRecordsDo: [ :record | (matches value: record) ifTrue: [ ^ record ] ].
	^ nil
]

{ #category : #reading }
GtLClaudeCodeStoredSession >> forgetWhatWasRead [
	super forgetWhatWasRead.
	directoryRecordSelection := nil.
	metadataRecords := nil.
	modificationTime := nil.
	sidecarRecords := nil.
	titleWindows := nil
]

{ #category : #views }
GtLClaudeCodeStoredSession >> gtIssuesFor: aView [
	<gtView>
	^ (GtLStoredSessionProblem problemsView: aView items: [ self issues ])
		priority: 15;
		question: 'What of this transcript could not be read or used (a bad line, an invalid time, a record of another session), where, and why?'
]

{ #category : #views }
GtLClaudeCodeStoredSession >> gtKindsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Record kinds';
		priority: 10;
		question: 'Which types of records does this transcript have, and how many of each?';
		items: [ self recordKinds associations sorted: [ :a :b | a key <= b key ] ];
		column: 'Kind' text: [ :aKindAndCount | aKindAndCount key ];
		column: 'Count' text: [ :aKindAndCount | aKindAndCount value ]
]

{ #category : #views }
GtLClaudeCodeStoredSession >> gtRawDataFor: aView [
	<gtView>
	^ aView textEditor
		title: 'Raw data';
		priority: 30;
		question: 'What does this transcript file contain, as text?';
		text: [ self rawData ]
]

{ #category : #views }
GtLClaudeCodeStoredSession >> gtRecordsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Metadata records';
		priority: 5;
		question: 'Which lines of this transcript name a project folder or a title, does each belong to this session, and which one gives its project folder?';
		items: [ self records ];
		column: 'Line' text: [ :aRecord | aRecord lineNumber ifNil: [ 'sidecar' ] ];
		column: 'Kind' text: [ :aRecord | aRecord kind ];
		column: 'Session matches' text: [ :aRecord | aRecord belongsToSession ];
		column: 'Directory' text: [ :aRecord | aRecord directory ];
		column: 'Directory evidence' text: [ :aRecord | aRecord directorySelectionReason ]
]

{ #category : #views }
GtLClaudeCodeStoredSession >> gtTitleRuleFor: aView [
	<gtView>
	file ifNil: [ ^ aView empty ].
	^ aView forward
		title: 'Title rule';
		priority: -9;
		question: 'In which order does the title rule look for a title, what does each step find in this transcript, and which step gives the title?';
		object: [ self titleRule ];
		view: #gtStepsFor:
]

{ #category : #views }
GtLClaudeCodeStoredSession >> gtTitlesFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Title evidence';
		priority: -10;
		question: 'Which lines of this transcript (and its custom-title.json) could give its title, which one gives it, and why was each other one not taken?';
		items: [ self titleRecordsWithReasons ];
		column: 'Line' text: [ :aRow | aRow key lineNumber ifNil: [ 'sidecar' ] ];
		column: 'Field' text: [ :aRow | aRow key titleField ];
		column: 'Title' text: [ :aRow | aRow key title ];
		column: 'Rule step' text: [ :aRow | aRow key titleStep ifNil: [ '' ] ];
		column: 'Decision' text: [ :aRow | aRow value ];
		send: [ :aRow | aRow key ]
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> issues [
	"Every issue of my transcript. Unless my records are held, the file is read whole for them and nothing of it is kept, so that the issues of many sessions can be checked without keeping their files."

	| result theRecords theLineIssues record |
	file ifNil: [ ^ #() ].
	theLineIssues := OrderedCollection new.
	theRecords := self recordsWithoutKeeping: theLineIssues.
	self sidecarRecords.
	self updatedAt.
	result := parseIssues copy.
	result addAll: theLineIssues.
	(theRecords select: [ :each | GtLClaudeCodeMetadataRecord includesMetadata: each rawData ]) , self sidecarRecords
		do: [ :each | 
			each belongsToSession
				ifFalse: [ result
						add: (self problemClass new
								file: each file;
								lineNumber: each lineNumber;
								description: 'Session ID disagrees with transcript filename';
								yourself) ] ].
	record := self directoryRecord.
	record
		ifNil: [ result
				add: (self newIssueAt: nil description: 'Project directory is unknown in transcript') ]
		ifNotNil: [ [ self directoryFromRecord: record ]
				on: Error
				do: [ :error | result add: (self newIssueAt: record lineNumber description: error messageText) ].
			(record rawData at: 'timestamp' ifAbsent: [ nil ])
				ifNotNil: [ :timestamp | 
					[ DateAndTime fromString: timestamp ]
						on: Error
						do: [ :error | 
							result
								add: (self
										newIssueAt: record lineNumber
										description: 'Invalid timestamp: ' , timestamp printString) ] ] ].
	^ result
]

{ #category : #private }
GtLClaudeCodeStoredSession >> lineCountOf: theLines [
	| aCount |
	aCount := 0.
	self readLines: theLines do: [ :aLine | aCount := aCount + 1 ].
	^ aCount
]

{ #category : #classes }
GtLClaudeCodeStoredSession >> metadataRecordClass [
	"The class of my metadata records (its class side picks the title record class). A deprecated subclass answers its old name, so that released code that checks the class keeps working."

	^ GtLClaudeCodeMetadataRecord
]

{ #category : #private }
GtLClaudeCodeStoredSession >> metadataRecordFromLine: line atLine: lineNumber [
	^ [ | text data |
	text := line isAsciiString
			ifTrue: [ line ]
			ifFalse: [ line asByteArray utf8Decoded ].
	data := STONJSON fromString: text.
	(data isDictionary)
		ifTrue: [ (self recordFrom: data)
				file: file;
				lineNumber: lineNumber;
				session: self;
				yourself ] ] on: Error do: [ :error | nil ]
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> metadataRecords [
	^ metadataRecords ifNil: [ metadataRecords := self parseMetadataRecords ]
]

{ #category : #private }
GtLClaudeCodeStoredSession >> metadataRecordsDo: aBlock [
	"Each record of my file that names a project folder (until the first of my session) or a title, to aBlock; only those lines are parsed. The block may leave by a return once it has what it needs (findDirectoryRecord): the file is not read further and is closed."

	| titleMarkers directoryFound lineNumber |
	titleMarkers := GtLClaudeCodeMetadataRecord titleFields
			collect: [ :field | '"' , field , '"' ].
	directoryFound := false.
	lineNumber := 0.
	self
		readLines: self fileLines
		do: [ :line |
			| directoryCandidate |
			lineNumber := lineNumber + 1.
			directoryCandidate := directoryFound not
					and: [ line includesSubstring: '"cwd"' ].
			(directoryCandidate
				or: [ titleMarkers anySatisfy: [ :marker | line includesSubstring: marker ] ])
				ifTrue: [ (self metadataRecordFromLine: line atLine: lineNumber)
						ifNotNil: [ :record |
							(record isTitleRecord or: [ directoryCandidate and: [ record hasDirectory ] ])
								ifTrue: [ aBlock value: record ].
							directoryFound := directoryFound
									or: [ record hasDirectory and: [ record belongsToSession ] ] ] ] ]
]

{ #category : #private }
GtLClaudeCodeStoredSession >> modificationTimeOfFile [
	^ [ file modificationTime ifNotNil: [ :aTime | aTime asUTC ] ]
		on: Error
		do: [ :anError |
			self addIssueOfFile: anError messageText.
			nil ]
]

{ #category : #'reading entries' }
GtLClaudeCodeStoredSession >> newDecoder [
	^ GtLClaudeCodeDecoder new
]

{ #category : #private }
GtLClaudeCodeStoredSession >> parseMetadataRecords [
	| records |
	records := OrderedCollection new.
	self metadataRecordsDo: [ :record | records add: record ].
	^ records
]

{ #category : #private }
GtLClaudeCodeStoredSession >> parseSidecarRecords [
	| sidecar data record |
	file ifNil: [ ^ #() ].
	sidecar := file parent / self sessionId / 'custom-title.json'.
	sidecar exists ifFalse: [ ^ #() ].
	^ [ data := STONJSON fromString: sidecar contents.
	data isDictionary ifFalse: [ self error: 'Expected a JSON object' ].
	(data includesKey: 'customTitle')
		ifFalse: [ #() ]
		ifTrue: [ record := self metadataRecordClass from: data.
			record
				file: sidecar;
				session: self.
			{record} ] ]
		on: Error
		do: [ :error | 
			parseIssues
				add: (self problemClass new
						file: sidecar;
						description: error messageText;
						yourself).
			#() ]
]

{ #category : #private }
GtLClaudeCodeStoredSession >> recordFrom: aDictionary [
	^ self metadataRecordClass from: aDictionary
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> records [
	^ self allRecords
		select: [ :record | GtLClaudeCodeMetadataRecord includesMetadata: record rawData ]
]

{ #category : #reading }
GtLClaudeCodeStoredSession >> selectedTitleRecord [
	^self selectedTitleRecordAmong: self titleRecords
]

{ #category : #private }
GtLClaudeCodeStoredSession >> selectedTitleRecordAmong: records [
	"The record the title rule takes: the latest of the highest rank (GtLClaudeCodeTitleRule>>#rankOf:)."

	| selected |
	selected := nil.
	records
		do: [ :record | 
			(record isUsable and: [ record priority > 0 ])
				ifTrue: [ (selected isNil or: [ record priority >= selected priority ])
						ifTrue: [ selected := record ] ] ].
	^ selected
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> sidecarRecords [
	^ sidecarRecords ifNil: [ sidecarRecords := self parseSidecarRecords ]
]

{ #category : #classes }
GtLClaudeCodeStoredSession >> sourceClass [
	"The class of my source. A deprecated subclass answers its old name, so that released code that checks the class keeps working."

	^ GtLStoredSessionSource
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> sources [
	| metadata |
	file ifNil: [ ^ super sources ].
	metadata := {'filenameSessionId' -> self sessionId} asDictionary.
	self directoryRecord ifNotNil: [ :record | metadata addAll: record rawData ].
	^ {self sourceClass new
			file: file;
			format: #claudeTranscript;
			metadata: metadata;
			yourself}
]

{ #category : #tokens }
GtLClaudeCodeStoredSession >> subagentCallsWithoutSidecar [
	"The sub-agent calls, in my file and in my sub-agents' files, whose sidecar is not there (Claude Code deletes sidecars after cleanupPeriodDays): their tokens are not in tokenCountsByModelWithSubagents, and the view says how many. A call whose sub-agent ran inline (a side chain of an older file) or as a workflow run has no sidecar to miss, also when its result names an agent id."

	| theSidecars theCallIds theCalls |
	theSidecars := self allSubagentSessions.
	theCallIds := (theSidecars collect: [ :each | each toolUseId ]) asSet.
	theCalls := OrderedCollection new.
	{self} , theSidecars asArray
		do: [ :aSession | 
			| theLinks theWithoutSidecar |
			theLinks := aSession readEntries entriesOfKind: GtLSessionSubagentLink.
			theWithoutSidecar := (theLinks
					select: [ :each | #(#inline #workflowRun) includes: each status ])
					collect: [ :each | each toolUseId ].
			theCalls
				addAll: (theLinks
						reject: [ :each | 
							(theWithoutSidecar includes: each toolUseId)
								or: [ theCallIds includes: each toolUseId ] ]) ].
	^ theCalls asArray
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> subagentIdsWithFiles [
	^ self subagentSessions collect: [ :each | each agentId ]
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> subagentSessionOfCall: aToolUseId [
	^ self subagentSessions detect: [ :each | each toolUseId = aToolUseId ] ifNone: [ nil ]
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> subagentSessions [
	"Claude Code keeps each sub-agent in <id>/subagents/agent-<aid>.jsonl, a workflow's agents in <id>/subagents/workflows/<run>/agent-<aid>.jsonl, each with the call that started it (toolUseId, in my file or, nested, in another sub-agent's) in agent-<aid>.meta.json."
	| aFolder |
	file ifNil: [ ^ #() ].
	aFolder := self subagentsFolder.
	aFolder isDirectory ifFalse: [ ^ #() ].
	^ ((aFolder allChildrenMatching: 'agent-*.jsonl') sorted: [ :a :b | a fullName <= b fullName ])
		collect: [ :each | GtLClaudeCodeSubagentSession on: each parent: self ]
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> subagentSessionsOfCall: aToolUseId [
	"The sub-agent files a call started: an Agent call's one (meta toolUseId), a Workflow call's agents (the run folder named by the call's result taskId; their meta has no toolUseId)."
	| theDirect aRun |
	theDirect := self subagentSessions select: [ :each | each toolUseId = aToolUseId ].
	theDirect ifNotEmpty: [ ^ theDirect ].
	aRun := (self readEntries entriesOfKind: GtLSessionSubagentLink) detect: [ :each | each toolUseId = aToolUseId and: [ each status = #workflowRun ] ] ifNone: [ ^ #() ].
	^ self subagentSessions select: [ :each | each workflowRun = aRun agentId ]
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> subagentsFolder [
	^ file parent / self sessionId / 'subagents'
]

{ #category : #testing }
GtLClaudeCodeStoredSession >> takesSlugAsTitle [
	"A session's slug is its title when it has no title record (gt4llm's order of title kinds)."
	^ true
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> title [
	"My title by my title rule (GtLClaudeCodeTitleRule), the same for the list and the plain view, read once; a transcript that cannot be read is an issue of mine and gives no title."

	file ifNil: [ ^ super title ].
	^ title
		ifNil: [ title := [ self titleRule title ]
					on: Error
					do: [ :anError | 
						self addIssueOfFile: anError messageText.
						'' ] ]
]

{ #category : #private }
GtLClaudeCodeStoredSession >> titleEntriesOfRawLines: theLines markers: theMarkers [
	"Entries of the lines holding one of the markers, each decoded (UTF-8) only then, by my own decoder (a sub-agent's file is its own conversation); records of another session are skipped."
	| aDecoder aBatch anId |
	aDecoder := self newDecoder.
	aBatch := GtLSessionEntryBatch new.
	anId := self sessionId.
	theLines doWithIndex: [ :aLine :i |
		(theMarkers anySatisfy: [ :each | aLine includesSubstring: each ])
			ifTrue: [ ([ (NeoJSONReader on: aLine asByteArray utf8Decoded readStream) mapClass: OrderedDictionary; next ] on: Error do: [ :e | nil ])
					ifNotNil: [ :aRecord | (aRecord isDictionary and: [ (aRecord at: 'sessionId' ifAbsent: [ anId ]) = anId ]) ifTrue: [ aDecoder decode: aRecord line: i offset: nil into: aBatch ] ] ] ].
	^ aBatch entries
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> titleOfEntries: anEntries [
	"The title of my entries' view: the list's (one rule for the list and the view), read now."

	file ifNil: [ ^ nil ].
	^ [ self titleRule title ] on: Error do: [ :anError | nil ]
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> titleRecords [
	^ (self metadataRecords select: [ :aRecord | aRecord isTitleRecord ]) , self sidecarRecords
]

{ #category : #views }
GtLClaudeCodeStoredSession >> titleRecordsWithReasons [
	"Each title record with why the title rule takes it or not, as the Title evidence view lists them; the record the rule takes is found once for all of them."

	| aSelected |
	aSelected := self selectedTitleRecord.
	^ self titleRecords collect: [ :aRecord | aRecord -> (aRecord selectionReasonBeside: aSelected) ]
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> titleRule [
	"A new title rule on me: it holds the lines of my transcript it reads only while it is used."

	^ GtLClaudeCodeTitleRule on: self
]

{ #category : #private }
GtLClaudeCodeStoredSession >> titleTailSize [
	^64 * 1024
]

{ #category : #private }
GtLClaudeCodeStoredSession >> titleWindows [
	"Which lines my title rule reads (GtLClaudeCodeTitleRule>>#readWindowBounds), kept with the size of my file they were counted for, so that ranking many title records counts the lines once, and again only once the file has grown."

	| aSize |
	aSize := self fileLines sourceSize.
	(titleWindows notNil and: [ titleWindows key = aSize ])
		ifFalse: [ titleWindows := aSize -> self titleRule readWindowBounds ].
	^ titleWindows value
]

{ #category : #tokens }
GtLClaudeCodeStoredSession >> tokenCountsByModelWithSubagents [
	"My tokens with my sub-agents', per model: my own requests, the inline side chains of my file, and the own requests of every sidecar (nested and workflow ones too, for a sub-agent its own children and theirs), each request once. A call whose sidecar is missing is not in it: subagentCallsWithoutSidecar. This is what Claude Code's session totals count (/usage's Usage by model and its cost)."
	| aTotal anEntries |
	anEntries := self readEntries.
	aTotal := GtLSessionEntries addCountsByModel: anEntries tokenCountsByModel to: Dictionary new.
	GtLSessionEntries addCountsByModel: anEntries subagentTokenCountsByModel to: aTotal.
	self allSubagentSessions do: [ :each | GtLSessionEntries addCountsByModel: each readEntries tokenCountsByModel to: aTotal ].
	^ aTotal
]

{ #category : #accessing }
GtLClaudeCodeStoredSession >> updatedAt [
	"The modification time of my file, asked once it is needed and kept until forgetWhatWasRead; nil when the file cannot tell it, which is one issue and is not asked again (an array also keeps a time that is not known)."

	file ifNil: [ ^ super updatedAt ].
	modificationTime ifNil: [ modificationTime := {self modificationTimeOfFile} ].
	^ modificationTime first
]
