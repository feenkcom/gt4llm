"
I describe a Smalltalk code evaluation error together with the code that triggered it.
"
Class {
	#name : #GtLSmalltalkCodeEvaluationExceptionDomainObject,
	#superclass : #GtLExceptionDomainObject,
	#instVars : [
		'code'
	],
	#category : #'Gt4LlmCore-Domain Objects'
}

{ #category : #accessing }
GtLSmalltalkCodeEvaluationExceptionDomainObject >> code [
	^ code
]

{ #category : #accessing }
GtLSmalltalkCodeEvaluationExceptionDomainObject >> code: aString [
	code := aString
]

{ #category : #accessing }
GtLSmalltalkCodeEvaluationExceptionDomainObject >> codeDescription [
	<magritteDescription>
	
	^ MAStringDescription new
		label: 'Code';
		accessor: #code;
		comment: 'The Smalltalk code that when executed triggered this error';
		beRequired
]

{ #category : #'gt-views' }
GtLSmalltalkCodeEvaluationExceptionDomainObject >> gtCodeFor: aView [
	<gtView>
	<gtLlmView>
	code ifNil: [ ^ aView empty ].
	^ aView explicit
		title: 'Code and exception';
		priority: 0;
		stencil: [ | container |
			container := BrVerticalPane new.
			container matchParent
				addAptitude: (BrLayoutResizerAptitude new common: [ container children ]);
				background: container theme default backdropBackground;
				addChild: ((GtPharoSnippetCoder new
						forSource: self code;
						subscribeToSystem;
						asExpandedOnlyElement)
						margin: (BlInsets all: 10);
						background: container theme default contentBackground;
						addAptitude: BrShadowAptitude;
						addAptitude: BrGlamorousWithVerticalResizerAptitude;
						vFitContentLimited);
				addChild: ((self exception gtViewsFor: GtPhlowEmptyView new) asElement
						margin: (BlInsets all: 10);
						background: container theme default contentBackground;
						addAptitude: BrShadowAptitude;
						vFitContentLimited;
						hMatchParent) ]
]
