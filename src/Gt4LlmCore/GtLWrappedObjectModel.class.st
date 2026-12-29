Class {
	#name : #GtLWrappedObjectModel,
	#superclass : #GtLWrappedModel,
	#instVars : [
		'packageDependencyChanges'
	],
	#category : #'Gt4LlmCore-Core'
}

{ #category : #visiting }
GtLWrappedObjectModel >> acceptVisitor: aVisitor [

	aVisitor visitWrappedObjectModel: self
]

{ #category : #accessing }
GtLWrappedObjectModel >> addContentOneLineSummaryTo: aWriteStream [
	| aString |
	aString := [ model printString ]
		on: Error
		do: [ :e | e return: model className ].
	aWriteStream
		nextPutAll: 'Object: ';
		nextPutAll: aString asString
]

{ #category : #adding }
GtLWrappedObjectModel >> addPromptTextTo: aStream [
	model addPromptTextOfWrappedModel: self to: aStream
]

{ #category : #testing }
GtLWrappedObjectModel >> isGtLlmErrorResult [
	^ self model isGtLlmErrorDomainObject
]

{ #category : #views }
GtLWrappedObjectModel >> llmModelDataViewsFor: aDataView [
	<gtLlmDataView>
	
	^aDataView forwardObject 
		object: [ self targetObject]
]

{ #category : #accessing }
GtLWrappedObjectModel >> packageDependencyChanges [
	^ packageDependencyChanges
]

{ #category : #accessing }
GtLWrappedObjectModel >> packageDependencyChanges: aRecord [
	packageDependencyChanges := aRecord
]

{ #category : #printing }
GtLWrappedObjectModel >> printOn: aStream [
	aStream 
		<< 'Wrapped Object: ';
		print: model
]

{ #category : #serialization }
GtLWrappedObjectModel >> serializeForMCPResponseOutput [
	<gsCode: '	"Serialize domain models without the Pharo data-view collector."
	^ {NeoJSONObject new
		at: ''type'' put: ''text'';
		at: ''text'' put: ((self model respondsTo: #llmJsonObject)
			ifTrue: [ NeoJSONWriter toString: self model llmJsonObject ]
			ifFalse: [ (GtMagritteJSONDataExporter forObject: self model) exportObjectAsJsonString ]);
		yourself}'>
	^ super serializeForMCPResponseOutput
]

{ #category : #serialization }
GtLWrappedObjectModel >> serializeForMCPResponseOutputUsing: aDataBlockVisitor [
	<gsCode: '	"GemStone serializes compact JSON anyway (see #serializeForMCPResponseOutput)"
	^ self serializeForMCPResponseOutput'>
	^ super serializeForMCPResponseOutputUsing: aDataBlockVisitor
]

{ #category : #accessing }
GtLWrappedObjectModel >> targetObject [
	^ self model
]
