"
Examples for {{gtClass:GtLMcpServerToolCallErrorRecord}}.
"
Class {
	#name : #GtLMcpServerToolCallErrorRecordExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #examples }
GtLMcpServerToolCallErrorRecordExamples >> recordForToolCallError [
	"A record of an error signalled during a tool call; its tool message has no output yet, so the Tool output view is empty"

	<gtExample>
	<return: #GtLMcpServerToolCallErrorRecord>
	| toolMessage frozenException record |
	toolMessage := GtLMcpServerExamples new serverAddsToolMessageToHistory.
	frozenException := [ 1 / 0 ]
			on: ZeroDivide
			do: [ :anError | GtSystemUtility freeze: anError ].
	record := GtLMcpServerToolCallErrorRecord
			forFrozenException: frozenException
			jsonRpc: self toolCallJsonRpc
			toolMessage: toolMessage.
	self assert: record exception == frozenException.
	self assert: record toolMessage == toolMessage.
	self assert: record toolName equals: 'Tool'.
	self assert: record rpcMethodDescription equals: 'tools/call Tool'.
	self assert: record errorReason equals: frozenException description.
	self assert: record request isNil.
	self assert: record response isNil.
	self assert: (record printString includesSubstring: 'ZeroDivide').
	self
		assert: ((record gtToolArgumentsFor: GtPhlowEmptyView new) isKindOf: GtPhlowEmptyView)
				not.
	self
		assert: ((record gtToolOutputFor: GtPhlowEmptyView new) isKindOf: GtPhlowEmptyView).
	^ record
]

{ #category : #examples }
GtLMcpServerToolCallErrorRecordExamples >> recordOfAServerToolError [
	"The record a server adds for an error signalled by a tool shows the tool's arguments and its error output"

	<gtExample>
	<return: #GtLMcpServerToolCallErrorRecord>
	| record |
	record := GtLMcpServerExamples new serverWithToolSignallingErrorSynchronously
			errorsSnapshot last.
	self assert: record toolMessage output isGtLlmErrorResult.
	self
		assert: ((record gtToolArgumentsFor: GtPhlowEmptyView new) isKindOf: GtPhlowEmptyView)
				not.
	self
		assert: ((record gtToolOutputFor: GtPhlowEmptyView new) isKindOf: GtPhlowEmptyView) not.
	^ record
]

{ #category : #examples }
GtLMcpServerToolCallErrorRecordExamples >> recordWithoutJsonRpcAndToolMessage [
	"A record without exception, JSON-RPC and tool message answers defaults and empty views"

	<gtExample>
	<return: #GtLMcpServerToolCallErrorRecord>
	| record |
	record := GtLMcpServerToolCallErrorRecord
			forFrozenException: nil
			jsonRpc: nil
			toolMessage: nil.
	self assert: record toolName isNil.
	self assert: record rpcMethodDescription equals: 'tools/call'.
	self assert: record errorReason equals: ''.
	self
		assert: ((record gtToolArgumentsFor: GtPhlowEmptyView new) isKindOf: GtPhlowEmptyView).
	self
		assert: ((record gtToolOutputFor: GtPhlowEmptyView new) isKindOf: GtPhlowEmptyView).
	^ record
]

{ #category : #examples }
GtLMcpServerToolCallErrorRecordExamples >> toolCallJsonRpc [
	<gtExample>
	^ GtLMcpJsonRpc
		on: {'jsonrpc' -> '2.0'.
				'id' -> 1.
				'method' -> 'tools/call'.
				'params' -> {'name' -> 'Tool'} asDictionary} asDictionary
]
