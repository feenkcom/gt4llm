Class {
	#name : #GtLToolForPreviewRefactoringExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#traits : 'TGtLExceptionDomainObjectAssertions',
	#classTraits : 'TGtLExceptionDomainObjectAssertions classTrait',
	#category : #'Gt4LlmCore-Examples'
}

{ #category : #helpers }
GtLToolForPreviewRefactoringExamples >> addClassTransformation [
	^ Dictionary new
		at: 'AddClass'
			put: (Dictionary new
					at: 'targetClassName' put: 'GtLPreviewedExampleClass';
					at: 'superclassName' put: 'Object';
					at: 'packageName' put: 'Gt4LlmCore-Examples';
					at: 'instanceSlotNames' put: #('first' 'second');
					at: 'packageTagName' put: '';
					yourself);
		yourself
]

{ #category : #helpers }
GtLToolForPreviewRefactoringExamples >> addMethodTransformation [
	^ Dictionary new
		at: 'AddMethod'
			put: (Dictionary new
					at: 'methodClassName' put: 'GtLToolForPreviewRefactoringExamples';
					at: 'classSide' put: false;
					at: 'protocol' put: 'examples';
					at: 'sourceCode' put: 'previewedMethod ^ 42';
					yourself);
		yourself
]

{ #category : #helpers }
GtLToolForPreviewRefactoringExamples >> argumentsWithTransformations: aCollection [
	^(Dictionary new)
		at: 'transformations' put: aCollection asArray;
		yourself
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewAddClass [
	"The new source of an added class is its fluid definition, as the applied refactoring reports it"

	<gtExample>
	| call targetObject |
	call := self
			executeTool: GtLToolForPreviewRefactoring new
			withArguments: (self
					argumentsWithTransformations: (Array with: self addClassTransformation))
			inContext: (GtLToolExecutionContext new objectStorage: GtLObjectStorage new).
	targetObject := self modelOf: call.
	self assert: targetObject class equals: GtLRefactoringPreview.
	self assert: targetObject changes size equals: 1.
	self
		assert: targetObject changes first changeDescription
		equals: 'Define GtLPreviewedExampleClass'.
	self
		assert: targetObject changes first newSource
		equals: 'Object << #GtLPreviewedExampleClass' , String cr , String tab
				, 'slots: { #first . #second };' , String cr , String tab
				, 'package: ''Gt4LlmCore-Examples'''.
	self assert: (Smalltalk globals includesKey: #GtLPreviewedExampleClass) not.
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewAddClassTrimsTheNames [
	"Like the other class tools, AddClass trims the names it is given"

	<gtExample>
	| call |
	call := self
			executeTool: GtLToolForPreviewRefactoring new
			withArguments: (self
					argumentsWithTransformations: {Dictionary new
								at: 'AddClass'
									put: (Dictionary new
											at: 'targetClassName' put: ' GtLPreviewedExampleClass ';
											at: 'superclassName' put: ' Object ';
											at: 'packageName' put: ' Gt4LlmCore-Examples ';
											at: 'instanceSlotNames' put: #(' first ');
											yourself);
								yourself})
			inContext: (GtLToolExecutionContext new objectStorage: GtLObjectStorage new).
	self
		assert: (self modelOf: call) changes first newSource
		equals: 'Object << #GtLPreviewedExampleClass' , String cr , String tab
				, 'slots: { #first };' , String cr , String tab
				, 'package: ''Gt4LlmCore-Examples'''.
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewAddClassWithMethod [
	<gtExample>
	| methodTransformation call targetObject |
	methodTransformation := Dictionary new
			at: 'AddMethod'
				put: (Dictionary new
						at: 'methodClassName' put: 'GtLPreviewedExampleClass';
						at: 'classSide' put: false;
						at: 'protocol' put: 'accessing';
						at: 'sourceCode' put: 'first ^ first';
						yourself);
			yourself.
	call := self
			executeTool: GtLToolForPreviewRefactoring new
			withArguments: (self
					argumentsWithTransformations: (Array with: self addClassTransformation with: methodTransformation))
			inContext: (GtLToolExecutionContext new objectStorage: GtLObjectStorage new).
	targetObject := self modelOf: call.
	self assert: targetObject class equals: GtLRefactoringPreview.
	self
		assert: (targetObject changes collect: [ :each | each changeDescription ]) asArray
		equals: #('Define GtLPreviewedExampleClass' 'Add GtLPreviewedExampleClass>>#first').
	self assert: targetObject changesCount equals: 2.
	self
		assert: targetObject changes last newSource
		equals: 'first
	^ first'.
	self assert: (Smalltalk globals includesKey: #GtLPreviewedExampleClass) not.
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewAddMethod [
	"The source of an added method is formatted as compileMethods formats it"

	<gtExample>
	| objectStorage call targetObject |
	objectStorage := GtLObjectStorage new.
	call := self
			executeTool: GtLToolForPreviewRefactoring new
			withArguments: (self
					argumentsWithTransformations: (Array with: self addMethodTransformation))
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	targetObject := self modelOf: call.
	self assert: targetObject class equals: GtLRefactoringPreview.
	self assert: targetObject changes size equals: 1.
	self
		assert: targetObject changes first changeDescription
		equals: 'Add GtLToolForPreviewRefactoringExamples>>#previewedMethod'.
	self
		assert: targetObject changes first newSource
		equals: 'previewedMethod
	^ 42'.
	self assert: targetObject isApplied not.
	self assert: (objectStorage objectAt: targetObject objectId) == targetObject.
	self assert: (self class includesSelector: #previewedMethod) not.
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewAddMethodWithLfLineEndings [
	"AddMethod formats the source as compileMethods does: its line endings become CR, also in strings"

	<gtExample>
	| lf call |
	lf := String lf.
	call := self
			executeTool: GtLToolForPreviewRefactoring new
			withArguments: (self
					argumentsWithTransformations: {Dictionary new
								at: 'AddMethod'
									put: (Dictionary new
											at: 'methodClassName' put: 'GtLToolForPreviewRefactoringExamples';
											at: 'classSide' put: false;
											at: 'protocol' put: 'examples';
											at: 'sourceCode' put: 'previewedMethod' , lf , '^ ''a' , lf , 'b''';
											yourself);
								yourself})
			inContext: (GtLToolExecutionContext new objectStorage: GtLObjectStorage new).
	self
		assert: (self modelOf: call) changes first newSource
		equals: 'previewedMethod' , String cr , String tab , '^ ''a' , String cr , 'b'''.
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewClassSideMethods [
	"classSide names the class side of methodClassName, as in the method tools; a method reference names its side"

	<gtExample>
	| call preview |
	call := self
			previewTransformations: {Dictionary new
						at: 'AddMethod'
							put: (Dictionary new
									at: 'methodClassName' put: 'GtLRewriteFixture';
									at: 'classSide' put: true;
									at: 'sourceCode' put: 'classSideProbe ^ 1';
									at: 'protocol' put: 'examples';
									yourself);
						yourself.
					Dictionary new
						at: 'RemoveMethod'
							put: (Dictionary new
									at: 'methodToRemove' put: 'GtLMcpServer class>>#current';
									yourself);
						yourself}.
	preview := self modelOf: call.
	self
		assert: (preview changes collect: [ :each | each kind -> each target ]) asArray
		equals: {'added method' -> 'GtLRewriteFixture class>>#classSideProbe'.
				'removed method' -> 'GtLMcpServer class>>#current'}.
	self assert: (GtLMcpServer class includesSelector: #current).
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewOverrideOfTraitProvidedMethod [
	"A method that a class only gets from a trait is added to the class, not modified"

	<gtExample>
	| call preview |
	call := self
			previewTransformations: {Dictionary new
						at: 'AddMethod'
							put: (Dictionary new
									at: 'methodClassName' put: GtLExampleTraitUser name asString;
									at: 'classSide' put: false;
									at: 'protocol' put: 'examples';
									at: 'sourceCode' put: 'traitMethod ^ 7';
									yourself);
						yourself}.
	preview := self modelOf: call.
	self assert: preview class equals: GtLRefactoringPreview.
	self assert: preview changes size equals: 1.
	self assert: preview changes first kind equals: 'added method'.
	self assert: preview isApplied not.
	self assert: (GtLExampleTraitUser includesLocalSelector: #traitMethod) not.
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewPushUpMethod [
	<gtExample>
	| objectStorage call targetObject |
	objectStorage := GtLObjectStorage new.
	call := self
			executeTool: GtLToolForPreviewRefactoring new
			withArguments: (self
					argumentsWithTransformations: (Array
							with: (self
									pushUpMethod: 'argumentsWithTransformations:'
									from: 'GtLToolForPreviewRefactoringExamples'
									to: 'GtLAbstractMagritteFunctionToolExamples')))
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	targetObject := self modelOf: call.
	self assert: targetObject class equals: GtLRefactoringPreview.
	self assert: targetObject changes notEmpty.
	self assert: targetObject isApplied not.
	self assert: (objectStorage objectAt: targetObject objectId) == targetObject.
	self
		assert: (GtLAbstractMagritteFunctionToolExamples
				includesSelector: #argumentsWithTransformations:) not.
	self assert: (self class includesSelector: #argumentsWithTransformations:).
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewPushUpOfTraitProvidedMethod [
	"A method that a class gets from a trait cannot be pushed up from that class"

	<gtExample>
	| call |
	call := self
			previewTransformations: {self
						pushUpMethod: 'traitMethod'
						from: GtLExampleTraitUser name asString
						to: 'Object'}.
	self
		assertProblem: (self modelOf: call)
		withErrorMessage: 'Invalid transformations: GtLExampleTraitUser>>#traitMethod is not defined in its own class: it is provided by a trait. Its source is TGtLExampleTrait>>#traitMethod'.
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewRemovalOfInheritedMethod [
	"An inherited method is reported as a problem instead of failing the refactoring preconditions"

	<gtExample>
	| call definingReference |
	call := self
			previewTransformations: {self removeMethod: 'printString' from: 'GtLToolForPreviewRefactoringExamples'}.
	definingReference := GtLMethodReference
			fromCompiledMethod: (GtLToolForPreviewRefactoringExamples lookupSelector: #printString).
	self
		assertProblem: (self modelOf: call)
		withErrorMessage: 'Invalid transformations: GtLToolForPreviewRefactoringExamples>>#printString is not defined in its own class: it is inherited. Its source is '
				, definingReference signatureString.
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewRemovalOfTraitMethod [
	"A method can be removed from the trait that defines it"

	<gtExample>
	| call preview |
	call := self
			previewTransformations: {self removeMethod: 'traitMethod' from: TGtLExampleTrait name asString}.
	preview := self modelOf: call.
	self assert: (preview isKindOf: GtLRefactoringPreview).
	self assert: preview isApplied not.
	self assert: (TGtLExampleTrait includesSelector: #traitMethod).
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewRemovalOfTraitProvidedMethod [
	<gtExample>
	| call |
	call := self
			previewTransformations: {self removeMethod: 'traitMethod' from: GtLExampleTraitUser name asString}.
	self
		assertProblem: (self modelOf: call)
		withErrorMessage: 'Invalid transformations: GtLExampleTraitUser>>#traitMethod is not defined in its own class: it is provided by a trait. Its source is TGtLExampleTrait>>#traitMethod'.
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewRemovalWithoutClassName [
	"The method reference names the class: a selector alone is not a method reference, and the error names the transformation and its field"

	<gtExample>
	| call |
	call := self
			previewTransformations: {Dictionary new
						at: 'RemoveMethod'
							put: (Dictionary new
									at: 'methodToRemove' put: 'printString';
									yourself);
						yourself}.
	self
		assertArgumentsError: (self modelOf: call)
		errorMessage: '@[transformations/0/RemoveMethod/methodToRemove] "printString" is not a method reference: >> is missing. Expected: '
				, self expectedMethodReferenceForm.
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewReplacedMethodKeepsItsProtocol [
	"Without a protocol, a replaced method keeps the one it has, as with compileMethods: an extension method stays in its package"

	<gtExample>
	| call preview |
	call := self
			previewTransformations: {Dictionary new
						at: 'AddMethod'
							put: (Dictionary new
									at: 'methodClassName' put: 'GtLRewriteFixture';
									at: 'classSide' put: false;
									at: 'sourceCode' put: 'valueOf: anObject ^ anObject';
									yourself);
						yourself}.
	preview := self modelOf: call.
	self assert: preview changes size equals: 1.
	self assert: preview changes first kind equals: 'modified method'.
	self
		assert: preview changes first change protocols asArray
		equals: {(GtLRewriteFixture >> #valueOf:) protocolName}.
	^ call
]

{ #category : #helpers }
GtLToolForPreviewRefactoringExamples >> previewTransformations: aCollection [
	^ self
		executeTool: GtLToolForPreviewRefactoring new
		withArguments: (self argumentsWithTransformations: aCollection)
		inContext: (GtLToolExecutionContext new objectStorage: GtLObjectStorage new)
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewWithEmptyTransformations [
	<gtExample>
	| call |
	call := self
			executeTool: GtLToolForPreviewRefactoring new
			withArguments: (self argumentsWithTransformations: #())
			inContext: (GtLToolExecutionContext new objectStorage: GtLObjectStorage new).
	self
		assertMissingArgument: (self modelOf: call)
		withArgumentName: 'transformations'
		errorMessage: 'Missing argument called transformations'.
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewWithFailingRefactoring [
	"An error of the refactoring engine, here a precondition the transformations do not check, answers the frozen exception with an errorReason"

	<gtExample>
	| call |
	call := self
			previewTransformations: {Dictionary new
						at: 'PushUpInstanceVariable'
							put: (Dictionary new
									at: 'variableClassName' put: 'GtLRewriteFixture';
									at: 'variableNameToPushUp' put: 'noSuchVariable';
									yourself);
						yourself}.
	self
		assertExceptionDomainObject: (self modelOf: call)
		withExceptionClass: RBRefactoringError
		messageSubstring: 'is not defined'.
	self
		assert: (self modelOf: call) errorReason
		equals: 'Error while previewing the refactoring'.
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewWithInvalidTransformations [
	<gtExample>
	| call |
	call := self
			executeTool: GtLToolForPreviewRefactoring new
			withArguments: (self
					argumentsWithTransformations: (Array with: self pushUpInstanceVariableOfUnknownClassTransformation))
			inContext: (GtLToolExecutionContext new objectStorage: GtLObjectStorage new).
	self
		assertProblem: (self modelOf: call)
		withErrorMessage: 'Invalid transformations: Class not found: ClassThatDoesNotExist'.
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewWithMethodInUnknownClass [
	<gtExample>
	| call |
	call := self
			executeTool: GtLToolForPreviewRefactoring new
			withArguments: (self
					argumentsWithTransformations: (Array
							with: (self
									pushUpMethod: 'unknownSelector42'
									from: 'ClassThatDoesNotExist'
									to: 'GtLAbstractMagritteFunctionToolExamples')))
			inContext: (GtLToolExecutionContext new objectStorage: GtLObjectStorage new).
	self
		assertProblem: (self modelOf: call)
		withErrorMessage: 'Invalid transformations: Class not found: ClassThatDoesNotExist'.
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewWithMethodNotImplemented [
	<gtExample>
	| call |
	call := self
			previewTransformations: {self
						pushUpMethod: 'unknownSelector42'
						from: 'GtLToolForPreviewRefactoringExamples'
						to: 'GtLAbstractMagritteFunctionToolExamples'}.
	self
		assertProblem: (self modelOf: call)
		withErrorMessage: 'Invalid transformations: GtLToolForPreviewRefactoringExamples>>#unknownSelector42 is not found'.
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewWithMissingTransformations [
	<gtExample>
	| call |
	call := self
			executeTool: GtLToolForPreviewRefactoring new
			withArguments: Dictionary new
			inContext: (GtLToolExecutionContext new objectStorage: GtLObjectStorage new).
	self
		assertMissingRequiredProperties: (self modelOf: call)
		withPropertyNames: #('transformations')
		path: #(nil)
		errorMessage: 'required properties missing [transformations]'.
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewWithPushUpMethodToUnknownClass [
	<gtExample>
	| call |
	call := self
			executeTool: GtLToolForPreviewRefactoring new
			withArguments: (self
					argumentsWithTransformations: (Array
							with: (self
									pushUpMethod: 'argumentsWithTransformations:'
									from: 'GtLToolForPreviewRefactoringExamples'
									to: 'ClassThatDoesNotExist')))
			inContext: (GtLToolExecutionContext new objectStorage: GtLObjectStorage new).
	self
		assertProblem: (self modelOf: call)
		withErrorMessage: 'Invalid transformations: Class not found: ClassThatDoesNotExist'.
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewWithSeveralInvalidTransformations [
	<gtExample>
	| call |
	call := self
			previewTransformations: {self pushUpInstanceVariableOfUnknownClassTransformation.
					self
						pushUpMethod: 'unknownSelector42'
						from: 'GtLToolForPreviewRefactoringExamples'
						to: 'GtLAbstractMagritteFunctionToolExamples'}.
	self
		assertProblem: (self modelOf: call)
		withErrorMessage: 'Invalid transformations: Class not found: ClassThatDoesNotExist; GtLToolForPreviewRefactoringExamples>>#unknownSelector42 is not found'.
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewWithUnknownTransformation [
	"A transformation that is none of the alternatives: the error lists their keys and its own"

	<gtExample>
	| transformation call error |
	transformation := Dictionary new
			at: 'RenameEverything' put: Dictionary new;
			yourself.
	call := self
			executeTool: GtLToolForPreviewRefactoring new
			withArguments: (self
					argumentsWithTransformations: (Array with: transformation))
			inContext: (GtLToolExecutionContext new objectStorage: GtLObjectStorage new).
	error := self modelOf: call.
	self assert: (error isKindOf: GtLJSONSchemaValidationErrorDomainObject).
	self assert: error path equals: #('transformations' 0).
	self assert: error messageText equals: error errorMessage.
	self
		assertNoAlternativeMessage: error errorMessage
		alternatives: #('AddClass' 'RenameClass' 'AddMethod' 'PushUpInstanceVariable' 'PushUpMethod' 'RemoveMethod' 'RenameMethod' 'RenameClassVariable' 'RenameInstanceVariable')
		keys: 'RenameEverything'.
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> previewWithoutObjectStorage [
	<gtExample>
	| call |
	call := self
			executeTool: GtLToolForPreviewRefactoring new
			withArguments: (self argumentsWithTransformations: (Array with: self addMethodTransformation)).
	self
		assertMissingInformation: (self modelOf: call)
		withModelName: 'objectStorage'
		errorMessage: 'Missing objectStorage'.
	^ call
]

{ #category : #helpers }
GtLToolForPreviewRefactoringExamples >> pushUpInstanceVariableOfUnknownClassTransformation [
	^(Dictionary new)
		at: 'PushUpInstanceVariable'
			put: ((Dictionary new)
					at: 'variableClassName' put: 'ClassThatDoesNotExist';
					at: 'variableNameToPushUp' put: 'unknownVariable';
					yourself);
		yourself
]

{ #category : #helpers }
GtLToolForPreviewRefactoringExamples >> pushUpMethod: aSelectorString from: aClassName to: aTargetClassName [
	^ Dictionary new
		at: 'PushUpMethod'
			put: (Dictionary new
					at: 'methodToPushUp' put: aClassName , '>>#' , aSelectorString;
					at: 'targetClassName' put: aTargetClassName;
					yourself);
		yourself
]

{ #category : #private }
GtLToolForPreviewRefactoringExamples >> refuseAddClassWith: aDictionary [
	^ self
		executeTool: GtLToolForPreviewRefactoring new
		withArguments: (self
				argumentsWithTransformations: {Dictionary new
							at: 'AddClass' put: aDictionary copy;
							yourself})
		inContext: (GtLToolExecutionContext new objectStorage: GtLObjectStorage new)
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> refuseAddClassWithInvalidSlotsOrSuperclass [
	"The slot names are checked as in the other class tools, and the superclass must be a class: not a trait, Trait or another global"

	<gtExample>
	| arguments call |
	arguments := Dictionary new
			at: 'targetClassName' put: 'GtLPreviewedExampleClass';
			at: 'superclassName' put: 'Object';
			at: 'packageName' put: 'Gt4LlmCore-Examples';
			at: 'instanceSlotNames' put: #('first' 'first');
			yourself.
	call := self refuseAddClassWith: arguments.
	self
		assertProblem: (self modelOf: call)
		withErrorMessage: 'Invalid transformations: first is given more than once in instanceSlotNames'.
	arguments at: 'instanceSlotNames' put: #('first').
	{'TGtLExampleTrait' -> 'TGtLExampleTrait is not a class'.
		'Trait' -> 'A class cannot have Trait as superclass'.
		'Transcript' -> 'Transcript is not a class'.
		'Object class' -> 'Class not found: Object class'}
		do: [ :each | 
			arguments at: 'superclassName' put: each key.
			call := self refuseAddClassWith: arguments.
			self
				assertProblem: (self modelOf: call)
				withErrorMessage: 'Invalid transformations: ' , each value ].
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> refuseInvalidAddClass [
	"The names of an added class are checked before the refactoring engine runs, and all the problems of a kind are named: the problems with the parameters first, then, once the parameters are valid, the problems with the code"

	<gtExample>
	| arguments call |
	arguments := Dictionary new
			at: 'targetClassName' put: 'Object';
			at: 'superclassName' put: 'GtLNoSuchSuperclass';
			at: 'packageName' put: ' ';
			yourself.
	call := self refuseAddClassWith: arguments.
	self
		assertProblem: (self modelOf: call)
		withErrorMessage: 'Invalid transformations: Missing package name'.
	arguments at: 'packageName' put: 'GtLNoSuchPackage'.
	call := self refuseAddClassWith: arguments.
	self
		assertProblem: (self modelOf: call)
		withErrorMessage: 'Invalid transformations: Object is already the name of a class or global variable; Class not found: GtLNoSuchSuperclass'.
	^ call
]

{ #category : #examples }
GtLToolForPreviewRefactoringExamples >> refuseInvalidAddMethod [
	"AddMethod checks the method as compileMethods does: a new method needs a protocol, and the source must parse"

	<gtExample>
	| addMethod newMethodCall syntaxErrorCall |
	addMethod := [ :aSource :aProtocol | 
		| fields |
		fields := Dictionary new
				at: 'methodClassName' put: 'GtLRewriteFixture';
				at: 'classSide' put: false;
				at: 'sourceCode' put: aSource;
				yourself.
		aProtocol ifNotNil: [ fields at: 'protocol' put: aProtocol ].
		self
			previewTransformations: {Dictionary new
						at: 'AddMethod' put: fields;
						yourself} ].
	newMethodCall := addMethod value: 'brandNewMethod ^ 1' value: nil.
	self
		assertProblem: (self modelOf: newMethodCall)
		withErrorMessage: 'Invalid transformations: GtLRewriteFixture>>#brandNewMethod is a new method: provide a protocol for it'.
	syntaxErrorCall := addMethod value: 'brokenMethod ^ (' value: 'examples'.
	self
		assert: ((self modelOf: syntaxErrorCall) errorMessage
				beginsWith: 'Invalid transformations: Syntax error while parsing the given method source code').
	^ newMethodCall
]

{ #category : #helpers }
GtLToolForPreviewRefactoringExamples >> removeMethod: aSelectorString from: aClassName [
	^ Dictionary new
		at: 'RemoveMethod'
			put: (Dictionary new
					at: 'methodToRemove' put: aClassName , '>>#' , aSelectorString;
					yourself);
		yourself
]
