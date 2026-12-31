"
I am the branches of a Claude Code file: I tell which of its records are on the latest branch, the conversation Claude Code resumes.

A rewind or a retry in Claude Code does not remove records: it goes on from an earlier record, so the file is a tree of records linked by parentUuid. I find the branch as Claude Code resumes it: the latest leaf is the last record of the main conversation with a uuid, and the branch is its chain of parentUuid links back to the start. A compaction record (compact_boundary) has no parent but a logicalParentUuid; when that record is not in the file, the record before the compaction is its parent.

Parallel tool calls look like forks and are not: Claude Code writes one record per content block of an answer, and the result of a tool use hangs off that tool use's record. So an assistant record off the chain whose blocks belong to an answer (message id) on the branch is on it too, and so is a user record holding only results of tool uses on the branch. Every other record off the chain was left by a rewind or a retry: {{gtMethod:GtLClaudeCodeBranches>>#leftRecords}}, and {{gtMethod:GtLClaudeCodeBranches>>#leftBranchCount}} counts the left branches that hold conversation, from the heads of the left records, which I keep until the left records change.

Ask {{gtMethod:GtLClaudeCodeBranches>>#isOnLatestBranch:}} of an entry. {{gtMethod:GtLSessionEntries>>#branches}} answers me for a file read to its end; to follow a growing file, start from {{gtMethod:GtLClaudeCodeBranches class>>#records:entries:}} with no records and send {{gtMethod:GtLClaudeCodeBranches>>#addBatch:}} for each batch. Once found, the branch grows with the records that come ({{gtMethod:GtLClaudeCodeBranches>>#growWith:}}): the records from the leaf before back to where the chain of the latest leaf joins it leave the branch, that chain joins it with the left records on it, and only the batch's records, the dropped ones and the left records the batch can bring onto the branch are looked at: those of an answer on the joined chain and those holding results of its tool uses, which I index by message id and by tool-use id when I find the branch. So a batch costs what it holds, also with thousands of left records, and the records of earlier batches it moved on or off the branch are {{gtMethod:GtLClaudeCodeBranches>>#movedRecords}}. A record whose uuid was seen before, a junction off the chain, or a record of the branch that would leave it makes me find the branch again over all records and say which records moved ({{gtMethod:GtLClaudeCodeBranches>>#findAgainAfter:}}); a file that grows line by line finds it once. A rewind cannot leave a record of a sub-agent's side chain or a record without a uuid (titles, last-prompt, every Codex record), so I answer true for them. My Left branches view shows what was left.

{{gtExample:GtLSessionReadingExamples>>#rewoundBranchIsLeft|codeExpanded=false|previewExpanded=true|previewShow=#gtConversationFor:|previewHeight=180}}
"
Class {
	#name : #GtLClaudeCodeBranches,
	#superclass : #Object,
	#instVars : [
		'records',
		'entriesByRecord',
		'onBranch',
		'left',
		'byUuid',
		'previous',
		'mainIndex',
		'leaf',
		'chain',
		'chainMessageIds',
		'toolUseIds',
		'leftByMessageId',
		'leftByToolUseId',
		'movedRecords',
		'leftHeads'
	],
	#category : #'Gt4Llm-AgentSessions-Claude Code'
}

{ #category : #'instance creation' }
GtLClaudeCodeBranches class >> records: theRecords entries: theEntries [
	^ self new setRecords: theRecords entries: theEntries
]

{ #category : #adding }
GtLClaudeCodeBranches >> addBatch: aBatch [
	aBatch isRestart
		ifTrue: [ records := OrderedCollection new.
			entriesByRecord := IdentityDictionary new.
			onBranch := nil ].
	self addRecords: aBatch records entries: aBatch entries
]

{ #category : #adding }
GtLClaudeCodeBranches >> addRecords: theRecords entries: theEntries [
	"Follows a growing file: the records and entries of one more batch. Once the latest branch is found, it grows with the batch's main records (growWith:), which finds it again over all records when it cannot. Either way I keep the records of earlier batches whose branch the batch changed (movedRecords)."

	| theMain |
	records addAll: theRecords.
	theEntries
		do: [ :each | 
			(entriesByRecord at: each record ifAbsentPut: [ OrderedCollection new ])
				add: each ].
	movedRecords := #().
	onBranch ifNil: [ ^ self ].
	theMain := theRecords select: [ :each | self isMainRecord: each ].
	theMain ifNotEmpty: [ self growWith: theMain ]
]

{ #category : #private }
GtLClaudeCodeBranches >> addToChain: aRecord [
	chain add: aRecord uuid.
	onBranch add: aRecord uuid.
	chainMessageIds addAll: (self messageIdsOf: aRecord)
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

{ #category : #private }
GtLClaudeCodeBranches >> chainFrom: aRecord until: aBlock do: anEachBlock [
	"Walks the parent links back from aRecord, giving each record to anEachBlock, until a record for which aBlock is true, a record seen in this walk (a cycle) or the start; answers the record where the walk stopped, nil at the start."

	| aCurrent theSeen |
	theSeen := Set new.
	aCurrent := aRecord.
	[ aCurrent isNil
		or: [ (theSeen includes: aCurrent uuid) or: [ aBlock value: aCurrent ] ] ]
		whileFalse: [ theSeen add: aCurrent uuid.
			anEachBlock value: aCurrent.
			aCurrent := self parentOf: aCurrent ].
	^ aCurrent
]

{ #category : #computing }
GtLClaudeCodeBranches >> compute [
	"Finds the latest branch over all my records: the chain of parents back from the leaf, then the records off the chain that belong to it (expandTo:with:). Indexes the left records by the messages and the tool uses they hold, so that growth looks only at those a batch can bring onto the branch."

	| theMain theChain |
	self resetBranch.
	theMain := records select: [ :each | self isMainRecord: each ].
	theMain do: [ :each | self noteMainRecord: each ].
	leaf ifNil: [ ^ self ].
	theChain := OrderedCollection new.
	self
		chainFrom: leaf
		until: [ :each | false ]
		do: [ :each | theChain add: each ].
	theChain do: [ :each | self addToChain: each ].
	left := self
			expandTo: (theMain reject: [ :each | onBranch includes: each uuid ])
			with: theChain.
	left do: [ :each | self indexLeftRecord: each ]
]

{ #category : #private }
GtLClaudeCodeBranches >> dropChainFrom: anOldLeaf to: aJunction [
	"Takes off the branch's chain its records from anOldLeaf back to aJunction, which the new chain joins; answers them. They stay on the branch only if they belong to it as records off the chain (pullOntoBranch:with:messageIds:)."

	| theDropped |
	theDropped := OrderedCollection new.
	aJunction ifNil: [ ^ theDropped ].
	self
		chainFrom: anOldLeaf
		until: [ :each | each uuid = aJunction uuid ]
		do: [ :each | theDropped add: each ].
	theDropped
		do: [ :each | 
			chain remove: each uuid.
			onBranch remove: each uuid.
			(self messageIdsOf: each) do: [ :anId | chainMessageIds remove: anId ] ].
	^ theDropped
]

{ #category : #private }
GtLClaudeCodeBranches >> expandTo: theOffRecords with: theChainRecords [
	"Puts on the branch the records off its chain that belong to it: the other blocks of an answer on the chain (parallel tool calls), then the user records holding only results of tool uses on the branch. Answers the others, which a rewind or a retry left, in the order of theOffRecords."

	| theOnRecords theLeft |
	theOnRecords := OrderedCollection withAll: theChainRecords.
	theOffRecords
		do: [ :each | 
			(self isPartOfMessages: chainMessageIds record: each)
				ifTrue: [ onBranch add: each uuid.
					theOnRecords add: each ] ].
	theOnRecords
		do: [ :each | 
			(entriesByRecord at: each ifAbsent: [ #() ])
				do: [ :anEntry | anEntry isToolUse ifTrue: [ toolUseIds add: anEntry toolUseId ] ] ].
	theLeft := OrderedCollection new.
	theOffRecords
		do: [ :each | 
			(onBranch includes: each uuid)
				ifFalse: [ (self isResultOfToolUses: toolUseIds record: each)
						ifTrue: [ onBranch add: each uuid ]
						ifFalse: [ theLeft add: each ] ] ].
	^ theLeft
]

{ #category : #private }
GtLClaudeCodeBranches >> findAgainAfter: theNewMain [
	"Finds the branch again over all records, after a batch that did not go on from it; keeps the records read before whose branch that changed (movedRecords)."

	| theLeftBefore theLeftAfter theBatch |
	theLeftBefore := left asIdentitySet.
	self compute.
	theLeftAfter := left asIdentitySet.
	theBatch := theNewMain asIdentitySet.
	movedRecords := (theLeftBefore reject: [ :each | theLeftAfter includes: each ])
			asOrderedCollection
			addAll: (left
					reject: [ :each | (theLeftBefore includes: each) or: [ theBatch includes: each ] ]);
			yourself
]

{ #category : #adding }
GtLClaudeCodeBranches >> growWith: theNewMain [
	"Grows the latest branch with the main records of one more batch, looking at what the batch can change and not at the rest, so that a batch costs what it holds: the chain of the new leaf back to where it joins the branch's chain (joinOf:), the records of the old chain after that point (dropChainFrom:to:), the left records the new chain runs through, and the left records the batch brings onto the branch by their answers and their tool results (pullOntoBranch:with:messageIds:). The new chain joins the old one at the old leaf, or before it at a record of the same answer, as the result of a parallel tool call does. When the batch does not go on from the branch (a rewind or a retry, a record of a uuid seen before) or a record of the branch would leave it, I find the branch again over all records (findAgainAfter:)."

	| anOldLeaf aJoin theSegment theDropped theNewIds thePulled theOff |
	(theNewMain anySatisfy: [ :each | byUuid includesKey: each uuid ])
		ifTrue: [ ^ self findAgainAfter: theNewMain ].
	anOldLeaf := leaf.
	theNewMain do: [ :each | self noteMainRecord: each ].
	aJoin := self joinOf: anOldLeaf.
	aJoin ifNil: [ ^ self findAgainAfter: theNewMain ].
	theSegment := aJoin value.
	theDropped := self dropChainFrom: anOldLeaf to: aJoin key.
	thePulled := self leftRecordsOf: theSegment besides: theNewMain.
	theNewIds := Set new.
	theSegment
		do: [ :each | 
			self addToChain: each.
			theNewIds addAll: (self messageIdsOf: each) ].
	(theDropped
		allSatisfy: [ :each | (self messageIdsOf: each) allSatisfy: [ :anId | chainMessageIds includes: anId ] ])
		ifFalse: [ ^ self findAgainAfter: theNewMain ].
	theOff := theDropped , theNewMain
			reject: [ :each | onBranch includes: each uuid ].
	thePulled
		addAll: (self
				pullOntoBranch: theOff
				with: theSegment
				messageIds: theNewIds).
	(theDropped allSatisfy: [ :each | onBranch includes: each uuid ])
		ifFalse: [ ^ self findAgainAfter: theNewMain ].
	self
		leave: (theOff reject: [ :each | onBranch includes: each uuid ])
		pulling: thePulled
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

{ #category : #private }
GtLClaudeCodeBranches >> indexLeftRecord: aRecord [
	(self messageIdsOf: aRecord)
		do: [ :anId | (leftByMessageId at: anId ifAbsentPut: [ IdentitySet new ]) add: aRecord ].
	(self resultToolUseIdsOf: aRecord)
		do: [ :anId | (leftByToolUseId at: anId ifAbsentPut: [ IdentitySet new ]) add: aRecord ]
]

{ #category : #private }
GtLClaudeCodeBranches >> isMainRecord: aRecord [
	^ aRecord uuid notNil and: [ aRecord isSubagentRecord not ]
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

	(self isMainRecord: aRecord) ifFalse: [ ^ true ].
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

{ #category : #private }
GtLClaudeCodeBranches >> joinOf: anOldLeaf [
	"The record where the chain of the new leaf joins the branch's chain, with the records of that chain after it, newest first; nil when it does not join it. It joins nothing only when there was no branch yet."

	| theSegment aJunction |
	theSegment := OrderedCollection new.
	aJunction := self
			chainFrom: leaf
			until: [ :each | chain includes: each uuid ]
			do: [ :each | theSegment add: each ].
	(aJunction isNil and: [ anOldLeaf notNil ]) ifTrue: [ ^ nil ].
	^ aJunction -> theSegment
]

{ #category : #private }
GtLClaudeCodeBranches >> leave: theLeft pulling: thePulled [
	"theLeft are left by a rewind or a retry, and thePulled, left before, are on the branch again: the batch moved them (movedRecords)."

	thePulled
		ifNotEmpty: [ | thePulledSet |
			thePulledSet := thePulled asIdentitySet.
			thePulled do: [ :each | self unindexLeftRecord: each ].
			left := left reject: [ :each | thePulledSet includes: each ] ].
	theLeft
		do: [ :each | 
			left add: each.
			self indexLeftRecord: each ].
	(thePulled notEmpty or: [ theLeft notEmpty ]) ifTrue: [ leftHeads := nil ].
	movedRecords := thePulled
]

{ #category : #accessing }
GtLClaudeCodeBranches >> leftBranchCount [
	"How many branches were left (a rewind, a retry): left records whose parent is on the branch or no record, counted when their branch holds conversation (a prompt, an answer, a thought, a tool use or result), not only attachments or system records."
	^ self leftHeads size
]

{ #category : #accessing }
GtLClaudeCodeBranches >> leftHeads [
	"The first record of each left branch that holds conversation, kept until the left records change."

	onBranch ifNil: [ self compute ].
	^ leftHeads
		ifNil: [ | theLeft |
			theLeft := (left collect: [ :each | each uuid ]) asSet.
			leftHeads := (left reject: [ :each | theLeft includes: each parentUuid ])
					select: [ :aHead | self branchHoldsConversation: aHead ] ]
]

{ #category : #accessing }
GtLClaudeCodeBranches >> leftRecords [
	onBranch ifNil: [ self compute ].
	^ left
]

{ #category : #private }
GtLClaudeCodeBranches >> leftRecordsAt: theIds in: aDictionary [
	| theRecords |
	theRecords := IdentitySet new.
	theIds
		do: [ :anId | aDictionary at: anId ifPresent: [ :theFound | theRecords addAll: theFound ] ].
	^ theRecords
]

{ #category : #private }
GtLClaudeCodeBranches >> leftRecordsOf: theSegment besides: theNewMain [
	"The records of the new chain that were read before and were off the branch: a rewind or a retry had left them, and the chain brings them back."

	| theNewMainSet |
	theNewMainSet := theNewMain asIdentitySet.
	^ theSegment
		reject: [ :each | (onBranch includes: each uuid) or: [ theNewMainSet includes: each ] ]
]

{ #category : #private }
GtLClaudeCodeBranches >> messageIdsOf: aRecord [
	^ ((entriesByRecord at: aRecord ifAbsent: [ #() ])
		select: [ :each | (each respondsTo: #messageId) and: [ each messageId notNil ] ])
		collect: [ :each | each messageId ]
]

{ #category : #accessing }
GtLClaudeCodeBranches >> movedRecords [
	"The records of earlier batches that the last batch moved on or off the latest branch: a parallel tool call's block or result that joined it, or what a rewind or a retry moved. Empty when the branch was not found yet."

	^ movedRecords ifNil: [ #() ]
]

{ #category : #private }
GtLClaudeCodeBranches >> newToolUseIdsOf: theRecords [
	"Notes the tool uses of theRecords, which came on the branch, and answers those it had not."

	| theNew |
	theNew := Set new.
	theRecords
		do: [ :each | 
			(entriesByRecord at: each ifAbsent: [ #() ])
				do: [ :anEntry | 
					(anEntry isToolUse and: [ (toolUseIds includes: anEntry toolUseId) not ])
						ifTrue: [ toolUseIds add: anEntry toolUseId.
							theNew add: anEntry toolUseId ] ] ].
	^ theNew
]

{ #category : #private }
GtLClaudeCodeBranches >> noteMainRecord: aRecord [
	byUuid at: aRecord uuid put: aRecord.
	previous at: aRecord put: leaf.
	mainIndex at: aRecord put: mainIndex size + 1.
	leaf := aRecord
]

{ #category : #private }
GtLClaudeCodeBranches >> parentOf: aRecord [
	"The record aRecord goes on from: its parent, else the logical parent of a compaction, or the main record before it when that one is not in the file."

	^ aRecord parentUuid
		ifNotNil: [ :anId | byUuid at: anId ifAbsent: [ nil ] ]
		ifNil: [ aRecord logicalParentUuid
				ifNotNil: [ :anId | byUuid at: anId ifAbsent: [ previous at: aRecord ] ] ]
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

{ #category : #private }
GtLClaudeCodeBranches >> pullOntoBranch: theOff with: theSegment messageIds: theNewIds [
	"Puts on the branch the records off its chain that belong to it: of theOff and of the left records, those of an answer on the chain, found by the new chain's message ids, and those holding only results of tool uses on the branch, found by the new tool uses. Answers the left records it put on the branch."

	| thePulled theOn theNewToolUseIds |
	thePulled := OrderedCollection new.
	theOn := OrderedCollection withAll: theSegment.
	theOff , (self leftRecordsAt: theNewIds in: leftByMessageId) asArray
		do: [ :each | 
			((onBranch includes: each uuid) not
				and: [ self isPartOfMessages: chainMessageIds record: each ])
				ifTrue: [ onBranch add: each uuid.
					theOn add: each.
					(theOff includes: each) ifFalse: [ thePulled add: each ] ] ].
	theNewToolUseIds := self newToolUseIdsOf: theOn.
	theOff , (self leftRecordsAt: theNewToolUseIds in: leftByToolUseId) asArray
		do: [ :each | 
			((onBranch includes: each uuid) not
				and: [ self isResultOfToolUses: toolUseIds record: each ])
				ifTrue: [ onBranch add: each uuid.
					(theOff includes: each) ifFalse: [ thePulled add: each ] ] ].
	^ thePulled
]

{ #category : #private }
GtLClaudeCodeBranches >> resetBranch [
	onBranch := Set new.
	left := OrderedCollection new.
	leftHeads := nil.
	chain := Set new.
	chainMessageIds := Bag new.
	toolUseIds := Set new.
	byUuid := Dictionary new.
	previous := IdentityDictionary new.
	mainIndex := IdentityDictionary new.
	leftByMessageId := Dictionary new.
	leftByToolUseId := Dictionary new.
	leaf := nil
]

{ #category : #private }
GtLClaudeCodeBranches >> resultToolUseIdsOf: aRecord [
	"The tool uses whose results or sub-agent links aRecord holds."

	^ ((entriesByRecord at: aRecord ifAbsent: [ #() ])
		select: [ :each | (each isToolResult or: [ each isSubagentLink ]) and: [ each toolUseId notNil ] ])
		collect: [ :each | each toolUseId ]
]

{ #category : #initialization }
GtLClaudeCodeBranches >> setRecords: theRecords entries: theEntries [
	records := OrderedCollection withAll: theRecords.
	entriesByRecord := IdentityDictionary new.
	theEntries
		do: [ :each | 
			(entriesByRecord at: each record ifAbsentPut: [ OrderedCollection new ])
				add: each ]
]

{ #category : #private }
GtLClaudeCodeBranches >> unindexLeftRecord: aRecord [
	(self messageIdsOf: aRecord)
		do: [ :anId | 
			leftByMessageId
				at: anId
				ifPresent: [ :theRecords | theRecords remove: aRecord ifAbsent: [  ] ] ].
	(self resultToolUseIdsOf: aRecord)
		do: [ :anId | 
			leftByToolUseId
				at: anId
				ifPresent: [ :theRecords | theRecords remove: aRecord ifAbsent: [  ] ] ]
]
