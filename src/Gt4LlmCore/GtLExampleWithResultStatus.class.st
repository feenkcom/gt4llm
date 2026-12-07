Class {
	#name : #GtLExampleWithResultStatus,
	#superclass : #GtLAbstractExampleResult,
	#category : #'Gt4LlmCore-Domain Objects'
}

{ #category : #'instance creation' }
GtLExampleWithResultStatus class >> exampleWithResult: aGtExampleWithResult objectId: anObjectIdOrNil [
	^ self new
		exampleWithResult: aGtExampleWithResult;
		objectId: anObjectIdOrNil;
		yourself
]

{ #category : #private }
GtLExampleWithResultStatus >> errorDetails [
	| anException |
	anException := self exampleWithResult returnValue.
	^ NeoJSONObject new
		at: 'errorMessage' put: anException description;
		at: 'errorClass' put: anException class name asString;
		yourself
]

{ #category : #'as yet unclassified' }
GtLExampleWithResultStatus >> gtCodeAndResultFor: aView [
	<gtView>
	<gtLlmView>
	^ aView explicit
		title: 'Example & result';
		priority: 1;
		stencil: [ | container |
			container := BrVerticalPane new.
			container matchParent
				addAptitude: (BrLayoutResizerAptitude new common: [ container children ]);
				background: container theme default backdropBackground;
				addChild: (( (GtPharoMethodCoder forExample: exampleWithResult) asExpandedOnlyElement vFitContentLimited )
						margin: (BlInsets all: 10);
						background: container theme default contentBackground;
						addAptitude: BrShadowAptitude;
						vFitContentLimited);
				addChild: ((exampleWithResult returnValue gtDefaultInspectorTool) asElement
						margin: (BlInsets all: 10);
						background: container theme default contentBackground;
						addAptitude: BrShadowAptitude;
						vFitContentLimited;
						hMatchParent) ]
]

{ #category : #printing }
GtLExampleWithResultStatus >> gtDisplayOn: stream [
	self exampleWithResult gtDisplayOn: stream
]

{ #category : #views }
GtLExampleWithResultStatus >> gtExampleSourceFor: aView [
	<gtView>
	^ aView forward
		title: 'Example source';
		priority: 20;
		object: [ exampleWithResult ];
		view: #gtSourceFor:
]

{ #category : #views }
GtLExampleWithResultStatus >> gtExampleWithResultFor: aView [
	<gtView>
	^ aView forward
		title: 'Example result';
		priority: 21;
		object: [ exampleWithResult ];
		view: #gtLiveFor:
]

{ #category : #testing }
GtLExampleWithResultStatus >> hasException [
	"A failure or an error: the result of the example is the exception"

	^ self exampleWithResult isError or: [ self exampleWithResult isFailure ]
]

{ #category : #serialization }
GtLExampleWithResultStatus >> llmJsonObject [
	<return: #NeoJSONObject>
	| data |
	data := self addExampleReferenceTo: NeoJSONObject new.
	data
		at: 'status' put: self statusText;
		at: 'objectId' put: self objectId.
	self hasException ifTrue: [ data at: 'errorDetails' put: self errorDetails ].
	^ self addProblemsTo: data
]
