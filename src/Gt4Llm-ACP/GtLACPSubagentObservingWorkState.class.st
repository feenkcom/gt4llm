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
