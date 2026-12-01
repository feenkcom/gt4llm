Class {
	#name : #GtLToolForApplyRefactoringExamples,
	#superclass : #GtLAbstractMagritteFunctionToolExamples,
	#traits : 'TGtLExceptionDomainObjectAssertions',
	#classTraits : 'TGtLExceptionDomainObjectAssertions classTrait',
	#category : #'Gt4LlmCore-Examples'
}

{ #category : #private }
GtLToolForApplyRefactoringExamples >> addClassTransformationNamed: aClassName in: aPackageName [
	^ Dictionary new
		at: 'AddClass'
			put: (Dictionary new
					at: 'targetClassName' put: aClassName asString;
					at: 'superclassName' put: 'Object';
					at: 'packageName' put: aPackageName asString;
					at: 'instanceSlotNames' put: #('first' 'second');
					at: 'packageTagName' put: '';
					yourself);
		yourself
]

{ #category : #helpers }
GtLToolForApplyRefactoringExamples >> addMethodTransformationTo: aClassName [
	^ Dictionary new
		at: 'AddMethod'
			put: (Dictionary new
					at: 'methodClassName' put: aClassName;
					at: 'classSide' put: false;
					at: 'protocol' put: 'examples';
					at: 'sourceCode' put: 'appliedRefactoringMethod ^ 42';
					yourself);
		yourself
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyAddClass [
	"The applied refactoring reports the definition of the added class as its preview showed it. The class is added to a temporary package"

	<gtExample>
	^ self
		withDummyHierarchyDo: [ :aRootClass :aLeafClass | 
			| objectStorage objectId call targetObject newClassName newClass previewedDefinition appliedDefinition |
			newClassName := aRootClass name , 'Added'.
			objectStorage := GtLObjectStorage new.
			objectId := self
					previewTransformation: (self addClassTransformationNamed: newClassName in: aRootClass package name)
					in: objectStorage.
			previewedDefinition := (objectStorage objectAt: objectId) changes first
					newSource.
			call := self
					executeTool: GtLToolForApplyRefactoring new
					withArguments: (self argumentsWithObjectId: objectId)
					inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
			targetObject := self modelOf: call.
			self assert: targetObject class equals: GtLRefactoringResult.
			self assert: targetObject status equals: 'applied'.
			self assert: targetObject changesCount equals: 1.
			self assert: targetObject preview == (objectStorage objectAt: objectId).
			self assert: targetObject preview isApplied.
			newClass := Smalltalk globals classNamed: newClassName.
			self assert: newClass notNil.
			self assert: newClass superclass equals: Object.
			self assert: newClass instVarNames asArray equals: #(#first #second).
			self assert: newClass package equals: aRootClass package.
			appliedDefinition := (targetObject codeChangeResults
					detect: [ :each | each isKindOf: GtLClassModificationResult ]) llmNewSource.
			self assert: appliedDefinition equals: previewedDefinition.
			call ]
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyAddClassInTag [
	"An added class can go to a tag of its package; without instanceSlotNames, it has no slots"

	<gtExample>
	^ self
		withDummyHierarchyDo: [ :aRootClass :aLeafClass | 
			| objectStorage objectId newClassName call newClass previewedDefinition appliedDefinition |
			newClassName := aRootClass name , 'Tagged'.
			objectStorage := GtLObjectStorage new.
			objectId := self
					previewTransformation: (Dictionary new
							at: 'AddClass'
								put: (Dictionary new
										at: 'targetClassName' put: newClassName;
										at: 'superclassName' put: 'Object';
										at: 'packageName' put: aRootClass package name asString;
										at: 'packageTagName' put: 'Support';
										yourself);
							yourself)
					in: objectStorage.
			previewedDefinition := (objectStorage objectAt: objectId) changes first
					newSource.
			self assert: (previewedDefinition includesSubstring: 'tag: ''Support''').
			self assert: (previewedDefinition includesSubstring: 'slots: {}').
			self
				assert: (objectStorage objectAt: objectId) refactoringDescription
				equals: 'Add class ' , newClassName , ' as subclass of Object in tag Support'.
			call := self
					executeTool: GtLToolForApplyRefactoring new
					withArguments: (self argumentsWithObjectId: objectId)
					inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
			self assert: (self modelOf: call) status equals: 'applied'.
			newClass := Smalltalk globals classNamed: newClassName.
			self assert: newClass package equals: aRootClass package.
			self assert: newClass packageTag name equals: #Support.
			self assert: newClass instVarNames isEmpty.
			appliedDefinition := ((self modelOf: call) codeChangeResults
					detect: [ :each | each isKindOf: GtLClassModificationResult ]) llmNewSource.
			self assert: appliedDefinition equals: previewedDefinition.
			call ]
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyAddMethod [
	<gtExample>
	^ self
		withDummyHierarchyDo: [ :aRootClass :aLeafClass | 
			| objectStorage objectId call targetObject |
			objectStorage := GtLObjectStorage new.
			objectId := self previewAddMethodTo: aLeafClass in: objectStorage.
			call := self
					executeTool: GtLToolForApplyRefactoring new
					withArguments: (self argumentsWithObjectId: objectId)
					inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
			targetObject := self modelOf: call.
			self assert: targetObject class equals: GtLRefactoringResult.
			self assert: targetObject status equals: 'applied'.
			self assert: targetObject changesCount equals: 1.
			self assert: targetObject preview == (objectStorage objectAt: objectId).
			self assert: targetObject preview isApplied.
			self
				assert: (aLeafClass >> #appliedRefactoringMethod) sourceCode
				equals: 'appliedRefactoringMethod
	^ 42'.
			call ]
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyAddMethodWithoutChangesInResponse [
	"With includeChanges false, the response only tells the status and the objectId of the stored result: the code changes are not listed, but the result keeps them"

	<gtExample>
	^ self
		withDummyHierarchyDo: [ :aRootClass :aLeafClass | 
			| objectStorage objectId call report result arguments json |
			objectStorage := GtLObjectStorage new.
			objectId := self previewAddMethodTo: aLeafClass in: objectStorage.
			arguments := self argumentsWithObjectId: objectId.
			arguments at: 'displayOptions' put: {'includeChanges' -> false} asDictionary.
			call := self
					executeTool: GtLToolForApplyRefactoring new
					withArguments: arguments
					inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
			report := call result targetObject.
			self assert: report class equals: GtLRefactoringResultReport.
			self
				assert: report displayOptions class
				equals: GtLRefactoringResultDisplayOptions.
			self assert: report includesChanges not.
			result := self modelOf: call.
			self assert: result status equals: 'applied'.
			self assert: result codeChangeResults size equals: 1.
			json := report llmJsonObject.
			self
				assert: json keys asArray
				equals: #('status' 'refactoringName' 'refactoringDescription' 'changesCount' 'objectId').
			self assert: (json at: 'objectId') equals: result objectId.
			self assert: (json at: 'objectId') ~= objectId.
			self assert: (objectStorage objectAt: result objectId) == result.
			self assert: (aLeafClass includesSelector: #appliedRefactoringMethod).
			call ]
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyAfterClassRemoval [
	"The class of a previewed method was removed after the preview: the preview is outdated, so nothing is applied and it stays not applied. A preview that fails while applying is in #applyFailingPreviewResponse"

	<gtExample>
	| environment className objectStorage objectId call |
	environment := GtPharoDummyEnvironment withPackages: 1 classes: 1.
	className := environment anyDummyClass className asString.
	objectStorage := GtLObjectStorage new.
	[ objectId := self
			previewTransformation: (self addMethodTransformationTo: className)
			in: objectStorage ] ensure: [ self removeDummies: environment ].
	call := GtRefactoryChangeManager
			isolatedInstanceDuring: [ self applyPreviewWithId: objectId in: objectStorage ].
	self
		assertOutdated: (self modelOf: call)
		withId: objectId
		changesSincePreview: {className , ' (removed class)'}.
	self assert: (objectStorage objectAt: objectId) isApplied not.
	self
		assert: (objectStorage objectAt: objectId) applicationStatus
		equals: 'not applied'.
	^ call
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyFailingPreviewResponse [
	"When applying fails partway, the response says so with the error and lists the changes made before it, also when the changes were not wanted. The stored result tells the same, and the preview is not applied again"

	<gtExample>
	^ self
		withDummyHierarchyDo: [ :aRootClass :aLeafClass | 
			| anOtherEnvironment anOtherClass aNamespace storage preview arguments call json again |
			anOtherEnvironment := GtPharoDummiesGenerator
					withPackages: 1
					classHierarchy: 1.
			[ anOtherClass := anOtherEnvironment anyDummyLeafClass realClass.
			aNamespace := GtRBNamespace new.
			(aNamespace classFor: aLeafClass)
				compile: 'appliedBeforeError ^ 1'
				classified: #examples.
			(aNamespace classFor: anOtherClass)
				compile: 'failingMethod ^ 2'
				classified: #examples ] ensure: [ self removeDummies: anOtherEnvironment ].
			storage := GtLObjectStorage new.
			preview := GtLRefactoringPreview namespace: aNamespace.
			preview
				objectId: (storage
						addNewObject: preview
						reason: (GtLStoredObjectStringReason text: 'Refactoring preview')).
			arguments := self argumentsWithObjectId: preview objectId.
			arguments at: 'displayOptions' put: {'includeChanges' -> false} asDictionary.
			call := self
					executeTool: GtLToolForApplyRefactoring new
					withArguments: arguments
					inContext: (GtLToolExecutionContext new objectStorage: storage).
			json := self jsonOf: call.
			self assert: (json at: 'status') equals: 'failed'.
			self assert: (json at: 'errorMessage') notEmpty.
			self
				assert: ((json at: 'codeChanges') collect: [ :each | each at: 'target' ]) asArray
				equals: {aLeafClass name asString , '>>#appliedBeforeError'}.
			self
				assert: (storage objectAt: (json at: 'objectId')) status
				equals: 'failed'.
			again := self
					executeTool: GtLToolForApplyRefactoring new
					withArguments: (self argumentsWithObjectId: preview objectId)
					inContext: (GtLToolExecutionContext new objectStorage: storage).
			self
				assert: ((self modelOf: again) errorMessage
						includesSubstring: 'was already applied and failed').
			again := self
					executeTool: GtLToolForApplyRefactoring new
					withArguments: (self argumentsWithObjectId: (json at: 'objectId'))
					inContext: (GtLToolExecutionContext new objectStorage: storage).
			self
				assert: ((self modelOf: again) errorMessage
						includesSubstring: 'is the result of an applied refactoring, not a preview').
			json ]
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyNonRefactoringObject [
	<gtExample>
	| objectStorage objectId call |
	objectStorage := GtLObjectStorage new.
	objectId := objectStorage addNewObject: 42 reasonString: 'example object'.
	call := self
			executeTool: GtLToolForApplyRefactoring new
			withArguments: (self argumentsWithObjectId: objectId)
			inContext: (GtLToolExecutionContext new objectStorage: objectStorage).
	self
		assertProblem: (self modelOf: call)
		withErrorMessage: objectId , ' is not a refactoring preview'.
	^ call
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyOutdatedPreviewAfterAnotherApply [
	"Two previews of the same method, both computed before either is applied: the second holds the source of the method without the change of the first, so applying it would undo that change. It is refused and stays not applied; previewing it again keeps both changes"

	<gtExample>
	^ self
		withDummyHierarchyDo: [ :aRootClass :aLeafClass | 
			| storage firstId secondId call json againId source |
			aLeafClass
				compile: 'outdatedProbe ^ self firstProbe + self secondProbe'
				classified: #examples.
			storage := GtLObjectStorage new.
			firstId := self
					previewRewriteFrom: '`@r firstProbe'
					to: '`@r firstProbeRewritten'
					inClass: aLeafClass
					in: storage.
			secondId := self
					previewRewriteFrom: '`@r secondProbe'
					to: '`@r secondProbeRewritten'
					inClass: aLeafClass
					in: storage.
			self
				assert: (self modelOf: (self applyPreviewWithId: firstId in: storage)) status
				equals: 'applied'.
			call := self applyPreviewWithId: secondId in: storage.
			self
				assertOutdated: (self modelOf: call)
				withId: secondId
				changesSincePreview: {aLeafClass name asString , '>>#outdatedProbe (modified method)'}.
			json := self jsonOf: call.
			self
				assert: json keys asSet
				equals: #('errorMessage' 'changesSincePreview' 'changesSincePreviewCount') asSet.
			self assert: (storage objectAt: secondId) isApplied not.
			source := (aLeafClass >> #outdatedProbe) sourceCode.
			self assert: (source includesSubstring: 'firstProbeRewritten').
			self assert: (source includesSubstring: 'secondProbeRewritten') not.
			againId := self
					previewRewriteFrom: '`@r secondProbe'
					to: '`@r secondProbeRewritten'
					inClass: aLeafClass
					in: storage.
			self
				assert: (self modelOf: (self applyPreviewWithId: againId in: storage)) status
				equals: 'applied'.
			source := (aLeafClass >> #outdatedProbe) sourceCode.
			self assert: (source includesSubstring: 'firstProbeRewritten').
			self assert: (source includesSubstring: 'secondProbeRewritten').
			call ]
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyOutdatedPreviewAfterClassChange [
	"The class of a previewed method is a target too: the method was previewed against the definition of its class, such as its instance variables"

	<gtExample>
	^ self
		withDummyHierarchyDo: [ :aRootClass :aLeafClass | 
			| storage objectId call |
			storage := GtLObjectStorage new.
			objectId := self previewAddMethodTo: aLeafClass in: storage.
			aLeafClass addInstVarNamed: 'addedAfterPreview'.
			call := self applyPreviewWithId: objectId in: storage.
			self
				assertOutdated: (self modelOf: call)
				withId: objectId
				changesSincePreview: {aLeafClass name asString , ' (changed class)'}.
			self assert: (aLeafClass includesSelector: #appliedRefactoringMethod) not.
			call ]
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyOutdatedPreviewAfterClassCommentChange [
	"The comment of the class of a previewed method counts too, as the descriptions of the preview tools say: the preview is refused"

	<gtExample>
	^ self
		withDummyHierarchyDo: [ :aRootClass :aLeafClass | 
			| storage objectId call |
			storage := GtLObjectStorage new.
			objectId := self previewAddMethodTo: aLeafClass in: storage.
			aLeafClass comment: 'Changed after the preview'.
			call := self applyPreviewWithId: objectId in: storage.
			self
				assertOutdated: (self modelOf: call)
				withId: objectId
				changesSincePreview: {aLeafClass name asString , ' (changed class comment)'}.
			self assert: (aLeafClass includesSelector: #appliedRefactoringMethod) not.
			call ]
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyOutdatedPreviewAfterMethodCompilation [
	"A method compiled after the preview, as compileMethods does, is a change that the preview does not know: applying the AddMethod would replace it"

	<gtExample>
	^ self
		withDummyHierarchyDo: [ :aRootClass :aLeafClass | 
			| storage objectId call |
			storage := GtLObjectStorage new.
			objectId := self previewAddMethodTo: aLeafClass in: storage.
			aLeafClass compile: 'appliedRefactoringMethod ^ 7' classified: #examples.
			call := self applyPreviewWithId: objectId in: storage.
			self
				assertOutdated: (self modelOf: call)
				withId: objectId
				changesSincePreview: {aLeafClass name asString
							, '>>#appliedRefactoringMethod (added method)'}.
			self
				assert: (aLeafClass >> #appliedRefactoringMethod) sourceCode
				equals: 'appliedRefactoringMethod ^ 7'.
			call ]
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyOutdatedPreviewAfterSnippetChange [
	"A Lepiter snippet that the preview changes, edited after the preview: applying the preview would replace the edit"

	<gtExample>
	| aPage aSnippet aNamespace storage preview call |
	aPage := LePage named: 'Outdated preview'.
	LeDatabase new addPage: aPage.
	aSnippet := LeTextSnippet string: 'Previewed text'.
	aPage addSnippet: aSnippet.
	aNamespace := GtRBNamespace new.
	aNamespace changes
		addChange: (LeSnippetChange new
				snippet: aSnippet;
				newSource: 'Rewritten text';
				yourself).
	storage := GtLObjectStorage new.
	preview := GtLRefactoringPreview namespace: aNamespace.
	preview
		objectId: (storage
				addNewObject: preview
				reason: (GtLStoredObjectStringReason text: 'Refactoring preview')).
	aSnippet string: 'Edited after the preview'.
	call := self applyPreviewWithId: preview objectId in: storage.
	self
		assertOutdated: (self modelOf: call)
		withId: preview objectId
		changesSincePreview: {'snippet ' , aSnippet uidString
					, ' in page Outdated preview (modified snippet)'}.
	self assert: aSnippet text asString equals: 'Edited after the preview'.
	^ call
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyOutdatedPreviewListsTheFirstChanges [
	"An outdated preview of many methods lists the first 20 changes since the preview and counts all of them; its message names the first three"

	<gtExample>
	^ self
		withDummyHierarchyDo: [ :aRootClass :aLeafClass | 
			| storage objectId call outdated |
			1
				to: 21
				do: [ :i | 
					aLeafClass
						compile: 'probe' , i printString , ' ^ self probeToRewrite'
						classified: #examples ].
			storage := GtLObjectStorage new.
			objectId := self
					previewRewriteFrom: '`@r probeToRewrite'
					to: '`@r rewrittenProbe'
					inClass: aLeafClass
					in: storage.
			1
				to: 21
				do: [ :i | 
					aLeafClass
						compile: 'probe' , i printString , ' ^ self probeEditedAfterThePreview'
						classified: #examples ].
			call := self applyPreviewWithId: objectId in: storage.
			outdated := self modelOf: call.
			self assert: outdated class equals: GtLPreviewIsOutdatedDomainObject.
			self assert: outdated changesSincePreviewCount equals: 21.
			self assert: outdated changesSincePreview size equals: 20.
			self
				assert: (outdated changesSincePreview
						allSatisfy: [ :each | each endsWith: ' (modified method)' ]).
			self
				assert: outdated errorMessage
				equals: objectId
						, ' is outdated: 21 methods, classes or snippets that it changes were changed after the preview ('
						, (', ' join: (outdated changesSincePreview first: 3))
						, ', ...). Applying it would overwrite these changes, so nothing was applied. Preview the refactoring again: the new preview starts from the code as it is now'.
			self
				assert: ((aLeafClass >> #probe1) sourceCode
						includesSubstring: 'probeEditedAfterThePreview').
			call ]
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyPreviewAfterChangeOfAnotherMethod [
	"Only the targets of the preview are checked: a change of another method of the same class does not make the preview outdated, also when the method now matches the rewrite; it is left as it is"

	<gtExample>
	^ self
		withDummyHierarchyDo: [ :aRootClass :aLeafClass | 
			| storage objectId call |
			aLeafClass
				compile: 'previewedProbe ^ self probeToRewrite'
				classified: #examples.
			aLeafClass compile: 'otherProbe ^ 1' classified: #examples.
			storage := GtLObjectStorage new.
			objectId := self
					previewRewriteFrom: '`@r probeToRewrite'
					to: '`@r rewrittenProbe'
					inClass: aLeafClass
					in: storage.
			aLeafClass compile: 'otherProbe ^ self probeToRewrite' classified: #examples.
			call := self applyPreviewWithId: objectId in: storage.
			self assert: (self modelOf: call) status equals: 'applied'.
			self
				assert: ((aLeafClass >> #previewedProbe) sourceCode includesSubstring: 'rewrittenProbe').
			self
				assert: (aLeafClass >> #otherProbe) sourceCode
				equals: 'otherProbe ^ self probeToRewrite'.
			call ]
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyPreviewAfterRecompilingTheSameSource [
	"The targets are compared by source: a method recompiled with the same source after the preview does not make it outdated"

	<gtExample>
	^ self
		withDummyHierarchyDo: [ :aRootClass :aLeafClass | 
			| storage objectId call |
			aLeafClass
				compile: 'previewedProbe ^ self probeToRewrite'
				classified: #examples.
			storage := GtLObjectStorage new.
			objectId := self
					previewRewriteFrom: '`@r probeToRewrite'
					to: '`@r rewrittenProbe'
					inClass: aLeafClass
					in: storage.
			aLeafClass
				compile: 'previewedProbe ^ self probeToRewrite'
				classified: #examples.
			call := self applyPreviewWithId: objectId in: storage.
			self assert: (self modelOf: call) status equals: 'applied'.
			self
				assert: ((aLeafClass >> #previewedProbe) sourceCode includesSubstring: 'rewrittenProbe').
			call ]
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyPreviewLeavesCodeAddedAfterThePreview [
	"The limit of the check: a method added after the preview that the rewrite would also change is not one of its targets. The preview is applied, and the added method keeps the old code; previewing again covers it"

	<gtExample>
	^ self
		withDummyHierarchyDo: [ :aRootClass :aLeafClass | 
			| storage objectId call |
			aLeafClass
				compile: 'previewedProbe ^ self probeToRewrite'
				classified: #examples.
			storage := GtLObjectStorage new.
			objectId := self
					previewRewriteFrom: '`@r probeToRewrite'
					to: '`@r rewrittenProbe'
					inClass: aLeafClass
					in: storage.
			aLeafClass
				compile: 'addedLaterProbe ^ self probeToRewrite'
				classified: #examples.
			call := self applyPreviewWithId: objectId in: storage.
			self assert: (self modelOf: call) status equals: 'applied'.
			self
				assert: ((aLeafClass >> #previewedProbe) sourceCode includesSubstring: 'rewrittenProbe').
			self
				assert: (aLeafClass >> #addedLaterProbe) sourceCode
				equals: 'addedLaterProbe ^ self probeToRewrite'.
			call ]
]

{ #category : #helpers }
GtLToolForApplyRefactoringExamples >> applyPreviewWithId: anObjectId in: anObjectStorage [
	^ self
		executeTool: GtLToolForApplyRefactoring new
		withArguments: (self argumentsWithObjectId: anObjectId)
		inContext: (GtLToolExecutionContext new objectStorage: anObjectStorage)
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyPushUpMethodResponse [
	"What an agent gets when it applies a preview with a changes list: the status, the refactoring, the objectId of the stored result and each change made in the image, with its kind and target. The result keeps the same changes"

	<gtExample>
	^ self
		withDummyHierarchyDo: [ :aRootClass :aLeafClass | 
			| storage objectId call json result |
			aLeafClass compile: 'pushedUpMethod ^ 42' classified: #examples.
			storage := GtLObjectStorage new.
			objectId := self
					previewTransformation: (Dictionary new
							at: 'PushUpMethod'
								put: (Dictionary new
										at: 'methodToPushUp' put: aLeafClass name asString , '>>#pushedUpMethod';
										at: 'targetClassName' put: aRootClass name asString;
										yourself);
							yourself)
					in: storage.
			call := self
					executeTool: GtLToolForApplyRefactoring new
					withArguments: (self argumentsWithObjectId: objectId)
					inContext: (GtLToolExecutionContext new objectStorage: storage).
			json := self jsonOf: call.
			self
				assert: json keys asSet
				equals: #('status' 'refactoringName' 'refactoringDescription' 'changesCount' 'objectId' 'codeChanges')
						asSet.
			self assert: (json at: 'status') equals: 'applied'.
			result := storage objectAt: (json at: 'objectId').
			self assert: result == (self modelOf: call).
			self assert: result preview == (storage objectAt: objectId).
			self
				assert: ((json at: 'codeChanges')
						collect: [ :each | (each at: 'kind') -> (each at: 'target') ]) asArray
				equals: {'added method' -> (aRootClass name asString , '>>#pushedUpMethod').
						'removed method' -> (aLeafClass name asString , '>>#pushedUpMethod')}.
			self assert: result codeChangeResults size equals: 2.
			json ]
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyTwice [
	"An applied preview is not applied again: the refusal names its result, whose changes are in the image"

	<gtExample>
	^ self
		withDummyHierarchyDo: [ :aRootClass :aLeafClass | 
			| objectStorage objectId context first call |
			objectStorage := GtLObjectStorage new.
			objectId := self previewAddMethodTo: aLeafClass in: objectStorage.
			context := GtLToolExecutionContext new objectStorage: objectStorage.
			first := self
					executeTool: GtLToolForApplyRefactoring new
					withArguments: (self argumentsWithObjectId: objectId)
					inContext: context.
			call := self
					executeTool: GtLToolForApplyRefactoring new
					withArguments: (self argumentsWithObjectId: objectId)
					inContext: context.
			self
				assertProblem: (self modelOf: call)
				withErrorMessage: objectId , ' was already applied (result ' , (self modelOf: first) objectId
						, '): its changes are in the image'.
			call ]
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyWithEmptyObjectId [
	<gtExample>
	| call |
	call := self
			executeTool: GtLToolForApplyRefactoring new
			withArguments: (self argumentsWithObjectId: '   ')
			inContext: (GtLToolExecutionContext new objectStorage: GtLObjectStorage new).
	self
		assertMissingArgument: (self modelOf: call)
		withArgumentName: 'objectId'
		errorMessage: 'Missing argument called objectId'.
	^ call
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyWithInvalidDisplayOption [
	"The JSON schema refuses a negative limit before the tool runs"

	<gtExample>
	| call arguments |
	arguments := self argumentsWithObjectId: 'abc123'.
	arguments at: 'displayOptions' put: {'methodsLimit' -> -1} asDictionary.
	call := self
			executeTool: GtLToolForApplyRefactoring new
			withArguments: arguments
			inContext: (GtLToolExecutionContext new objectStorage: GtLObjectStorage new).
	self
		assert: (self modelOf: call) class
		equals: GtLJSONSchemaValidationErrorDomainObject.
	self
		assert: (self modelOf: call) errorMessage
		equals: '@[displayOptions/methodsLimit] smaller than minimum [0]'.
	^ call
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyWithMissingObjectId [
	<gtExample>
	| call |
	call := self
			executeTool: GtLToolForApplyRefactoring new
			withArguments: Dictionary new
			inContext: (GtLToolExecutionContext new objectStorage: GtLObjectStorage new).
	self
		assertMissingRequiredProperties: (self modelOf: call)
		withPropertyNames: #('objectId')
		path: #(nil)
		errorMessage: 'required properties missing [objectId]'.
	^ call
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyWithUnknownObjectId [
	<gtExample>
	| call |
	call := self
			executeTool: GtLToolForApplyRefactoring new
			withArguments: (self argumentsWithObjectId: 'missing-object-id')
			inContext: (GtLToolExecutionContext new objectStorage: GtLObjectStorage new).
	self
		assertMissingObject: (self modelOf: call)
		withObjectName: 'missing-object-id'
		errorMessage: 'missing-object-id is not found'.
	^ call
]

{ #category : #examples }
GtLToolForApplyRefactoringExamples >> applyWithoutObjectStorage [
	<gtExample>
	| call |
	call := self
			executeTool: GtLToolForApplyRefactoring new
			withArguments: (self argumentsWithObjectId: 'missing-object-id').
	self
		assertMissingInformation: (self modelOf: call)
		withModelName: 'objectStorage'
		errorMessage: 'Missing objectStorage'.
	^ call
]

{ #category : #helpers }
GtLToolForApplyRefactoringExamples >> argumentsWithObjectId: aString [
	^(Dictionary new)
		at: 'objectId' put: aString;
		yourself
]

{ #category : #helpers }
GtLToolForApplyRefactoringExamples >> assertOutdated: aDomainObject withId: anObjectId changesSincePreview: anArray [
	self assert: aDomainObject isGtLlmErrorDomainObject.
	self assert: aDomainObject class equals: GtLPreviewIsOutdatedDomainObject.
	self assert: aDomainObject previewObjectId equals: anObjectId.
	self assert: aDomainObject changesSincePreview asArray equals: anArray.
	self assert: aDomainObject changesSincePreviewCount equals: anArray size.
	self
		assert: aDomainObject errorMessage
		equals: anObjectId
				, ' is outdated: a method, class or snippet that it changes was changed after the preview ('
				, anArray first
				, '). Applying it would overwrite this change, so nothing was applied. Preview the refactoring again: the new preview starts from the code as it is now'
]

{ #category : #support }
GtLToolForApplyRefactoringExamples >> executeTool: aTool withArguments: aDictionary inContext: aContext [
	"Applying changes the image: keep the changes out of the global undo/redo history"

	^ GtRefactoryChangeManager
		isolatedInstanceDuring: [ super
				executeTool: aTool
				withArguments: aDictionary
				inContext: aContext ]
]

{ #category : #private }
GtLToolForApplyRefactoringExamples >> previewAddMethodTo: aClass in: anObjectStorage [
	^ self
		previewTransformation: (self addMethodTransformationTo: aClass name asString)
		in: anObjectStorage
]

{ #category : #helpers }
GtLToolForApplyRefactoringExamples >> previewRewriteFrom: aFromString to: aToString inClass: aClass in: anObjectStorage [
	| call |
	call := self
			executeTool: GtLToolForPreviewRewrite new
			withArguments: (Dictionary new
					at: 'from' put: aFromString;
					at: 'to' put: aToString;
					at: 'isMethodPattern' put: false;
					at: 'className' put: aClass name asString;
					at: 'packageName' put: '';
					yourself)
			inContext: (GtLToolExecutionContext new objectStorage: anObjectStorage).
	^ (self modelOf: call) objectId
]

{ #category : #helpers }
GtLToolForApplyRefactoringExamples >> previewTransformation: aTransformation in: anObjectStorage [
	| call |
	call := self
			executeTool: GtLToolForPreviewRefactoring new
			withArguments: (Dictionary new
					at: 'transformations' put: (Array with: aTransformation);
					yourself)
			inContext: (GtLToolExecutionContext new objectStorage: anObjectStorage).
	^ (self modelOf: call) objectId
]
