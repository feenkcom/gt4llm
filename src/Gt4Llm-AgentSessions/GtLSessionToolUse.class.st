"
I am a tool call the agent made: its id, the tool's name and its input.

The {{gtClass:GtLSessionToolResult}} with my {{gtMethod:GtLSessionToolUse>>#toolUseId}} is my result, and a {{gtClass:GtLSessionSubagentLink}} with it says that I started a sub-agent. How Codex's MCP calls and command executions are named is a rule of {{gtClass:GtLCodexDecoder}}. {{gtMethod:GtLSessionToolUse>>#summary}} gives the tool and the gist of its input (its command, path, pattern, url, query, description or prompt).
"
Class {
	#name : #GtLSessionToolUse,
	#superclass : #GtLSessionEntry,
	#instVars : [
		'toolUseId',
		'name',
		'input',
		'messageId'
	],
	#category : #'Gt4Llm-AgentSessions-Entries'
}

{ #category : #visiting }
GtLSessionToolUse >> accept: aVisitor [
	^ self dispatchTo: aVisitor selector: #visitToolUse:
]

{ #category : #views }
GtLSessionToolUse >> gtInputFor: aView [
	<gtView>
	| anEditor |
	input ifNil: [ ^ aView empty ].
	anEditor := aView textEditor
			title: 'Input';
			priority: 1;
			question: 'With which input did the agent call this tool?';
			aptitude: BrGlamorousCodeEditorAptitude;
			text: [ self viewTextOf: input ].
	input isString ifFalse: [ anEditor styler: JSONParser gtStyler ].
	^ anEditor
]

{ #category : #testing }
GtLSessionToolUse >> holdsConversation [
	^ true
]

{ #category : #accessing }
GtLSessionToolUse >> input [
	^ input
]

{ #category : #accessing }
GtLSessionToolUse >> input: anObject [
	input := anObject
]

{ #category : #testing }
GtLSessionToolUse >> isToolUse [
	^ true
]

{ #category : #accessing }
GtLSessionToolUse >> messageId [
	^ messageId
]

{ #category : #accessing }
GtLSessionToolUse >> messageId: anObject [
	messageId := anObject
]

{ #category : #accessing }
GtLSessionToolUse >> name [
	^ name
]

{ #category : #accessing }
GtLSessionToolUse >> name: anObject [
	name := anObject
]

{ #category : #accessing }
GtLSessionToolUse >> summary [
	"The tool and what it was asked: the command, path, pattern, url, query, description or prompt of its input, else the input as JSON."

	| aText |
	aText := input isDictionary
			ifTrue: [ #('command' 'file_path' 'path' 'pattern' 'url' 'query' 'description' 'prompt')
					detect: [ :each | (input at: each ifAbsent: [ nil ]) isString ]
					ifFound: [ :aKey | input at: aKey ]
					ifNone: [ [ STONJSON toString: input ]
							on: Error
							do: [ :anError | input printString ] ] ]
			ifFalse: [ input ifNil: [ '' ] ifNotNil: [ :anInput | anInput asString ] ].
	^ (name ifNil: [ '?' ] ifNotNil: [ :aName | aName asString ]) , ' ' , aText
]

{ #category : #accessing }
GtLSessionToolUse >> toolUseId [
	^ toolUseId
]

{ #category : #accessing }
GtLSessionToolUse >> toolUseId: anObject [
	toolUseId := anObject
]
