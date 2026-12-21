"
Abstract explicit reason for why an object was stored in GtLObjectStorage.

Each reason class answers its {{gtMethod:GtLStoredObjectReason>>#reasonKind}}, which listObjectStorage lists and filters: evaluation ({{gtClass:GtLStoredObjectCodeExecutionReason}}), example ({{gtClass:GtLStoredObjectExampleMethodReason}}), refactoring ({{gtClass:GtLStoredObjectRefactoringReason}}), pagination ({{gtClass:GtLStoredObjectIteratorReason}}), and other by default. A new kind of reason answers its own kind and adds it to {{gtMethod:GtLSearchStoredObjectReasonKindFilter class>>#reasonKinds}}.
"
Class {
	#name : #GtLStoredObjectReason,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Object Storage'
}

{ #category : #printing }
GtLStoredObjectReason >> asReasonString [
	^ self subclassResponsibility
]

{ #category : #testing }
GtLStoredObjectReason >> canReplayProvenance [
	^ false
]

{ #category : #printing }
GtLStoredObjectReason >> gtDisplayOn: aStream [
	aStream nextPutAll: self asReasonString
]

{ #category : #'gt extensions' }
GtLStoredObjectReason >> gtInspectorTargetModels [
	^ #()
]

{ #category : #'gt extensions' }
GtLStoredObjectReason >> gtViewsInContext: aPhlowContext [
	| collectedViews |
	collectedViews := Array
		streamContents: [ :aStream |
			aStream nextPutAll: (super gtViewsInContext: aPhlowContext).
			self gtInspectorTargetModels do: [ :eachTargetModel |
				aStream nextPutAll: (GtPhlowViewsCollector new
					fromObject: eachTargetModel;
					pragmaNames: GtLSettings messageViewPragmaNames;
					context: aPhlowContext;
					collect) ] ].

	GtPhlowUtility sortByPriority: collectedViews.

	^ collectedViews
]

{ #category : #printing }
GtLStoredObjectReason >> printOn: aStream [
	super printOn: aStream.
	aStream << ' (' << self asReasonString << ')'
]

{ #category : #provenance }
GtLStoredObjectReason >> provenanceToolCall [
	^ nil
]

{ #category : #accessing }
GtLStoredObjectReason >> reasonKind [
	"What kind of reason I am, as listObjectStorage lists and filters it; see GtLSearchStoredObjectReasonKindFilter class>>#reasonKinds"

	^ 'other'
]
