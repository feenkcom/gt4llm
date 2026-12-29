"
I am a Codex session store for examples that lists exactly the stored session given to {{gtMethod:GtLACPStoredSessionSearchStoreForExamples>>#storedSession:}}, without reading a folder.
"
Class {
	#name : #GtLACPStoredSessionSearchStoreForExamples,
	#superclass : #GtLCodexSessionStore,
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
