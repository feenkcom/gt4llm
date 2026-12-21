"
I am the reason of an object stored by an example tool: the example that answered it, as a {{gtClass:GtLExampleReference}}.
"
Class {
	#name : #GtLStoredObjectExampleMethodReason,
	#superclass : #GtLStoredObjectToolBasedReason,
	#instVars : [
		'exampleReference'
	],
	#category : #'Gt4LlmCore-Object Storage'
}

{ #category : #'instance creation' }
GtLStoredObjectExampleMethodReason class >> toolCall: aToolCall exampleReference: anExampleReference [
	^ (self toolCall: aToolCall)
		exampleReference: anExampleReference;
		yourself
]

{ #category : #printing }
GtLStoredObjectExampleMethodReason >> asReasonString [
	^ self exampleName
]

{ #category : #testing }
GtLStoredObjectExampleMethodReason >> canReplayProvenance [
	^ true
]

{ #category : #accessing }
GtLStoredObjectExampleMethodReason >> code [
	^ String
		streamContents: [ :stream | 
			stream nextPutAll: exampleReference methodClassName.
			exampleReference isClassSide ifFalse: [ stream nextPutAll: ' new' ].
			stream
				space;
				nextPutAll: exampleReference methodName ]
]

{ #category : #accessing }
GtLStoredObjectExampleMethodReason >> exampleName [
	^ self exampleReference ifNil: [ '' ] ifNotNil: [ :anExample | anExample signatureString ]
]

{ #category : #accessing }
GtLStoredObjectExampleMethodReason >> exampleReference [
	^ exampleReference
]

{ #category : #accessing }
GtLStoredObjectExampleMethodReason >> exampleReference: anExampleReference [
	exampleReference := anExampleReference
]

{ #category : #accessing }
GtLStoredObjectExampleMethodReason >> reasonKind [
	^ 'example'
]
