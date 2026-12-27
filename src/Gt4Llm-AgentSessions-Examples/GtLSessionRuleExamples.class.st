"
I test the rules of the reading layer that cut across its features, each in one example that fails when a change breaks its rule.

My files are built from the records of my superclass {{gtClass:GtLSessionFixtures}} in a memory file system, except {{gtMethod:GtLSessionRuleExamples>>#pastedIdIsComparedExactlyOnACaseInsensitiveDisk}}, which needs a real disk and uses a temporary folder that it deletes. The rules:
- every kind of entry has a summary and a print string ({{gtMethod:GtLSessionRuleExamples>>#everyEntryKindPrintsAndShows}}, the kinds shown below)
- a one-shot read reads a last line without its newline, and a reader that follows the file waits for it ({{gtMethod:GtLSessionRuleExamples>>#lastLineWithoutNewlineIsRead}})
- a line spread over many chunks is joined once ({{gtMethod:GtLSessionRuleExamples>>#longLineIsJoinedOnce}})
- a file replaced after a first read of a few bytes is read again from its start ({{gtMethod:GtLSessionRuleExamples>>#replacementAfterAShortFirstReadIsFound}})
- a prompt that quotes a task notification is the user's prompt ({{gtMethod:GtLSessionRuleExamples>>#quotedTaskNotificationIsAPrompt}})
- an id is compared exactly with the file names, also on a disk that ignores case, and a path is no id; only a project folder's `<session id>.jsonl` is a transcript ({{gtMethod:GtLSessionRuleExamples>>#sessionFileNamesAreTheTranscripts}})
- a Codex thread looked up by its id has the title and update time a store read gives ({{gtMethod:GtLSessionRuleExamples>>#codexLookupsById}})
- a title follows its order (custom, AI, summary, slug, first prompt) and reads only parts of a file, and a sub-agent's slug is never its title ({{gtMethod:GtLSessionRuleExamples>>#titleRuleFollowsItsOrderAndWindows}})
- the tokens of sub-agents are counted apart and added up as Claude Code does ({{gtMethod:GtLSessionRuleExamples>>#subagentTokensAreCountedApartAsClaudeCodeDoes}})
- an Agent call whose sub-agent ran inline, as a side chain, is not missing its sidecar ({{gtMethod:GtLSessionRuleExamples>>#inlineCallIsNoMissingSidecar}})
- `new` gives a store without a root, which refuses a read and every lookup that goes to disk ({{gtMethod:GtLSessionRuleExamples>>#aStoreWithoutARootRefusesEveryLookup}})
- only forUser gives the user's store, and only it asks for the agent's default folder ({{gtMethod:GtLSessionRuleExamples>>#storeReadsOnlyItsRoot}})
- the layer names none of its consumers ({{gtMethod:GtLSessionRuleExamples>>#layerRefersToNoConsumer}})
- every view of the layer shows content on a fixture object without error, says the question it answers, and gives an object for a click on a list item ({{gtMethod:GtLSessionRuleExamples>>#everyViewShowsItsObjectAndAsksItsQuestion}})

{{gtExample:GtLSessionRuleExamples>>#everyEntryKindPrintsAndShows|codeExpanded=false|previewExpanded=true|previewShow=#gtItemsFor:|previewHeight=250}}
"
Class {
	#name : #GtLSessionRuleExamples,
	#superclass : #GtLSessionFixtures,
	#category : #'Gt4Llm-AgentSessions-Examples-Reading'
}

{ #category : #examples }
GtLSessionRuleExamples >> aStoreWithoutARootRefusesEveryLookup [
	"A store without a root (new, or onFileOf: a file outside any store) refuses to read its root and every lookup that goes to disk, with one message that says why and what to send instead, rather than answer that a session is absent or fail on a missing folder. A lookup among the sessions already read needs no root: it has read none, so it answers absent or empty."

	<gtExample>
	<return: #Dictionary>
	| aClaude aCodex aNow theRefusals |
	aClaude := GtLClaudeCodeSessionStore new.
	aCodex := GtLCodexSessionStore new.
	aNow := DateAndTime now.
	theRefusals := Dictionary new.
	{ 'Claude Code read' -> [ aClaude read ].
		'Claude Code readSince:' -> [ aClaude readSince: 1 day ].
		'Claude Code storedSessionWithId:ifAbsent:' -> [ aClaude storedSessionWithId: 'abc' ifAbsent: [ nil ] ].
		'Claude Code copiesOfSessionId:' -> [ aClaude copiesOfSessionId: 'abc' ].
		'Claude Code sessionFileOf:inProjectOf:' -> [ aClaude sessionFileOf: 'abc' inProjectOf: '/tmp/p' asFileReference ].
		'Claude Code of a file outside a store' -> [ (GtLClaudeCodeStoredSession on: self memoryFile) store storedSessionWithId: 'abc' ifAbsent: [ nil ] ].
		'Codex read' -> [ aCodex read ].
		'Codex storedSessionWithId:ifAbsent:' -> [ aCodex storedSessionWithId: 'abc' ifAbsent: [ nil ] ].
		'Codex rolloutOf:' -> [ aCodex rolloutOf: 'abc' ].
		'Codex rolloutOf:since:until:' -> [ aCodex rolloutOf: 'abc' since: aNow until: aNow ].
		'Codex sessionStartedIn:since:until:excluding:' -> [ aCodex sessionStartedIn: '/tmp/p' asFileReference since: aNow until: aNow excluding: [ :anId | false ] ].
		'Codex storedSessionOn:' -> [ aCodex storedSessionOn: self memoryFile ] }
		do: [ :aLookup |
			theRefusals
				at: aLookup key
				put: ([ aLookup value value.
					nil ] on: Error do: [ :anError | anError return: anError messageText ]) ].
	self assert: theRefusals values asSet size equals: 1.
	self assert: (theRefusals anyOne includesSubstring: 'has no root folder').
	self assert: (theRefusals anyOne includesSubstring: 'on: aFolder').
	{ aClaude. aCodex }
		do: [ :aStore |
			self assert: (aStore sessionWithId: 'abc' ifAbsent: [ #absent ]) equals: #absent.
			self assert: aStore sessions isEmpty.
			self assert: aStore allSessions isEmpty ].
	^ theRefusals
]

{ #category : #examples }
GtLSessionRuleExamples >> classViewsDescribeTheExamplesPackage [
	"The class views of this examples package, in place of a package comment that would fall out of date: the manifest lists the package's classes that hold examples with the first sentence of each comment, and the fixtures show their folders, sessions, records and what the reading layer makes of the records. Each renders and says its question, and the listed sentences show annotations as the names they link to."

	<gtExample>
	<return: #Array>
	| aFixtures aManifest theClasses |
	aFixtures := GtLStoredSessionFixtures new.
	aManifest := ManifestGt4LlmAgentSessionsExamples.
	theClasses := {aManifest.
			GtLStoredSessionFixtures.
			GtLSessionFixtures}.
	theClasses
		do: [ :aClass | 
			| theMethods |
			theMethods := aClass class methods
					select: [ :aMethod | aMethod hasPragmaNamed: #gtClassView ].
			self assert: theMethods notEmpty.
			theMethods
				do: [ :aMethod | 
					| aView |
					aView := aClass perform: aMethod selector with: GtPhlowView empty.
					aFixtures
						assertView: aView
						of: aClass
						renders: aMethod.
					self
						assert: (aView questions anySatisfy: [ :aQuestion | aQuestion string trimBoth notEmpty ]) ] ].
	self assert: (aManifest classesWithExamples includes: self class).
	self
		assert: (aManifest classesWithExamples
				includesAny: {aManifest.
						GtLStoredSessionFixtures.
						GtLSessionFixtures}) not.
	aManifest classesWithExamples
		do: [ :aClass | 
			| aSentence |
			aSentence := aManifest firstSentenceOfCommentOf: aClass.
			self assert: aSentence notEmpty.
			self assert: (aSentence includesSubstring: '{{') not ].
	self
		assert: (GtLSessionFixtures readRecordSets
				allSatisfy: [ :each | each value entries notEmpty ]).
	^ theClasses
]

{ #category : #examples }
GtLSessionRuleExamples >> codexLookupsById [
	"The Codex lookups on the store: a thread's rollout anywhere and among recent day folders, and its stored session by id without reading the store, with the title and update time session_index.jsonl gives it as a store read does; a sub-agent's thread too, with its title."

	<gtExample>
	<return: #GtLCodexStoredSession>
	| aRoot aDay aFile aStore aSession |
	aRoot := FileSystem memory root.
	aDay := (aRoot / 'sessions' / '2026' / '12' / '02') ensureCreateDirectory.
	aFile := aDay / 'rollout-2026-12-02T08-00-00-th1.jsonl'.
	aFile
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: (self lineOf: self codexRealShapeRecords first);
				lf ].
	aRoot / 'session_index.jsonl'
		writeStreamDo: [ :aStream | 
			{Dictionary new
					at: 'id' put: 'th1';
					at: 'thread_name' put: 'Older title';
					at: 'updated_at' put: '2026-12-02T08:30:00Z';
					yourself.
				Dictionary new
					at: 'id' put: 'th2';
					at: 'thread_name' put: 'Another thread';
					at: 'updated_at' put: '2026-12-02T10:00:00Z';
					yourself.
				Dictionary new
					at: 'id' put: 'th1';
					at: 'thread_name' put: 'Index title';
					at: 'updated_at' put: '2026-12-02T09:00:00Z';
					yourself.
				Dictionary new
					at: 'id' put: 'ch1';
					at: 'thread_name' put: 'Child title';
					at: 'updated_at' put: '2026-12-02T09:30:00Z';
					yourself}
				do: [ :each | 
					aStream
						nextPutAll: (self lineOf: each);
						lf ] ].
	aDay / 'rollout-2026-12-02T08-10-00-ch1.jsonl'
		writeStreamDo: [ :aStream | 
			| aMeta |
			aMeta := self codexRealShapeRecords first.
			(aMeta at: 'payload')
				at: 'id' put: 'ch1';
				at: 'source'
					put: (Dictionary new
							at: 'subagent'
								put: (Dictionary new
										at: 'thread_spawn'
											put: (Dictionary new
													at: 'parent_thread_id' put: 'th1';
													at: 'depth' put: 1;
													yourself);
										yourself);
							yourself).
			aStream
				nextPutAll: (self lineOf: aMeta);
				lf ].
	aStore := GtLCodexSessionStore on: aRoot.
	self assert: (aStore rolloutOf: 'th1') equals: aFile.
	self assert: (aStore rolloutOf: 'none') isNil.
	self assert: (aStore rolloutOf: '../th1') isNil.
	self
		assert: (aStore
				rolloutOf: 'th1'
				since: (DateAndTime
						year: 2026
						month: 12
						day: 1)
				until: (DateAndTime
						year: 2026
						month: 12
						day: 3))
		equals: aFile.
	aSession := aStore storedSessionWithId: 'th1' ifAbsent: [ nil ].
	self assert: aSession notNil.
	self assert: aSession sessionId equals: 'th1'.
	self assert: aSession title equals: (aStore read sessionWithId: 'th1') title.
	self assert: aSession title equals: 'Index title'.
	self
		assert: aSession updatedAt
		equals: (aStore read sessionWithId: 'th1') updatedAt.
	self
		assert: aSession updatedAt >= (DateAndTime fromString: '2026-12-02T09:00:00Z').
	self
		assert: (aStore storedSessionWithId: 'none' ifAbsent: [ #absent ])
		equals: #absent.
	self
		assert: ((aStore storedSessionWithId: 'ch1' ifAbsent: [ nil ])
				ifNotNil: [ :aChild | aChild isSubagent ])
		equals: true.
	self
		assert: (aStore storedSessionWithId: 'ch1' ifAbsent: [ nil ]) title
		equals: 'Child title'.
	^ aSession
]

{ #category : #fixtures }
GtLSessionRuleExamples >> codexNoteRecords [
	"Codex records of a plan, a web search and a compaction with its summary."

	^ {Dictionary new
			at: 'type' put: 'event_msg';
			at: 'payload'
				put: (Dictionary new
						at: 'type' put: 'item_completed';
						at: 'item'
							put: (Dictionary new
									at: 'type' put: 'Plan';
									at: 'id' put: 'p1';
									at: 'text' put: '1. List the files.' , String lf , '2. Count them.';
									yourself);
						yourself);
			yourself.
		Dictionary new
			at: 'type' put: 'event_msg';
			at: 'payload'
				put: (Dictionary new
						at: 'type' put: 'web_search_end';
						at: 'call_id' put: 'w1';
						at: 'query' put: 'pharo file streams';
						yourself);
			yourself.
		Dictionary new
			at: 'type' put: 'compacted';
			at: 'payload' put: (Dictionary new at: 'message' put: 'The user asked to list the files.'; yourself);
			yourself}
]

{ #category : #examples }
GtLSessionRuleExamples >> everyEntryKindPrintsAndShows [
	"Every entry kind has a display summary and a printString, and the plain Conversation view lists them, each on one line; a compaction's summary text is summaryText (nil for Claude Code), its summary the display one."

	<gtExample>
	<return: #Array>
	| theContents theEntries theKinds aCompaction |
	theContents := {(GtLSessionEntryReader
				claudeCodeOn: (self fileWithRecords: self realShapeRecords)) readAll.
			(GtLSessionEntryReader
				claudeCodeOn: (self fileWithRecords: self claudeRecords)) readAll.
			(GtLSessionEntryReader
				codexOn: (self fileWithRecords: self codexRealShapeRecords)) readAll}.
	theEntries := theContents flatCollect: [ :each | each entries ].
	theKinds := (theEntries collect: [ :each | each class ]) asSet.
	self assert: (theKinds includes: GtLSessionCompaction).
	self assert: (theKinds includes: GtLSessionTaskNotification).
	self assert: theKinds size >= 13.
	theEntries
		do: [ :each | 
			self assert: each summary isString.
			self assert: each printString notEmpty ].
	aCompaction := theEntries
			detect: [ :each | each isKindOf: GtLSessionCompaction ].
	self assert: aCompaction summaryText isNil.
	self assert: aCompaction summary isString.
	theContents
		do: [ :each | 
			self
				assert: (each gtConversationFor: GtPhlowEmptyView new) title
				equals: 'Conversation'.
			each conversationEntries
				do: [ :anEntry | self assert: (anEntry viewSummary includes: Character lf) not ] ].
	^ theKinds asArray
]

{ #category : #examples }
GtLSessionRuleExamples >> everyViewShowsItsObjectAndAsksItsQuestion [
	"Every view of the layer (a <gtView> method of Gt4Llm-AgentSessions) has content on a fixture object of its class, renders it without error, gives an object for a click on the first item of a list (the send: block), and says in words the question it answers (question:), by which an agent or a user picks the view.
 Each view is rendered once, on the first object that gives it content."

	<gtExample>
	<return: #OrderedDictionary>
	| aFixtures theViewMethods theShown theNotShown |
	aFixtures := GtLStoredSessionFixtures new.
	theViewMethods := 'Gt4Llm-AgentSessions' asPackage methods select: [ :aMethod | aMethod hasPragmaNamed: #gtView ].
	theShown := Dictionary new.
	self viewedObjects
		do: [ :anObject | 
			(theViewMethods
				select: [ :aMethod | 
					(anObject class lookupSelector: aMethod selector) == aMethod
						and: [ (theShown includesKey: aMethod printString) not ] ])
				do: [ :aMethod | 
					| aView |
					aView := anObject perform: aMethod selector with: GtPhlowView empty.
					aView
						ifItHasContent: [ aFixtures assertView: aView of: anObject renders: aMethod.
							theShown at: aMethod printString put: anObject ] ] ].
	theNotShown := (theViewMethods collect: [ :aMethod | aMethod printString ])
			reject: [ :aName | theShown includesKey: aName ].
	self assert: theNotShown isEmpty description: [ 'never shown with content: ' , theNotShown asArray printString ].
	^ (theShown associations sorted: [ :a :b | a key <= b key ]) asOrderedDictionary
]

{ #category : #examples }
GtLSessionRuleExamples >> inlineCallIsNoMissingSidecar [
	"An older file's Agent call whose sub-agent ran inline, as a side chain, has no sidecar to miss, also when its result names an agent id (two links for one call: #inline and completed); a call whose sidecar is gone is missing."

	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
	| aRoot aFolder aFile aStored theLinks |
	aRoot := FileSystem memory root.
	aFolder := (aRoot / 'projects' / '-tmp-p') ensureCreateDirectory.
	aFile := aFolder / 's.jsonl'.
	aFile
		writeStreamDo: [ :aStream | 
			{self
					record: 'user'
					uuid: 'u1'
					parent: nil
					message: 'Delegate.'.
				(self
					record: 'assistant'
					uuid: 'a1'
					parent: 'u1'
					message: nil)
					at: 'message'
						put: (self assistantMessage: 'm1' blocks: {self toolUse: 't1' name: 'Agent'});
					yourself.
				(self
					record: 'user'
					uuid: 's1'
					parent: nil
					message: 'Do the part.')
					at: 'isSidechain' put: true;
					yourself.
				(self
					record: 'user'
					uuid: 'r1'
					parent: 'a1'
					message: {self toolResult: 't1'})
					at: 'toolUseResult'
						put: (Dictionary new
								at: 'agentId' put: 'inl';
								at: 'status' put: 'completed';
								yourself);
					yourself.
				(self
					record: 'assistant'
					uuid: 'a2'
					parent: 'r1'
					message: nil)
					at: 'message'
						put: (self assistantMessage: 'm2' blocks: {self toolUse: 't2' name: 'Agent'});
					yourself.
				(self
					record: 'user'
					uuid: 'r2'
					parent: 'a2'
					message: {self toolResult: 't2'})
					at: 'toolUseResult'
						put: (Dictionary new
								at: 'agentId' put: 'gone';
								at: 'status' put: 'completed';
								yourself);
					yourself}
				do: [ :each | 
					aStream
						nextPutAll: (self lineOf: each);
						lf ] ].
	aStored := GtLClaudeCodeStoredSession on: aFile.
	theLinks := aStored readEntries entriesOfKind: GtLSessionSubagentLink.
	self
		assert: ((theLinks select: [ :each | each toolUseId = 't1' ])
				collect: [ :each | each status ]) asSet
		equals: #(#inline 'completed') asSet.
	self
		assert: (aStored subagentCallsWithoutSidecar collect: [ :each | each toolUseId ])
				asArray
		equals: #('t2').
	^ aStored
]

{ #category : #examples }
GtLSessionRuleExamples >> lastLineWithoutNewlineIsRead [
	"A one-shot read parses a last line that has no newline; a torn last line that is no JSON is a #torn problem; a reader that follows the file never flushes, the rest may come."

	<gtExample>
	<return: #GtLSessionEntries>
	| aFile aContent aTorn aReader |
	aFile := self memoryFile.
	aFile
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: (self lineOf: self claudeRecords first);
				lf;
				nextPutAll: (self lineOf: (self claudeRecords at: 13)) ].
	aContent := (GtLSessionEntryReader claudeCodeOn: aFile) readAll.
	self assert: aContent recordCount equals: 2.
	self assert: aContent problems isEmpty.
	self assert: aContent reader pendingBytes equals: 0.
	self assert: (GtLClaudeCodeStoredSession on: aFile) allRecords size equals: 2.
	aReader := GtLSessionEntryReader claudeCodeOn: aFile.
	self assert: (aReader nextBatchMaxBytes: 1000000) recordCount equals: 1.
	self assert: aReader pendingBytes > 0.
	aTorn := FileSystem memory root / 'torn.jsonl'.
	aTorn
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: (self lineOf: self claudeRecords first);
				lf;
				nextPutAll: '{"type":"user","mess' ].
	aTorn := (GtLSessionEntryReader claudeCodeOn: aTorn) readAll.
	self assert: aTorn recordCount equals: 1.
	self
		assert: (aTorn problems collect: [ :each | each kind ]) asArray
		equals: #(#torn).
	^ aContent
]

{ #category : #examples }
GtLSessionRuleExamples >> layerRefersToNoConsumer [
	"The layer's package and its examples package refer to no class of its consumers (Gt4Llm-ACP, and the Agent Workbench where it is loaded), not even in a block, send no selector only they define, and has no slot that only their methods use (a registry of Gt4Llm-ACP is one of a stored session's properties): they extend the layer, never the reverse."

	<gtExample>
	<return: #Dictionary>
	| isConsumer theOnlyConsumerSelectors theFound |
	isConsumer := [ :aPackageName | 
		#('Gt4Llm-ACP' 'Gt4Llm-Workbench')
			anySatisfy: [ :each | aPackageName beginsWith: each ] ].
	theOnlyConsumerSelectors := ('Gt4Llm-ACP' asPackage extensionMethods
			collect: [ :each | each selector ]) asSet
			select: [ :aSelector | 
				(SystemNavigation default allImplementorsOf: aSelector)
					allSatisfy: [ :each | isConsumer value: each package name ] ].
	theFound := Dictionary new.
	#('Gt4Llm-AgentSessions' 'Gt4Llm-AgentSessions-Examples')
		do: [ :aName | 
			aName asPackage methods
				do: [ :aMethod | 
					| theRefs |
					theRefs := (({aMethod} , aMethod allBlocks asArray
							flatCollect: [ :each | each literals ])
							select: [ :each | 
								each isVariableBinding
									and: [ each value isClass and: [ isConsumer value: each value package name ] ] ])
							collect: [ :each | each key ].
					theRefs := theRefs
							, (aMethod messages select: [ :each | theOnlyConsumerSelectors includes: each ])
									asArray.
					theRefs ifNotEmpty: [ theFound at: aMethod printString put: theRefs ] ] ].
	'Gt4Llm-AgentSessions' asPackage definedClasses
		do: [ :aClass | 
			aClass localSlots
				do: [ :aSlot | 
					| theUsers |
					theUsers := aClass withAllSubclasses
							flatCollect: [ :each | each methods select: [ :aMethod | aMethod accessesSlot: aSlot ] ].
					(theUsers notEmpty
						and: [ theUsers allSatisfy: [ :aMethod | isConsumer value: aMethod package name ] ])
						ifTrue: [ theFound
								at: aClass name , '.' , aSlot name
								put: (theUsers collect: [ :each | each printString ]) asArray ] ] ].
	self assert: theFound isEmpty.
	self assert: theOnlyConsumerSelectors notEmpty.
	^ theFound
]

{ #category : #examples }
GtLSessionRuleExamples >> longLineIsJoinedOnce [
	"A line longer than many chunks is kept as one part per chunk and joined once, when its newline comes: the bytes joined are the line's size, not its size times the chunks it spans (a reader that joins the parts with every chunk joins about 150 times as much here)."

	<gtExample>
	<return: #GtLSessionEntries>
	| aFile aRecord aContent aReader aLineSize |
	aRecord := self
			record: 'user'
			uuid: 'u1'
			parent: nil
			message: (String new: 300000 withAll: $a).
	aLineSize := (self lineOf: aRecord) utf8Encoded size.
	aFile := self
			fileWithRecords: {aRecord.
					self
						record: 'user'
						uuid: 'u2'
						parent: 'u1'
						message: 'Short.'}.
	aReader := GtLSessionEntryReader claudeCodeOn: aFile.
	aReader chunkSize: 1024.
	100 timesRepeat: [ aReader nextBatchMaxBytes: 1024 ].
	self assert: aReader lines pendingPartCount equals: 100.
	self assert: aReader lines joinedByteCount equals: 0.
	aContent := aReader readAll.
	self assert: aContent recordCount equals: 2.
	self assert: aReader lines joinedByteCount equals: aLineSize.
	self
		assert: (aContent entriesOfKind: GtLSessionPrompt) first text size
		equals: 300000.
	^ aContent
]

{ #category : #examples }
GtLSessionRuleExamples >> pastedIdIsComparedExactlyOnACaseInsensitiveDisk [
	"An id is compared exactly with the file names, also on a disk that ignores case (macOS): the same id in other letters is not the conversation; a path or .. is no id."

	<gtExample>
	<return: #Array>
	| aRoot aProject aStore anId theFound |
	anId := 'a1b2c3d4-0000-4000-8000-00000000000e'.
	aRoot := (FileLocator temp / ('gtl-claude-' , UUID new asString36))
			asFileReference ensureCreateDirectory.
	^ [ aProject := (aRoot / 'projects' / '-a-folder') ensureCreateDirectory.
	aProject / (anId , '.jsonl')
		writeStreamDo: [ :aStream | aStream nextPutAll: '{}' ].
	aStore := GtLClaudeCodeSessionStore on: aRoot.
	self assert: (aStore copiesOfSessionId: anId asUppercase) isEmpty.
	self
		assert: (aStore storedSessionWithId: anId asUppercase ifAbsent: [ #absent ])
		equals: #absent.
	self assert: (aStore copiesOfSessionId: '../-a-folder/' , anId) isEmpty.
	theFound := aStore copiesOfSessionId: anId.
	self assert: theFound equals: {aProject / (anId , '.jsonl')}.
	theFound asArray ] ensure: [ aRoot deleteAll ]
]

{ #category : #examples }
GtLSessionRuleExamples >> quotedTaskNotificationIsAPrompt [
	"Claude Code delivers a task notification as a text that starts with it; a prompt that quotes one later is the user's prompt, and a notification followed by text is still a delivery (its text injected)."

	<gtExample>
	<return: #Array>
	| aNotification aQuoted aLeading |
	aNotification := '<task-notification>' , String lf , '<task-id>bg1</task-id>'
			, String lf , '<tool-use-id>tu9</tool-use-id>' , String lf
			, '<status>completed</status>' , String lf , '</task-notification>'.
	aQuoted := (GtLSessionEntryReader
			claudeCodeOn: (self
					fileWithRecords: {self
								record: 'user'
								uuid: 'u1'
								parent: nil
								message: 'Why does this appear: ' , aNotification , ' in my log?'}))
			readAll.
	self assert: aQuoted taskNotifications isEmpty.
	self
		assert: ((aQuoted entriesOfKind: GtLSessionPrompt) collect: [ :each | each kind ])
				asArray
		equals: #(#prompt).
	self
		assert: ((aQuoted entriesOfKind: GtLSessionPrompt) first text
				includesSubstring: '<task-id>bg1</task-id>').
	aLeading := (GtLSessionEntryReader
			claudeCodeOn: (self
					fileWithRecords: {self
								record: 'user'
								uuid: 'u1'
								parent: nil
								message: aNotification , String lf , 'And now please continue'}))
			readAll.
	self
		assert: (aLeading taskNotifications collect: [ :each | each toolUseId ]) asArray
		equals: #('tu9').
	self
		assert: ((aLeading entriesOfKind: GtLSessionPrompt) collect: [ :each | each kind ])
				asArray
		equals: #(#injected).
	^ {aQuoted.
		aLeading}
]

{ #category : #fixtures }
GtLSessionRuleExamples >> recordWithAnUnknownBlock [
	"A Claude Code assistant record with a content block of a type no decoder knows."

	^ (self record: 'assistant' uuid: 'o1' parent: 'i1' message: nil)
		at: 'message' put: (self assistantMessage: 'm9' blocks: {Dictionary new at: 'type' put: 'server_tool_use'; yourself});
		yourself
]

{ #category : #examples }
GtLSessionRuleExamples >> replacementAfterAShortFirstReadIsFound [
	"A file first read while it was shorter than the bytes kept to tell a replacement keeps the bytes of later reads too, so a file replaced by one that starts the same for those few bytes is read again from its start."
	<gtExample>
	<return: #GtLJsonLinesReader>
	| aFile aReader aBatch |
	aFile := self memoryFile.
	aFile writeStreamDo: [ :aStream | aStream nextPutAll: '{"a":1}'; lf ].
	aReader := GtLJsonLinesReader new setFile: aFile.
	self assert: (aReader nextBatchMaxBytes: 4096) size equals: 1.
	aFile writeStreamDo: [ :aStream | aStream setToEnd; nextPutAll: '{"b":2}'; lf ].
	self assert: (aReader nextBatchMaxBytes: 4096) size equals: 1.
	self assert: aReader firstBytes size equals: 16.
	aFile delete.
	aFile writeStreamDo: [ :aStream | aStream nextPutAll: '{"a":1}'; lf; nextPutAll: '{"c":3}'; lf; nextPutAll: '{"d":4}'; lf ].
	aBatch := aReader nextBatchMaxBytes: 4096.
	self assert: aBatch isRestart.
	self assert: aBatch size equals: 3.
	^ aReader
]

{ #category : #examples }
GtLSessionRuleExamples >> sessionFileNamesAreTheTranscripts [
	"A project folder's <id>.jsonl is a session's transcript; the copies Claude Code sets aside are not."

	<gtExample>
	<return: #Array>
	| theNames |
	theNames := #('abc-1.jsonl' 'abc-1.orphaned-2.jsonl' 'abc-1.superseded-3.jsonl' 'abc-1.json' 'abc-1.meta.json')
			select: [ :each | GtLClaudeCodeSessionStore isSessionFileName: each ].
	self assert: theNames equals: #('abc-1.jsonl').
	^ theNames
]

{ #category : #examples }
GtLSessionRuleExamples >> slugIsTheTitleWithoutATitleRecord [
	"gt4llm's order of title kinds: without a custom, AI or summary title the latest slug is the title, in the list and the plain view alike; an AI title wins over it; without a slug the first prompt is the title; a sidecar's slug (its conversation's) is never its title."
	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
	| aRoot aFolder aWrite aSession theTitles aSubagent |
	aRoot := FileSystem memory root.
	aFolder := aRoot / 'projects' / '-tmp-p'.
	aFolder ensureCreateDirectory.
	aWrite := [ :aName :theRecords |
		(aFolder / (aName , '.jsonl')) writeStreamDo: [ :aStream |
			theRecords do: [ :each | aStream nextPutAll: (self lineOf: (each at: 'sessionId' put: aName; yourself)); lf ] ] ].
	aWrite value: 's' value: {
		(self record: 'user' uuid: 'u1' parent: nil message: 'Rename the class.') at: 'slug' put: 'early-slug'; at: 'cwd' put: '/tmp/p'; yourself.
		(self record: 'assistant' uuid: 'a2' parent: 'u1' message: nil) at: 'slug' put: 'later-slug'; yourself }.
	aWrite value: 't' value: {
		(self record: 'user' uuid: 'u1' parent: nil message: 'Rename the class.') at: 'slug' put: 'a-slug'; yourself.
		Dictionary new at: 'type' put: 'ai-title'; at: 'aiTitle' put: 'Class rename'; yourself }.
	aWrite value: 'n' value: { self record: 'user' uuid: 'u1' parent: nil message: 'Rename the class.
And its tests.' }.
	(aFolder / 's' / 'subagents') ensureCreateDirectory.
	(aFolder / 's' / 'subagents' / 'agent-ag1.jsonl') writeStreamDo: [ :aStream |
		aStream nextPutAll: (self lineOf: ((self record: 'user' uuid: 'v1' parent: nil message: 'Count.') at: 'isSidechain' put: true; at: 'agentId' put: 'ag1'; at: 'slug' put: 'later-slug'; yourself)); lf ].
	(aFolder / 's' / 'subagents' / 'agent-ag1.meta.json') writeStreamDo: [ :aStream | aStream nextPutAll: '{"toolUseId":"task1","agentType":"general-purpose"}' ].
	theTitles := ((GtLClaudeCodeSessionStore on: aRoot) read sessions collect: [ :each | each sessionId -> each title ]) asDictionary.
	self assert: (theTitles at: 's') equals: 'later-slug'.
	self assert: (theTitles at: 't') equals: 'Class rename'.
	self assert: (theTitles at: 'n') equals: 'Rename the class.'.
	aSession := GtLClaudeCodeStoredSession on: aFolder / 's.jsonl'.
	self assert: aSession readEntries title equals: 'later-slug'.
	self assert: (GtLClaudeCodeStoredSession on: aFolder / 't.jsonl') readEntries title equals: 'Class rename'.
	aSubagent := aSession subagentSessions first.
	self assert: aSubagent title equals: 'Count.'.
	self assert: aSubagent readEntries title equals: 'Count.'.
	^ aSession
]

{ #category : #fixtures }
GtLSessionRuleExamples >> slugPrompt: aString slug: aSlug [
	^ (self record: 'user' uuid: 'u1' parent: nil message: aString) at: 'slug' put: aSlug; removeKey: 'sessionId'; yourself
]

{ #category : #examples }
GtLSessionRuleExamples >> storeReadsOnlyItsRoot [
	"A store reads only the root it was given. new gives a store without a root (so does onFileOf: of a file outside a projects folder): it prints and refuses to read. No store class of the layer defines its own new. The user's own store is only forUser's, the one sender of defaultDirectory in the layer, and no method of the layer or of its examples sends forUser (so no example reads the user's sessions)."

	<gtExample>
	<return: #GtLClaudeCodeSessionStore>
	| aStore theLayer |
	aStore := GtLClaudeCodeSessionStore new.
	self assert: aStore rootDirectory isNil.
	self assert: aStore printString equals: 'Claude Code sessions at (no root)'.
	self assert: ([ aStore read. false ] on: Error do: [ :anError | anError messageText includesSubstring: 'has no root' ]).
	self assert: (GtLClaudeCodeStoredSession on: self memoryFile) store rootDirectory isNil.
	theLayer := #('Gt4Llm-AgentSessions' 'Gt4Llm-AgentSessions-Examples').
	self assert: ((GtLSessionStore withAllSubclasses select: [ :each | theLayer includes: each package name ]) noneSatisfy: [ :each | each class includesSelector: #new ]).
	self assert: ((SystemNavigation default allSendersOf: #forUser) select: [ :each | (theLayer includes: each methodClass package name) and: [ each messages includes: #forUser ] ]) isEmpty.
	self assert: ((SystemNavigation default allSendersOf: #defaultDirectory) select: [ :each | (theLayer includes: each methodClass package name) and: [ each messages includes: #defaultDirectory ] ]) asArray
		equals: { GtLSessionStore class >> #forUser }.
	^ aStore
]

{ #category : #examples }
GtLSessionRuleExamples >> subagentTokensAreCountedApartAsClaudeCodeDoes [
	"The main conversation's tokens are its own requests (1 output token); with sub-agents they add the inline side chain (100), the sidecar ag1 (10, its one request recorded twice counted once), its nested ag2 (20) and ag2's nested ag3 (40), and a workflow's sidecar (400): 571. Sent to ag1 the total is ag1 and everything below it: 70. The call whose sidecar is gone (call9) is the one call without a sidecar, and its tokens are in no total. The link carries the Agent result's tool uses, duration and tokens (Claude Code's per-call line)."
	<gtExample>
	<return: #GtLClaudeCodeStoredSession>
	| aRoot aFolder aSubagents anAssistant aUsage aResult aWriteSidecar aSession anAg1 aLink |
	aRoot := FileSystem memory root.
	aFolder := aRoot / 'projects' / '-tmp-p'.
	aSubagents := aFolder / 's' / 'subagents'.
	(aSubagents / 'workflows' / 'run1') ensureCreateDirectory.
	aUsage := [ :anOutput | Dictionary new at: 'input_tokens' put: 0; at: 'output_tokens' put: anOutput; at: 'cache_read_input_tokens' put: 0; at: 'cache_creation_input_tokens' put: 0; yourself ].
	anAssistant := [ :anId :anOutput :theBlocks |
		(self record: 'assistant' uuid: 'a' , anId last asString parent: nil message: nil)
			at: 'message' put: ((self assistantMessage: anId blocks: theBlocks) at: 'usage' put: (aUsage value: anOutput); yourself); yourself ].
	aResult := [ :aCallId :anAgentId |
		(self record: 'user' uuid: 'u2' parent: nil message: { self toolResult: aCallId })
			at: 'toolUseResult' put: (Dictionary new
				at: 'agentId' put: anAgentId; at: 'status' put: 'completed';
				at: 'totalTokens' put: 260; at: 'totalToolUseCount' put: 2; at: 'totalDurationMs' put: 3000;
				yourself); yourself ].
	(aFolder / 's.jsonl') writeStreamDo: [ :aStream |
		{ (self record: 'user' uuid: 'u1' parent: nil message: 'Delegate.') at: 'cwd' put: '/tmp/p'; yourself.
		  anAssistant value: 'm1' value: 1 value: { self toolUse: 'call1' name: 'Agent'. self toolUse: 'call9' name: 'Agent' }.
		  aResult value: 'call1' value: 'ag1'.
		  aResult value: 'call9' value: 'ag9'.
		  (self record: 'user' uuid: 'c1' parent: nil message: 'Inline.') at: 'isSidechain' put: true; yourself.
		  (anAssistant value: 'mc' value: 100 value: { self text: 'Inline answer.' }) at: 'isSidechain' put: true; at: 'parentUuid' put: 'c1'; yourself }
			do: [ :each | aStream nextPutAll: (self lineOf: each); lf ] ].
	aWriteSidecar := [ :aFile :anAgentId :theRecords :aMeta |
		aFile writeStreamDo: [ :aStream | theRecords do: [ :each | aStream nextPutAll: (self lineOf: (each at: 'isSidechain' put: true; at: 'agentId' put: anAgentId; yourself)); lf ] ].
		(aFile parent / (aFile basenameWithoutExtension , '.meta.json')) writeStreamDo: [ :aStream | aStream nextPutAll: aMeta ] ].
	aWriteSidecar value: aSubagents / 'agent-ag1.jsonl' value: 'ag1'
		value: { anAssistant value: 'm2' value: 10 value: { self toolUse: 'call2' name: 'Agent' }. anAssistant value: 'm2' value: 10 value: { self text: 'Same request.' } }
		value: '{"toolUseId":"call1","agentType":"general-purpose","description":"One"}'.
	aWriteSidecar value: aSubagents / 'agent-ag2.jsonl' value: 'ag2'
		value: { anAssistant value: 'm3' value: 20 value: { self toolUse: 'call3' name: 'Agent' } }
		value: '{"toolUseId":"call2","parentAgentId":"ag1","agentType":"general-purpose","description":"Two"}'.
	aWriteSidecar value: aSubagents / 'agent-ag3.jsonl' value: 'ag3'
		value: { anAssistant value: 'm4' value: 40 value: { self text: 'Deep.' } }
		value: '{"toolUseId":"call3","parentAgentId":"ag2","agentType":"general-purpose","description":"Three"}'.
	aWriteSidecar value: aSubagents / 'workflows' / 'run1' / 'agent-w1.jsonl' value: 'w1'
		value: { anAssistant value: 'm5' value: 400 value: { self text: 'Step.' } }
		value: '{"agentType":"workflow-step","description":"Step"}'.
	aSession := GtLClaudeCodeStoredSession on: aFolder / 's.jsonl'.
	self assert: ((aSession readEntries tokenCountsByModel at: 'claude-test') at: 'output') equals: 1.
	self assert: ((aSession readEntries subagentTokenCountsByModel at: 'claude-test') at: 'output') equals: 100.
	self assert: ((aSession tokenCountsByModelWithSubagents at: 'claude-test') at: 'output') equals: 571.
	anAg1 := aSession subagentSessionOfCall: 'call1'.
	self assert: ((anAg1 tokenCountsByModelWithSubagents at: 'claude-test') at: 'output') equals: 70.
	self assert: (aSession subagentCallsWithoutSidecar collect: [ :each | each toolUseId ]) asArray equals: #('call9').
	aLink := (aSession readEntries entriesOfKind: GtLSessionSubagentLink) detect: [ :each | each toolUseId = 'call1' ].
	self assert: aLink toolUses equals: 2.
	self assert: aLink durationMs equals: 3000.
	self assert: aLink totalTokens equals: 260.
	^ aSession
]

{ #category : #fixtures }
GtLSessionRuleExamples >> titleRecord: aString field: aField [
	^ Dictionary new
		at: 'type' put: (aField = 'customTitle' ifTrue: [ 'custom-title' ] ifFalse: [ 'ai-title' ]);
		at: aField put: aString;
		yourself
]

{ #category : #examples }
GtLSessionRuleExamples >> titleRuleFollowsItsOrderAndWindows [
	"The order custom, AI, summary, slug, first prompt (each pair once, so a swapped order fails); the tail before the head, but a rank before a window; the last slug line of another session skipped; a custom-title.json of another session skipped; a top-level summary key on any record a summary title; and the view's title always the list's."
	<gtExample>
	<return: #Dictionary>
	| aRoot aFolder aWrite aFiller theCases theTitles |
	aRoot := FileSystem memory root.
	aFolder := aRoot / 'projects' / '-tmp-p'.
	aFolder ensureCreateDirectory.
	aFiller := Dictionary new at: 'type' put: 'progress'; at: 'data' put: (String new: 70000 withAll: $x); yourself.
	aWrite := [ :aName :theRecords |
		(aFolder / (aName , '.jsonl')) writeStreamDo: [ :aStream |
			theRecords do: [ :each | aStream nextPutAll: (self lineOf: ((each includesKey: 'sessionId') ifTrue: [ each ] ifFalse: [ each copy at: 'sessionId' put: aName; yourself ])); lf ] ] ].
	theCases := Dictionary new.
	theCases at: 'cai' put: 'Mine'.
	aWrite value: 'cai' value: { self titleRecord: 'Mine' field: 'customTitle'. self titleRecord: 'Later AI' field: 'aiTitle' }.
	theCases at: 'ais' put: 'Class rename'.
	aWrite value: 'ais' value: { self titleRecord: 'Class rename' field: 'aiTitle'. (Dictionary new at: 'type' put: 'summary'; at: 'summary' put: 'Later summary'; at: 'leafUuid' put: 'u1'; yourself) }.
	theCases at: 'sus' put: 'Sum'.
	aWrite value: 'sus' value: { (Dictionary new at: 'type' put: 'summary'; at: 'summary' put: 'Sum'; at: 'leafUuid' put: 'u1'; yourself). self slugPrompt: 'Rename.' slug: 'later-slug' }.
	theCases at: 'slp' put: 'a-slug'.
	aWrite value: 'slp' value: { self slugPrompt: 'Rename the class.' slug: 'a-slug' }.
	theCases at: 'win' put: 'tail-slug'.
	aWrite value: 'win' value: { self slugPrompt: 'Rename.' slug: 'head-slug'. aFiller. self slugPrompt: 'Go on.' slug: 'tail-slug' }.
	theCases at: 'rnk' put: 'Head AI'.
	aWrite value: 'rnk' value: { self titleRecord: 'Head AI' field: 'aiTitle'. aFiller. self slugPrompt: 'Go on.' slug: 'tail-slug' }.
	theCases at: 'oth' put: 'mine'.
	aWrite value: 'oth' value: { self slugPrompt: 'Rename.' slug: 'mine'. (self slugPrompt: 'Other.' slug: 'theirs') at: 'sessionId' put: 'x'; yourself }.
	theCases at: 'sys' put: 'Sys summary'.
	aWrite value: 'sys' value: { self slugPrompt: 'Rename.' slug: 'sl'. Dictionary new at: 'type' put: 'system'; at: 'subtype' put: 'x'; at: 'summary' put: 'Sys summary'; yourself }.
	theCases at: 'jso' put: 'AI'.
	aWrite value: 'jso' value: { self titleRecord: 'AI' field: 'aiTitle' }.
	(aFolder / 'jso') ensureCreateDirectory.
	(aFolder / 'jso' / 'custom-title.json') writeStreamDo: [ :aStream | aStream nextPutAll: '{"customTitle":"Json other","sessionId":"x"}' ].
	theCases at: 'jsm' put: 'Json mine'.
	aWrite value: 'jsm' value: { self titleRecord: 'AI' field: 'aiTitle' }.
	(aFolder / 'jsm') ensureCreateDirectory.
	(aFolder / 'jsm' / 'custom-title.json') writeStreamDo: [ :aStream | aStream nextPutAll: '{"customTitle":"Json mine"}' ].
	theTitles := Dictionary new.
	(GtLClaudeCodeSessionStore on: aRoot) read sessions do: [ :each | theTitles at: each sessionId put: each title ].
	theCases keysAndValuesDo: [ :anId :aTitle |
		self assert: (theTitles at: anId) equals: aTitle.
		self assert: (GtLClaudeCodeStoredSession on: aFolder / (anId , '.jsonl')) readEntries title equals: aTitle ].
	^ theTitles
]

{ #category : #fixtures }
GtLSessionRuleExamples >> viewedObjects [
	"One or more objects of every class of the layer that has views, each with the data its views show: the stores and their sessions, records, title rule and issues read from the fixture folders, a check of the sessions of each store (one without problems, one with), and readers, batches and entries of every kind read from fixture files, and the lines of files and bytes (GtLByteLines, GtLLineSplitter) as their examples leave them, one splitter with a torn line still waiting."

	| aStores aClaudeStore aCodexStore aClaudeSession aCodexSession anOriginStore aReader theContents aLines aTornSplitter theObjects |
	aStores := GtLStoredSessionFixtures new.
	aClaudeStore := aStores claudeStore.
	aCodexStore := aStores codexStore.
	anOriginStore := GtLCodexStoredSessionExamples new topLevelSessions.
	aClaudeSession := aClaudeStore sessionWithId: aStores firstId.
	aCodexSession := aCodexStore sessionWithId: aStores firstId.
	aReader := GtLSessionEntryReader
			claudeCodeOn: (self fileWithRecords: self realShapeRecords).
	theContents := {aReader readAll.
			GtLSessionReadingExamples new rewoundBranchIsLeft.
			GtLSessionReadingExamples new badLinesAreProblemsOfTheirLine.
			(GtLSessionEntryReader
				claudeCodeOn: (self fileWithRecords: self claudeRecords , {self recordWithAnUnknownBlock}))
				readAll.
			(GtLSessionEntryReader
				codexOn: (self fileWithRecords: self codexRealShapeRecords , self codexNoteRecords))
				readAll}.
	aLines := GtLByteLinesExamples new.
	aTornSplitter := GtLLineSplitter new.
	aTornSplitter
		addBytes: ('{"type":"user"}' , String lf , '{"type":') asByteArray
		do: [ :aLine :anOffset |  ].
	aTornSplitter addBytes: '"assi' asByteArray do: [ :aLine :anOffset |  ].
	theObjects := OrderedCollection new.
	theObjects
		addAll: {aClaudeStore.
				aCodexStore.
				anOriginStore.
				aClaudeStore forDirectory: aStores projectDirectory.
				aClaudeSession.
				aClaudeSession subagentSessions first.
				aClaudeSession records first.
				aClaudeSession titleRecords first.
				aClaudeSession titleRule.
				aClaudeSession sources first.
				aCodexSession.
				aCodexSession allRecords first.
				anOriginStore allSessions detect: [ :aSession | aSession isSubagent ].
				(aCodexStore sessionWithId: aStores compressedId) sources first.
				aCodexStore issues first.
				aClaudeStore checkSessions.
				aCodexStore checkSessions.
				aReader.
				aReader lines.
				theContents second branches.
				(GtLSessionEntryReader claudeCodeOn: theContents third reader file)
					nextBatchMaxBytes: 1000.
				(GtLJsonLinesReader on: theContents third reader file)
					nextBatchMaxBytes: 1000.
				aLines stopEndsAfterTheCurrentLine.
				aLines aFileThatCannotBeReadIsAReadError.
				aLines theLastBytesLeaveOutTheirCutFirstLine.
				aLines aLineLongerThanAChunkIsJoinedOnce.
				aTornSplitter};
		addAll: aCodexSession sources;
		addAll: theContents;
		addAll: (theContents flatCollect: [ :aContent | aContent entries ]);
		addAll: (theContents flatCollect: [ :aContent | aContent records ]).
	^ theObjects asArray
]
