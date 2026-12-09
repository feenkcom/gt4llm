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
