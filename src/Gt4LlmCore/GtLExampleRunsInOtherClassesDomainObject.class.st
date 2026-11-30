"
I am the error answered for an example reference whose class does not run the example itself: the examples of a trait run in the classes that use it ({{gtClass:GtLExampleOfTraitDomainObject}}), and the examples of an abstract class in its concrete subclasses ({{gtClass:GtLExampleOfAbstractClassDomainObject}}), as GT runs the examples of a package. My errorMessage names the same example in such a class: the first by name in which the example reference runs the example method ({{gtMethod:GtLExampleRunsInOtherClassesDomainObject>>#runsExampleIn:}}). When the example comes from another class or trait, my definingMethodReference names the method that holds its source. exampleMethodRun answers me; examplesInClassesRun answers my errorMessage for each such example ({{gtClass:GtLExampleRefusalStatus}}).
"
Class {
	#name : #GtLExampleRunsInOtherClassesDomainObject,
	#superclass : #GtLErroneousConditionDomainObject,
	#instVars : [
		'exampleReference',
		'method'
	],
	#category : #'Gt4LlmCore-Domain Objects'
}

{ #category : #accessing }
GtLExampleRunsInOtherClassesDomainObject >> definingMethodReference [
	^ exampleReference definingMethodReferenceOf: method
]

{ #category : #magritte }
GtLExampleRunsInOtherClassesDomainObject >> definingMethodReferenceDescription [
	"Only for an example whose method another class or trait defines, so that the key is absent otherwise"

	<magritteDescription>
	self definingMethodReference ifNil: [ ^ nil ].
	^ GtLStringEncodedValueDescription new
		label: 'Defining method reference';
		accessor: #definingMethodReference;
		valueClass: GtLMethodReference;
		comment: 'The method of another class or trait that holds the source of the example.';
		beOptional
]

{ #category : #'api - accessing' }
GtLExampleRunsInOtherClassesDomainObject >> errorMessage [
	^ self messageText
]

{ #category : #magritte }
GtLExampleRunsInOtherClassesDomainObject >> errorMessageDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Error message';
		accessor: #errorMessage;
		beRequired
]

{ #category : #accessing }
GtLExampleRunsInOtherClassesDomainObject >> exampleReference [
	^ exampleReference
]

{ #category : #accessing }
GtLExampleRunsInOtherClassesDomainObject >> exampleReference: anExampleReference [
	exampleReference := anExampleReference
]

{ #category : #magritte }
GtLExampleRunsInOtherClassesDomainObject >> exampleReferenceDescription [
	<magritteDescription>
	^ GtLStringEncodedValueDescription new
		label: 'Example reference';
		accessor: #exampleReference;
		valueClass: GtLExampleReference;
		beRequired
]

{ #category : #private }
GtLExampleRunsInOtherClassesDomainObject >> exampleReferenceIn: aClass [
	^ GtLExampleReference
		className: aClass name
		selector: exampleReference methodName
		classSide: exampleReference isClassSide
]

{ #category : #accessing }
GtLExampleRunsInOtherClassesDomainObject >> firstClassRunningExampleAmong: aCollectionOfClasses [
	"The first by name, so that the message names the same class each time"

	^ (aCollectionOfClasses asSortedCollection: [ :a :b | a name <= b name ])
		detect: [ :each | each isAbstract not and: [ self runsExampleIn: each ] ]
		ifNone: [ nil ]
]

{ #category : #'llm views' }
GtLExampleRunsInOtherClassesDomainObject >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	
	^ aDataView magritteObject: [ self ]
]

{ #category : #accessing }
GtLExampleRunsInOtherClassesDomainObject >> method [
	^ method
]

{ #category : #accessing }
GtLExampleRunsInOtherClassesDomainObject >> method: aCompiledMethod [
	method := aCompiledMethod
]

{ #category : #private }
GtLExampleRunsInOtherClassesDomainObject >> runsExampleIn: aClass [
	"Whether exampleMethodRun runs my example for the example reference in aClass: aClass resolves it to an example whose method has the source of mine, not to an override or to nothing"

	^ (self exampleReferenceIn: aClass)
		exampleIfPresent: [ :anExample | 
			(GtLMethodReference fromDefinitionOf: anExample method)
				= (GtLMethodReference fromDefinitionOf: method) ]
		ifMissing: [ :anError | false ]
]
