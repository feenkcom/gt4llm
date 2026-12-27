"
I am a Codex store whose sessions have an item of their own in the context menu of a list of sessions.

I make my sessions as {{gtClass:GtLExampleListedCodexSession}} ({{gtMethod:GtLExampleListedCodexStore>>#storedSessionClass}}), so that {{gtMethod:GtLSessionStoreExamples>>#sessionsListsShowTheSessionsListActions}} sees in the layer alone that a list's menu shows the item a session's action gives, and hides it when the action is not given.
"
Class {
	#name : #GtLExampleListedCodexStore,
	#superclass : #GtLCodexSessionStore,
	#category : #'Gt4Llm-AgentSessions-Examples-Support'
}

{ #category : #private }
GtLExampleListedCodexStore >> storedSessionClass [
	^ GtLExampleListedCodexSession
]
