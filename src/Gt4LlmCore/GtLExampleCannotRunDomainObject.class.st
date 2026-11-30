"
I am the error answered for an example reference whose class does not run the example itself: the examples of a trait run in the classes that use it ({{gtClass:GtLExampleCannotRunInTraitDomainObject}}), and the examples of an abstract class in its concrete subclasses ({{gtClass:GtLExampleCannotRunInAbstractClassDomainObject}}), as GT runs the examples of a package. My errorMessage names the same example in such a class: the first by name in which the example reference runs the example method ({{gtMethod:GtLExampleCannotRunDomainObject>>#runsExampleIn:}}). When the example comes from another class or trait, my definingMethodReference names the method that holds its source. exampleMethodRun answers me; examplesInClassesRun answers my errorMessage for each such example ({{gtClass:GtLExampleRefusalStatus}}).
"
Class {
	#name : #GtLExampleCannotRunDomainObject,
	#superclass : #GtLErroneousConditionDomainObject,
	#instVars : [
		'exampleReference',
		'method'
	],
	#category : #'Gt4LlmCore-Domain Objects'
}

{ #category : #testing }
GtLExampleCannotRunDomainObject class >> appliesToExample: aGtExample [
	^ self subclassResponsibility
]

{ #category : #'instance creation' }
GtLExampleCannotRunDomainObject class >> refusalOfExample: aGtExample [
	"The error that the example answers instead of running, or nil when it runs: an example of a trait runs in the classes that use the trait, an example of an abstract class in its concrete subclasses"

	{GtLExampleCannotRunInTraitDomainObject.
		GtLExampleCannotRunInAbstractClassDomainObject}
		do: [ :aClass | (aClass appliesToExample: aGtExample) ifTrue: [ ^ aClass example: aGtExample ] ].
	^ nil
]

{ #category : #accessing }
GtLExampleCannotRunDomainObject >> definingMethodReference [
	^ exampleReference definingMethodReferenceOf: method
]

{ #category : #magritte }
GtLExampleCannotRunDomainObject >> definingMethodReferenceDescription [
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
GtLExampleCannotRunDomainObject >> errorMessage [
	^ self messageText
]

{ #category : #magritte }
GtLExampleCannotRunDomainObject >> errorMessageDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Error message';
		accessor: #errorMessage;
		beRequired
]

{ #category : #accessing }
GtLExampleCannotRunDomainObject >> exampleReference [
	^ exampleReference
]

{ #category : #accessing }
GtLExampleCannotRunDomainObject >> exampleReference: anExampleReference [
	exampleReference := anExampleReference
]

{ #category : #magritte }
GtLExampleCannotRunDomainObject >> exampleReferenceDescription [
	<magritteDescription>
	^ GtLStringEncodedValueDescription new
		label: 'Example reference';
		accessor: #exampleReference;
		valueClass: GtLExampleReference;
		beRequired
]

{ #category : #private }
GtLExampleCannotRunDomainObject >> exampleReferenceIn: aClass [
	^ GtLExampleReference
		className: aClass name
		selector: exampleReference methodName
		classSide: exampleReference isClassSide
]

{ #category : #accessing }
GtLExampleCannotRunDomainObject >> firstClassRunningExampleAmong: aCollectionOfClasses [
	"The first by name, so that the message names the same class each time"

	^ (aCollectionOfClasses asSortedCollection: [ :a :b | a name <= b name ])
		detect: [ :each | each isAbstract not and: [ self runsExampleIn: each ] ]
		ifNone: [ nil ]
]

{ #category : #'llm views' }
GtLExampleCannotRunDomainObject >> llmRawDataViewFor: aDataView [
	<gtLlmDataView>
	
	^ aDataView magritteObject: [ self ]
]

{ #category : #accessing }
GtLExampleCannotRunDomainObject >> method [
	^ method
]

{ #category : #accessing }
GtLExampleCannotRunDomainObject >> method: aCompiledMethod [
	method := aCompiledMethod
]

{ #category : #private }
GtLExampleCannotRunDomainObject >> runsExampleIn: aClass [
	"Whether exampleMethodRun runs my example for the example reference in aClass: aClass resolves it to an example whose method has the source of mine, not to an override or to nothing"

	^ (self exampleReferenceIn: aClass)
		exampleIfPresent: [ :anExample | 
			(GtLMethodReference fromDefinitionOf: anExample method)
				= (GtLMethodReference fromDefinitionOf: method) ]
		ifMissing: [ :anError | false ]
]
