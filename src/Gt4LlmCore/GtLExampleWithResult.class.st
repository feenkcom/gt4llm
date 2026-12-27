Class {
	#name : #GtLExampleWithResult,
	#superclass : #GtLAbstractExampleResult,
	#instVars : [
		'playgroundPageReference'
	],
	#category : #'Gt4LlmCore-Domain Objects'
}

{ #category : #'as yet unclassified' }
GtLExampleWithResult >> asExampleExecutionSummary [
	^ GtLExampleExecutionSummary new
		successes: (self isSuccessResult ifTrue: [ {self} ] ifFalse: [ {} ]);
		failures: (self isFailureResult ifTrue: [ {self} ] ifFalse: [ {} ]);
		errors: (self isErrorResult ifTrue: [ {self} ] ifFalse: [ {} ]);
		skipped: (self isSkippedResult ifTrue: [ {self} ] ifFalse: [ {} ]);
		result: self
]

{ #category : #magritte }
GtLExampleWithResult >> definingMethodReferenceDescription [
	<magritteDescription>
	^ GtLStringEncodedValueDescription new
		label: 'Defining method reference';
		accessor: #definingMethodReference;
		valueClass: GtLMethodReference;
		comment: 'The method that defines an inherited example method; null for a method of the example class.';
		beOptional
]

{ #category : #magritte }
GtLExampleWithResult >> exampleReferenceDescription [
	<magritteDescription>
	^ GtLStringEncodedValueDescription new
		label: 'Example reference';
		accessor: #exampleReference;
		valueClass: GtLExampleReference;
		beOptional
]

{ #category : #views }
GtLExampleWithResult >> gtExampleSourceAndResultFor: aView [
	<gtView>
	<gtLlmView>
	^ aView explicit
		title: 'Code and object';
		priority: 9;
		stencil: [ | container |
			container := BrVerticalPane new.
			container matchParent
				addAptitude: (BrLayoutResizerAptitude new common: [ container children ]);
				background: container theme default backdropBackground;
				addChild: ((GtPharoMethodCoder forExample: exampleWithResult) asExpandedOnlyElement
						margin: (BlInsets all: 10);
						background: container theme default contentBackground;
						addAptitude: BrShadowAptitude;
						addAptitude: BrGlamorousWithVerticalResizerAptitude;
						vFitContentLimited);
				addChild: (exampleWithResult returnValue gtDefaultInspectorTool asElement
						margin: (BlInsets all: 10);
						background: container theme default contentBackground;
						addAptitude: BrShadowAptitude;
						matchParent) ]
]

{ #category : #'llm views' }
GtLExampleWithResult >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	^ aDataView
		jsonObject: [ :aJson | 
			self addExampleReferenceTo: aJson.
			aJson at: 'exampleStatus' put: self statusText.
			self addProblemsTo: aJson ]
]

{ #category : #views }
GtLExampleWithResult >> llmResultObjectViewFor: aDataView [
	<gtLlmDataView>
	
	^ aDataView forwardObject
			title: 'Object details';
			dataKey: #result;
			object: [ 
					(GtLObjectStorageValueResult 
						forObject: self exampleWithResult returnValue
						withId: self objectId)
							playgroundPageReference: self playgroundPageReference;
							yourself ]
]

{ #category : #magritte }
GtLExampleWithResult >> objectIdDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Object id';
		accessor: #objectId;
		beOptional
]

{ #category : #accessing }
GtLExampleWithResult >> playgroundPageReference [
	^ playgroundPageReference
]

{ #category : #accessing }
GtLExampleWithResult >> playgroundPageReference: aPageReference [
	playgroundPageReference := aPageReference
]

{ #category : #accessing }
GtLExampleWithResult >> result [
	^ (GtLObjectStorageValueResult
		forObject: self exampleWithResult returnValue
		withId: self objectId)
		playgroundPageReference: self playgroundPageReference;
		yourself
]

{ #category : #magritte }
GtLExampleWithResult >> resultDescription [
	<magritteDescription>
	^ MAToOneRelationDescription new
		label: 'Result';
		accessor: #result;
		classes: { GtLObjectStorageValueResult };
		beOptional
]

{ #category : #magritte }
GtLExampleWithResult >> statusTextDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Example status';
		accessor: #statusText;
		beOptional
]

{ #category : #private }
GtLExampleWithResult >> updatePlaygroundPageReferenceForDatabase: aDatabase [
	| returnValue |
	
	aDatabase ifNil: [ ^ self ].
	returnValue := self exampleWithResult returnValue.
	returnValue ifNil: [ ^ self ].
	
	returnValue gtPlaygroundPageStrategy
		detectPlaygroundPageInDatabase: aDatabase
		forObject: returnValue
		ifPresent: [ :aPage | 
			self playgroundPageReference: (GtLLepiterPageReference new page: aPage) ]
		ifAbsent: [ ]
]
