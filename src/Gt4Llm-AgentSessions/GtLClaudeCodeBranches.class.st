"
I am the branches of a Claude Code file: I tell which of its records are on the latest branch, the conversation Claude Code resumes.

A rewind or a retry in Claude Code does not remove records: it goes on from an earlier record, so the file is a tree of records linked by parentUuid. I find the branch as Claude Code resumes it: the latest leaf is the last record of the main conversation with a uuid, and the branch is its chain of parentUuid links back to the start. A compaction record (compact_boundary) has no parent but a logicalParentUuid; when that record is not in the file, the record before the compaction is its parent.

Parallel tool calls look like forks and are not: Claude Code writes one record per content block of an answer, and the result of a tool use hangs off that tool use's record. So an assistant record off the chain whose blocks belong to an answer (message id) on the branch is on it too, and so is a user record holding only results of tool uses on the branch. Every other record off the chain was left by a rewind or a retry: {{gtMethod:GtLClaudeCodeBranches>>#leftRecords}}, and {{gtMethod:GtLClaudeCodeBranches>>#leftBranchCount}} counts the left branches that hold conversation.

Ask {{gtMethod:GtLClaudeCodeBranches>>#isOnLatestBranch:}} of an entry. {{gtMethod:GtLSessionEntries>>#branches}} answers me for a file read to its end; to follow a growing file, start from {{gtMethod:GtLClaudeCodeBranches class>>#records:entries:}} with no records and send {{gtMethod:GtLClaudeCodeBranches>>#addBatch:}} for each batch. A rewind cannot leave a record of a sub-agent's side chain or a record without a uuid (titles, last-prompt, every Codex record), so I answer true for them. My Left branches view shows what was left.

{{gtExample:GtLSessionReadingExamples>>#rewoundBranchIsLeft|codeExpanded=false|previewExpanded=true|previewShow=#gtConversationFor:|previewHeight=180}}
"
Class {
	#name : #GtLClaudeCodeBranches,
	#superclass : #Object,
	#instVars : [
		'records',
		'entriesByRecord',
		'onBranch',
		'left'
	],
	#category : #'Gt4Llm-AgentSessions-Claude Code'
}

{ #category : #'instance creation' }
GtLClaudeCodeBranches class >> records: theRecords entries: theEntries [
	^ self new setRecords: theRecords entries: theEntries
]

{ #category : #adding }
GtLClaudeCodeBranches >> addBatch: aBatch [
	aBatch isRestart ifTrue: [ records := #(). entriesByRecord := IdentityDictionary new ].
	self addRecords: aBatch records entries: aBatch entries
]

{ #category : #adding }
GtLClaudeCodeBranches >> addRecords: theRecords entries: theEntries [
	"Follow a growing file: the records and entries of one more batch; the latest branch is found again when asked (a rewind appended later leaves earlier entries)."
	records := records , theRecords asArray.
	theEntries do: [ :each | (entriesByRecord at: each record ifAbsentPut: [ OrderedCollection new ]) add: each ].
	onBranch := nil
]

{ #category : #private }
GtLClaudeCodeBranches >> branchHoldsConversation: aHead [
	| theUuids |
	theUuids := Set with: aHead uuid.
	left do: [ :each | (theUuids includes: each parentUuid) ifTrue: [ theUuids add: each uuid ] ].
	^ left anySatisfy: [ :each |
		(theUuids includes: each uuid)
			and: [ (entriesByRecord at: each ifAbsent: [ #() ]) anySatisfy: [ :anEntry | anEntry holdsConversation ] ] ]
]

{ #category : #computing }
GtLClaudeCodeBranches >> compute [
	| theMain byUuid previous aRecord theMessageIds theToolUseIds |
	onBranch := Set new.
	left := OrderedCollection new.
	theMain := records select: [ :each | each uuid notNil and: [ each isSubagentRecord not ] ].
	theMain ifEmpty: [ ^ self ].
	byUuid := Dictionary new.
	previous := IdentityDictionary new.
	theMain
		inject: nil
		into: [ :aPrevious :each | 
			byUuid at: each uuid put: each.
			previous at: each put: aPrevious.
			each ].
	aRecord := theMain last.
	[ aRecord notNil and: [ (onBranch includes: aRecord uuid) not ] ]
		whileTrue: [ onBranch add: aRecord uuid.
			aRecord := aRecord parentUuid
					ifNotNil: [ :anId | byUuid at: anId ifAbsent: [ nil ] ]
					ifNil: [ aRecord logicalParentUuid
							ifNotNil: [ :anId | byUuid at: anId ifAbsent: [ previous at: aRecord ] ] ] ].
	theMessageIds := Set new.
	theMain do: [ :each | (onBranch includes: each uuid) ifTrue: [ theMessageIds addAll: (self messageIdsOf: each) ] ].
	theMain do: [ :each |
		((onBranch includes: each uuid) not and: [ self isPartOfMessages: theMessageIds record: each ])
			ifTrue: [ onBranch add: each uuid ] ].
	theToolUseIds := Set new.
	theMain
		do: [ :each | 
			(onBranch includes: each uuid)
				ifTrue: [ (entriesByRecord at: each ifAbsent: [ #() ])
						do: [ :anEntry | anEntry isToolUse ifTrue: [ theToolUseIds add: anEntry toolUseId ] ] ] ].
	theMain
		do: [ :each | 
			(onBranch includes: each uuid)
				ifFalse: [ (self isResultOfToolUses: theToolUseIds record: each)
						ifTrue: [ onBranch add: each uuid ]
						ifFalse: [ left add: each ] ] ]
]

{ #category : #views }
GtLClaudeCodeBranches >> gtLeftFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Left branches';
		priority: 10;
		question: 'Which records did a rewind or a retry leave off the latest branch, and how many entries came from each?';
		items: [ self leftRecords asArray ];
		column: 'Record' text: [ :aRecord | aRecord printString ];
		column: 'Entries' text: [ :aRecord | (entriesByRecord at: aRecord ifAbsent: [ #() ]) size ] width: 60;
		send: [ :aRecord | entriesByRecord at: aRecord ifAbsent: [ #() ] ]
]

{ #category : #testing }
GtLClaudeCodeBranches >> isOnLatestBranch: anEntry [
	^ self isRecordOnLatestBranch: anEntry record
]

{ #category : #testing }
GtLClaudeCodeBranches >> isPartOfMessages: theMessageIds record: aRecord [
	"Parallel tool calls: the agent writes one record per content block of one answer (one message id); a block's record off the chain belongs to the answer on it."
	| theIds |
	aRecord type = 'assistant' ifFalse: [ ^ false ].
	theIds := self messageIdsOf: aRecord.
	^ theIds notEmpty and: [ theIds allSatisfy: [ :each | theMessageIds includes: each ] ]
]

{ #category : #testing }
GtLClaudeCodeBranches >> isRecordOnLatestBranch: aRecord [
	"Whether the record of an entry is on the latest branch (isOnLatestBranch:). A consumer that follows the file may keep the record, which holds no content, instead of the entry."

	(aRecord uuid isNil or: [ aRecord isSubagentRecord ]) ifTrue: [ ^ true ].
	onBranch ifNil: [ self compute ].
	^ onBranch includes: aRecord uuid
]

{ #category : #testing }
GtLClaudeCodeBranches >> isResultOfToolUses: theToolUseIds record: aRecord [
	"A user record holding only results of tool uses on the branch (with the sub-agent link an Agent result carries)."
	| theEntries |
	aRecord type = 'user' ifFalse: [ ^ false ].
	theEntries := entriesByRecord at: aRecord ifAbsent: [ ^ false ].
	(theEntries anySatisfy: [ :each | each isToolResult ]) ifFalse: [ ^ false ].
	^ theEntries allSatisfy: [ :each |
		(each isToolResult or: [ each isSubagentLink ])
			and: [ theToolUseIds includes: each toolUseId ] ]
]

{ #category : #accessing }
GtLClaudeCodeBranches >> leftBranchCount [
	"How many branches were left (a rewind, a retry): left records whose parent is on the branch or no record, counted when their branch holds conversation (a prompt, an answer, a thought, a tool use or result), not only attachments or system records."
	^ self leftHeads size
]

{ #category : #accessing }
GtLClaudeCodeBranches >> leftHeads [
	"The first record of each left branch that holds conversation."
	| theLeft |
	onBranch ifNil: [ self compute ].
	theLeft := (left collect: [ :each | each uuid ]) asSet.
	^ (left reject: [ :each | theLeft includes: each parentUuid ]) select: [ :aHead | self branchHoldsConversation: aHead ]
]

{ #category : #accessing }
GtLClaudeCodeBranches >> leftRecords [
	onBranch ifNil: [ self compute ].
	^ left
]

{ #category : #private }
GtLClaudeCodeBranches >> messageIdsOf: aRecord [
	^ ((entriesByRecord at: aRecord ifAbsent: [ #() ])
		select: [ :each | (each respondsTo: #messageId) and: [ each messageId notNil ] ])
		collect: [ :each | each messageId ]
]

{ #category : #printing }
GtLClaudeCodeBranches >> printOn: aStream [
	aStream
		nextPutAll: 'branches of ';
		print: records size;
		nextPutAll: (' record' asPluralBasedOn: records size);
		nextPutAll: ', ';
		print: self leftBranchCount;
		nextPutAll: ' left'
]

{ #category : #initialization }
GtLClaudeCodeBranches >> setRecords: theRecords entries: theEntries [
	records := theRecords.
	entriesByRecord := IdentityDictionary new.
	theEntries do: [ :each | (entriesByRecord at: each record ifAbsentPut: [ OrderedCollection new ]) add: each ]
]
