Extension { #name : #RBRefactoryClassChange }

{ #category : #'*Gt4LlmCore' }
RBRefactoryClassChange >> gtLlmAddChangeTargetsTo: aChangeTargets [
	"A class level change affects the (instance side) class it changes"

	aChangeTargets addClassNamed: self changeClassName
]

{ #category : #'*Gt4LlmCore' }
RBRefactoryClassChange >> gtLlmChangeKind [
	^ 'changed class'
]

{ #category : #'*Gt4LlmCore' }
RBRefactoryClassChange >> gtLlmChangeTarget [
	^ self displayClassName asString
]

{ #category : #'*Gt4LlmCore' }
RBRefactoryClassChange >> gtLlmMatchesCodeChangeResult: aCodeChangeResult [
	^ aCodeChangeResult isClassChangeResult
		and: [ aCodeChangeResult targetClassName asString = self changeClassName asString ]
]

{ #category : #'*Gt4LlmCore' }
RBRefactoryClassChange >> gtLlmMatchesMethodChangeResult: aCodeChangeResult selector: aSelector [
	"Return true if aCodeChangeResult describes the method named aSelector of the class I change"

	^ aCodeChangeResult isMethodChangeResult
		and: [ aCodeChangeResult methodReference = (self gtLlmMethodReferenceFor: aSelector) ]
]

{ #category : #'*Gt4LlmCore' }
RBRefactoryClassChange >> gtLlmMethodReferenceFor: aSelector [
	^ GtLMethodReference
		className: self changeClassName
		selector: aSelector
		classSide: self isMeta = true
]

{ #category : #'*Gt4LlmCore' }
RBRefactoryClassChange >> gtLlmNewChangeEntry [
	"A class-level change, such as a slot or package change, is described by its change string: the class name alone does not say what changes"

	^ GtLRefactoringClassChangeEntry new
		className: self changeClassName asString;
		changeDescription: self changeString asString;
		yourself
]
