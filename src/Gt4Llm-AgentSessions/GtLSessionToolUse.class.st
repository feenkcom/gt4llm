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

{ #category : #accessing }
GtLSessionToolUse >> inputSummary [
	"What the tool was asked, in one line: the command, path, pattern, url, query, code, description or prompt of its input (a command given as a list of words, as Codex gives a shell's, joined by spaces); else, as for an MCP tool's arguments, its only argument when it is a text; else every argument as a short key: value part by key (shortTextOf:), never the raw JSON."

	input isDictionary
		ifFalse: [ ^ input ifNil: [ '' ] ifNotNil: [ :anInput | anInput asString ] ].
	#('command' 'file_path' 'path' 'pattern' 'url' 'query' 'code' 'description' 'prompt')
		detect: [ :each | self isTextOrWords: (input at: each ifAbsent: [ nil ]) ]
		ifFound: [ :aKey | ^ self textOf: (input at: aKey) ].
	(input size = 1 and: [ input anyOne isString ]) ifTrue: [ ^ input anyOne ].
	^ GtLSessionEntry cut: (self partsTextOf: input) to: 80
]

{ #category : #private }
GtLSessionToolUse >> isTextOrWords: anObject [
	anObject isString ifTrue: [ ^ true ].
	^ anObject isArray
		and: [ anObject notEmpty and: [ anObject allSatisfy: [ :each | each isString ] ] ]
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
GtLSessionToolUse >> partsTextOf: aDictionary [
	"The arguments of aDictionary as key: value parts by key, each value as shortTextOf: says it."

	^ ', '
		join: ((aDictionary keys asSortedCollection: [ :a :b | a asString <= b asString ])
				collect: [ :aKey | aKey asString , ': ' , (self shortTextOf: (aDictionary at: aKey)) ])
]

{ #category : #accessing }
GtLSessionToolUse >> shortTextOf: aValue [
	"A value of an argument in a few characters, by what it holds: a text as it is, a list as its items in brackets, a dictionary as its key: value parts in braces, anything else printed; cut with … past 40 characters."

	| aText |
	aText := aValue isString
			ifTrue: [ aValue ]
			ifFalse: [ aValue isDictionary
					ifTrue: [ '{' , (self partsTextOf: aValue) , '}' ]
					ifFalse: [ aValue isCollection
							ifTrue: [ '['
									, (', ' join: (aValue asArray collect: [ :each | self shortTextOf: each ]))
									, ']' ]
							ifFalse: [ aValue printString ] ] ].
	^ GtLSessionEntry cut: aText to: 40
]

{ #category : #accessing }
GtLSessionToolUse >> summary [
	"The tool and what it was asked (inputSummary)."

	^ (name ifNil: [ '?' ] ifNotNil: [ :aName | aName asString ]) , ' '
		, self inputSummary
]

{ #category : #private }
GtLSessionToolUse >> textOf: aTextOrWords [
	aTextOrWords isString ifTrue: [ ^ aTextOrWords ].
	^ ' ' join: aTextOrWords
]

{ #category : #accessing }
GtLSessionToolUse >> toolUseId [
	^ toolUseId
]

{ #category : #accessing }
GtLSessionToolUse >> toolUseId: anObject [
	toolUseId := anObject
]
