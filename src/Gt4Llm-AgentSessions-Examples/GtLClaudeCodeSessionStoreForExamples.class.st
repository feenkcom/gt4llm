"
I am a Claude Code store whose default folder is one that an example gives, in place of the user's own Claude Code folder.

Gt4Llm-ACP tells a client where the sessions are (CLAUDE_CONFIG_DIR, in its `GtLSessionStore>>#clientEnvironment`) only when a store's root was given to it and is not the agent's default folder in the home ({{gtMethod:GtLSessionStore>>#defaultDirectoryInHome}}). With me, an example shows that rule on a folder in a memory file system, without naming or reading the user's home. Set the folder with {{gtMethod:GtLClaudeCodeSessionStoreForExamples>>#homeDirectory:}} and the root with {{gtMethod:GtLSessionStore class>>#on:}}; everything else is a {{gtClass:GtLClaudeCodeSessionStore}}.

No example of this package uses me; the examples of Gt4Llm-ACP do (GtLACPStoredSessionExamples, GtLACPClaudeCodeClientForExamples).
"
Class {
	#name : #GtLClaudeCodeSessionStoreForExamples,
	#superclass : #GtLClaudeCodeSessionStore,
	#instVars : [
		'homeDirectory'
	],
	#category : #'Gt4Llm-AgentSessions-Examples-Support'
}

{ #category : #defaults }
GtLClaudeCodeSessionStoreForExamples >> defaultDirectoryInHome [
	^ homeDirectory
]

{ #category : #accessing }
GtLClaudeCodeSessionStoreForExamples >> homeDirectory: aDirectory [
	homeDirectory := aDirectory asFileReference
]
