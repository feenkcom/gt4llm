"
I am a stored session whose conversation is one JSON Lines file, which I read into entries.

{{gtMethod:GtLFileStoredSession>>#readEntries}} reads my file to its end into a {{gtClass:GtLSessionEntries}}, which my Conversation view shows. {{gtMethod:GtLFileStoredSession>>#newEntryReader}} gives a {{gtClass:GtLSessionEntryReader}} to a consumer that follows the file while the agent writes it. I keep neither: each read starts afresh. Without a file (a Codex thread known only from its index, or whose rollout is compressed), or when my file is gone, I have no conversation: I read as no entries, and my Conversation view says why ({{gtMethod:GtLFileStoredSession>>#hasConversationFile}}). My subclass names the file and the decoder of its format ({{gtMethod:GtLFileStoredSession>>#newDecoder}}).

Listing me reads only a few lines. {{gtMethod:GtLFileStoredSession>>#fileLines}} gives the lines of my file one at a time ({{gtClass:GtLByteLines}}), from the bytes I hold, else from the file, and my subclasses read through it what they list: the records that name a project folder, the first or last bytes that hold a title, the start of a rollout. {{gtMethod:GtLFileStoredSession>>#readLines:do:}} makes a file that cannot be read one issue of mine, however often it is read. My detail views (such as Record kinds) show the whole file line by line instead: {{gtMethod:GtLFileStoredSession>>#allRecords}} parses every line, with {{gtMethod:GtLJsonLinesReader class>>#batchOfBytes:}}, into a record of my subclass (a {{gtClass:GtLClaudeCodeMetadataRecord}} or a {{gtClass:GtLCodexRolloutLine}}). These are not the records that entries are decoded with ({{gtClass:GtLSessionRecord}}). The file's bytes are read once for them and kept. A check of my issues that reads the whole file, as a Claude Code session's does, keeps nothing of it when my records are not kept ({{gtMethod:GtLFileStoredSession>>#recordsWithoutKeeping:}}), so that the issues of many sessions can be checked. {{gtMethod:GtLFileStoredSession>>#forgetWhatWasRead}} forgets the bytes, the records and the listed values, so that the next access reads the file again. A line that cannot be parsed is an issue of its line, never a failed read.
"
Class {
	#name : #GtLFileStoredSession,
	#superclass : #GtLStoredSession,
	#instVars : [
		'rawBytes',
		'allRecords',
		'parseIssues'
	],
	#category : #'Gt4Llm-AgentSessions-Stored sessions'
}

{ #category : #private }
GtLFileStoredSession >> addIssueOfFile: aString [
	"An issue of my file as a whole (no line). The same one is noted once: every read of a file that cannot be read meets it again."

	(parseIssues anySatisfy: [ :anIssue | anIssue lineNumber isNil and: [ anIssue description = aString ] ])
		ifFalse: [ parseIssues add: (self newIssueAt: nil description: aString) ]
]

{ #category : #accessing }
GtLFileStoredSession >> allRecords [
	^ allRecords ifNil: [ allRecords := self parseRecords ]
]

{ #category : #accessing }
GtLFileStoredSession >> file [
	^ self subclassResponsibility
]

{ #category : #reading }
GtLFileStoredSession >> fileLines [
	"The lines of my file, to traverse once (GtLByteLines), maybe only its first or last bytes: of the bytes I hold, else of the file itself; none when I have no file. Every read of my file's lines goes through here, so this is the one place that chooses between bytes in memory and the file."

	self hasRawBytes ifTrue: [ ^ GtLByteLines onBytes: self rawBytes ].
	^ self file
		ifNil: [ GtLByteLines onBytes: #[] ]
		ifNotNil: [ :aFile | GtLByteLines onFile: aFile ]
]

{ #category : #reading }
GtLFileStoredSession >> forgetWhatWasRead [
	"Forget what was read of my file (its bytes, records, listed values and their problems): the next access reads the file again."

	rawBytes := nil.
	allRecords := nil.
	directory := nil.
	createdAt := nil.
	updatedAt := nil.
	title := nil.
	parseIssues removeAll
]

{ #category : #views }
GtLFileStoredSession >> gtEntriesFor: aView [
	<gtView>
	| aQuestion |
	aQuestion := 'What did the user and the agent say and do in this session, as its file says now?'.
	self hasConversationFile
		ifFalse: [ ^ aView textEditor
				title: 'Conversation';
				priority: -20;
				question: aQuestion;
				text: [ self noConversationText ] ].
	^ aView forward
		title: 'Conversation';
		priority: -20;
		question: aQuestion;
		object: [ self readEntries ];
		view: #gtConversationFor:
]

{ #category : #testing }
GtLFileStoredSession >> hasConversationFile [
	"Whether I have a file to read my conversation from: a Codex thread known only from its index, or whose rollout is compressed, has none, and a file can be gone since it was listed."

	^ self file notNil and: [ self file exists ]
]

{ #category : #testing }
GtLFileStoredSession >> hasParsedRecords [
	^ allRecords isNotNil
]

{ #category : #testing }
GtLFileStoredSession >> hasRawBytes [
	^ rawBytes isNotNil
]

{ #category : #testing }
GtLFileStoredSession >> hasRawData [
	"The text is never kept beside the byte snapshot: rawData decodes the snapshot each time."

	^ false
]

{ #category : #initialization }
GtLFileStoredSession >> initialize [
	super initialize.
	parseIssues := OrderedCollection new
]

{ #category : #'reading entries' }
GtLFileStoredSession >> newDecoder [
	"The decoder of my agent's format."
	^ self subclassResponsibility
]

{ #category : #'reading entries' }
GtLFileStoredSession >> newEntryReader [
	"An incremental reader of my file's entries, from its start: each nextBatch reads one more bounded chunk of what was appended. It takes no lock; the caller applies the batches to its model."
	^ GtLSessionEntryReader on: self file decoder: self newDecoder
]

{ #category : #'reading entries' }
GtLFileStoredSession >> newGrowingEntries [
	"Entries of my file that grow with the batches their reader reads (GtLSessionEntries>>#addBatch:): none yet, with a reader of mine from my file's start (newEntryReader) and myself as their session, so that, as the entries I read at once (readEntries), they find my sub-agents' files and take my title by its rule. A consumer that follows my file reads the batches with their reader."

	^ (GtLSessionEntries on: self newEntryReader)
		storedSession: self;
		yourself
]

{ #category : #private }
GtLFileStoredSession >> newIssueAt: aLine description: aString [
	^ self problemClass new
		file: self file;
		lineNumber: aLine;
		description: aString;
		yourself
]

{ #category : #private }
GtLFileStoredSession >> noConversationText [
	"What my Conversation view says when I have no file to read."

	^ self file
		ifNil: [ 'No conversation to read: this session has no file that can be read. Either it is known only from an index, or its file is one that is not read, such as a compressed rollout. Its Sources view shows where it was found, and its Read problems view what could not be read.' ]
		ifNotNil: [ :aFile | 'No conversation to read: the file ' , aFile fullName , ' does not exist.' ]
]

{ #category : #private }
GtLFileStoredSession >> parseRecords [
	"The records of every line, for the detail views; a bad line is an issue of mine."

	^ self parseRecordsOf: self rawBytes noting: parseIssues
]

{ #category : #private }
GtLFileStoredSession >> parseRecordsOf: theBytes noting: theIssues [
	"The records of every line of theBytes, parsed by GtLJsonLinesReader class>>#batchOfBytes: (each line decoded on its own, the last one even without its newline); a bad line is an issue of its line, added to theIssues."

	| aBatch result sourceFile |
	result := OrderedCollection new.
	sourceFile := self file.
	aBatch := GtLJsonLinesReader batchOfBytes: theBytes.
	aBatch recordsDo: [ :aDictionary :aLine :anOffset |
		[ | record |
			record := self recordFrom: aDictionary.
			record session: self; file: sourceFile; lineNumber: aLine.
			result add: record ] on: Error do: [ :error | theIssues add: (self newIssueAt: aLine description: error messageText) ] ].
	aBatch problems do: [ :each | theIssues add: (self newIssueAt: each line description: each description) ].
	^ result
]

{ #category : #classes }
GtLFileStoredSession >> problemClass [
	"The class of my read problems. A deprecated subclass answers its old name, so that released code that checks the class keeps working."

	^ GtLStoredSessionProblem
]

{ #category : #accessing }
GtLFileStoredSession >> rawBytes [
	^ rawBytes ifNil: [ rawBytes := self readBytes ]
]

{ #category : #accessing }
GtLFileStoredSession >> rawData [
	"The text of the byte snapshot, decoded each time it is asked for, so that the file is not kept twice."

	^ [ self rawBytes utf8Decoded ] on: Error do: [ :error | '' ]
]

{ #category : #accessing }
GtLFileStoredSession >> rawData: aString [
	self forgetWhatWasRead.
	rawBytes := aString utf8Encoded
]

{ #category : #private }
GtLFileStoredSession >> readBytes [
	"The bytes of my file, read now; none without a file, and a file that cannot be read is one issue of mine."

	^ self file
		ifNil: [ #[] ]
		ifNotNil: [ :aFile |
			[ aFile binaryContents ]
				on: Error
				do: [ :error |
					self addIssueOfFile: error messageText.
					#[] ] ]
]

{ #category : #'reading entries' }
GtLFileStoredSession >> readEntries [
	"My file read once, to its end, into entries; nothing of it is kept by me. Without a file, or when it is gone, there are none."
	^ (self newEntryReader readAll)
		storedSession: self;
		yourself
]

{ #category : #reading }
GtLFileStoredSession >> readLines: theLines [
	"The lines of theLines (my fileLines), in a collection; a file that cannot be read is one issue of mine."

	| theResult |
	theResult := OrderedCollection new.
	self readLines: theLines do: [ :aLine | theResult add: aLine ].
	^ theResult
]

{ #category : #reading }
GtLFileStoredSession >> readLines: theLines do: aBlock [
	"Each line of theLines (my fileLines) to aBlock; a file that cannot be read is one issue of mine, however often it is read."

	theLines do: aBlock.
	theLines readError ifNotNil: [ :anError | self addIssueOfFile: anError messageText ]
]

{ #category : #accessing }
GtLFileStoredSession >> recordCount [
	^ self allRecords size
]

{ #category : #private }
GtLFileStoredSession >> recordFrom: aDictionary [
	^ self subclassResponsibility
]

{ #category : #accessing }
GtLFileStoredSession >> recordKinds [
	| counts |
	counts := Dictionary new.
	self allRecords
		do: [ :record | 
			| kind |
			kind := record kind.
			kind isString ifFalse: [ kind := 'invalid type' ].
			counts at: kind put: (counts at: kind ifAbsent: [ 0 ]) + 1 ].
	^ counts
]

{ #category : #private }
GtLFileStoredSession >> recordsWithoutKeeping: theIssues [
	"My records, those I hold, else those of my file read now and kept nowhere, so that checking many sessions keeps none of their files; the problems of a line read now are added to theIssues."

	self hasParsedRecords ifTrue: [ ^ self allRecords ].
	^ self parseRecordsOf: (rawBytes ifNil: [ self readBytes ]) noting: theIssues
]

{ #category : #accessing }
GtLFileStoredSession >> refreshSubagentSessions [
	"Reads again the sub-agents' files that subagentSessionsOfCall:withLinks: finds a call's sub-agents among, when they changed; none here. Answers whether they changed."

	^ false
]

{ #category : #accessing }
GtLFileStoredSession >> subagentSessions [
	"The stored sessions of the sub-agents that have a file of their own; an inline sub-agent is in my entries (GtLSessionEntries>>#subagentEntriesOf:)."
	^ #()
]

{ #category : #accessing }
GtLFileStoredSession >> subagentSessionsOfCall: aToolUseId withLinks: aBlock [
	"The stored sessions of the sub-agents a call of mine started that have a file of their own. aBlock answers the sub-agent links of my entries (GtLSessionSubagentLink), for a consumer that read them already; it is evaluated only when they are needed. None here: a Codex sub-agent is a thread of its own, not linked by a call (GtLCodexStoredSession>>#subagentSessions)."

	^ #()
]

{ #category : #accessing }
GtLFileStoredSession >> subagentSessionsOfUnnamedRunsWithLinks: theLinks from: aStart to: anEnd [
	"The sub-agents' files of a Workflow call that has no result yet; none here."

	^ #()
]
