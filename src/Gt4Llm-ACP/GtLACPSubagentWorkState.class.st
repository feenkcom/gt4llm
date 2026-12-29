"
I am the work state of a subagent as its parent session reports it in a subagent update, with the reported name. {{gtMethod:GtLACPSubagentWorkState class>>#fromSnapshot:}} chooses my subclass: running and requires_action are active, idle is idle with its stop reason, a missing or unknown state is observing; any other name stays with me. {{gtMethod:GtLACPSubagentWorkState>>#applyTo:}} brings the child session and its current turn in line with the state; I change nothing. {{gtMethod:GtLACPSubagent>>#workState}} answers closed or disconnected instead when the child session is closed or its connection is not ready.
"
Class {
	#name : #GtLACPSubagentWorkState,
	#superclass : #GtLACPObject,
	#instVars : [
		'name'
	],
	#category : #'Gt4Llm-ACP-Subagent states'
}

{ #category : #'instance creation' }
GtLACPSubagentWorkState class >> fromSnapshot: aSnapshot [
	| stateName |
	aSnapshot ifNil: [ ^ GtLACPSubagentObservingWorkState named: #unconfirmed ].
	stateName := (aSnapshot at: 'state' ifAbsent: [ 'unknown' ]) asSymbol.
	(#(#running #requires_action) includes: stateName)
		ifTrue: [ ^ GtLACPSubagentActiveWorkState named: stateName ].
	stateName = #idle
		ifTrue: [ ^ GtLACPSubagentIdleWorkState new
				stopReason: (aSnapshot at: 'stopReason' ifAbsent: [ nil ]);
				yourself ].
	stateName = #unknown
		ifTrue: [ ^ GtLACPSubagentObservingWorkState named: stateName ].
	^ self named: stateName
]

{ #category : #'instance creation' }
GtLACPSubagentWorkState class >> named: aSymbol [
	^ self new
		name: aSymbol;
		yourself
]

{ #category : #updating }
GtLACPSubagentWorkState >> applyTo: aSession [
	^ self
]

{ #category : #printing }
GtLACPSubagentWorkState >> asString [
	^ self name asString
]

{ #category : #testing }
GtLACPSubagentWorkState >> isActive [
	^ false
]

{ #category : #accessing }
GtLACPSubagentWorkState >> name [
	^ name
]

{ #category : #accessing }
GtLACPSubagentWorkState >> name: aSymbol [
	name := aSymbol
]

{ #category : #printing }
GtLACPSubagentWorkState >> printOn: aStream [
	aStream nextPutAll: self asString
]
