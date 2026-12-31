"
I am the entries of a session file for examples, whose branches count how often they are computed over all records ({{gtClass:GtLCountingClaudeCodeBranches}}).
"
Class {
	#name : #GtLCountingSessionEntries,
	#superclass : #GtLSessionEntries,
	#category : #'Gt4Llm-AgentSessions-Examples-Support'
}

{ #category : #private }
GtLCountingSessionEntries >> newBranches [
	^ GtLCountingClaudeCodeBranches records: records entries: entries
]
