"
I identify the ACP domain model. Inspector views are defined on the concrete objects around their data and responsibilities; I do not provide a generic state presentation.
"
Class {
	#name : #GtLACPObject,
	#superclass : #Object,
	#category : #'Gt4Llm-ACP-Core'
}

{ #category : #views }
GtLACPObject >> viewTextOf: anObject [
	"A value as my views show it: yes or no for a Boolean, a dash for nil, a string without its quotes, anything else as it displays."

	anObject isNil ifTrue: [ ^ '—' ].
	anObject == true ifTrue: [ ^ 'yes' ].
	anObject == false ifTrue: [ ^ 'no' ].
	^ anObject gtDisplayString
]
