"
I give the examples of the stored session's tool a Claude Code store in memory with conversations to show ({{gtMethod:GtLStoredSessionToolFixtures>>#conversationStore}}): three sessions, the newest first, two of them in one project folder; its sessions count how often their conversation is read ({{gtClass:GtLCountingClaudeCodeSessionStore}}). I also open a tool and wait for its chat ({{gtMethod:GtLStoredSessionToolFixtures>>#waitForChatOf:in:}}) or for a condition ({{gtMethod:GtLStoredSessionToolFixtures>>#waitFor:in:}}).

I have no examples of my own; my subclasses here are {{gtClass:GtLStoredSessionToolExamples}} and {{gtClass:GtLStoredSessionNavigationExamples}}. The folders of my superclass {{gtClass:GtLStoredSessionFixtures}} are there too.
"
Class {
	#name : #GtLStoredSessionToolFixtures,
	#superclass : #GtLStoredSessionFixtures,
	#category : #'Gt4Llm-AgentSessions-UI-Examples-Support'
}

{ #category : #fixtures }
GtLStoredSessionToolFixtures >> codexConversationRoot [
	"Two Codex threads with the conversation of GtLSessionFixtures>>#codexRecords: codex-p in /tmp/p, then codex-q in /tmp/q."

	| aRoot aFixtures |
	aRoot := FileSystem memory root / 'codex'.
	aFixtures := GtLSessionFixtures new.
	{'codex-p' -> '/tmp/p' -> '2026-12-02T08-00-00'.
		'codex-q' -> '/tmp/q' -> '2026-12-01T08-00-00'}
		do: [ :each | 
			| theRecords |
			theRecords := aFixtures codexRecords.
			(theRecords first at: 'payload')
				at: 'id' put: each key key;
				at: 'cwd' put: each key value.
			self
				writeRecords: theRecords
				to: aRoot / 'sessions' / '2026' / '12' / '02'
						/ ('rollout-' , each value , '-' , each key key , '.jsonl') ].
	^ aRoot
]

{ #category : #fixtures }
GtLStoredSessionToolFixtures >> conversationRoot [
	"projects/-tmp-p/look.jsonl (the real-shaped records, titled Looking around), projects/-tmp-p/read.jsonl (Reading files) and projects/-tmp-q/other.jsonl (Reading elsewhere), last modified in that order."

	| aRoot aFixtures |
	aRoot := FileSystem memory root / 'claude'.
	aFixtures := GtLSessionFixtures new.
	{'look' -> '-tmp-p' -> aFixtures realShapeRecords -> '2026-12-03T10:00:00Z'.
		'read' -> '-tmp-p' -> aFixtures claudeRecords -> '2026-12-02T10:00:00Z'.
		'other' -> '-tmp-q' -> aFixtures claudeRecords -> '2026-12-01T10:00:00Z'}
		do: [ :each | 
			| anId aFolder theRecords aFile |
			anId := each key key key.
			aFolder := each key key value.
			theRecords := each key value
					collect: [ :aRecord | 
						aRecord copy
							at: 'sessionId' put: anId;
							yourself ].
			theRecords first at: 'cwd' put: (aFolder copyReplaceAll: '-' with: '/').
			anId = 'other'
				ifTrue: [ theRecords last at: 'aiTitle' put: 'Reading elsewhere' ].
			aFile := aRoot / 'projects' / aFolder / (anId , '.jsonl').
			self writeRecords: theRecords to: aFile.
			self modificationTime: (DateAndTime fromString: each value) forFile: aFile ].
	^ aRoot
]

{ #category : #fixtures }
GtLStoredSessionToolFixtures >> conversationStore [
	^ (GtLCountingClaudeCodeSessionStore on: self conversationRoot) read
]

{ #category : #support }
GtLStoredSessionToolFixtures >> detailedScripterOnToolOf: aStoredSession [
	| aScripter |
	aScripter := self scripterOnToolOf: aStoredSession.
	aScripter element states addState: GtPhlowToolDetailState detailed.
	aScripter pulseUntilReady.
	self waitForSessionsIn: aScripter.
	^ aScripter
]

{ #category : #support }
GtLStoredSessionToolFixtures >> scripterOnInspectorOf: aStoredSession [
	| aScripter |
	aScripter := BlScripter new
			extent: 1300 @ 800;
			model: aStoredSession;
			element: (GtTreePager createWrappedOn: aStoredSession gtDefaultInspectorTool);
			yourself.
	aScripter pulseUntilReady.
	self
		waitForChatOf: (aScripter element query // GtLStoredSessionToolElement) anyOne
		in: aScripter.
	^ aScripter
]

{ #category : #support }
GtLStoredSessionToolFixtures >> scripterOnToolOf: aStoredSession [
	| aScripter |
	aScripter := BlScripter new
			extent: 1300 @ 700;
			element: ((GtLStoredSessionTool forStoredSession: aStoredSession)
					asElementDo: [ :anElement | anElement ]);
			yourself.
	aScripter pulseUntilReady.
	self waitForChatOf: aScripter element in: aScripter.
	^ aScripter
]

{ #category : #support }
GtLStoredSessionToolFixtures >> sessionIdsIn: aNavigationElement [
	^ (aNavigationElement list items collect: [ :each | each sessionId ]) asArray
]

{ #category : #support }
GtLStoredSessionToolFixtures >> waitFor: aBlock in: aScripter [
	"Pulse until aBlock answers true; at most 5 seconds."

	| aDeadline |
	aDeadline := Time millisecondClockValue + 5000.
	[ aBlock value or: [ Time millisecondClockValue > aDeadline ] ]
		whileFalse: [ (Delay forMilliseconds: 10) wait.
			aScripter pulseUntilReady ].
	aScripter pulseUntilReady
]

{ #category : #support }
GtLStoredSessionToolFixtures >> waitFor: aBlock pulsing: aScripter [
	"Pulse, without waiting for the tasks of the scripter's element, until aBlock answers true; at most 5 seconds."

	| aDeadline |
	aDeadline := Time millisecondClockValue + 5000.
	[ aBlock value or: [ Time millisecondClockValue > aDeadline ] ]
		whileFalse: [ (Delay forMilliseconds: 10) wait.
			aScripter pulse ]
]

{ #category : #support }
GtLStoredSessionToolFixtures >> waitForChatOf: aToolElement in: aScripter [
	"Pulse until aToolElement shows the chat of its session, read in the background; at most 5 seconds."

	| aDeadline |
	aDeadline := Time millisecondClockValue + 5000.
	[ (aToolElement chat notNil
		and: [ aToolElement chat storedSession == aToolElement storedSession ])
		or: [ Time millisecondClockValue > aDeadline ] ]
		whileFalse: [ (Delay forMilliseconds: 10) wait.
			aScripter pulseUntilReady ].
	aScripter pulseUntilReady.
	self assert: aToolElement chat notNil.
	^ aToolElement
]

{ #category : #support }
GtLStoredSessionToolFixtures >> waitForSessionsIn: aScripter [
	| aDeadline |
	aDeadline := Time millisecondClockValue + 5000.
	[ (aScripter element navigationElement notNil
		and: [ aScripter element navigationElement list items notEmpty ])
		or: [ Time millisecondClockValue > aDeadline ] ]
		whileFalse: [ (Delay forMilliseconds: 10) wait.
			aScripter pulseUntilReady ].
	aScripter pulseUntilReady
]
