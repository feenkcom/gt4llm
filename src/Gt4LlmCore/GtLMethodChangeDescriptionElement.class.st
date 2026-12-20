"
Description element for method-related code changes.
"
Class {
	#name : #GtLMethodChangeDescriptionElement,
	#superclass : #GtLCodeChangeDescriptionElement,
	#instVars : [
		'classNameLabel',
		'methodNameLabel'
	],
	#category : #'Gt4LlmCore-Summaries'
}

{ #category : #accessing }
GtLMethodChangeDescriptionElement >> changeResult: aChangeResult [
	self removeChildren.
	self addChild: (self 
		displayBehavior: aChangeResult methodReference methodClassName).
	self addChild: (self 
		displayOperation: '>>').
	self addChild: (self 
		displayString: aChangeResult methodReference methodName)
]

{ #category : #accessing }
GtLMethodChangeDescriptionElement >> initialize [
	super initialize.

	self fitContent.
	self vExact: 26.
	self alignCenterLeft.

	self addChild: (classNameLabel := self buildNewLabel).
	self addChild: (self buildNewMetadataLabel text: '>>').
	self addChild: (methodNameLabel := self buildNewLabel)
]

{ #category : #updating }
GtLMethodChangeDescriptionElement >> updateForChangeObject: aChangeResult [
	| reference classLabel |
	reference := aChangeResult methodReference.
	classLabel := reference methodClassName.
	reference isClassSide ifTrue: [ classLabel := classLabel , ' class' ].
	classNameLabel text: classLabel asRopedText.
	methodNameLabel text: reference methodName
]
