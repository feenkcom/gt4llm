"
I am what a running agent adds to the {{gtClass:GtLSessionChat}} of its file: the chat's one seam to what its file does not say ({{gtMethod:GtLSessionChat>>#run}}). I am the run of a stored file, where nothing runs: the file is all there is.

- {{gtMethod:GtLSessionChatRun>>#stateOf:in:}} is what a turn says of its answer ({{gtClass:GtLSessionChatTurnState}}): here what the file says of it ({{gtMethod:GtLSessionChatTurn>>#storedState}}); a running agent's says that the turn it works on is working, or waits for the user's permission.
- {{gtMethod:GtLSessionChatRun>>#pendingTurnIn:}} is the turn of a prompt the agent was given that the file does not show yet ({{gtMethod:GtLSessionChat>>#turnOfPrompt:at:}}), or nil: the chat shows it after its turns ({{gtMethod:GtLSessionChat>>#shownTurns}}) and counts it. It must answer the same object while the file does not show the prompt: the element compares it by identity.
- {{gtMethod:GtLSessionChatRun>>#noticeIn:}} is the line the chat shows above its turns, or nil: here why the chat has no turn.
- {{gtMethod:GtLSessionChatRun>>#extrasOfToolCall:}} are elements the row of a tool call shows after its status, and {{gtMethod:GtLSessionChatRun>>#toolCallToOpen:}} what a click on the row opens: none, and the call. When they change, my {{gtMethod:GtLSessionChatRun>>#version}} changes, so that the element's next update shows them.

A consumer that follows a running agent's file gives its chat a subclass of mine ({{gtMethod:GtLSessionChat>>#run:}}), grows the chat ({{gtMethod:GtLSessionChat>>#addBatch:}}) and updates the element that shows it ({{gtMethod:GtLSessionChatElement>>#update}}).

{{gtExample:GtLSessionChatElementExamples>>#aWorkingTurnSaysSoAndItsOpenCallsRun|codeExpanded=false|previewExpanded=true|previewHeight=300}}
"
Class {
	#name : #GtLSessionChatRun,
	#superclass : #Object,
	#category : #'Gt4Llm-AgentSessions-UI-Chat'
}

{ #category : #accessing }
GtLSessionChatRun >> extrasOfToolCall: aToolCall [
	"What the row of aToolCall shows after its status, as data (GtLSessionChatToolCallExtra): flags and buttons, which the chat's element renders."

	^ #()
]

{ #category : #accessing }
GtLSessionChatRun >> noticeIn: aChat [
	"The line aChat shows above its turns, or nil: why it has no turn."

	^ aChat emptyReason
]

{ #category : #accessing }
GtLSessionChatRun >> pendingTurnIn: aChat [
	"The turn of a prompt the agent was given that the file does not show yet (GtLSessionChat>>#turnOfPrompt:at:), or nil: the chat shows it after its turns (GtLSessionChat>>#shownTurns). A run answers the same turn object while the prompt stays pending, as the element keeps the rows of the turns it showed before by identity, and shows them all again for another one."

	^ nil
]

{ #category : #updating }
GtLSessionChatRun >> refreshFacts [
	"Takes again what my answers depend on besides the file; answers whether it changed, so that a new version (version) binds the rows again. A run whose answers depend only on the file has nothing to take."

	^ false
]

{ #category : #accessing }
GtLSessionChatRun >> stateOf: aTurn in: aChat [
	"What aTurn says of its answer: as aChat's file shows it."

	^ aTurn storedState
]

{ #category : #accessing }
GtLSessionChatRun >> toolCallToOpen: aToolCall [
	"What a click on the row of aToolCall opens."

	^ aToolCall
]

{ #category : #accessing }
GtLSessionChatRun >> version [
	"A number that changes when what I add to a turn changes without its file: the extras of a call or what a click on it opens. The element binds the turns in view again when it changed (GtLSessionChatElement>>#signatureOf:); the states it compares itself."

	^ 0
]
