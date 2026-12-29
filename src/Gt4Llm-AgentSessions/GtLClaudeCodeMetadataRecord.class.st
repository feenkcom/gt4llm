"
I am one line of a Claude Code transcript, kept as a few of its fields ({{gtMethod:GtLClaudeCodeMetadataRecord class>>#metadataKeys}}), never its message.

To list a session without reading its conversation, the session makes me only for the lines that hold a cwd or a title key ({{gtMethod:GtLClaudeCodeStoredSession>>#metadataRecords}}); its detail views make me for every line ({{gtMethod:GtLFileStoredSession>>#allRecords}}). The first record of the session with a cwd gives it its project folder and creation time. A record whose sessionId is not the file's belongs to another session: it gives nothing and is an issue. A record with a customTitle, aiTitle, summary or slug key is a {{gtClass:GtLClaudeCodeTitleRecord}}.

My Fields view shows what I kept and my File view the file. The session's Metadata records view says which record gave its folder.
"
Class {
	#name : #GtLClaudeCodeMetadataRecord,
	#superclass : #Object,
	#instVars : [
		'rawData',
		'file',
		'lineNumber',
		'session'
	],
	#category : #'Gt4Llm-AgentSessions-Claude Code'
}

{ #category : #accessing }
GtLClaudeCodeMetadataRecord class >> from: aDictionary [
	| recordClass |
	recordClass := (self titleFields
			anySatisfy: [ :key | aDictionary includesKey: key ])
			ifTrue: [ self titleRecordClass ]
			ifFalse: [ self ].
	^ recordClass new
		rawData: (aDictionary associations
				select: [ :entry | self metadataKeys includes: entry key ]) asDictionary;
		yourself
]

{ #category : #accessing }
GtLClaudeCodeMetadataRecord class >> includesMetadata: aDictionary [
	^ (aDictionary includesKey: 'cwd')
		or: [ self titleFields anySatisfy: [ :key | aDictionary includesKey: key ] ]
]

{ #category : #accessing }
GtLClaudeCodeMetadataRecord class >> metadataKeys [
	^ #('type' 'sessionId' 'cwd' 'timestamp' 'slug' 'gitBranch' 'version' 'customTitle' 'aiTitle' 'summary')
]

{ #category : #accessing }
GtLClaudeCodeMetadataRecord class >> titleFields [
	^ #('customTitle' 'aiTitle' 'summary' 'slug')
]

{ #category : #classes }
GtLClaudeCodeMetadataRecord class >> titleRecordClass [
	"The class of a record with a title. A deprecated subclass answers its old name, so that released code that checks the class keeps working."

	^ GtLClaudeCodeTitleRecord
]

{ #category : #accessing }
GtLClaudeCodeMetadataRecord >> belongsToSession [
	^ (rawData at: 'sessionId' ifAbsent: [ session sessionId ]) = session sessionId
]

{ #category : #accessing }
GtLClaudeCodeMetadataRecord >> directory [
	^ rawData at: 'cwd' ifAbsent: [ '' ]
]

{ #category : #accessing }
GtLClaudeCodeMetadataRecord >> directorySelectionReason [
	self hasDirectory ifFalse: [ ^ '' ].
	self belongsToSession ifFalse: [ ^ 'Different session' ].
	(self sameLocationAs: session directoryRecord)
		ifTrue: [ ^ 'Selected directory' ].
	^ 'Later directory record'
]

{ #category : #accessing }
GtLClaudeCodeMetadataRecord >> file [
	^ file
]

{ #category : #accessing }
GtLClaudeCodeMetadataRecord >> file: anObject [
	file := anObject
]

{ #category : #views }
GtLClaudeCodeMetadataRecord >> gtFieldsFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Fields';
		priority: 0;
		question: 'Which fields of this transcript line were kept (type, session id, time, project folder, git branch, version and the title keys), with which values?';
		items: [ rawData associations sorted: [ :a :b | a key <= b key ] ];
		column: 'Field' text: [ :aField | aField key ];
		column: 'Value' text: [ :aField | aField value printString ];
		send: [ :aField | aField value ]
]

{ #category : #views }
GtLClaudeCodeMetadataRecord >> gtFileFor: aView [
	<gtView>
	^ aView forward
		title: 'File';
		priority: 20;
		question: 'What does the file of this line hold, all its fields included?';
		object: [ file ];
		view: #gtContentsFor:
]

{ #category : #accessing }
GtLClaudeCodeMetadataRecord >> hasDirectory [
	^ rawData includesKey: 'cwd'
]

{ #category : #accessing }
GtLClaudeCodeMetadataRecord >> isTitleRecord [
	^ false
]

{ #category : #accessing }
GtLClaudeCodeMetadataRecord >> kind [
	^ rawData at: 'type' ifAbsent: [ file basename ]
]

{ #category : #accessing }
GtLClaudeCodeMetadataRecord >> lineNumber [
	^ lineNumber
]

{ #category : #accessing }
GtLClaudeCodeMetadataRecord >> lineNumber: anObject [
	lineNumber := anObject
]

{ #category : #accessing }
GtLClaudeCodeMetadataRecord >> printOn: aStream [
	aStream
		nextPutAll: self kind asString;
		nextPutAll: ' at ';
		nextPutAll: (lineNumber ifNil: [ 'sidecar' ] ifNotNil:
			[ :v | v asString ])
]

{ #category : #accessing }
GtLClaudeCodeMetadataRecord >> rawData [
	^ rawData
]

{ #category : #accessing }
GtLClaudeCodeMetadataRecord >> rawData: anObject [
	rawData := anObject
]

{ #category : #testing }
GtLClaudeCodeMetadataRecord >> sameLocationAs: aRecord [
	^ aRecord notNil
		and: [ session == aRecord session
				and: [ file = aRecord file and: [ lineNumber = aRecord lineNumber ] ] ]
]

{ #category : #accessing }
GtLClaudeCodeMetadataRecord >> session [
	^ session
]

{ #category : #accessing }
GtLClaudeCodeMetadataRecord >> session: anObject [
	session := anObject
]
