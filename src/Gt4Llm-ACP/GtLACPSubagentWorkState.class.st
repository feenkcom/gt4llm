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
