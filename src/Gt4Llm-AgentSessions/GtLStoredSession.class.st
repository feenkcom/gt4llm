"
I am one conversation an agent stored on disk, as its store found it: its id, project folder, title and times.

I am what a list of sessions shows and what a consumer opens; I am found and read without starting the agent. My subclasses read their agent's files: {{gtClass:GtLClaudeCodeStoredSession}} and {{gtClass:GtLCodexStoredSession}}, both file stored sessions ({{gtClass:GtLFileStoredSession}}), which also read the conversation into entries.

- {{gtMethod:GtLStoredSession>>#directory}} is the folder the agent worked in, as the session's records state it; nil when they do not say, never guessed.
- my title follows the title rule of my subclass ({{gtMethod:GtLClaudeCodeStoredSession>>#title}}, {{gtMethod:GtLCodexStoredSession>>#title}}), one rule for the list and for the plain view of the conversation ({{gtMethod:GtLSessionEntries>>#title}}).
- {{gtMethod:GtLStoredSession>>#sources}} are the files the values were read from ({{gtClass:GtLStoredSessionSource}}, my Sources view), so that each value can be checked against its file.
- {{gtMethod:GtLStoredSession>>#propertyAt:put:}} lets a consumer keep its own objects with me, without this package knowing them.

Two words each name two things here:
- a record: the records of my detail views are my file's lines parsed for them ({{gtMethod:GtLFileStoredSession>>#allRecords}}); the record of an entry is the line it was decoded from ({{gtClass:GtLSessionRecord}}).
- a problem: an issue ({{gtClass:GtLStoredSessionProblem}}, from issues) is met while finding, listing or showing me; a read problem ({{gtClass:GtLReadProblem}}, in the {{gtMethod:GtLSessionEntries>>#problems}} of my entries) is met while reading my conversation.

That a session is found does not mean its agent can resume it: that is for a consumer to decide.

{{gtMethod:GtLStoredSession class>>#sessionsView:items:}} is the list view of sessions that stores and queries share; the context menu of a row has my actions whose target is {{gtClass:GtLStoredSessionsListTarget}}.

{{gtExample:GtLClaudeCodeStoredSessionExamples>>#detailsParseConversationRecordsOnDemand|codeExpanded=false|previewExpanded=true|previewShow=#gtDetailsFor:|previewHeight=180}}
"
Class {
	#name : #GtLStoredSession,
	#superclass : #Object,
	#instVars : [
		'store',
		'sessionId',
		'directory',
		'title',
		'createdAt',
		'updatedAt',
		'sources',
		'properties'
	],
	#category : #'Gt4Llm-AgentSessions-Stored sessions'
}

{ #category : #views }
GtLStoredSession class >> sessionsView: aView items: aBlock [
	"The list of sessions that stores and queries share; each caller gives it its question. A row's context menu has the actions of its session whose target is GtLStoredSessionsListTarget."

	^ aView columnedList
		title: 'Sessions';
		priority: 0;
		items: aBlock;
		column: 'Agent' text: [ :aSession | aSession agentName ] width: 85;
		column: 'Title' text: [ :aSession | aSession title ];
		column: 'Project directory'
			text: [ :aSession | aSession directory ifNil: [ '?' ] ifNotNil: [ :aDirectory | aDirectory fullName ] ];
		column: 'Session ID'
			text: [ :aSession | 
				aSession sessionId asRopedText
					glamorousCodeFont;
					glamorousCodeTinySize ];
		column: 'Time'
			text: [ :aSession | 
				(aSession updatedAt ifNil: [ aSession createdAt ])
					ifNil: [ '?' ]
					ifNotNil: [ :aTime | aTime printToMinute ] ]
			width: 110;
		contextActionsForTarget: GtLStoredSessionsListTarget;
		actionUpdateButtonTooltip: 'Refresh session list'
]

{ #category : #reading }
GtLStoredSession >> addSource: aSource [
 sources add: aSource
]

{ #category : #accessing }
GtLStoredSession >> agentName [
 ^ store agentName
]

{ #category : #accessing }
GtLStoredSession >> createdAt [
 ^ createdAt
]

{ #category : #accessing }
GtLStoredSession >> createdAt: anObject [
 createdAt := anObject
]

{ #category : #accessing }
GtLStoredSession >> directory [
 ^ directory
]

{ #category : #accessing }
GtLStoredSession >> directory: anObject [
 directory := anObject
]

{ #category : #private }
GtLStoredSession >> directoryPathInRecords [
	"The session's folder as its records write it, or nil."

	^ nil
]

{ #category : #views }
GtLStoredSession >> gtDetailsFor: aView [
	<gtView>
	| valueText |
	valueText := [ :aValue | aValue ifNil: [ '(unknown)' ] ifNotNil: [ aValue asString ] ].
	^ aView details
		title: 'Details';
		priority: -50;
		question: 'Which agent recorded this session, under which id and project folder, with which title, and when was it created and last updated?';
		row: 'Agent' value: [ self agentName ] text: valueText;
		row: 'Session ID' value: [ self sessionId ] text: valueText;
		row: 'Project directory' value: [ self directory ] text: valueText;
		row: 'Title' value: [ self title ] text: valueText;
		row: 'Created' value: [ self createdAt ] text: valueText;
		row: 'Updated' value: [ self updatedAt ] text: valueText
]

{ #category : #views }
GtLStoredSession >> gtSourcesFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Sources';
		priority: 0;
		question: 'From which files, in which formats, was this session found?';
		items: [ self sources ];
		column: 'Format' text: [ :aSource | aSource format ] width: 130;
		column: 'File' text: [ :aSource | aSource file fullName ]
]

{ #category : #initialization }
GtLStoredSession >> initialize [
 super initialize.
 sources := OrderedCollection new.
 title := ''
]

{ #category : #printing }
GtLStoredSession >> printOn: aStream [
 aStream nextPutAll: self agentName; nextPutAll: ' session '; nextPutAll: sessionId.
 directory ifNotNil: [ aStream nextPutAll: ' in '; nextPutAll: directory fullName ]
]

{ #category : #properties }
GtLStoredSession >> propertyAt: aKey ifAbsent: aBlock [
	"What a user of the layer keeps with me, such as a registry a consumer hands me."
	^ properties ifNil: [ aBlock value ] ifNotNil: [ :theProperties | theProperties at: aKey ifAbsent: aBlock ]
]

{ #category : #properties }
GtLStoredSession >> propertyAt: aKey put: anObject [
	^ (properties ifNil: [ properties := IdentityDictionary new ]) at: aKey put: anObject
]

{ #category : #accessing }
GtLStoredSession >> recordedDirectoryPath [
	"The session's folder as the agent wrote it, in the path syntax of the system it ran on, or nil. The adapter's path rules (relative tool titles, file links) apply to this string; directory is the same path read on this system, which may print it otherwise (/proj is \proj on Windows). A folder that is not the recorded one (given by hand) is the path this system prints."

	| aDirectory aPath |
	aDirectory := self directory ifNil: [ ^ nil ].
	aPath := self directoryPathInRecords.
	^ (aPath isString
		and: [ aPath notEmpty and: [ aPath asFileReference = aDirectory ] ])
		ifTrue: [ aPath ]
		ifFalse: [ aDirectory fullName ]
]

{ #category : #accessing }
GtLStoredSession >> sessionId [
 ^ sessionId
]

{ #category : #accessing }
GtLStoredSession >> sessionId: anObject [
 sessionId := anObject
]

{ #category : #accessing }
GtLStoredSession >> sortKey [
	^ self updatedAt
		ifNil: [ self createdAt ifNil: [ '' ] ifNotNil: [ :date | date asString ] ]
		ifNotNil: [ :date | date asString ]
]

{ #category : #accessing }
GtLStoredSession >> sources [
 ^ sources
]

{ #category : #accessing }
GtLStoredSession >> store [
 ^ store
]

{ #category : #accessing }
GtLStoredSession >> store: anObject [
 store := anObject
]

{ #category : #accessing }
GtLStoredSession >> subagentIdsWithFiles [
	"The ids of my sub-agents that have a file of their own, which a consumer may show as child sessions, not as tool calls of mine; none for an agent whose sub-agents are sessions of their own (a Codex child thread)."
	^ #()
]

{ #category : #testing }
GtLStoredSession >> takesSlugAsTitle [
	^ false
]

{ #category : #accessing }
GtLStoredSession >> title [
 ^ title
]

{ #category : #accessing }
GtLStoredSession >> title: anObject [
 title := anObject
]

{ #category : #accessing }
GtLStoredSession >> titleOfEntries: anEntries [
	"The title my entries' view shows, when it is the list's (see GtLClaudeCodeStoredSession); nil: the entries' own rule."
	^ nil
]

{ #category : #accessing }
GtLStoredSession >> updatedAt [
 ^ updatedAt
]

{ #category : #accessing }
GtLStoredSession >> updatedAt: anObject [
 updatedAt := anObject
]
