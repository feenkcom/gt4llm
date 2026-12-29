"
I am the work state of a subagent whose state is not known: not reported yet (unconfirmed) or reported as unknown. I make its session observing and observe its current turn.
"
Class {
	#name : #GtLACPSubagentObservingWorkState,
	#superclass : #GtLACPSubagentWorkState,
	#category : #'Gt4Llm-ACP-Subagent states'
}

{ #category : #updating }
GtLACPSubagentObservingWorkState >> applyTo: aSession [
	aSession state: GtLACPSessionObservingState new.
	aSession currentTurn ifNotNil: [ :aTurn | aTurn observe ]
]
