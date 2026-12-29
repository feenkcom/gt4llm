"
I am the work state of a subagent whose session is closed in this image; {{gtMethod:GtLACPSubagent>>#workState}} answers me instead of the reported state.
"
Class {
	#name : #GtLACPSubagentClosedWorkState,
	#superclass : #GtLACPSubagentWorkState,
	#category : #'Gt4Llm-ACP-Subagent states'
}

{ #category : #accessing }
GtLACPSubagentClosedWorkState >> name [
	^ #closed
]
