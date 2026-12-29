"
I am the state of a prompt turn that this image did not start and has not seen at work: a turn of a subagent session that its parent reported, or an active turn whose live state was reset. {{gtMethod:GtLACPPromptTurnState>>#start}} makes it running when the subagent is reported at work.
"
Class {
	#name : #GtLACPPromptTurnObservedState,
	#superclass : #GtLACPPromptTurnState,
	#category : #'Gt4Llm-ACP-Turn states'
}

{ #category : #testing }
GtLACPPromptTurnObservedState >> isObserved [
	^ true
]

{ #category : #accessing }
GtLACPPromptTurnObservedState >> name [
	^ #observed
]
