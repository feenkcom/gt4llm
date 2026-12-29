"
I am the work state of a subagent reported idle, with the stop reason it reported, if any. I make its session ready and end its running or observed turn: idle without a stop reason, failed for error, and otherwise ended with the reported reason, which gives a cancelled turn for cancelled and a completed one for any other reason.
"
Class {
	#name : #GtLACPSubagentIdleWorkState,
	#superclass : #GtLACPSubagentWorkState,
	#instVars : [
		'stopReason'
	],
	#category : #'Gt4Llm-ACP-Subagent states'
}

{ #category : #updating }
GtLACPSubagentIdleWorkState >> applyTo: aSession [
	| turn |
	aSession state: GtLACPSessionReadyState new.
	turn := aSession currentTurn.
	(turn notNil and: [ turn isActive or: [ turn isObserved ] ])
		ifTrue: [ stopReason
				ifNil: [ turn finishIdle ]
				ifNotNil: [ stopReason = 'error'
						ifTrue: [ turn fail: 'Subagent reported an error' ]
						ifFalse: [ turn complete: stopReason ] ] ].
	aSession updateToolSummarizers
]

{ #category : #accessing }
GtLACPSubagentIdleWorkState >> name [
	^ #idle
]

{ #category : #accessing }
GtLACPSubagentIdleWorkState >> stopReason [
	^ stopReason
]

{ #category : #accessing }
GtLACPSubagentIdleWorkState >> stopReason: aReason [
	stopReason := aReason
]
