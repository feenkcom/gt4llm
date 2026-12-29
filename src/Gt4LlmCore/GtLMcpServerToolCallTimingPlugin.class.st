"
I add the duration of every tools/call to its result, as a last text block such as [ms=12], so that a client sees slow calls; the tool's own content stays first.
The duration runs from the start of the tool call ({{gtMethod:GtLFunctionToolCall>>#executionStartTime}}, recorded by the tool) to the serialized result, error results included. It does not include the time a request waits before the tool starts.
Add me with {{gtMethod:GtLMcpServer>>#addPlugin:}}.
"
Class {
	#name : #GtLMcpServerToolCallTimingPlugin,
	#superclass : #GtLMcpServerPlugin,
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #private }
GtLMcpServerToolCallTimingPlugin >> timingContentFor: aDuration [
	"The text starts with a line break: clients such as Claude Code join text blocks without a separator, and the timing would stick to the end of the tool's text, e.g. after its JSON"

	^ {'type' -> 'text'.
		'text' -> (String lf , (self timingTextFor: aDuration))} asDictionary
]

{ #category : #private }
GtLMcpServerToolCallTimingPlugin >> timingTextFor: aDuration [
	"A short text, as it comes with every tool call: the whole milliseconds of aDuration, e.g. [ms=12]; 0 when the clock was set back"

	^ '[ms=' , (aDuration asMilliSeconds max: 0) printString , ']'
]

{ #category : #hooks }
GtLMcpServerToolCallTimingPlugin >> toolCallContent: aContentCollection ofToolMessage: aToolMessage [
	"Answer aContentCollection with a last text block with the duration of the tool call; nothing is added when the tool call did not record its start.
	The duration is measured up to now, after the serialization; the tool call's own #totalExecutionDuration ends before it, when the tool records its result"

	| startTime |
	startTime := aToolMessage toolCall executionStartTime
			ifNil: [ ^ aContentCollection ].
	^ aContentCollection asArray
		copyWith: (self timingContentFor: DateAndTime now - startTime)
]
