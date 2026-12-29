"
I am a plugin for the examples of {{gtClass:GtLMcpServerPluginExamples}}: I record the hooks the server calls ({{gtMethod:GtLMcpServerExampleRecordingPlugin>>#events}}), answer the response given to {{gtMethod:GtLMcpServerExampleRecordingPlugin>>#response:}} for every request when it is set, add an experimental capability and a text block to tool call contents, and fail in the hooks named in {{gtMethod:GtLMcpServerExampleRecordingPlugin>>#failOn:}}.
"
Class {
	#name : #GtLMcpServerExampleRecordingPlugin,
	#superclass : #GtLMcpServerPlugin,
	#instVars : [
		'events',
		'failingHooks',
		'response'
	],
	#category : #'Gt4LlmCore-Mcp'
}

{ #category : #hooks }
GtLMcpServerExampleRecordingPlugin >> addCapabilitiesTo: aCapabilitiesDictionary [
	self record: #addCapabilitiesTo:.
	(aCapabilitiesDictionary at: 'experimental' ifAbsentPut: [ Dictionary new ])
		at: 'examplePlugin'
		put: Dictionary new
]

{ #category : #hooks }
GtLMcpServerExampleRecordingPlugin >> attachTo: anMcpServer [
	self record: #attachTo:
]

{ #category : #hooks }
GtLMcpServerExampleRecordingPlugin >> detachFrom: anMcpServer [
	self record: #detachFrom:
]

{ #category : #accessing }
GtLMcpServerExampleRecordingPlugin >> events [
	"The hooks the server called, in order"

	^ events
]

{ #category : #accessing }
GtLMcpServerExampleRecordingPlugin >> failOn: aCollectionOfSelectors [
	"Fail in the hooks with these selectors"

	failingHooks := aCollectionOfSelectors
]

{ #category : #initialization }
GtLMcpServerExampleRecordingPlugin >> initialize [
	super initialize.
	events := OrderedCollection new.
	failingHooks := #()
]

{ #category : #private }
GtLMcpServerExampleRecordingPlugin >> record: aSelector [
	events add: aSelector.
	(failingHooks includes: aSelector)
		ifTrue: [ self error: 'The example plugin fails in ' , aSelector ]
]

{ #category : #accessing }
GtLMcpServerExampleRecordingPlugin >> response: aZnResponseOrNil [
	"The response I answer for every request; nil to handle no request"

	response := aZnResponseOrNil
]

{ #category : #hooks }
GtLMcpServerExampleRecordingPlugin >> responseForRequest: aZnRequest server: anMcpServer [
	self record: #responseForRequest:server:.
	^ response
]

{ #category : #hooks }
GtLMcpServerExampleRecordingPlugin >> serverStopped: anMcpServer [
	self record: #serverStopped:
]

{ #category : #hooks }
GtLMcpServerExampleRecordingPlugin >> toolCallContent: aContentCollection ofToolMessage: aToolMessage [
	self record: #toolCallContent:ofToolMessage:.
	^ aContentCollection asArray
		copyWith: {'type' -> 'text'.
				'text' -> 'example plugin'} asDictionary
]
