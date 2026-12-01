"
I discover native agent sessions from a configurable storage root. Concrete stores interpret their own formats. My Sessions view answers what was found; Read problems explains incomplete discovery. Reading never starts or resumes an agent.
"
Class {
	#name : #GtLACPExternalSessionStore,
	#superclass : #GtLACPObject,
	#instVars : [
		'rootDirectory',
		'sessions',
		'issues'
	],
	#category : #'Gt4Llm-ACP-Session discovery'
}

{ #category : #'instance creation' }
GtLACPExternalSessionStore class >> on: aDirectory [
 ^ self new rootDirectory: aDirectory; yourself
]

{ #category : #accessing }
GtLACPExternalSessionStore >> agentName [
 self subclassResponsibility
]

{ #category : #accessing }
GtLACPExternalSessionStore >> allSessions [
	^ self sessions
]

{ #category : #reading }
GtLACPExternalSessionStore >> dateFrom: aValue file: aFile line: aLine [
 aValue ifNil: [ ^ nil ].
 ^ [ (DateAndTime fromString: aValue) asUTC ]
  on: Error do: [ :error |
   self issueFor: aFile line: aLine description: 'Invalid timestamp: ', aValue printString.
   nil ]
]

{ #category : #defaults }
GtLACPExternalSessionStore >> defaultDirectory [
 self subclassResponsibility
]

{ #category : #reading }
GtLACPExternalSessionStore >> directory: aString for: aSession file: aFile line: aLine [
 | project |
 aString isString ifFalse: [ self error: 'Project directory must be a string' ].
 aString ifEmpty: [ self error: 'Project directory must not be empty' ].
 project := aString asFileReference.
 project isAbsolute ifFalse: [ self error: 'Recorded project directory must be absolute' ].
 aSession directory ifNotNil: [ :previous |
  previous = project ifFalse: [
   self issueFor: aFile line: aLine description: 'Conflicting project directory; earlier source retained'.
   ^ self ] ].
 aSession directory: project
]

{ #category : #private }
GtLACPExternalSessionStore >> entry: entry modifiedSince: cutoff [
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

{ #category : #private }
GtLACPExternalSessionStore >> firstJsonLineFrom: stream [
	"Probe below Zinc's buffer-bypass threshold. Leave the stream positioned after the first LF."

	| prefix lineFeed newline |
	lineFeed := Character lf asciiValue.
	prefix := stream next: stream defaultBufferSize // 2 - 1.
	newline := prefix indexOf: lineFeed startingAt: 1.
	newline = 0
		ifTrue: [ stream atEnd ifTrue: [ ^ prefix ].
			^ prefix , (stream upTo: lineFeed) ].
	stream position: newline.
	^ prefix copyFrom: 1 to: newline - 1
]

{ #category : #querying }
GtLACPExternalSessionStore >> forDirectory: aDirectory [
 ^ GtLACPStoredSessionQuery new
  store: self; directory: aDirectory asFileReference asAbsolute; yourself
]

{ #category : #'gt - views' }
GtLACPExternalSessionStore >> gtIssuesFor: aView [
	"What problems were found while reading the discovered sessions?"

	<gtView>
	^ aView columnedList
		title: 'Read problems';
		priority: 10;
		items: [ self issues ];
		column: 'File' text: [ :issue | issue file fullName ];
		column: 'Line' text: [ :issue | issue lineNumber ifNil: [ '' ] ];
		column: 'Reason' text: #description
]

{ #category : #'gt-extensions' }
GtLACPExternalSessionStore >> gtSessionsByIdFor: aSearch [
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
GtLACPExternalSessionStore >> gtSessionsByNameFor: aSearch [
	<gtSearch>
	^ aSearch list
		priority: 10;
		title: 'Sessions by name';
		items: [ self sessions reject: [ :aSession | aSession title isEmptyOrNil ] ];
		itemName: [ :aSession | aSession title ];
		filterBySubstring;
		wantsToDisplayOnEmptyQuery: true
]

{ #category : #'gt - views' }
GtLACPExternalSessionStore >> gtSessionsFor: aView [
	<gtView>
	^ (GtLACPStoredSession sessionsView: aView items: [ self sessions ])
		contextItemIcon: BrGlamorousVectorIcons play
		label: 'Load session'
		id: #'acp-load-stored-session'
		action: [ :anElement :aStoredSession | 
			| session |
			session := aStoredSession load.
			GtLACPSessionRegistry current registerSession: session.
			anElement phlow spawnObject: session ]
]

{ #category : #initialization }
GtLACPExternalSessionStore >> initialize [
 super initialize.
 rootDirectory := self defaultDirectory.
 sessions := Dictionary new.
 issues := OrderedCollection new
]

{ #category : #reading }
GtLACPExternalSessionStore >> issueFor: aFile line: aLine description: aString [
	issues
		add: (GtLACPStoredSessionReadIssue new
				file: aFile;
				lineNumber: aLine;
				description: aString;
				yourself)
]

{ #category : #accessing }
GtLACPExternalSessionStore >> issues [
 ^ issues
]

{ #category : #sessions }
GtLACPExternalSessionStore >> loadSession: anId [
	^ self loadSession: anId configureClient: [ :client |  ]
]

{ #category : #loading }
GtLACPExternalSessionStore >> loadSession: anId configureClient: aBlock [
	^ (self sessionWithId: anId) loadConfigureClient: aBlock
]

{ #category : #reading }
GtLACPExternalSessionStore >> metadataFrom: aDictionary keys: keys [
 | selected |
 selected := Dictionary new.
 keys do: [ :key | aDictionary at: key ifPresent: [ :value | selected at: key put: value ] ].
 ^ selected
]

{ #category : #clients }
GtLACPExternalSessionStore >> newClient [
	"Create the client that understands this store's native sessions."

	^ self subclassResponsibility
]

{ #category : #printing }
GtLACPExternalSessionStore >> printOn: aStream [
 aStream nextPutAll: self agentName; nextPutAll: ' sessions at '; nextPutAll: rootDirectory fullName
]

{ #category : #reading }
GtLACPExternalSessionStore >> read [
	^ self readSinceCutoff: nil
]

{ #category : #reading }
GtLACPExternalSessionStore >> readJsonLines: aFile limit: aLimit do: aBlock [
	"Read UTF-8 JSONL one byte line at a time. A true result stops before the
	next line is read, so a rollout's conversation body remains untouched."

	| lineNumber |
	lineNumber := 0.
	[ aFile
		binaryReadStreamDo: [ :stream | 
			[ stream atEnd not and: [ lineNumber < aLimit ] ]
				whileTrue: [ | bytes |
					lineNumber := lineNumber + 1.
					bytes := lineNumber = 1
							ifTrue: [ self firstJsonLineFrom: stream ]
							ifFalse: [ stream upTo: 10 ].
					bytes
						ifNotEmpty: [ [ | record |
							record := STONJSON fromString: (self textFromJsonLine: bytes).
							(record isKindOf: Dictionary)
								ifFalse: [ self error: 'Expected a JSON object' ].
							(aBlock value: record value: lineNumber) ifTrue: [ ^ self ] ]
								on: Error
								do: [ :error | 
									self
										issueFor: aFile
										line: lineNumber
										description: error messageText ] ] ] ] ]
		on: Error
		do: [ :error | 
			self
				issueFor: aFile
				line: lineNumber
				description: error messageText ]
]

{ #category : #reading }
GtLACPExternalSessionStore >> readSessions [
 self subclassResponsibility
]

{ #category : #private }
GtLACPExternalSessionStore >> readSessionsSince: cutoff [
	self subclassResponsibility
]

{ #category : #reading }
GtLACPExternalSessionStore >> readSince: aDuration [
	"Discover sessions from transcript files modified at or after the cutoff."

	^ self readSinceCutoff: DateAndTime now - aDuration
]

{ #category : #private }
GtLACPExternalSessionStore >> readSinceCutoff: cutoff [
	sessions removeAll.
	issues removeAll.
	rootDirectory isDirectory
		ifFalse: [ self
				issueFor: rootDirectory
				line: nil
				description: 'Storage directory is absent'.
			^ self ].
	[ cutoff
		ifNil: [ self readSessions ]
		ifNotNil: [ self readSessionsSince: cutoff ] ]
		on: Error
		do: [ :error | 
			self
				issueFor: rootDirectory
				line: nil
				description: error messageText ].
	^ self
]

{ #category : #accessing }
GtLACPExternalSessionStore >> rootDirectory [
 ^ rootDirectory
]

{ #category : #accessing }
GtLACPExternalSessionStore >> rootDirectory: aDirectory [
 rootDirectory := aDirectory asFileReference
]

{ #category : #private }
GtLACPExternalSessionStore >> sessionAt: anId [
	self validateSessionId: anId.
	^ sessions
		at: anId
		ifAbsentPut: [ self storedSessionClass new
				store: self;
				sessionId: anId;
				yourself ]
]

{ #category : #querying }
GtLACPExternalSessionStore >> sessionWithId: anId [
	^ self
		sessionWithId: anId
		ifAbsent: [ self
				error: 'Session not found in ' , self agentName , ' store: ' , anId asString ]
]

{ #category : #querying }
GtLACPExternalSessionStore >> sessionWithId: anId ifAbsent: aBlock [
	"Look up discovered metadata without creating a session entry. Send read first."

	^ sessions at: anId ifAbsent: aBlock
]

{ #category : #querying }
GtLACPExternalSessionStore >> sessionWithId: anId ifPresent: aBlock [
	^ self
		sessionWithId: anId
		ifPresent: aBlock
		ifAbsent: [ nil ]
]

{ #category : #querying }
GtLACPExternalSessionStore >> sessionWithId: anId ifPresent: aPresentBlock ifAbsent: anAbsentBlock [
	"Look up discovered metadata without creating an entry. Send read first."

	^ sessions
		at: anId
		ifPresent: aPresentBlock
		ifAbsent: anAbsentBlock
]

{ #category : #accessing }
GtLACPExternalSessionStore >> sessions [
 ^ sessions values sorted: [ :a :b |
  a sortKey = b sortKey ifTrue: [ a sessionId <= b sessionId ]
   ifFalse: [ a sortKey > b sortKey ] ]
]

{ #category : #reading }
GtLACPExternalSessionStore >> sourceFile: aFile format: aSymbol metadata: aDictionary [
 ^ GtLACPStoredSessionSource new file: aFile; format: aSymbol; metadata: aDictionary; yourself
]

{ #category : #private }
GtLACPExternalSessionStore >> storedSessionClass [
	^ self subclassResponsibility
]

{ #category : #private }
GtLACPExternalSessionStore >> textFromJsonLine: bytes [
	^ (ZnUTF8Encoder default findFirstNonASCIIIn: bytes startingAt: 1) = 0
		ifTrue: [ bytes asString ]
		ifFalse: [ bytes utf8Decoded ]
]

{ #category : #private }
GtLACPExternalSessionStore >> validateSessionId: anId [
	(anId isString and: [ anId notEmpty ])
		ifFalse: [ self error: 'Session ID must be a nonempty string' ]
]
