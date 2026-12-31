"
I am a Claude Code store for examples whose sessions count what reads their file ({{gtClass:GtLCountingClaudeCodeStoredSession}}); everything else is a {{gtClass:GtLClaudeCodeSessionStore}}. An example can hold my next read of the folder until it lets it go on ({{gtMethod:GtLCountingClaudeCodeSessionStore>>#readGate:}}), and make my next list fail ({{gtMethod:GtLCountingClaudeCodeSessionStore>>#failNextList}}).
"
Class {
	#name : #GtLCountingClaudeCodeSessionStore,
	#superclass : #GtLClaudeCodeSessionStore,
	#instVars : [
		'readGate',
		'failsNextList'
	],
	#category : #'Gt4Llm-AgentSessions-Examples-Support'
}

{ #category : #accessing }
GtLCountingClaudeCodeSessionStore >> failNextList [
	"Make my next list of sessions fail, as a store whose folder cannot be listed for a moment."

	failsNextList := true
]

{ #category : #testing }
GtLCountingClaudeCodeSessionStore >> failsNextList [
	^ failsNextList == true
]

{ #category : #accessing }
GtLCountingClaudeCodeSessionStore >> readGate [
	^ readGate
]

{ #category : #accessing }
GtLCountingClaudeCodeSessionStore >> readGate: aSemaphore [
	"A semaphore that my next read of the folder waits for, before it lists a session, so that an example can act while a read runs."

	readGate := aSemaphore
]

{ #category : #reading }
GtLCountingClaudeCodeSessionStore >> readSessions [
	readGate
		ifNotNil: [ :aGate | 
			readGate := nil.
			aGate wait ].
	^ super readSessions
]

{ #category : #accessing }
GtLCountingClaudeCodeSessionStore >> sessions [
	failsNextList == true
		ifTrue: [ failsNextList := false.
			self error: 'The sessions could not be listed' ].
	^ super sessions
]

{ #category : #private }
GtLCountingClaudeCodeSessionStore >> storedSessionClass [
	^ GtLCountingClaudeCodeStoredSession
]
