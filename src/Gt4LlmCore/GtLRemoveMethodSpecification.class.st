"
I am the RemoveMethod transformation: I remove methodToRemove from its class.
"
Class {
	#name : #GtLRemoveMethodSpecification,
	#superclass : #GtLExistingMethodTransformationSpecification,
	#category : #'Gt4LlmCore-Formats'
}

{ #category : #testing }
GtLRemoveMethodSpecification class >> isConcrete [
	^ true
]

{ #category : #accessing }
GtLRemoveMethodSpecification class >> jsonSchemaLabel [
	^ 'RemoveMethod'
]

{ #category : #refactoring }
GtLRemoveMethodSpecification >> asRefactoringIn: aNamespace [
	^ RBRemoveMethodRefactoring
		model: aNamespace
		selector: methodReference methodName asSymbol
		from: self behaviorName asSymbol
]

{ #category : #magritte }
GtLRemoveMethodSpecification >> descriptionContainer [
	^ super descriptionContainer
		comment: 'Removes the method methodToRemove from its class, or from its class side for a class-side method reference.'
]

{ #category : #printing }
GtLRemoveMethodSpecification >> gtDisplayOn: aStream [
	aStream
		nextPutAll: 'Remove method ';
		nextPutAll: self displayedMethodName;
		nextPutAll: ' from class ';
		nextPutAll: self displayedBehaviorName
]

{ #category : #accessing }
GtLRemoveMethodSpecification >> methodToRemove [
	^ methodReference
]

{ #category : #accessing }
GtLRemoveMethodSpecification >> methodToRemove: aMethodReference [
	methodReference := aMethodReference
]

{ #category : #magritte }
GtLRemoveMethodSpecification >> methodToRemoveDescription [
	<magritteDescription>
	^ GtLStringEncodedValueDescription new
		label: 'Method to remove';
		accessor: #methodToRemove;
		valueClass: GtLMethodReference;
		comment: 'The method reference of the method to remove, defined by its class or trait itself.';
		beRequired
]
