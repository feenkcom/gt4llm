"
I am the work state of a subagent whose connection is not ready; {{gtMethod:GtLACPSubagent>>#workState}} answers me instead of the reported state.
"
Class {
	#name : #GtLACPSubagentDisconnectedWorkState,
	#superclass : #GtLACPSubagentWorkState,
	#category : #'Gt4Llm-ACP-Subagent states'
}

{ #category : #accessing }
GtLACPSubagentDisconnectedWorkState >> name [
	^ #disconnected
]
