"
I am the branches of a Claude Code file for examples, which count how often they find the latest branch over all records ({{gtMethod:GtLClaudeCodeBranches>>#compute}}), so that an example shows that a growing file's branches grow without it ({{gtMethod:GtLClaudeCodeBranches>>#growWith:}}). {{gtClass:GtLCountingSessionEntries}} makes me.
"
Class {
	#name : #GtLCountingClaudeCodeBranches,
	#superclass : #GtLClaudeCodeBranches,
	#instVars : [
		'computeCount'
	],
	#category : #'Gt4Llm-AgentSessions-Examples-Support'
}

{ #category : #computing }
GtLCountingClaudeCodeBranches >> compute [
	computeCount := self computeCount + 1.
	super compute
]

{ #category : #accessing }
GtLCountingClaudeCodeBranches >> computeCount [
	"How often the latest branch was found over all records."

	^ computeCount ifNil: [ 0 ]
]
