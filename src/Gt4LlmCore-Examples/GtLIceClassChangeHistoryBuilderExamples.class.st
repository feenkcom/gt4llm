Class {
	#name : #GtLIceClassChangeHistoryBuilderExamples,
	#superclass : #Object,
	#category : #'Gt4LlmCore-Examples-Summarizers'
}

{ #category : #fixtures }
GtLIceClassChangeHistoryBuilderExamples class >> diffFixture [
	^ self diffTarget
]

{ #category : #fixtures }
GtLIceClassChangeHistoryBuilderExamples class >> diffTarget [
	^ 1
]

{ #category : #'private - assertions' }
GtLIceClassChangeHistoryBuilderExamples >> assertDiffPane: anEditorId shows: aSource in: aScripter [
	aScripter
		checkStep: [ :step | 
			step
				// GtMethodDiffElement;
				// anEditorId;
				do: [ :editor | self assert: editor text asString equals: aSource ] ]
]

{ #category : #'private - assertions' }
GtLIceClassChangeHistoryBuilderExamples >> assertDiffTargetIn: anEditorId in: aScripter [
	aScripter
		clickStep: [ :step | 
			step
				// anEditorId;
				// (GtPharoMethodExpanderId indexed: 1) ].
	aScripter
		checkStep: [ :step | 
			step
				// anEditorId;
				// (GtPharoEmbeddedMethodId indexed: 1);
				do: [ :coderElement | 
					self
						assert: coderElement textualCoderViewModel coder compiledMethod
								== (self class class >> #diffTarget) ] ]
]

{ #category : #asserting }
GtLIceClassChangeHistoryBuilderExamples >> assertExpandedSource: aSource in: anEditorId saveTo: aBehavior in: aScripter [
	aScripter
		clickStep: [ :step | 
			step
				// anEditorId;
				// (GtPharoMethodExpanderId indexed: 1) ].
	aScripter
		checkStep: [ :step | 
			step
				// anEditorId;
				// (GtPharoEmbeddedMethodId indexed: 1);
				do: [ :coderElement | 
					| viewModel editor |
					self assert: (coderElement isKindOf: GtExpandableMethodCoderElement).
					viewModel := coderElement textualCoderViewModel.
					editor := (coderElement query // GtSourceCoderEditorInnerId) anyOne.
					self assert: editor text asString equals: aSource.
					self assert: editor isReadOnly equals: aBehavior isNil.
					self assert: viewModel isSaveEnabled equals: aBehavior notNil.
					aBehavior
						ifNotNil: [ self assert: viewModel defaultCompilationBehavior == aBehavior ] ] ]
]

{ #category : #'private - assertions' }
GtLIceClassChangeHistoryBuilderExamples >> assertMixedHistory: aHistory [
	| classChange originalClass updatedClass instanceMethod classMethod addedMethod removedMethod variableHistories stableSlot |
	self assert: aHistory targetClassName asSymbol equals: self targetClassName.
	self assert: aHistory behaviourChanges size equals: 1.
	classChange := aHistory initialBehaviourChange changeResult.
	originalClass := classChange originalClass.
	updatedClass := classChange updatedClass.
	self
		assert: (originalClass instanceSlotNames collect: #asSymbol) asSet
		equals: #(stableSlot removedSlot movedSlot) asSet.
	self
		assert: (updatedClass instanceSlotNames collect: #asSymbol) asSet
		equals: #(stableSlot addedSlot) asSet.
	self
		assert: (originalClass classSlotNames collect: #asSymbol) asSet
		equals: #(removedClassSlot) asSet.
	self
		assert: (updatedClass classSlotNames collect: #asSymbol) asSet
		equals: #(movedSlot addedClassSlot) asSet.
	self
		assert: (originalClass classVariableNames collect: #asSymbol) asSet
		equals: #(OldShared) asSet.
	self
		assert: (updatedClass classVariableNames collect: #asSymbol) asSet
		equals: #(NewShared) asSet.
	variableHistories := aHistory variableChangeHistories.
	self assert: variableHistories size equals: 9.
	stableSlot := variableHistories
			historyForVariableNamed: #stableSlot
			type: GtLInstanceSlotType uniqueInstance.
	self assert: stableSlot notNil.
	self assert: stableSlot changes isEmpty.
	self assert: aHistory methodHistories size equals: 4.
	instanceMethod := self
			methodHistoryNamed: #sharedSelector
			classSide: false
			in: aHistory.
	classMethod := self
			methodHistoryNamed: #sharedSelector
			classSide: true
			in: aHistory.
	addedMethod := self
			methodHistoryNamed: #addedMethod
			classSide: false
			in: aHistory.
	removedMethod := self
			methodHistoryNamed: #removedMethod
			classSide: false
			in: aHistory.
	self
		assert: instanceMethod initialChange changeResult oldStateMethodSourceCode
		equals: 'sharedSelector self removedMethod. ^ removedSlot'.
	self
		assert: instanceMethod latestChange changeResult newStateMethodSourceCode
		equals: 'sharedSelector self addedMethod. ^ addedSlot'.
	self
		assert: classMethod initialChange changeResult oldStateMethodSourceCode
		equals: 'sharedSelector ^ removedClassSlot + OldShared'.
	self
		assert: classMethod latestChange changeResult newStateMethodSourceCode
		equals: 'sharedSelector ^ movedSlot + NewShared + addedClassSlot'.
	self assert: addedMethod isInitialChangeAddition.
	self
		assert: addedMethod latestChange changeResult newStateMethodSourceCode
		equals: 'addedMethod ^ addedSlot'.
	self assert: removedMethod isLatestChangeRemoval.
	self
		assert: removedMethod initialChange changeResult oldStateMethodSourceCode
		equals: 'removedMethod ^ removedSlot'
]

{ #category : #'private - fixtures' }
GtLIceClassChangeHistoryBuilderExamples >> classDefinitionWithInstanceSlots: instanceSlots classSlots: classSlots classVariables: classVariables [
	^ (MCClassDefinition named: self targetClassName)
		packageName: self packageName;
		instVarNames: instanceSlots;
		classInstVarNames: classSlots;
		classVarNames: classVariables;
		yourself
]

{ #category : #'private - fixtures' }
GtLIceClassChangeHistoryBuilderExamples >> classSideNodeIn: aPackageNode [
	^ aPackageNode / (self targetClassName , ' class')
]

{ #category : #examples }
GtLIceClassChangeHistoryBuilderExamples >> historyForMethodOnlyChange [
	<gtExample>
	<return: #GtLClassChangeHistory>
	| original updated diff classNode history blueprint |
	original := self originalDefinitions.
	updated := original copy.
	updated
		at: 2
		put: (self
				methodDefinitionNamed: #sharedSelector
				classSide: false
				source: 'sharedSelector ^ 42').
	diff := self iceDiffFrom: original to: updated.
	classNode := self instanceClassNodeIn: diff.
	self assert: classNode value isNoModification.
	history := GtLIceClassChangeHistoryBuilder historyFor: classNode.
	self assert: history hasOnlyMethodChanges.
	self assert: history methodHistories size equals: 1.
	self
		assert: history methodHistories first latestChange changeResult newStateMethodSourceCode
		equals: 'sharedSelector ^ 42'.
	blueprint := GtLClassChangeBlueprint on: history.
	self
		assert: (history variableChangeHistories collect: [ :slot | slot variableName asSymbol ])
				asSet
		equals: #(stableSlot removedSlot movedSlot removedClassSlot OldShared) asSet.
	self
		assert: (blueprint variableHistories
				allSatisfy: [ :slot | (blueprint nodeStatuses at: slot) = #unchanged ]).
	^ history
]

{ #category : #examples }
GtLIceClassChangeHistoryBuilderExamples >> historyFromBothSides [
	<gtExample>
	<return: #GtLClassChangeHistory>
	| diff instanceHistory classHistory |
	diff := self iceClassDiff.
	instanceHistory := GtLIceClassChangeHistoryBuilder
			historyFor: (self instanceClassNodeIn: diff).
	classHistory := GtLIceClassChangeHistoryBuilder
			historyFor: (self classSideNodeIn: diff).
	self assertMixedHistory: instanceHistory.
	self assertMixedHistory: classHistory.
	^ instanceHistory
]

{ #category : #fixtures }
GtLIceClassChangeHistoryBuilderExamples >> historyWithRemovedSelfSend [
	| history builder |
	history := GtLClassChangeHistory new
			targetClassName: self targetClassName;
			yourself.
	builder := GtLIceClassChangeHistoryBuilder new.
	{#foo -> 'foo ^ self bar'.
		#bar -> 'bar ^ 1'}
		do: [ :entry | 
			| definition |
			definition := IceMethodDefinition
					className: self targetClassName
					classIsMeta: false
					protocol: 'fixtures'
					name: entry key
					sourceCode: entry value.
			history
				addMethodHistory: (builder
						methodHistoryFor: (IceRemoval definition: definition)
						previousClass: nil
						updatedClass: nil) ].
	^ history
]

{ #category : #examples }
GtLIceClassChangeHistoryBuilderExamples >> iceBlueprintView [
	<gtExample>
	<return: #GtPhlowCanvassableView>
	| diff instanceNode methodNode emptyView view blueprint history changed added removed |
	diff := self iceClassDiff.
	instanceNode := self instanceClassNodeIn: diff.
	methodNode := instanceNode / #sharedSelector.
	emptyView := GtPhlowView empty.
	self assert: (GtLIceClassChangeHistoryBuilder historyFor: diff) isNil.
	self assert: (GtLIceClassChangeHistoryBuilder historyFor: methodNode) isNil.
	self
		assert: (diff gtViewClassBlueprintFor: emptyView) class
		equals: emptyView class.
	self
		assert: (methodNode gtViewClassBlueprintFor: emptyView) class
		equals: emptyView class.
	view := (self classSideNodeIn: diff) gtViewClassBlueprintFor: emptyView.
	self assert: (view isKindOf: GtPhlowCanvassableView).
	self assert: view title equals: 'Class Blueprint'.
	blueprint := view stencilBuilder build.
	self assert: (blueprint isKindOf: GtLClassChangeBlueprint).
	history := blueprint classHistory.
	self assertMixedHistory: history.
	changed := self
			methodHistoryNamed: #sharedSelector
			classSide: false
			in: history.
	added := self
			methodHistoryNamed: #addedMethod
			classSide: false
			in: history.
	removed := self
			methodHistoryNamed: #removedMethod
			classSide: false
			in: history.
	self
		assert: (blueprint relationshipStatuses
				at: {changed.
						added})
		equals: #added.
	self
		assert: (blueprint relationshipStatuses
				at: {changed.
						removed})
		equals: #removed.
	self assert: view stencilBuilder asElement children isNotEmpty.
	^ view
]

{ #category : #examples }
GtLIceClassChangeHistoryBuilderExamples >> iceClassDiff [
	<gtExample>
	<return: #IceNode>
	| diff instanceNode classNode |
	diff := self iceDiffFrom: self originalDefinitions to: self updatedDefinitions.
	instanceNode := self instanceClassNodeIn: diff.
	classNode := self classSideNodeIn: diff.
	self assert: (Smalltalk globals includesKey: self targetClassName) not.
	self assert: instanceNode value isModification.
	self assert: classNode value isModification.
	self assert: (instanceNode / #sharedSelector) value isModification.
	self assert: (classNode / #sharedSelector) value isModification.
	self assert: (instanceNode / #addedMethod) value isAddition.
	self assert: (instanceNode / #removedMethod) value isRemoval.
	self assert: (instanceNode / #unchangedMethod) value isNoModification.
	^ diff
]

{ #category : #examples }
GtLIceClassChangeHistoryBuilderExamples >> iceClassDiffUsesPlainDiff [
	<gtExample>
	| node view diff |
	node := self instanceClassNodeIn: self iceClassDiff.
	view := node gtViewTwoPanesDiffFor: GtPhlowView empty.
	view
		asElementDo: [ :element | diff := (element query // GtDiffElement) anyOne ].
	self assert: diff class equals: GtDiffElement.
	self assert: diff fromLabel equals: 'Repository:'.
	self assert: diff toLabel equals: 'Working Copy (local):'.
	^ diff
]

{ #category : #'private - fixtures' }
GtLIceClassChangeHistoryBuilderExamples >> iceDiffFrom: originalDefinitions to: updatedDefinitions [
	^ IceDiff new
		mergedTreeOf: (self packageNodeWithDefinitions: updatedDefinitions)
		with: (self packageNodeWithDefinitions: originalDefinitions)
]

{ #category : #examples }
GtLIceClassChangeHistoryBuilderExamples >> iceMethodDiffUsesClassSideContext [
	<gtExample>
	| node view scripter |
	node := self methodDiffFixtureNode.
	view := node gtViewTwoPanesDiffFor: GtPhlowView empty.
	scripter := self
			scripterForDiffView: view
			fromLabel: 'Repository:'
			toLabel: 'Working Copy (local):'.
	self
		assertDiffPane: GtDiffOldTextId
		shows: node value rightContents
		in: scripter.
	self
		assertDiffPane: GtDiffNewTextId
		shows: node value leftContents
		in: scripter.
	self assertDiffTargetIn: GtDiffNewTextId in: scripter.
	^ scripter
]

{ #category : #'private - fixtures' }
GtLIceClassChangeHistoryBuilderExamples >> instanceClassNodeIn: aPackageNode [
	^ aPackageNode / self targetClassName
]

{ #category : #examples }
GtLIceClassChangeHistoryBuilderExamples >> methodChangeHistoryDiffForAnAddition [
	<gtExample>
	| classHistory history view scripter |
	classHistory := GtLIceClassChangeHistoryBuilder
			historyFor: (self instanceClassNodeIn: self iceClassDiff).
	history := self
			methodHistoryNamed: #addedMethod
			classSide: false
			in: classHistory.
	view := history gtDiffFor: GtPhlowView empty.
	scripter := self
			scripterForDiffView: view
			fromLabel: 'Initial version'
			toLabel: 'Changed version'.
	self
		assertDiffPane: GtDiffOldTextId
		shows: ''
		in: scripter.
	self
		assertDiffPane: GtDiffNewTextId
		shows: 'addedMethod ^ addedSlot'
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtLIceClassChangeHistoryBuilderExamples >> methodChangeHistoryDiffUsesClassSideContext [
	<gtExample>
	| history view scripter |
	history := self methodDiffFixtureHistory.
	view := history gtDiffFor: GtPhlowView empty.
	scripter := self
			scripterForDiffView: view
			fromLabel: 'Initial version'
			toLabel: 'Changed version'.
	self
		assertDiffPane: GtDiffOldTextId
		shows: 'diffFixture ^ self diffTarget + 1'
		in: scripter.
	self
		assertDiffPane: GtDiffNewTextId
		shows: 'diffFixture ^ self diffTarget + 2'
		in: scripter.
	self assertDiffTargetIn: GtDiffOldTextId in: scripter.
	^ scripter
]

{ #category : #examples }
GtLIceClassChangeHistoryBuilderExamples >> methodChangeHistoryDiffWithCurrentUsesClassSideContext [
	<gtExample>
	| history view scripter |
	history := self methodDiffFixtureHistory.
	view := history gtDiffWithCurrentVersionFor: GtPhlowView empty.
	scripter := self
			scripterForDiffView: view
			fromLabel: 'Image content:'
			toLabel: 'Change content:'.
	self
		assertDiffPane: GtDiffOldTextId
		shows: (self class class >> #diffFixture) sourceCode
		in: scripter.
	self
		assertDiffPane: GtDiffNewTextId
		shows: 'diffFixture ^ self diffTarget + 2'
		in: scripter.
	self assertDiffTargetIn: GtDiffOldTextId in: scripter.
	^ scripter
]

{ #category : #'private - fixtures' }
GtLIceClassChangeHistoryBuilderExamples >> methodDefinitionNamed: aSelector classSide: isClassSide source: aSource [
	^ MCMethodDefinition
		className: self targetClassName
		classIsMeta: isClassSide
		selector: aSelector
		category: 'accessing'
		timeStamp: ''
		source: aSource
]

{ #category : #'private - fixtures' }
GtLIceClassChangeHistoryBuilderExamples >> methodDiffFixtureHistory [
	^ GtLIceClassChangeHistoryBuilder new
		methodHistoryFor: self methodDiffFixtureNode value
		previousClass: nil
		updatedClass: nil
]

{ #category : #'private - fixtures' }
GtLIceClassChangeHistoryBuilderExamples >> methodDiffFixtureNode [
	| before after |
	before := IceMethodDefinition
			className: self class name
			classIsMeta: true
			protocol: 'fixtures'
			name: #diffFixture
			sourceCode: 'diffFixture ^ self diffTarget + 1'.
	after := IceMethodDefinition
			className: self class name
			classIsMeta: true
			protocol: 'fixtures'
			name: #diffFixture
			sourceCode: 'diffFixture ^ self diffTarget + 2'.
	^ IceNode value: (IceModification left: after right: before)
]

{ #category : #examples }
GtLIceClassChangeHistoryBuilderExamples >> methodHistoryExpandsEachPanesRecordedSource [
	<gtExample>
	| tool view scripter |
	tool := self modifiedSelfSendDiffFixture.
	view := GtPhlowView empty
			on: tool object
			perform: #gtDiffFor:context:
			withContext: tool objectHolder context.
	scripter := self
			scripterForDiffView: view
			fromLabel: 'Initial version'
			toLabel: 'Changed version'.
	self
		assertExpandedSource: 'diffTarget ^ 2'
		in: GtDiffOldTextId
		saveTo: self class classSide
		in: scripter.
	self
		assertExpandedSource: 'diffTarget ^ 3'
		in: GtDiffNewTextId
		saveTo: self class classSide
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtLIceClassChangeHistoryBuilderExamples >> methodHistoryExpandsLiveAndRecordedSourceWithCurrent [
	<gtExample>
	| tool view scripter |
	tool := self modifiedSelfSendDiffFixture.
	view := GtPhlowView empty
			on: tool object
			perform: #gtDiffWithCurrentVersionFor:context:
			withContext: tool objectHolder context.
	scripter := self
			scripterForDiffView: view
			fromLabel: 'Image content:'
			toLabel: 'Change content:'.
	self assertDiffTargetIn: GtDiffOldTextId in: scripter.
	self
		assertExpandedSource: 'diffTarget ^ 3'
		in: GtDiffNewTextId
		saveTo: self class classSide
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtLIceClassChangeHistoryBuilderExamples >> methodHistoryExpandsRemovedSelfSendFromClassInspector [
	<gtExample>
	| scripter history |
	history := self historyWithRemovedSelfSend.
	scripter := BlScripter new.
	scripter extent: 1200 @ 500.
	scripter
		element: (GtPagerSettings usedPager createWrappedOn: history gtDefaultInspectorTool).
	scripter inspectorStep
		clickOnTabWithName: 'Methods';
		play.
	scripter
		doubleClickStep: [ :step | 
			step
				// BrColumnedTree;
				// GtLCodeChangesDetailsElement;
				@ 1 ].
	scripter inspectorStep
		onPagerPaneWithIndex: 2;
		assertInspectedObjectOfType: GtLMethodChangeHistory;
		clickOnTabWithName: 'Diff';
		play.
	self
		assertDiffPane: GtDiffOldTextId
		shows: 'foo ^ self bar'
		in: scripter.
	self
		assertExpandedSource: 'bar ^ 1'
		in: GtDiffOldTextId
		saveTo: nil
		in: scripter.
	^ scripter
]

{ #category : #'private - assertions' }
GtLIceClassChangeHistoryBuilderExamples >> methodHistoryNamed: aSelector classSide: isClassSide in: aClassHistory [
	^ aClassHistory methodHistories
		detect: [ :each | 
			each methodReference methodName asSymbol = aSelector
				and: [ each methodReference isClassSide = isClassSide ] ]
]

{ #category : #fixtures }
GtLIceClassChangeHistoryBuilderExamples >> modifiedSelfSendDiffFixture [
	| history builder caller |
	history := GtLClassChangeHistory new
			targetClassName: self class name;
			yourself.
	builder := GtLIceClassChangeHistoryBuilder new.
	caller := self methodDiffFixtureHistory.
	history addMethodHistory: caller.
	#(false true)
		do: [ :isClassSide | 
			| before after |
			before := IceMethodDefinition
					className: self class name
					classIsMeta: isClassSide
					protocol: 'fixtures'
					name: #diffTarget
					sourceCode: (isClassSide
							ifTrue: [ 'diffTarget ^ 2' ]
							ifFalse: [ 'diffTarget ^ 4' ]).
			after := IceMethodDefinition
					className: self class name
					classIsMeta: isClassSide
					protocol: 'fixtures'
					name: #diffTarget
					sourceCode: (isClassSide
							ifTrue: [ 'diffTarget ^ 3' ]
							ifFalse: [ 'diffTarget ^ 5' ]).
			history
				addMethodHistory: (builder
						methodHistoryFor: (IceModification left: after right: before)
						previousClass: nil
						updatedClass: nil) ].
	^ history inspectorToolForMethodHistory: caller
]

{ #category : #'private - fixtures' }
GtLIceClassChangeHistoryBuilderExamples >> originalDefinitions [
	^ {self
			classDefinitionWithInstanceSlots: #(stableSlot '#removedSlot => InstanceVariableSlot' movedSlot)
			classSlots: #(removedClassSlot)
			classVariables: #(OldShared).
		self
			methodDefinitionNamed: #sharedSelector
			classSide: false
			source: 'sharedSelector self removedMethod. ^ removedSlot'.
		self
			methodDefinitionNamed: #sharedSelector
			classSide: true
			source: 'sharedSelector ^ removedClassSlot + OldShared'.
		self
			methodDefinitionNamed: #removedMethod
			classSide: false
			source: 'removedMethod ^ removedSlot'.
		self
			methodDefinitionNamed: #unchangedMethod
			classSide: false
			source: 'unchangedMethod ^ 42'}
]

{ #category : #'private - fixtures' }
GtLIceClassChangeHistoryBuilderExamples >> packageName [
	^ 'SomePackage-Examples'
]

{ #category : #'private - fixtures' }
GtLIceClassChangeHistoryBuilderExamples >> packageNodeWithDefinitions: someDefinitions [
	| node importer |
	node := IceNode
			value: ((IcePackageDefinition named: self packageName)
					packageName: self packageName;
					yourself).
	importer := IceMCDefinitionImporter new
			packageNode: node;
			snapshot: (MCSnapshot fromDefinitions: someDefinitions);
			yourself.
	someDefinitions do: [ :each | each accept: importer ].
	^ node
]

{ #category : #'private - assertions' }
GtLIceClassChangeHistoryBuilderExamples >> scripterForDiffView: aView fromLabel: beforeLabel toLabel: afterLabel [
	| scripter |
	scripter := BlScripter new.
	scripter extent: 900 @ 400.
	aView asElementDo: [ :element | scripter element: element ].
	scripter
		checkStep: [ :step | 
			step
				// GtMethodDiffElement;
				do: [ :diff | 
					self assert: diff fromLabel equals: beforeLabel.
					self assert: diff toLabel equals: afterLabel ] ].
	^ scripter
]

{ #category : #'private - fixtures' }
GtLIceClassChangeHistoryBuilderExamples >> targetClassName [
	^ #GtLIceBlueprintAbsentExampleTarget
]

{ #category : #'private - fixtures' }
GtLIceClassChangeHistoryBuilderExamples >> updatedDefinitions [
	^ {self
			classDefinitionWithInstanceSlots: #(stableSlot addedSlot)
			classSlots: #(movedSlot '#addedClassSlot => InstanceVariableSlot')
			classVariables: #(NewShared).
		self
			methodDefinitionNamed: #sharedSelector
			classSide: false
			source: 'sharedSelector self addedMethod. ^ addedSlot'.
		self
			methodDefinitionNamed: #sharedSelector
			classSide: true
			source: 'sharedSelector ^ movedSlot + NewShared + addedClassSlot'.
		self
			methodDefinitionNamed: #addedMethod
			classSide: false
			source: 'addedMethod ^ addedSlot'.
		self
			methodDefinitionNamed: #unchangedMethod
			classSide: false
			source: 'unchangedMethod ^ 42'}
]

{ #category : #examples }
GtLIceClassChangeHistoryBuilderExamples >> wholeClassHistories [
	<gtExample>
	<return: #Array>
	| addition removal addedHistory removedHistory |
	addition := self iceDiffFrom: #() to: self updatedDefinitions.
	removal := self iceDiffFrom: self originalDefinitions to: #().
	addedHistory := GtLIceClassChangeHistoryBuilder
			historyFor: (self classSideNodeIn: addition).
	removedHistory := GtLIceClassChangeHistoryBuilder
			historyFor: (self instanceClassNodeIn: removal).
	self assert: addedHistory isInitialDefinitionChangeAddition.
	self assert: removedHistory isLatestDefinitionChangeRemoval.
	self assert: addedHistory methodHistories size equals: 4.
	self assert: removedHistory methodHistories size equals: 4.
	self
		assert: (addedHistory methodHistories allSatisfy: #isInitialChangeAddition).
	self
		assert: (removedHistory methodHistories allSatisfy: #isLatestChangeRemoval).
	self
		assert: (addedHistory variableChangeHistories allSatisfy: #isInitialChangeAddition).
	self
		assert: (removedHistory variableChangeHistories allSatisfy: #isLatestChangeRemoval).
	^ {addedHistory.
		removedHistory}
]
