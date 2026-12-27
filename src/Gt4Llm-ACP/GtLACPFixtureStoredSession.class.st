"
I am a Claude Code stored session for examples: my client is given (one that talks to an in-memory adapter), and so is my folder. I count how often my ACP session is built from my file, and keep the notifications of a failed Continue.
"
Class {
	#name : #GtLACPFixtureStoredSession,
	#superclass : #GtLClaudeCodeStoredSession,
	#instVars : [
		'client',
		'fixedDirectory',
		'builtSessionCount',
		'continueFailures'
	],
	#category : #'Gt4Llm-ACP-Examples'
}

{ #category : #accessing }
GtLACPFixtureStoredSession >> builtSessionCount [
	"How often my ACP session was built from my file."

	^ builtSessionCount ifNil: [ 0 ]
]

{ #category : #accessing }
GtLACPFixtureStoredSession >> client: aClient [
	client := aClient
]

{ #category : #accessing }
GtLACPFixtureStoredSession >> continueFailures [
	"The notifications a failed Continue gave."

	^ continueFailures ifNil: [ continueFailures := OrderedCollection new ]
]

{ #category : #accessing }
GtLACPFixtureStoredSession >> directory [
	^ fixedDirectory ifNil: [ super directory ]
]

{ #category : #accessing }
GtLACPFixtureStoredSession >> directory: aDirectory [
	fixedDirectory := aDirectory
]

{ #category : #loading }
GtLACPFixtureStoredSession >> newAcpSession [
	builtSessionCount := self builtSessionCount + 1.
	^ super newAcpSession
]

{ #category : #loading }
GtLACPFixtureStoredSession >> newClient [
	^ client ifNil: [ super newClient ]
]

{ #category : #loading }
GtLACPFixtureStoredSession >> newClientWithoutFixture [
	^ super newClient
]

{ #category : #accessing }
GtLACPFixtureStoredSession >> notifyContinueFailure: aString in: anElement [
	self continueFailures add: aString.
	super notifyContinueFailure: aString in: anElement
]
