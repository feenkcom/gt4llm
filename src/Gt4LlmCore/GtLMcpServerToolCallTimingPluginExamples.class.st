"
I show {{gtClass:GtLMcpServerToolCallTimingPlugin}}: the duration block it adds to tools/call results.
"
Class {
	#name : #GtLMcpServerToolCallTimingPluginExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #utils }
GtLMcpServerToolCallTimingPluginExamples >> assertIsTimingContent: aContentDictionary [
	"A text block with a line break, then the duration, e.g. [ms=12]"

	| text |
	self assert: (aContentDictionary at: 'type') equals: 'text'.
	text := aContentDictionary at: 'text'.
	self assert: text first equals: Character lf.
	self assert: (text allButFirst matchesRegex: '\[ms=\d+\]')
]

{ #category : #examples }
GtLMcpServerToolCallTimingPluginExamples >> failingToolCallWithTiming [
	"An error result gets the duration too"

	<gtExample>
	| server result |
	server := self serverWithTimingPlugin.
	result := self serverExamples
			toolCallResultOfCalling: self serverExamples signallingServerTool
			on: server.
	self assert: (result at: 'isError').
	self
		assert: (((result at: 'content') first at: 'text') includesSubstring: 'ZeroDivide').
	self assertIsTimingContent: (result at: 'content') last.
	^ server
]

{ #category : #utils }
GtLMcpServerToolCallTimingPluginExamples >> serverExamples [
	^ GtLMcpServerExamples new
]

{ #category : #examples }
GtLMcpServerToolCallTimingPluginExamples >> serverWithTimingPlugin [
	"A server with the timing plugin"

	<gtExample>
	| server |
	server := GtLMcpServer new.
	server addPlugin: GtLMcpServerToolCallTimingPlugin new.
	^ server
]

{ #category : #examples }
GtLMcpServerToolCallTimingPluginExamples >> timingTexts [
	"The text is short, with whole milliseconds; a negative duration, after the clock was set back, gives 0"

	<gtExample>
	| plugin |
	plugin := GtLMcpServerToolCallTimingPlugin new.
	self
		assert: (plugin timingTextFor: (Duration milliSeconds: 12))
		equals: '[ms=12]'.
	self
		assert: (plugin timingTextFor: (Duration milliSeconds: 12.6))
		equals: '[ms=12]'.
	self
		assert: (plugin timingTextFor: (Duration milliSeconds: -5))
		equals: '[ms=0]'.
	^ plugin
]

{ #category : #examples }
GtLMcpServerToolCallTimingPluginExamples >> toolCallThatDidNotStart [
	"A tool call that did not record its start gets no duration"

	<gtExample>
	| plugin content |
	plugin := GtLMcpServerToolCallTimingPlugin new.
	content := {{'type' -> 'text'.
				'text' -> 'result'} asDictionary}.
	self
		assert: (plugin
				toolCallContent: content
				ofToolMessage: (GtLToolMessage new toolCall: GtLFunctionToolCall new))
		equals: content.
	^ plugin
]

{ #category : #examples }
GtLMcpServerToolCallTimingPluginExamples >> toolCallWithTiming [
	"The duration comes as the last content block, after the tool's own content; without the plugin there is none"

	<gtExample>
	| server content |
	server := self serverWithTimingPlugin.
	content := (self serverExamples
			toolCallResultOfCalling: self serverExamples noArgumentsServerTool
			on: server) at: 'content'.
	self assert: content size equals: 2.
	self assert: ((content first at: 'text') includesSubstring: '42').
	self assertIsTimingContent: content last.
	self
		assert: ((self serverExamples
				toolCallResultOfCalling: self serverExamples noArgumentsServerTool
				on: GtLMcpServer new) at: 'content') size
		equals: 1.
	^ server
]
