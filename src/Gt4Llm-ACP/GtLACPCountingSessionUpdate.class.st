"
I am a session update for examples that counts how often a session checks whether I am a context usage report.
"
Class {
	#name : #GtLACPCountingSessionUpdate,
	#superclass : #GtLACPSessionUpdate,
	#instVars : [
		'checkCount'
	],
	#category : #'Gt4Llm-ACP-Examples'
}

{ #category : #accessing }
GtLACPCountingSessionUpdate >> checkCount [
	^ checkCount ifNil: [ 0 ]
]

{ #category : #accessing }
GtLACPCountingSessionUpdate >> isValidContextUsage [
	checkCount := self checkCount + 1.
	^ super isValidContextUsage
]
