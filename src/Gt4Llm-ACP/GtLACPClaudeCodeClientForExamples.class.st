"
I am a Claude Code client for examples whose user's store is a store they give, so that the stored title of a load without a stored session is shown without reading the user's sessions.
"
Class {
	#name : #GtLACPClaudeCodeClientForExamples,
	#superclass : #GtLACPClaudeCodeClient,
	#instVars : [
		'usersStore'
	],
	#category : #'Gt4Llm-ACP-Examples'
}

{ #category : #'instance creation' }
GtLACPClaudeCodeClientForExamples class >> withAnEmptyUsersStore [
	"A client whose user's store is an empty one in memory: a load without a stored session and without a root reads nothing of the user's."

	| aRoot |
	aRoot := FileSystem memory root / 'claude'.
	^ self new
		usersStore: ((GtLClaudeCodeSessionStoreForExamples on: aRoot)
				homeDirectory: aRoot;
				yourself);
		yourself
]

{ #category : #accessing }
GtLACPClaudeCodeClientForExamples >> usersStore [
	^ usersStore
]

{ #category : #accessing }
GtLACPClaudeCodeClientForExamples >> usersStore: aStore [
	usersStore := aStore
]
