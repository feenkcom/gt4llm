"
I am a turn of a chat whose prompt cannot be shown, for the example of a row that fails to build ({{gtMethod:GtLSessionChatElementExamples>>#aTurnThatCannotBeShownSaysSoInItsRow}}).
"
Class {
	#name : #GtLFailingSessionChatTurn,
	#superclass : #GtLSessionChatTurn,
	#category : #'Gt4Llm-AgentSessions-UI-Examples-Support'
}

{ #category : #accessing }
GtLFailingSessionChatTurn >> shownPromptText [
	^ self error: 'a prompt that cannot be shown'
]
