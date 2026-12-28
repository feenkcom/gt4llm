"
I collect recorded package dependency changes from tool results for a message or conversation.
"
Class {
	#name : #GtLPackageDependencyChangesSummarizer,
	#superclass : #GtLToolCallsSummarizer,
	#instVars : [
		'dependencyChanges'
	],
	#category : #'Gt4LlmCore-Summaries'
}

{ #category : #accessing }
GtLPackageDependencyChangesSummarizer class >> isActive [
	^ true
]

{ #category : #accessing }
GtLPackageDependencyChangesSummarizer >> aggregateComparisons [
	| packageNames |
	packageNames := OrderedCollection new.
	self dependencyChanges
		do: [ :each | 
			(packageNames includes: each packageName)
				ifFalse: [ packageNames add: each packageName ] ].
	^ (packageNames
		collect: [ :eachName | 
			| packageChanges comparison |
			packageChanges := self dependencyChanges
					select: [ :each | each packageName = eachName ].
			comparison := GtPackageDependencyStatusesComparison
					before: packageChanges first comparison before
					after: packageChanges last comparison after.
			eachName -> comparison ]) reject: [ :each | each value differences isEmpty ]
]

{ #category : #accessing }
GtLPackageDependencyChangesSummarizer >> aggregateRows [
	^ self aggregateComparisons
		flatCollect: [ :each | each value differences collect: [ :aDifference | each key -> aDifference ] ]
]

{ #category : #accessing }
GtLPackageDependencyChangesSummarizer >> dependencyChanges [
	^ dependencyChanges
]

{ #category : #views }
GtLPackageDependencyChangesSummarizer >> flowElementShowingUnchanged: aBoolean [
	| container comparisons |
	container := BlElement new
			layout: BlLinearLayout vertical;
			constraintsDo: [ :c | 
				c horizontal fitContent.
				c vertical fitContent ];
			padding: (BlInsets all: 20);
			background: Color white;
			yourself.
	comparisons := self aggregateComparisons.
	comparisons
		ifEmpty: [ container
				addChild: (BrLabel new
						aptitude: BrGlamorousLabelAptitude;
						text: 'No dependency changes';
						yourself) ].
	comparisons
		do: [ :each | 
			container
				addChild: (BrLabel new
						aptitude: BrGlamorousLabelAptitude new bold;
						text: each key asString;
						margin: (BlInsets top: 12);
						yourself).
			container
				addChild: (GtPackageDependencyStatusesComparisonFlowElement
						comparison: each value
						showsUnchanged: aBoolean) ].
	^ container
]

{ #category : #views }
GtLPackageDependencyChangesSummarizer >> gtChangesFor: aView [
	<gtView>
	<gtLlmView>
	^ aView columnedList
		title: 'Dependency changes';
		priority: 10;
		question: 'What is the net dependency change for each source package?';
		items: [ self aggregateRows ];
		column: 'Change'
			do: [ :aColumn | 
				aColumn
					width: 60;
					cellStencil: [ BlElement new
							layout: BlFrameLayout new;
							constraintsDo: [ :c | 
								c horizontal fitContent.
								c vertical fitContent ] ];
					dataBinder: [ :aCell :each | 
						aCell
							removeChildren;
							addChild: (each value iconElementIn: aCell theme status) ] ];
		column: 'Source package' text: [ :each | each key asString ];
		column: 'Dependency'
			text: [ :each :row :column :theme | 
				each value packageName asRopedText
					foreground: (each value kindBorderColorIn: theme status) ];
		column: 'Before'
			text: [ :each :row :column :theme | 
				each value beforeStatusLabel asRopedText
					foreground: (each value beforeColorIn: theme status) ]
			width: 200;
		column: 'After'
			text: [ :each :row :column :theme | 
				each value afterStatusLabel asRopedText
					foreground: (each value afterColorIn: theme status) ]
			width: 200;
		column: 'Dependencies'
			text: [ :each :row :column :theme | 
				each value amountsLabel asRopedText
					foreground: (each value kindBorderColorIn: theme status) ]
			width: 100;
		actionButtonIcon: BrGlamorousVectorIcons inspect
			tooltip: 'Inspect summarizer'
			action: [ :aButton | aButton phlow spawnObject: self ]
]

{ #category : #views }
GtLPackageDependencyChangesSummarizer >> gtDependencyChangesFor: aView [
	<gtView>
	^ aView columnedList
		title: 'Per tool changes';
		priority: 12;
		items: [ self dependencyChanges ];
		column: 'Package' text: [ :each | each packageName ];
		column: 'Changes'
			text: [ :each | each differences size asString ]
			width: 90;
		column: 'Tool' text: [ :each | each toolCall name ]
]

{ #category : #views }
GtLPackageDependencyChangesSummarizer >> gtFlowFor: aView [
	<gtView>
	| showsUnchanged |
	showsUnchanged := false.
	^ aView canvassable
		title: 'Flow';
		priority: 11;
		question: 'How did dependencies move between status groups across source packages?';
		stencil: [ self flowElementShowingUnchanged: showsUnchanged ];
		actionToggleDo: [ :aToggle | 
			aToggle
				label: 'Show unchanged';
				isActivated: false;
				activatedAction: [ :aButton :aTab | 
					showsUnchanged := true.
					aTab viewContentElement phlow update ];
				deactivatedAction: [ :aButton :aTab | 
					showsUnchanged := false.
					aTab viewContentElement phlow update ] ]
]

{ #category : #testing }
GtLPackageDependencyChangesSummarizer >> hasSummaryData [
	^ dependencyChanges isEmpty not
]

{ #category : #initialization }
GtLPackageDependencyChangesSummarizer >> initializeWithToolCalls: aToolCallGroup [
	super initializeWithToolCalls: aToolCallGroup.
	dependencyChanges := OrderedCollection new.
	self originalToolCalls
		do: [ :each | 
			each result
				ifNotNil: [ :aResult | 
					(aResult respondsTo: #packageDependencyChanges)
						ifTrue: [ aResult packageDependencyChanges
								ifNotNil: [ :record | dependencyChanges addAll: record changes ] ] ] ]
]

{ #category : #accessing }
GtLPackageDependencyChangesSummarizer >> relevantToolCalls [
	| calls |
	calls := (dependencyChanges collect: #toolCall) asSet.
	^ self originalToolCalls select: [ :each | calls includes: each ]
]

{ #category : #accessing }
GtLPackageDependencyChangesSummarizer >> summaryText [
	^ self title , ': ' , dependencyChanges size asString
]

{ #category : #accessing }
GtLPackageDependencyChangesSummarizer >> title [
	^ 'Dependency changes'
]
