Class {
	#name : #GtLFunctionToolCall,
	#superclass : #GtLEntity,
	#instVars : [
		'id',
		'arguments',
		'name',
		'tool',
		'result',
		'runtimeValues',
		'rawArguments',
		'executionDetails'
	],
	#category : #'Gt4LlmCore-Core'
}

{ #category : #accessing }
GtLFunctionToolCall class >> leJsonV4Name [

	^ #gtLFunctionToolCall
]

{ #category : #serialization }
GtLFunctionToolCall class >> serializationProperties [
	^ {#id -> #id.
		#function -> #function}
]

{ #category : #accessing }
GtLFunctionToolCall >> anyArgument [
	^ self arguments anyOne
]

{ #category : #accessing }
GtLFunctionToolCall >> arguments [
	arguments ifNil: [
			rawArguments ifNotNil: [
				(rawArguments isKindOf: String)
					ifTrue: [ arguments := STONJSON fromString: rawArguments ]
					ifFalse: [ arguments := rawArguments ] ] ].
	^ arguments
]

{ #category : #accessing }
GtLFunctionToolCall >> arguments: anObject [
	arguments := anObject.
]

{ #category : #printing }
GtLFunctionToolCall >> argumentsDisplayString [
	^ ', ' join: (self arguments values collect: #gtDisplayString)
]

{ #category : #accessing }
GtLFunctionToolCall >> at: aString putRuntimeValue: anObject [
	^ runtimeValues at: aString put: anObject
]

{ #category : #accessing }
GtLFunctionToolCall >> description [
	^ tool ifNotNil: [ :aTool | aTool description ] ifNil: [ '' ]
]

{ #category : #accessing }
GtLFunctionToolCall >> executionDetails: anExecutionDetailsObject [
	executionDetails := anExecutionDetailsObject
]

{ #category : #accessing }
GtLFunctionToolCall >> executionDurationWithoutGc [
	^ executionDetails durationWithoutGc
]

{ #category : #accessing }
GtLFunctionToolCall >> executionEndTime [
	^ executionDetails endTime
]

{ #category : #accessing }
GtLFunctionToolCall >> executionStartTime [
	^ executionDetails startTime
]

{ #category : #accessing }
GtLFunctionToolCall >> function [
	^ {'name' -> name.
		'arguments' -> (STONJSON toString: arguments)} asDictionary
]

{ #category : #accessing }
GtLFunctionToolCall >> function: aDict [
	name := aDict at: 'name'.
	arguments := aDict at: 'arguments'.

	(arguments isKindOf: String)
		ifTrue: [ arguments := STONJSON fromString: arguments ]
]

{ #category : #accessing }
GtLFunctionToolCall >> gcExecutionDuration [
	^ executionDetails gcDuration
]

{ #category : #views }
GtLFunctionToolCall >> gtActionForResultFor: anAction [
	<gtAction>
	^ anAction button
		icon: (GtPhlowGlamorousVectorIconNameStencil new
				iconName: #inspect);
		label: 'Result';
		tooltip: 'Spawn the result object';
		action: [ :button | 
			button phlow spawnObject: result ]
]

{ #category : #views }
GtLFunctionToolCall >> gtActionForToolFor: anAction [
	<gtAction>
	^ anAction button
		icon: (GtPhlowGlamorousVectorIconNameStencil new
				iconName: #inspect);
		label: 'Tool';
		tooltip: 'Spawn the tool object';
		action: [ :button | 
			button phlow spawnObject: tool ]
]

{ #category : #'gt - extensions' }
GtLFunctionToolCall >> gtArgumentsFor: aView [
	<gtView>
	
	arguments ifNil: [ ^ aView empty ].
	
	^ aView forward
		title: 'Arguments';
		priority: 9;
		object: [ self arguments ];
		view: #gtTreeFor:
]

{ #category : #views }
GtLFunctionToolCall >> gtDebugActionFor: anAction [
	<gtAction>
	^ anAction button
		icon: (GtPhlowGlamorousVectorIconNameStencil new
				iconName: #debug);
		debugBlock: [ 
			| newCall |
			newCall := self class new.
			newCall 
				name: self name;
				rawArguments:  self rawArguments.
			self tool performToolCall: newCall	];
		tooltip: 'Debug a new tool call'
]

{ #category : #printing }
GtLFunctionToolCall >> gtDisplayOn: aStream [
	self name ifNil: [ ^ super gtDisplayOn: aStream ].
	aStream
		nextPutAll: self name;
		nextPut: $(;
		nextPutAll: (self argumentsDisplayString);
		nextPut: $)
]

{ #category : #'gt - extensions' }
GtLFunctionToolCall >> gtInspectorTargetModels [
	| collection |
	collection := {result}.
	^ (result respondsTo: #gtInspectorTargetModels)
		ifTrue: [ collection , result gtInspectorTargetModels ]
		ifFalse: [ collection ]
]

{ #category : #'gt - extensions' }
GtLFunctionToolCall >> gtViewsInContext: aPhlowContext [
	| collectedViews |
	collectedViews := Array
			streamContents: [ :aStream | 
				aStream nextPutAll: (super gtViewsInContext: aPhlowContext).
				self gtInspectorTargetModels
					do: [ :eachTargetModel | 
						aStream
							nextPutAll: (GtPhlowViewsCollector new
									fromObject: eachTargetModel;
									pragmaNames: GtLSettings messageViewPragmaNames;
									collect) ] ].

	GtPhlowUtility sortByPriority: collectedViews.

	^ collectedViews
]

{ #category : #printing }
GtLFunctionToolCall >> humanReadable [
	^ self name , ' ('
		, (', '
				join: (self arguments associations
						collect: [ :anArgument | anArgument key , ': ' , anArgument value asString])), ')'
]

{ #category : #accessing }
GtLFunctionToolCall >> id [
	^ id
]

{ #category : #accessing }
GtLFunctionToolCall >> id: anObject [
	id := anObject
]

{ #category : #initialization }
GtLFunctionToolCall >> initialize [
	super initialize.
	
	runtimeValues := Dictionary new.
	executionDetails := GtLFunctionToolCallExecutionDetails new.
]

{ #category : #testing }
GtLFunctionToolCall >> isFinished [
	^ result notNil
]

{ #category : #execution }
GtLFunctionToolCall >> markAsStartedByTool: aTool [
	self performedByTool: aTool.
	self updateExecutionDetailsAtStart.
	(GtLCodeChangesToolCallsSummarizer new isCodeChangeToolCall: self)
		ifTrue: [ [ self
				at: #packageDependencyChanges
				putRuntimeValue: (GtLPackageDependencyChanges forToolCall: self) ]
				on: Error
				do: [ :anError |
					GtSystemUtility reportCatchedException: anError named: 'Package dependencies'.
					anError return: nil ] ]
]

{ #category : #accessing }
GtLFunctionToolCall >> name [
	^ name
]

{ #category : #accessing }
GtLFunctionToolCall >> name: anObject [
	name := anObject
]

{ #category : #accessing }
GtLFunctionToolCall >> packageDependencyChanges [
	^ self
		runtimeValueAt: #packageDependencyChanges
		ifAbsent: [ result
				ifNotNil: [ :aResult | 
					(aResult respondsTo: #packageDependencyChanges)
						ifTrue: [ aResult packageDependencyChanges ]
						ifFalse: [ nil ] ] ]
]

{ #category : #actions }
GtLFunctionToolCall >> performedByTool: aTool [
	tool := aTool.
	self name: aTool name.
]

{ #category : #printing }
GtLFunctionToolCall >> printOn: aStream [
	super printOn: aStream.

	self name ifNil: [ ^ self ].

	aStream
		nextPut: $(;
		nextPutAll: self name;
		nextPut: $)
]

{ #category : #accessing }
GtLFunctionToolCall >> rawArguments [
	^ rawArguments
]

{ #category : #accessing }
GtLFunctionToolCall >> rawArguments: aStringOrDictionary [
	rawArguments := aStringOrDictionary
]

{ #category : #accessing }
GtLFunctionToolCall >> rawArgumentsJsonObject [
	^ (rawArguments isKindOf: String)
				ifTrue: [ NeoJSONReader fromString:  rawArguments ]
				ifFalse: [ rawArguments  ] 
]

{ #category : #accessing }
GtLFunctionToolCall >> rawArgumentsJsonString [
	^ (rawArguments isKindOf: String)
				ifTrue: [ rawArguments ]
				ifFalse: [  NeoJSONWriter toStringPretty: rawArguments ] 
]

{ #category : #accessing }
GtLFunctionToolCall >> responseInputForAnthropicMessagesAPI [
	^ {
		'content' ->{{
			'type' -> 'tool_use'.
			'id' -> self id.
			'name' -> self name.
			'input' ->  self rawArguments} asDictionary}.
		'role' -> 'assistant' } asDictionary 
	
]

{ #category : #accessing }
GtLFunctionToolCall >> responseInputForOpenAIResponsesAPI [
	^ {'type' -> 'function_call'.
		'call_id' -> self id.
		'name' -> self name.
		'arguments' -> self rawArgumentsJsonString} asDictionary
]

{ #category : #accessing }
GtLFunctionToolCall >> result [
	^ result
]

{ #category : #accessing }
GtLFunctionToolCall >> result: aToolResult [
	result := aToolResult
]

{ #category : #accessing }
GtLFunctionToolCall >> runtimeValueAt: aKey ifAbsent: aBlock [
	^ runtimeValues at: aKey ifAbsent: aBlock
]

{ #category : #accessing }
GtLFunctionToolCall >> tool [
	^ tool
]

{ #category : #accessing }
GtLFunctionToolCall >> totalExecutionDuration [
	^ executionDetails 
			ifNil: [ nil ] 
			ifNotNil: [ :anExecutionDetails |
				anExecutionDetails durationWithGc ]
]

{ #category : #updating }
GtLFunctionToolCall >> updateExecutionDetailsAtStart [
	executionDetails updateExecutionStarted
]

{ #category : #updating }
GtLFunctionToolCall >> updateExecutionDetailsAtTermination [
	executionDetails updateExecutionTerminated
]

{ #category : #execution }
GtLFunctionToolCall >> updateResult: aToolResult [
	| capture |
	capture := self runtimeValueAt: #packageDependencyChanges ifAbsent: [ nil ].
	result := aToolResult.
	capture
		ifNotNil: [ [ capture complete.
			(aToolResult respondsTo: #packageDependencyChanges:)
				ifTrue: [ aToolResult packageDependencyChanges: capture ] ]
				on: Error
				do: [ :anError | nil ] ].
	runtimeValues removeKey: #packageDependencyChanges ifAbsent: [  ].
	self updateExecutionDetailsAtTermination
]
