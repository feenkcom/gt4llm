"
Deprecated: use {{gtClass:GtLStoredSessionProblem}}. I am the earlier name of {{gtClass:GtLStoredSessionProblem}} in gt4llm, kept as its subclass so that code that names me keeps working; I will be removed in a later release.
"
Class {
	#name : #GtLACPStoredSessionReadIssue,
	#superclass : #GtLStoredSessionProblem,
	#category : #'Gt4Llm-ACP-Deprecated'
}

{ #category : #testing }
GtLACPStoredSessionReadIssue class >> isDeprecated [
	^ true
]
