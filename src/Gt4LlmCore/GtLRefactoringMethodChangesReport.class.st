"
I report the changed methods of a refactoring, sorted by class, side and selector.
"
Class {
	#name : #GtLRefactoringMethodChangesReport,
	#superclass : #GtLRefactoringChangesReport,
	#category : #'Gt4LlmCore-Refactorings'
}

{ #category : #private }
GtLRefactoringMethodChangesReport >> listKey [
	^ 'methods'
]

{ #category : #private }
GtLRefactoringMethodChangesReport >> sortBlock [
	"By class, instance side first, then by selector"

	^ [ :a :b | 
	| aReference bReference |
	aReference := 
	a methodReference.
	bReference := b methodReference.
	aReference methodClassName = bReference methodClassName
		ifTrue: [ aReference isClassSide = bReference isClassSide
				ifTrue: [ aReference methodName <= bReference methodName ]
				ifFalse: [ bReference isClassSide ] ]
		ifFalse: [ aReference methodClassName <= bReference methodClassName ] ]
]
