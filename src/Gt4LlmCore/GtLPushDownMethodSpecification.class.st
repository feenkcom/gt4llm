"
I am the PushDownMethod transformation: I move methodToPushDown from its class to its subclasses. I am not offered to agents (#isConcrete is false); {{gtClass:GtLPushDownMethodSpecificationExamples}} tests me.
"
Class {
	#name : #GtLPushDownMethodSpecification,
	#superclass : #GtLExistingMethodTransformationSpecification,
	#category : #'Gt4LlmCore-Formats'
}

{ #category : #testing }
GtLPushDownMethodSpecification class >> isConcrete [
	^ false
]

{ #category : #accessing }
GtLPushDownMethodSpecification class >> jsonSchemaLabel [
	^ 'PushDownMethod'
]

{ #category : #'as yet unclassified' }
GtLPushDownMethodSpecification >> asRefactoringIn: aNamespace [
	"RB pushes down a collection of selectors"

	^ RBPushDownMethodRefactoring
		model: aNamespace
		pushDown: {methodReference methodName asSymbol}
		from: self behaviorName asSymbol
]

{ #category : #'as yet unclassified' }
GtLPushDownMethodSpecification >> descriptionContainer [
	^ super descriptionContainer
		comment: 'Moves the method methodToPushDown from its class down to the direct subclasses of the class, or from and to their class sides for a class-side method reference. Each subclass that does not define the method gets a copy of it; a subclass that defines it keeps its own. The method is then removed from its class. Refused when the class is not abstract, or when a subclass sends the method to super.'
]

{ #category : #printing }
GtLPushDownMethodSpecification >> gtDisplayOn: aStream [
	aStream
		nextPutAll: 'Push down method ';
		nextPutAll: self displayedMethodName;
		nextPutAll: ' from ';
		nextPutAll: self displayedBehaviorName
]

{ #category : #accessing }
GtLPushDownMethodSpecification >> methodToPushDown [
	^ methodReference
]

{ #category : #accessing }
GtLPushDownMethodSpecification >> methodToPushDown: aMethodReference [
	methodReference := aMethodReference
]

{ #category : #description }
GtLPushDownMethodSpecification >> methodToPushDownDescription [
	<magritteDescription>
	^ GtLStringEncodedValueDescription new
		label: 'Method to push down';
		accessor: #methodToPushDown;
		valueClass: GtLMethodReference;
		comment: 'The method reference of the method to push down.';
		beRequired
]
