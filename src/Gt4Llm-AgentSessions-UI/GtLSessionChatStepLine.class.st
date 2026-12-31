"
I say what a step of a turn's work is, as its row shows it: its kind and its text in one line. A tool call is its tool's name and its input, a task notification its status and its result, a thought or an interim answer its text, any other entry its kind and its summary. The rows of the work ({{gtMethod:GtLSessionChatWorkElement>>#newStepRowOf:}}) and the work's line ({{gtMethod:GtLSessionChatTurn>>#latestStepKindAndText}}) take their texts from me, so a step says the same in both.
{{gtExample:GtLSessionChatExamples>>#theWorkLineSaysWhatTheLatestStepRowSays|codeExpanded=false|previewExpanded=true|previewHeight=150}}
"
Class {
	#name : #GtLSessionChatStepLine,
	#superclass : #GtLSessionEntryVisitor,
	#category : #'Gt4Llm-AgentSessions-UI-Chat'
}

{ #category : #accessing }
GtLSessionChatStepLine class >> kindAndTextOf: aStep [
	"The kind of aStep, as the badge of its row says it, with the text of its row."

	^ aStep accept: self new
]

{ #category : #accessing }
GtLSessionChatStepLine class >> lineOf: aStep [
	"aStep in one line: its kind, then its text."

	| aKindAndText |
	aKindAndText := self kindAndTextOf: aStep.
	^ aKindAndText value
		ifEmpty: [ aKindAndText key ]
		ifNotEmpty: [ :aText | aKindAndText key , ' ' , aText ]
]

{ #category : #visiting }
GtLSessionChatStepLine >> visitAnswer: anAnswer [
	^ 'Interim answer' -> (GtLSessionChat lineOf: anAnswer text)
]

{ #category : #visiting }
GtLSessionChatStepLine >> visitEntry: anEntry [
	^ anEntry kindName -> (GtLSessionChat lineOf: anEntry viewSummary)
]

{ #category : #visiting }
GtLSessionChatStepLine >> visitTaskNotification: aNotification [
	^ ('Task ' , (aNotification status ifNil: [ 'running' ]))
		-> (GtLSessionChat lineOf: aNotification resultText)
]

{ #category : #visiting }
GtLSessionChatStepLine >> visitThought: aThought [
	^ 'Thought' -> (GtLSessionChat lineOf: aThought text)
]

{ #category : #visiting }
GtLSessionChatStepLine >> visitToolCall: aToolCall [
	^ aToolCall displayName -> aToolCall inputSummary
]
