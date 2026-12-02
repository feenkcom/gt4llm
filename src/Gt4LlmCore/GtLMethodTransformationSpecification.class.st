"
I am the abstract superclass of the transformations of one method. I have no slots: my subclasses tell #methodClassName and #classSide, {{gtClass:GtLAddMethodSpecification}} as fields, the subclasses of {{gtClass:GtLExistingMethodTransformationSpecification}} from their method reference. From them I build the name RB takes ({{gtMethod:GtLMethodTransformationSpecification>>#behaviorName}}) and check that a class name leaves out ' class', with the hint of {{gtMethod:GtLMethodTransformationSpecification>>#classSideHint}}.
"
Class {
	#name : #GtLMethodTransformationSpecification,
	#superclass : #GtLCodeTransformationSpecification,
	#category : #'Gt4LlmCore-Formats'
}

{ #category : #accessing }
GtLMethodTransformationSpecification >> behaviorName [
	"The name of the class or metaclass of the method, as RB takes it: MyClass, or MyClass class"

	^ self behaviorNameOf: self methodClassName
]

{ #category : #accessing }
GtLMethodTransformationSpecification >> behaviorNameOf: aClassName [
	"The class or, for a class-side method, the metaclass named aClassName, as RB takes it"

	^ self classSide
		ifTrue: [ aClassName asString , ' class' ]
		ifFalse: [ aClassName asString ]
]

{ #category : #accessing }
GtLMethodTransformationSpecification >> classSide [
	^ self subclassResponsibility
]

{ #category : #validation }
GtLMethodTransformationSpecification >> classSideHint [
	"How to give the class side, for a class name that ends with ' class'"

	^ self subclassResponsibility
]

{ #category : #accessing }
GtLMethodTransformationSpecification >> methodClassName [
	^ self subclassResponsibility
]

{ #category : #validation }
GtLMethodTransformationSpecification >> parameterProblemsWithClassName: aString [
	"The class names of a method transformation leave out ' class'"

	(super parameterProblemsWithClassName: aString)
		ifNotEmpty: [ :someProblems | ^ someProblems ].
	(aString asString endsWith: ' class')
		ifTrue: [ ^ {self
					parameterProblem: ('{1} is the class side of {2}: name {2} and {3}'
							format: {aString.
									self class instanceSideNameOf: aString.
									self classSideHint})} ].
	^ #()
]

{ #category : #accessing }
GtLMethodTransformationSpecification >> usedClassNames [
	^ {self methodClassName} reject: [ :each | each isNil ]
]
