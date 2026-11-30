"
I list a changed method by its {{gtClass:GtLMethodReference}}, in JSON as {""kind"": ..., ""methodReference"": ""Foo>>#bar""}.
"
Class {
	#name : #GtLRefactoringMethodChangeEntry,
	#superclass : #GtLRefactoringChangeEntry,
	#instVars : [
		'methodReference'
	],
	#category : #'Gt4LlmCore-Refactorings'
}

{ #category : #converting }
GtLRefactoringMethodChangeEntry >> addTargetPropertiesTo: aJsonObject [
	aJsonObject at: 'methodReference' put: methodReference encodedString
]

{ #category : #accessing }
GtLRefactoringMethodChangeEntry >> groupKind [
	^ #method
]

{ #category : #accessing }
GtLRefactoringMethodChangeEntry >> methodReference [
	^ methodReference
]

{ #category : #accessing }
GtLRefactoringMethodChangeEntry >> methodReference: aMethodReference [
	methodReference := aMethodReference
]

{ #category : #accessing }
GtLRefactoringMethodChangeEntry >> target [
	^ methodReference signatureString
]

{ #category : #accessing }
GtLRefactoringMethodChangeEntry >> useNewClassNames: aDictionary [
	aDictionary
		at: methodReference methodClassName
		ifPresent: [ :aNewName | methodReference := GtLMethodReference
					className: aNewName
					selector: methodReference methodName
					classSide: methodReference isClassSide ]
]
