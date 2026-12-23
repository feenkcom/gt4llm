Class {
	#name : #GtLWrappedModel,
	#superclass : #Object,
	#instVars : [
		'name',
		'model',
		'cachedMainDataView'
	],
	#category : #'Gt4LlmCore-Core'
}

{ #category : #visiting }
GtLWrappedModel >> acceptVisitor: aVisitor [

	aVisitor visitWrappedModel: self
]

{ #category : #adding }
GtLWrappedModel >> addContentOneLineSummaryTo: aStringStream [
	self subclassResponsibility
]

{ #category : #adding }
GtLWrappedModel >> addInstructionsTo: aMessageInstructions [

]

{ #category : #adding }
GtLWrappedModel >> addPromptTextTo: aStream [
	"Add my content as the user wrote it; by default, my one-line summary"

	self addContentOneLineSummaryTo: aStream
]

{ #category : #serialization }
GtLWrappedModel >> computeMainDataView [
	^(self llmDataViewsFor: GtLDataView new)
		dataKey: self name
]

{ #category : #adding }
GtLWrappedModel >> contentOneLineMultiLabelSummaryWith: aBuilder [
	aBuilder newTextFromStringStream: [ :aWriteStream | 
		self addContentOneLineSummaryTo: aWriteStream ]
]

{ #category : #accessing }
GtLWrappedModel >> description [
	^ model gtDisplayString
]

{ #category : #views }
GtLWrappedModel >> gtExportedJsonFor: aView [
	<gtView>
	^ aView forward
		title: 'JSON string';
		priority: 12;
		object: [ self mainDataView serializeToLlmPrimiteData ];
		view: #gtViewCondensedJsonStringFor:;
		actionButtonIcon: (GtPhlowGlamorousVectorIconNameStencil new
				iconName: #inspect)
			label: 'JSON'
			tooltip: 'Inspect JSON Object'
			action: [ :aButton | aButton phlow 
				spawnObject: self mainDataView 
					serializeToLlmPrimiteData llmJsonData asGtJson ]
]

{ #category : #'gt - inspector' }
GtLWrappedModel >> gtInspectorTargetModels [
	^ {self . model}
]

{ #category : #views }
GtLWrappedModel >> gtSpawnDataBlockFor: anAction [
	<gtAction>
	^ anAction button
		icon: (GtPhlowGlamorousVectorIconNameStencil new
				iconName: #inspect);
		label: 'Block';
		tooltip: 'Spawn the data block';
		action: [ :button | button phlow spawnObject: self mainDataView ]
]

{ #category : #views }
GtLWrappedModel >> gtSpawnDataViewFor: anAction [
	<gtAction>
	^ anAction button
		icon: (GtPhlowGlamorousVectorIconNameStencil new
				iconName: #inspect);
		label: 'Data';
		tooltip: 'Spawn the data view';
		action: [ :button | button phlow spawnObject: self mainDataView ]
]

{ #category : #views }
GtLWrappedModel >> gtSpawnModelFor: anAction [
	<gtAction>
	^ anAction button
		icon: (GtPhlowGlamorousVectorIconNameStencil new
				iconName: #inspect);
		label: 'Model';
		tooltip: 'Spawn the model';
		action: [ :button | button phlow spawnObject: model ]
]

{ #category : #'gt - inspector' }
GtLWrappedModel >> gtViewContentDictionaryFor: aView [
	<gtView>
	^ aView forward
			title: 'Result data';
			priority: 11;
			object: [ 
				self mainDataView serializeToLlmPrimiteData ];
			view: #gtViewCondensedJsonDataFor:
]

{ #category : #views }
GtLWrappedModel >> gtViewLlmSerializationJSONFor: aView [
	<gtView>
	^ aView forward
		title: 'LLM JSON';
		priority: 40;
		object: [ self mainDataView serializeToLlmPrimiteData ];
		view: #gtViewSerializationJSONFor:
]

{ #category : #ui }
GtLWrappedModel >> gtViewsInContext: aPhlowContext [
	| collectedViews |
	collectedViews := Array
			streamContents: [ :aStream | 
				aStream nextPutAll: (super gtViewsInContext: aPhlowContext).
				model
					ifNotNil: [ :aModel | 
						aStream
							nextPutAll: (GtPhlowViewsCollector new
									fromObject: aModel;
									pragmaNames: GtLSettings messageViewPragmaNames;
									collect) ] ].

	GtPhlowUtility sortByPriority: collectedViews.

	^ collectedViews
]

{ #category : #testing }
GtLWrappedModel >> hasInstructions [

	^ false
]

{ #category : #testing }
GtLWrappedModel >> isGtLlmErrorResult [
	"Return true if I wrap the failure of a tool call (see #isGtLlmErrorDomainObject): an MCP server answers it with isError true"

	^ false
]

{ #category : #serialization }
GtLWrappedModel >> llmModelDataViewsFor: aDataView [
	self subclassResponsibility
]

{ #category : #serialization }
GtLWrappedModel >> mainDataView [
	^cachedMainDataView ifNil: [
		cachedMainDataView := self computeMainDataView ]
]

{ #category : #accessing }
GtLWrappedModel >> model [
	^ model
]

{ #category : #accessing }
GtLWrappedModel >> model: anObject [ 
	model := anObject
]

{ #category : #accessing }
GtLWrappedModel >> name [
	^ name
]

{ #category : #accessing }
GtLWrappedModel >> name: aString [ 
	name := aString 
]

{ #category : #serialization }
GtLWrappedModel >> serializeForMCPResponseOutput [
	^ self serializeToLlmPrimiteData  serializeForMCP
]

{ #category : #serialization }
GtLWrappedModel >> serializeForMCPResponseOutputUsing: aDataBlockVisitor [
	"My MCP content, built by aDataBlockVisitor from my primitive data (see GtLMcpServerCompactToolResultSerializer)"

	^ aDataBlockVisitor visitNode: self serializeToLlmPrimiteData
]

{ #category : #serialization }
GtLWrappedModel >> serializeToAnthropicResponseOutput [
	^ self serializeToLlmPrimiteData  serializeForAnthropic
]

{ #category : #serialization }
GtLWrappedModel >> serializeToLlmPrimiteData [
	^ self mainDataView  serializeToLlmPrimiteData
]

{ #category : #serialization }
GtLWrappedModel >> serializeToOllamaGenerateResponseOutput [
	^ self serializeToLlmPrimiteData  serializeForOllamaGenerate
]

{ #category : #serialization }
GtLWrappedModel >> serializeToOllamaOpenAiResponseOutput [
	^ self serializeToLlmPrimiteData  serializeForOllamaOpenAi
]

{ #category : #serialization }
GtLWrappedModel >> serializeToOpenAIResponseOutput [
	^ self serializeToLlmPrimiteData  serializeForOpenAI
]
