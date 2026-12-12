Class {
	#name : #GtLACPStoredSessionSearchStoreForExamples,
	#superclass : #GtLACPCodexSessionStore,
	#instVars : [
		'storedSession'
	],
	#category : #'Gt4Llm-ACP-Examples'
}

{ #category : #reading }
GtLACPStoredSessionSearchStoreForExamples >> read [
	^ self
]

{ #category : #querying }
GtLACPStoredSessionSearchStoreForExamples >> sessions [
	^ {storedSession}
]

{ #category : #accessing }
GtLACPStoredSessionSearchStoreForExamples >> storedSession: aStoredSession [
	storedSession := aStoredSession
]
