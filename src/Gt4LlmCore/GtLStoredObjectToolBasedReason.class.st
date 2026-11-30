"
Abstract superclass for stored object reasons that derive their information from a function tool call.
"
Class {
	#name : #GtLStoredObjectToolBasedReason,
	#superclass : #GtLStoredObjectReason,
	#instVars : [
		'toolCall'
	],
	#category : #'Gt4LlmCore-Object Storage'
}

{ #category : #'instance creation' }
GtLStoredObjectToolBasedReason class >> toolCall: aToolCall [
	^ self new toolCall: aToolCall; yourself
]

{ #category : #printing }
GtLStoredObjectToolBasedReason >> asReasonString [
	"The tool and its arguments, for a tool without a reason of its own"

	| aStream anArguments |
	aStream := WriteStream on: String new.
	aStream nextPutAll: (self toolCall name ifNil: [ self toolCall tool name ]) asString.
	anArguments := self toolCall arguments.
	(anArguments keys asSortedCollection: [ :a :b | a asString <= b asString ])
		do: [ :aKey | 
			aStream
				space;
				nextPutAll: aKey asString;
				nextPut: $=;
				nextPutAll: (anArguments at: aKey) asString ].
	^ aStream contents
]

{ #category : #provenance }
GtLStoredObjectToolBasedReason >> provenanceBindings [
	^ #()
]

{ #category : #provenance }
GtLStoredObjectToolBasedReason >> provenanceToolCall [
	^ self toolCall
]

{ #category : #accessing }
GtLStoredObjectToolBasedReason >> toolCall [
	^ toolCall
]

{ #category : #accessing }
GtLStoredObjectToolBasedReason >> toolCall: aToolCall [
	toolCall := aToolCall
]
