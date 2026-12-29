"
I am the state of a prompt turn that the agent ended while its background work still runs (see {{gtClass:GtLACPSessionWaitingForBackgroundWorkState}}). {{gtMethod:GtLACPPromptTurnWaitingForBackgroundWorkState>>#waitForMilliseconds:}} lets a waiter wait until the turn leaves me.
"
Class {
	#name : #GtLACPPromptTurnWaitingForBackgroundWorkState,
	#superclass : #GtLACPPromptTurnActiveState,
	#instVars : [
		'settled'
	],
	#category : #'Gt4Llm-ACP-Turn states'
}

{ #category : #initialization }
GtLACPPromptTurnWaitingForBackgroundWorkState >> initialize [
	super initialize.
	settled := Semaphore new
]

{ #category : #testing }
GtLACPPromptTurnWaitingForBackgroundWorkState >> isWaitingForBackgroundWork [
	^ true
]

{ #category : #accessing }
GtLACPPromptTurnWaitingForBackgroundWorkState >> name [
	^ #waitingForBackgroundWork
]

{ #category : #waiting }
GtLACPPromptTurnWaitingForBackgroundWorkState >> signalSettled [
	settled signal
]

{ #category : #waiting }
GtLACPPromptTurnWaitingForBackgroundWorkState >> waitForMilliseconds: milliseconds [
	(settled waitTimeoutMilliseconds: milliseconds)
		ifTrue: [ self error: 'Timed out waiting for ACP background work' ].
	settled signal
]
