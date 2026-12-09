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
