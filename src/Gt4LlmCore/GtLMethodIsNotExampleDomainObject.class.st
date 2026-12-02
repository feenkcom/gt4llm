Class {
	#name : #GtLMethodIsNotExampleDomainObject,
	#superclass : #GtLErroneousConditionDomainObject,
	#instVars : [
		'method',
		'exampleReference'
	],
	#category : #'Gt4LlmCore-Domain Objects'
}

{ #category : #accessing }
GtLMethodIsNotExampleDomainObject >> definingMethodReference [
	"The method that holds the source of the method that the example reference found, when its class does not define it itself"

	^ exampleReference definingMethodReferenceOf: method
]

{ #category : #magritte }
GtLMethodIsNotExampleDomainObject >> definingMethodReferenceDescription [
	"Only for a method that the class of the example does not define itself, so that the key is absent otherwise"

	<magritteDescription>
	self definingMethodReference ifNil: [ ^ nil ].
	^ GtLStringEncodedValueDescription new
		label: 'Defining method reference';
		accessor: #definingMethodReference;
		valueClass: GtLMethodReference;
		comment: 'The superclass or trait method that holds the source of the method found.';
		beOptional
]

{ #category : #'api - accessing' }
GtLMethodIsNotExampleDomainObject >> errorMessage [
	^ self messageText
]

{ #category : #accessing }
GtLMethodIsNotExampleDomainObject >> errorMessageDescription [
	<magritteDescription>

	^ MAStringDescription new
			label: 'Error message';
			accessor: #errorMessage;
			beRequired
]

{ #category : #accessing }
GtLMethodIsNotExampleDomainObject >> exampleReference [
	^ exampleReference
]

{ #category : #accessing }
GtLMethodIsNotExampleDomainObject >> exampleReference: anExampleReference [
	exampleReference := anExampleReference
]

{ #category : #magritte }
GtLMethodIsNotExampleDomainObject >> exampleReferenceDescription [
	<magritteDescription>
	^ GtLStringEncodedValueDescription new
		label: 'Example reference';
		accessor: #exampleReference;
		valueClass: GtLExampleReference;
		beRequired
]

{ #category : #'llm views' }
GtLMethodIsNotExampleDomainObject >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	
	^ aDataView magritteObject: [ self ]
]

{ #category : #'api - accessing' }
GtLMethodIsNotExampleDomainObject >> messageText [
	^ '{1} is not an example' format: {exampleReference signatureString}
]

{ #category : #accessing }
GtLMethodIsNotExampleDomainObject >> method [
	^ method
]

{ #category : #accessing }
GtLMethodIsNotExampleDomainObject >> method: anObject [
	method := anObject
]
