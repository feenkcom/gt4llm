"
I am the state of a session whose agent ended the current turn with end_turn while the turn still has background work: Claude Code background tasks ({{gtClass:GtLACPClaudeCodeBackgroundWork}}) or active work of its subagents. The session takes no prompt. When the work is no longer busy, I wait a handoff delay (750 ms when Claude Code background work is followed, none otherwise); only the work becoming busy again restarts that delay, so further changes that leave it idle do not. When the delay ends with the work still idle, I complete the turn with the agent's stop reason and make the session ready.
"
Class {
	#name : #GtLACPSessionWaitingForBackgroundWorkState,
	#superclass : #GtLACPSessionState,
	#instVars : [
		'turn',
		'stopReason',
		'settlementToken'
	],
	#category : #'Gt4Llm-ACP-Session states'
}

{ #category : #accessing }
GtLACPSessionWaitingForBackgroundWorkState >> asString [
	^ 'Waiting for background work'
]

{ #category : #private }
GtLACPSessionWaitingForBackgroundWorkState >> backgroundWorkChanged [
	| token handoffMilliseconds |
	turn isBackgroundWorkBusy
		ifTrue: [ settlementToken := nil.
			^ self ].
	settlementToken ifNotNil: [ ^ self ].
	token := Object new.
	settlementToken := token.
	handoffMilliseconds := turn backgroundWorkHandoffMilliseconds.
	handoffMilliseconds = 0 ifTrue: [ ^ self settleIfCurrent: token ].
	[ (Delay forMilliseconds: handoffMilliseconds) wait.
	self settleIfCurrent: token ] forkAt: Processor userBackgroundPriority
]

{ #category : #presentation }
GtLACPSessionWaitingForBackgroundWorkState >> badgeColorIn: aStatusTheme [
	^ aStatusTheme activityBackgroundColor
]

{ #category : #testing }
GtLACPSessionWaitingForBackgroundWorkState >> isWaitingForBackgroundWork [
	^ true
]

{ #category : #accessing }
GtLACPSessionWaitingForBackgroundWorkState >> name [
	^ #waitingForBackgroundWork
]

{ #category : #private }
GtLACPSessionWaitingForBackgroundWorkState >> settleIfCurrent: aToken [
	(session state == self
		and: [ settlementToken == aToken
				and: [ session currentTurn == turn
						and: [ turn isWaitingForBackgroundWork and: [ turn isBackgroundWorkBusy not ] ] ] ])
		ifFalse: [ ^ self ].
	session state: GtLACPSessionReadyState new.
	turn complete: stopReason.
	session updateToolSummarizers.
	session announceChanged
]

{ #category : #accessing }
GtLACPSessionWaitingForBackgroundWorkState >> turn: aTurn stopReason: aString [
	turn := aTurn.
	stopReason := aString
]
