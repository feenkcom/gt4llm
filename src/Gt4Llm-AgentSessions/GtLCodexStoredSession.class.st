"
I am one Codex session (a thread), as its store found it in the rollout header and the index lines about it.

Codex spreads what is known of a thread over several files, so I keep each record I was found from as a source:
- {{gtClass:GtLCodexIndexRecord}}: a line of `session_index.jsonl`, with a thread name and an update time;
- {{gtClass:GtLCodexSessionMetaRecord}}: the session_meta of a rollout, with the project folder, the start time and where the thread came from;
- {{gtClass:GtLCodexCompressedRolloutRecord}}: a compressed rollout, known by its name only.

My folder comes from the first rollout header that names one (a different one in another is an issue), my update time from the index line updated last. My title ({{gtMethod:GtLCodexStoredSession>>#title}}) follows one rule, the same for the list and for the plain view of the conversation ({{gtMethod:GtLSessionEntries>>#title}}): the latest thread name, else the first line of the first prompt near the start of my rollout. My Title evidence, Directory evidence and Agent origin views show why each value was chosen. Once my rollout was read, my Details view also gives the tokens the thread has used ({{gtMethod:GtLCodexStoredSession>>#totalTokenUsage}}).

Listing me reads at most the start of my rollout, for the first prompt when the index gives no name. {{gtMethod:GtLFileStoredSession>>#readEntries}} reads the whole conversation from my first uncompressed rollout ({{gtMethod:GtLCodexStoredSession>>#file}}); a thread known only from the index or a compressed rollout has no file, so no conversation to read.

A Codex sub-agent (a delegated agent, or one of Codex's own: a review, a compaction, a guardian review) is a thread of its own, whose session_meta says so: {{gtMethod:GtLCodexStoredSession>>#isSubagent}}. {{gtMethod:GtLCodexStoredSession>>#parentSession}} and {{gtMethod:GtLCodexStoredSession>>#subagentSessions}} look among the threads my store has read, so for a session looked up alone they find none.

{{gtExample:GtLCodexStoredSessionExamples>>#directoryConflict|codeExpanded=false|previewExpanded=true|previewShow=#gtDirectoryEvidenceFor:|previewHeight=150}}
"
Class {
	#name : #GtLCodexStoredSession,
	#superclass : #GtLFileStoredSession,
	#instVars : [
		'originRecord'
	],
	#category : #'Gt4Llm-AgentSessions-Codex'
}

{ #category : #adding }
GtLCodexStoredSession >> addRecord: aRecord [
	aRecord sessionId = sessionId
		ifFalse: [ self error: 'Record belongs to another session' ].
	aRecord session: self.
	self addSource: aRecord.
	self forgetWhatWasRead
]

{ #category : #accessing }
GtLCodexStoredSession >> agentKind [
	^ self originRecord
		ifNil: [ 'unknown' ]
		ifNotNil: [ :record | record agentKind ]
]

{ #category : #accessing }
GtLCodexStoredSession >> agentNickname [
	^ self originRecord ifNotNil: [ :record | record agentNickname ]
]

{ #category : #accessing }
GtLCodexStoredSession >> agentPath [
	^ self originRecord ifNotNil: [ :record | record agentPath ]
]

{ #category : #accessing }
GtLCodexStoredSession >> createdAt [
	^ createdAt
		ifNil: [ createdAt := self createdAtRecord ifNotNil: [ :record | record createdAt ] ]
]

{ #category : #accessing }
GtLCodexStoredSession >> createdAtRecord [
	| selected |
	selected := nil.
	self rolloutRecords
		do: [ :record | record createdAt ifNotNil: [ selected := record ] ].
	^ selected
]

{ #category : #accessing }
GtLCodexStoredSession >> directory [
	^ directory
		ifNil: [ directory := self directoryRecord ifNotNil: [ :record | record directory ] ]
]

{ #category : #private }
GtLCodexStoredSession >> directoryPathInRecords [
	^ self directoryRecord ifNotNil: [ :aRecord | aRecord recordedDirectoryPath ]
]

{ #category : #accessing }
GtLCodexStoredSession >> directoryRecord [
	^ self rolloutRecords
		detect: [ :record | record directory notNil ]
		ifNone: [ nil ]
]

{ #category : #accessing }
GtLCodexStoredSession >> file [
	"Full entries are read from the first uncompressed rollout; all sources remain navigable."

	^ self rolloutRecords
		ifEmpty: [ nil ]
		ifNotEmpty: [ :records | records first file ]
]

{ #category : #searching }
GtLCodexStoredSession >> firstPromptLine [
	"The first line of the first prompt near the start of my rollout, else empty. The first 64 KB are read (titleHeadSize); while they hold no prompt and the rollout goes on, a window twice as large is read, up to titleHeadLimit, so a first line longer than the window (a session_meta with long instructions, a long first prompt) does not hide the prompt. Each window is one bounded read (GtLByteLines>>#firstBytes:), its lines found on bytes, a line cut by its end left out, and only the lines that can hold a prompt decoded, in order, by one decoder."

	| aSize aWindow aLine |
	aSize := self fileLines sourceSize.
	aWindow := self titleHeadSize.
	[ aLine := self firstPromptLineIn: (self fileLines firstBytes: aWindow).
	aLine isEmpty and: [ aSize > aWindow and: [ aWindow < self titleHeadLimit ] ] ]
		whileTrue: [ aWindow := aWindow * 2 ].
	^ aLine
]

{ #category : #private }
GtLCodexStoredSession >> firstPromptLineIn: theLines [
	"The first line of the first prompt in theLines (a window of my fileLines), else empty."

	| aDecoder aBatch aLineNumber |
	aDecoder := self newDecoder.
	aBatch := GtLSessionEntryBatch new.
	aLineNumber := 0.
	self
		readLines: theLines
		do: [ :aLine |
			aLineNumber := aLineNumber + 1.
			(#('"user_message"' '"user"' '"UserMessage"')
				anySatisfy: [ :each | aLine includesSubstring: each ])
				ifTrue: [ ([ (NeoJSONReader on: aLine asByteArray utf8Decoded readStream)
						mapClass: OrderedDictionary;
						next ] on: Error do: [ :anError | nil ])
						ifNotNil: [ :aRecord |
							aRecord isDictionary
								ifTrue: [ aDecoder
										decode: aRecord
										line: aLineNumber
										offset: nil
										into: aBatch ] ] ] ].
	^ aBatch entries
		detect: [ :each |
			each isUserPrompt and: [ each text notEmpty ] ]
		ifFound: [ :aPrompt |
			aPrompt text lines
				ifEmpty: [ aPrompt text ]
				ifNotEmpty: [ :theLines | theLines first ] ]
		ifNone: [ '' ]
]

{ #category : #reading }
GtLCodexStoredSession >> forgetWhatWasRead [
	super forgetWhatWasRead.
	originRecord := nil
]

{ #category : #'gt - views' }
GtLCodexStoredSession >> gtDetailsFor: aView [
	<gtView>
	^ (super gtDetailsFor: aView)
		question: 'Which agent recorded this Codex thread, under which id and project folder, with which title, when was it created and last updated, and how many tokens has it used, once its rollout was read?';
		row: 'Total token usage'
			value: [ self hasParsedRecords ifTrue: [ self totalTokenUsage ] ]
			text: [ :aCount | 
				aCount
					ifNil: [ '(unknown)' ]
					ifNotNil: [ aCount humanReadableSISizeString allButLast trimBoth ] ]
]

{ #category : #views }
GtLCodexStoredSession >> gtDirectoryEvidenceFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Directory evidence';
		priority: 6;
		question: 'Which rollout gives this thread its project folder, and does another rollout name a different one?';
		items: [ self rolloutRecords ];
		column: 'Directory'
			text: [ :aRecord | aRecord directory ifNil: [ '(unknown)' ] ifNotNil: [ :aDirectory | aDirectory fullName ] ];
		column: 'Created' text: [ :aRecord | aRecord createdAt ifNil: [ '(unknown)' ] ];
		column: 'File' text: [ :aRecord | aRecord file fullName ];
		column: 'Decision' text: [ :aRecord | aRecord selectionReason ]
]

{ #category : #views }
GtLCodexStoredSession >> gtIssuesFor: aView [
	<gtView>
	^ (GtLStoredSessionProblem problemsView: aView items: [ self issues ])
		priority: 15;
		question: 'What could not be read or used for this thread (a bad line, an invalid time, a compressed rollout, a conflicting project folder), in which file and line, and why?'
]

{ #category : #views }
GtLCodexStoredSession >> gtKindsFor: aView [
	<gtView>
	self file ifNil: [ ^ aView empty ].
	^ aView columnedList
		title: 'Record kinds';
		priority: 25;
		question: 'Which types of lines does this thread''s rollout have, and how many of each?';
		items: [ self recordKinds associations sorted: [ :a :b | a key <= b key ] ];
		column: 'Kind' text: [ :aKindAndCount | aKindAndCount key ];
		column: 'Count' text: [ :aKindAndCount | aKindAndCount value ]
]

{ #category : #views }
GtLCodexStoredSession >> gtMetadataRecordsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Metadata records';
		priority: -5;
		question: 'From which index lines, rollout headers and compressed rollouts was this thread found, and which values did it take from each?';
		items: [ self metadataRecords ];
		column: 'Format' text: [ :aRecord | aRecord format ];
		column: 'File' text: [ :aRecord | aRecord file fullName ];
		column: 'Line' text: [ :aRecord | aRecord lineNumber ifNil: [ '' ] ];
		column: 'Selection' text: [ :aRecord | aRecord selectionReason ]
]

{ #category : #views }
GtLCodexStoredSession >> gtOriginFor: aView [
	<gtView>
	self originRecord ifNil: [ ^ aView empty ].
	^ aView forward
		title: 'Agent origin';
		priority: 8;
		question: 'What started this Codex thread: the user, another thread that delegated to it, or Codex itself?';
		object: [ self originRecord ];
		view: #gtOriginFor:
]

{ #category : #views }
GtLCodexStoredSession >> gtRawDataFor: aView [
	<gtView>
	self file ifNil: [ ^ aView empty ].
	^ aView textEditor
		title: 'Raw data';
		priority: 30;
		question: 'What does this thread''s rollout file contain, as text?';
		text: [ self rawData ]
]

{ #category : #views }
GtLCodexStoredSession >> gtRolloutLinesFor: aView [
	<gtView>
	self file ifNil: [ ^ aView empty ].
	^ aView columnedList
		title: 'Rollout lines';
		priority: 20;
		question: 'Which lines does this thread''s rollout have, of which type, and when was each written?';
		items: [ self allRecords ];
		column: 'Line' text: [ :aLine | aLine lineNumber ];
		column: 'Kind' text: [ :aLine | aLine kind ];
		column: 'Timestamp' text: [ :aLine | aLine timestamp ]
]

{ #category : #views }
GtLCodexStoredSession >> gtTitleEvidenceFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Title evidence';
		priority: -10;
		question: 'Which line of session_index.jsonl gives this thread its title, and why was each other one not taken?';
		items: [ self indexRecords ];
		column: 'Title' text: [ :aRecord | aRecord title ];
		column: 'Updated' text: [ :aRecord | aRecord updatedAt ifNil: [ '(unknown)' ] ];
		column: 'Line' text: [ :aRecord | aRecord lineNumber ];
		column: 'Decision' text: [ :aRecord | aRecord selectionReason ]
]

{ #category : #accessing }
GtLCodexStoredSession >> indexRecords [
	^ self metadataRecords select: [ :aRecord | aRecord isIndexRecord ]
]

{ #category : #testing }
GtLCodexStoredSession >> isGuardianReview [
	^ self originRecord
		ifNil: [ false ]
		ifNotNil: [ :record | record isGuardianReview ]
]

{ #category : #testing }
GtLCodexStoredSession >> isInternalAgent [
	^ self originRecord
		ifNil: [ false ]
		ifNotNil: [ :record | record isInternalAgent ]
]

{ #category : #testing }
GtLCodexStoredSession >> isSubagent [
	^ self originRecord ifNil: [ false ] ifNotNil: [ :record | record isSubagent ]
]

{ #category : #accessing }
GtLCodexStoredSession >> issues [
	"Discovery problems and problems from details already requested; do not force the body."

	| result selected |
	result := parseIssues copy.
	self metadataRecords do: [ :record | result addAll: record issues ].
	selected := self directoryRecord.
	selected
		ifNotNil: [ self rolloutRecords
				do: [ :record | 
					(record directory notNil and: [ record directory ~= selected directory ])
						ifTrue: [ result
								add: (record newIssue: 'Conflicting project directory; earlier source retained') ] ] ].
	^ result
]

{ #category : #accessing }
GtLCodexStoredSession >> metadataRecords [
	^ sources select: [ :source | source isKindOf: GtLCodexSessionRecord ]
]

{ #category : #'reading entries' }
GtLCodexStoredSession >> newDecoder [
	^ GtLCodexDecoder new
]

{ #category : #accessing }
GtLCodexStoredSession >> originRecord [
	^ originRecord
		ifNil: [ originRecord := self rolloutRecords detect: [ :aRecord | aRecord hasOrigin ] ifNone: [ nil ] ]
]

{ #category : #accessing }
GtLCodexStoredSession >> parentSession [
	^ self parentThreadId
		ifNotNil: [ :identifier | store sessionWithId: identifier ifAbsent: [ nil ] ]
]

{ #category : #accessing }
GtLCodexStoredSession >> parentThreadId [
	^ self originRecord ifNotNil: [ :record | record parentThreadId ]
]

{ #category : #private }
GtLCodexStoredSession >> recordFrom: aDictionary [
	^ self rolloutLineClass new
		rawData: aDictionary;
		yourself
]

{ #category : #accessing }
GtLCodexStoredSession >> records [
	^ self metadataRecords
]

{ #category : #classes }
GtLCodexStoredSession >> rolloutLineClass [
	"The class of my rollout lines (allRecords). A deprecated subclass answers its old name, so that released code that checks the class keeps working."

	^ GtLCodexRolloutLine
]

{ #category : #accessing }
GtLCodexStoredSession >> rolloutRecords [
	^ self metadataRecords select: [ :aRecord | aRecord isRolloutRecord ]
]

{ #category : #accessing }
GtLCodexStoredSession >> source [
	^ self originRecord ifNotNil: [ :record | record source ]
]

{ #category : #accessing }
GtLCodexStoredSession >> subagentSessions [
	"Codex writes a sub-agent as a thread of its own whose session_meta names this one as its parent."
	store ifNil: [ ^ #() ].
	^ store allSessions select: [ :each | each parentThreadId = self sessionId ]
]

{ #category : #accessing }
GtLCodexStoredSession >> threadSource [
	^ self originRecord ifNotNil: [ :record | record threadSource ]
]

{ #category : #accessing }
GtLCodexStoredSession >> title [
	"The one title rule, for the list and the plain view alike: the latest thread name of session_index.jsonl, else the first line of the first prompt near the start of the rollout (firstPromptLine)."

	^ title ifNil: [ title := self titleByTheOneRule ]
]

{ #category : #private }
GtLCodexStoredSession >> titleByTheOneRule [
	(self titleRecord ifNotNil: [ :aRecord | aRecord title ])
		ifNotNil: [ :aTitle | (aTitle isString and: [ aTitle trimBoth notEmpty ]) ifTrue: [ ^ aTitle ] ].
	^ [ self firstPromptLine ]
		on: Error
		do: [ :anError |
			self addIssueOfFile: anError messageText.
			'' ]
]

{ #category : #private }
GtLCodexStoredSession >> titleHeadLimit [
	"The largest window of my rollout's start that firstPromptLine reads to find the first prompt: 1 MB."

	^ 1024 * 1024
]

{ #category : #private }
GtLCodexStoredSession >> titleHeadSize [
	^ 64 * 1024
]

{ #category : #accessing }
GtLCodexStoredSession >> titleOfEntries: anEntries [
	"The title of my entries' view: the list's (one rule for the list and the view)."

	^ self title
]

{ #category : #accessing }
GtLCodexStoredSession >> titleRecord [
	| selected latest |
	selected := nil.
	latest := nil.
	self indexRecords
		do: [ :record | 
			| updated |
			updated := record updatedAt.
			(latest isNil or: [ updated notNil and: [ updated >= latest ] ])
				ifTrue: [ selected := record.
					updated ifNotNil: [ latest := updated ] ] ].
	^ selected
]

{ #category : #accessing }
GtLCodexStoredSession >> toolUseId [
	^ nil
]

{ #category : #accessing }
GtLCodexStoredSession >> totalTokenUsage [
	"The tokens my thread has used so far: the total of the thread's usage in the latest token_usage_record of my rollout (Codex writes one after each model request), or nil when there is none or that record does not give it."

	| aRecord aPayload aUsage |
	aRecord := self allRecords reverse
			detect: [ :each | each kind = 'token_usage_record' ]
			ifNone: [ ^ nil ].
	aPayload := aRecord rawData at: 'payload' ifAbsent: [ nil ].
	aPayload isDictionary ifFalse: [ ^ nil ].
	aUsage := aPayload at: 'thread_token_usage' ifAbsent: [ nil ].
	aUsage isDictionary ifFalse: [ ^ nil ].
	^ aUsage at: 'total_tokens' ifAbsent: [ nil ]
]

{ #category : #accessing }
GtLCodexStoredSession >> updatedAt [
	^ updatedAt
		ifNil: [ updatedAt := self titleRecord ifNotNil: [ :record | record updatedAt ] ]
]
