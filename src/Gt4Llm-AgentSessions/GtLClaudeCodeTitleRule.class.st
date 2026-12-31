"
I am the title rule of a Claude Code session ({{gtMethod:GtLClaudeCodeStoredSession>>#title}}). Like Claude Code's own list, I read only the last and the first 64 KB of the transcript and `custom-title.json`, and I take the title of my first step ({{gtClass:GtLClaudeCodeTitleStep}}) that finds one ({{gtMethod:GtLClaudeCodeTitleRule>>#steps}}):
1. the latest custom title in the last 64 KB, then in custom-title.json, then in the first 64 KB;
2. the latest AI title, then the latest summary, then the latest slug (not for a sub-agent), each in the last 64 KB, then in the first;
3. the first line of the first prompt.

The Title evidence view of the session ranks each title record by the same steps ({{gtMethod:GtLClaudeCodeTitleRule>>#rankOf:}}), so the order is written once. My views show what each step finds (Steps), which lines each window holds (Windows), and which step reads each title record, with its rank (Title records).

I read a window only when a step needs it and keep its lines only while I am used: the session makes a new rule each time ({{gtMethod:GtLClaudeCodeStoredSession>>#titleRule}}) and keeps only the title and the line bounds of the windows.

{{gtExample:GtLClaudeCodeStoredSessionExamples>>#titleEvidenceFollowsTheTitleRule|codeExpanded=false|previewExpanded=true|previewShow=#gtTitleRuleFor:|previewHeight=250}}
"
Class {
	#name : #GtLClaudeCodeTitleRule,
	#superclass : #Object,
	#instVars : [
		'session',
		'steps',
		'holdsWholeFile',
		'lastLines',
		'firstLines',
		'lastTitles',
		'firstTitles'
	],
	#category : #'Gt4Llm-AgentSessions-Claude Code'
}

{ #category : #'instance creation' }
GtLClaudeCodeTitleRule class >> on: aClaudeCodeStoredSession [
	^ self new
		setSession: aClaudeCodeStoredSession;
		yourself
]

{ #category : #windows }
GtLClaudeCodeTitleRule >> firstLines [
	^ firstLines
		ifNil: [ firstLines := self holdsWholeFile
					ifTrue: [ session readLines: session fileLines ]
					ifFalse: [ session readLines: (session fileLines firstBytes: self windowSize) ] ]
]

{ #category : #'finding titles' }
GtLClaudeCodeTitleRule >> firstPromptLine [
	"The first line of the first prompt the user typed in the first window (not a sub-agent's), or nil. Only the lines of user records are decoded, in order, up to that prompt."

	^ (session
		firstEntryOfRawLines: self firstLines
		markers: #('"user"')
		satisfying: [ :each | 
			each isUserPrompt
				and: [ each text notEmpty and: [ each isSubagentContent not ] ] ])
		ifNotNil: [ :aPrompt | 
			aPrompt text lines
				ifEmpty: [ aPrompt text ]
				ifNotEmpty: [ :theLines | theLines first ] ]
]

{ #category : #views }
GtLClaudeCodeTitleRule >> gtStepsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Steps';
		priority: 10;
		question: 'In which order does the title rule look for a title, what does each step find, and which step gives the title?';
		items: [ | aTaken |
			aTaken := false.
			self steps
				collect: [ :aStep | 
					| aTitle aDecision |
					aTitle := self titleAt: aStep.
					aDecision := aTitle isNil
							ifTrue: [ 'Nothing found' ]
							ifFalse: [ aTaken ifTrue: [ 'Not needed' ] ifFalse: [ 'Gives the title' ] ].
					aTitle ifNotNil: [ aTaken := true ].
					{aStep.
						aTitle.
						aDecision} ] ];
		column: 'Step' text: [ :aRow | aRow first ];
		column: 'Found' text: [ :aRow | aRow second ifNil: [ '' ] ];
		column: 'Decision' text: [ :aRow | aRow third ];
		send: [ :aRow | aRow first ]
]

{ #category : #views }
GtLClaudeCodeTitleRule >> gtTitleRecordsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Title records';
		priority: 30;
		question: 'Which title records of the transcript and its custom-title.json does each step read, with which rank, and which one gives the title?';
		items: [ session titleRecordsWithReasons ];
		column: 'Line' text: [ :aRow | aRow key lineNumber ifNil: [ 'sidecar' ] ];
		column: 'Title' text: [ :aRow | aRow key title ];
		column: 'Step'
			text: [ :aRow | (self stepOf: aRow key) ifNil: [ 'no step reads it' ] ];
		column: 'Rank' text: [ :aRow | self rankOf: aRow key ];
		column: 'Decision' text: [ :aRow | aRow value ];
		send: [ :aRow | aRow key ]
]

{ #category : #views }
GtLClaudeCodeTitleRule >> gtWindowsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Windows';
		priority: 20;
		question: 'Which parts of the transcript does the title rule read: how large is the file, does one window hold all of it, and which lines does each window hold whole?';
		items: [ | aSize theBounds |
			aSize := session fileLines sourceSize.
			theBounds := self windowBounds.
			{'File size' -> (aSize printString , ' bytes').
				'Window size' -> (self windowSize printString , ' bytes').
				'One window holds the whole file' -> self holdsWholeFile.
				'First window'
					-> (theBounds first
							ifNil: [ 'the whole file' ]
							ifNotNil: [ :aLast | 'lines 1 to ' , aLast printString ]).
				'Last window'
					-> (theBounds last
							ifNil: [ 'the whole file' ]
							ifNotNil: [ :aFirst | 'lines ' , aFirst printString , ' to the end' ]).
				'Lines of the first window' -> (self linesIn: #first) size.
				'Lines of the last window' -> (self linesIn: #last) size.
				'custom-title.json'
					-> (session sidecarRecords
							ifEmpty: [ 'none' ]
							ifNotEmpty: [ :theRecords | theRecords first file ])} ];
		column: 'Property' text: [ :aRow | aRow key ];
		column: 'Value' text: [ :aRow | aRow value asString ];
		send: [ :aRow | aRow value ]
]

{ #category : #windows }
GtLClaudeCodeTitleRule >> holdsWholeFile [
	"Whether one window holds the whole transcript, which is then read once for both; the file's size is asked once, so both windows agree on it."

	^ holdsWholeFile
		ifNil: [ holdsWholeFile := session fileLines sourceSize <= self windowSize ]
]

{ #category : #windows }
GtLClaudeCodeTitleRule >> lastLines [
	^ lastLines
		ifNil: [ lastLines := self holdsWholeFile
					ifTrue: [ self firstLines ]
					ifFalse: [ session readLines: (session fileLines lastBytes: self windowSize) ] ]
]

{ #category : #'finding titles' }
GtLClaudeCodeTitleRule >> latestSlugIn: theLines [
	"The slug of the last of theLines that has one, or nil. Nearly every record carries the slug, so only that one line is decoded."

	theLines
		reverseDo: [ :aLine | 
			(aLine includesSubstring: '"slug"')
				ifTrue: [ ((session titleEntriesOfRawLines: {aLine} markers: #('"slug"'))
						detect: [ :each | 
							(each isInfoNamed: #slug)
								and: [ each value isString and: [ each value trimBoth notEmpty ] ] ]
						ifNone: [ nil ]) ifNotNil: [ :anInfo | ^ anInfo value ] ] ].
	^ nil
]

{ #category : #'finding titles' }
GtLClaudeCodeTitleRule >> latestTitleOfKind: aKind in: aWindow [
	"The text of the last title entry of that kind in the window, or nil."

	^ (self titleEntriesIn: aWindow) reverse
		detect: [ :each | 
			(each isTitleOfKind: aKind)
				and: [ each text isString and: [ each text trimBoth notEmpty ] ] ]
		ifFound: [ :anEntry | anEntry text ]
		ifNone: [ nil ]
]

{ #category : #windows }
GtLClaudeCodeTitleRule >> linesIn: aWindow [
	"The lines the window (#first or #last) holds whole, read when first asked for."

	aWindow = #first ifTrue: [ ^ self firstLines ].
	^ self lastLines
]

{ #category : #printing }
GtLClaudeCodeTitleRule >> printOn: aStream [
	aStream nextPutAll: 'Title rule of '.
	session printOn: aStream
]

{ #category : #ranking }
GtLClaudeCodeTitleRule >> rankOf: aTitleRecord [
	"Where I put a title record, higher first: the rank of the step that reads it, 0 when no step reads it."

	^ (self stepOf: aTitleRecord)
		ifNil: [ 0 ]
		ifNotNil: [ :aStep | self steps size + 1 - aStep number ]
]

{ #category : #windows }
GtLClaudeCodeTitleRule >> readWindowBounds [
	"Which lines my two windows hold whole: { the last line of the first window. the first line of the last window }, both nil when one window holds the whole file. The line that ends at the byte before the last window, or inside it, is cut; the one after it is the first the last window holds whole."

	| aSize |
	self holdsWholeFile
		ifTrue: [ ^ {nil.
				nil} ].
	aSize := session fileLines sourceSize.
	^ {session lineCountOf: (session fileLines firstBytes: self windowSize).
		(session
			lineCountOf: (session fileLines firstBytes: aSize - self windowSize - 1)) + 2}
]

{ #category : #accessing }
GtLClaudeCodeTitleRule >> session [
	^ session
]

{ #category : #initialization }
GtLClaudeCodeTitleRule >> setSession: aClaudeCodeStoredSession [
	session := aClaudeCodeStoredSession
]

{ #category : #'finding titles' }
GtLClaudeCodeTitleRule >> sidecarTitle [
	"The custom title of custom-title.json, when it is usable (of my session, not blank), or nil."

	^ session sidecarRecords reverse
		detect: [ :each | each isTitleRecord and: [ each isUsable ] ]
		ifFound: [ :aRecord | aRecord title ]
		ifNone: [ nil ]
]

{ #category : #ranking }
GtLClaudeCodeTitleRule >> stepOf: aTitleRecord [
	"My first step that reads the title record, or nil."

	^ self steps
		detect: [ :aStep | aStep reads: aTitleRecord in: self ]
		ifNone: [ nil ]
]

{ #category : #accessing }
GtLClaudeCodeTitleRule >> steps [
	"Where I look for a title, in my order: the first step that finds one gives the title."

	steps ifNotNil: [ ^ steps ].
	steps := OrderedCollection new.
	steps
		add: (GtLClaudeCodeTitleStep field: 'customTitle' in: #last);
		add: (GtLClaudeCodeTitleStep field: 'customTitle' in: #sidecar);
		add: (GtLClaudeCodeTitleStep field: 'customTitle' in: #first).
	#('aiTitle' 'summary')
		do: [ :aField | 
			steps
				add: (GtLClaudeCodeTitleStep field: aField in: #last);
				add: (GtLClaudeCodeTitleStep field: aField in: #first) ].
	session takesSlugAsTitle
		ifTrue: [ steps
				add: (GtLClaudeCodeTitleStep field: 'slug' in: #last);
				add: (GtLClaudeCodeTitleStep field: 'slug' in: #first) ].
	steps add: (GtLClaudeCodeTitleStep field: 'firstPrompt' in: #first).
	steps withIndexDo: [ :aStep :anIndex | aStep number: anIndex ].
	^ steps
]

{ #category : #accessing }
GtLClaudeCodeTitleRule >> title [
	"The title of the first of my steps that finds one, else an empty string."

	self steps
		do: [ :aStep | (self titleAt: aStep) ifNotNil: [ :aTitle | ^ aTitle ] ].
	^ ''
]

{ #category : #accessing }
GtLClaudeCodeTitleRule >> titleAt: aStep [
	"The title aStep finds, or nil."

	aStep isSidecar ifTrue: [ ^ self sidecarTitle ].
	aStep isFirstPrompt ifTrue: [ ^ self firstPromptLine ].
	aStep isSlug ifTrue: [ ^ self latestSlugIn: (self linesIn: aStep window) ].
	^ self latestTitleOfKind: aStep entryKind in: aStep window
]

{ #category : #'finding titles' }
GtLClaudeCodeTitleRule >> titleEntriesIn: aWindow [
	"The title entries of the window: only its lines with a title key are decoded, once."

	aWindow = #first
		ifTrue: [ ^ firstTitles ifNil: [ firstTitles := self titleEntriesOf: self firstLines ] ].
	^ lastTitles
		ifNil: [ lastTitles := self holdsWholeFile
					ifTrue: [ self titleEntriesIn: #first ]
					ifFalse: [ self titleEntriesOf: self lastLines ] ]
]

{ #category : #'finding titles' }
GtLClaudeCodeTitleRule >> titleEntriesOf: theLines [
	^ session
		titleEntriesOfRawLines: theLines
		markers: #('"customTitle"' '"aiTitle"' '"summary"')
]

{ #category : #windows }
GtLClaudeCodeTitleRule >> window: aWindow holdsLine: aLineNumber [
	"Whether the window (#first or #last) holds that line of the transcript whole; when one window holds the whole file, both hold every line."

	| theBounds |
	theBounds := self windowBounds.
	aWindow = #first
		ifTrue: [ ^ theBounds first isNil or: [ aLineNumber <= theBounds first ] ].
	^ theBounds last isNil or: [ aLineNumber >= theBounds last ]
]

{ #category : #windows }
GtLClaudeCodeTitleRule >> windowBounds [
	"{ the last line of the first window. the first line of the last window } (readWindowBounds). The session keeps them, since rules are made and dropped for each use and many title records are ranked by them."

	^ session titleWindows
]

{ #category : #windows }
GtLClaudeCodeTitleRule >> windowSize [
	^ session titleTailSize
]
