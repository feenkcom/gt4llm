"
I am the reason of a refactoring preview or result stored by the refactoring tools (previewRefactoring, previewRewrite, applyRefactoring and the tools that apply one transformation, such as renameClass). My text says which, such as 'Refactoring preview'. My reasonKind is refactoring ({{gtMethod:GtLStoredObjectReason>>#reasonKind}}).
"
Class {
	#name : #GtLStoredObjectRefactoringReason,
	#superclass : #GtLStoredObjectStringReason,
	#category : #'Gt4LlmCore-Object Storage'
}

{ #category : #accessing }
GtLStoredObjectRefactoringReason >> reasonKind [
	^ 'refactoring'
]
