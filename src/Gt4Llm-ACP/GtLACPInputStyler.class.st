"
Styles the leading ACP invocation.
"
Class {
	#name : #GtLACPInputStyler,
	#superclass : #BlTextStyler,
	#instVars : [
		'completionStrategy'
	],
	#category : #'Gt4Llm-ACP-UI'
}

{ #category : #accessing }
GtLACPInputStyler >> completionStrategy [
	^ completionStrategy
]

{ #category : #styling }
GtLACPInputStyler >> privateStyle: aText [
	| token command |
	token := completionStrategy commandTokenIn: aText.
	token ifEmpty: [ ^ aText ].
	command := completionStrategy commandFor: aText.
	command ifNotNil: [ (aText from: 1 to: token size) bold ].
	^ aText
]

{ #category : #accessing }
GtLACPInputStyler >> session: aSession [
	completionStrategy := GtLACPInputCompletionStrategy new session: aSession
]
