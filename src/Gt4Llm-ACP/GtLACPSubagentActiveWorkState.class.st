"
I am the work state of a subagent reported at work (running or requires_action). I make its session prompting and start its current turn, or an observed turn when it has none that runs.
"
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
