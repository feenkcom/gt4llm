Class {
	#name : #GtLACPSubagentActiveWorkState,
	#superclass : #GtLACPSubagentWorkState,
	#category : #'Gt4Llm-ACP-Subagent states'
}

{ #category : #updating }
GtLACPSubagentActiveWorkState >> applyTo: aSession [
	| turn |
	aSession state: GtLACPSessionPromptingState new.
	turn := aSession currentTurn.
	(turn isNil or: [ turn isActive not and: [ turn isObserved not ] ])
		ifTrue: [ turn := aSession newObservedTurn ].
	turn start
]

{ #category : #testing }
GtLACPSubagentActiveWorkState >> isActive [
	^ true
]
