"
I capture package dependency reports before a code-changing tool call and compare them with reports after its result. The completed record is attached to the tool result.
"
Class {
	#name : #GtLPackageDependencyChanges,
	#superclass : #Object,
	#instVars : [
		'toolCall',
		'beforeByPackageName',
		'changes'
	],
	#category : #'Gt4LlmCore-Summaries'
}

{ #category : #accessing }
GtLPackageDependencyChanges class >> forToolCall: aToolCall [
	^ self new initializeForToolCall: aToolCall
]

{ #category : #capturing }
GtLPackageDependencyChanges >> addCandidatesFrom: aValue key: aKey to: names [
	(aValue isKindOf: Dictionary)
		ifTrue: [ aValue
				keysAndValuesDo: [ :eachKey :eachValue | 
					self
						addCandidatesFrom: eachValue
						key: eachKey asString
						to: names ].
			^ self ].
	(aValue isKindOf: Collection)
		ifTrue: [ (aValue isKindOf: String)
				ifFalse: [ aValue
						do: [ :each | 
							self
								addCandidatesFrom: each
								key: aKey
								to: names ].
					^ self ] ].
	(aValue isString or: [ aValue isSymbol ]) ifFalse: [ ^ self ].
	(#('packageName' 'originalPackageName' 'newPackageName') includes: aKey)
		ifTrue: [ names add: aValue asString.
			^ self ].
	aKey = 'protocol'
		ifTrue: [ (aValue beginsWith: '*')
				ifTrue: [ | extensionPackage |
					extensionPackage := PackageOrganizer default
							packageMatchingExtensionName: aValue allButFirst.
					extensionPackage ifNotNil: [ names add: extensionPackage name asString ] ].
			^ self ].
	(#('methodToRename' 'methodReference' 'methodReferences') includes: aKey)
		ifTrue: [ self addPackageOfMethodReference: aValue asString to: names.
			^ self ].
	(#('methodClassName' 'targetClassName' 'targetTraitName' 'className')
		includes: aKey)
		ifTrue: [ self addPackageOfBehaviourNamed: aValue asString to: names ]
]

{ #category : #capturing }
GtLPackageDependencyChanges >> addPackageNamedInSource: aSource to: names [
	| start remainder firstQuote secondQuote |
	aSource ifNil: [ ^ self ].
	start := aSource findString: 'package:' startingAt: 1.
	start = 0 ifTrue: [ ^ self ].
	remainder := aSource copyFrom: start + 8 to: aSource size.
	firstQuote := remainder indexOf: $'.
	firstQuote = 0 ifTrue: [ ^ self ].
	secondQuote := remainder indexOf: $' startingAt: firstQuote + 1.
	secondQuote = 0 ifTrue: [ ^ self ].
	names add: (remainder copyFrom: firstQuote + 1 to: secondQuote - 1)
]

{ #category : #capturing }
GtLPackageDependencyChanges >> addPackageOfBehaviourNamed: aName to: names [
	| className behavior |
	className := (aName copyUpTo: $>) copyUpTo: Character space.
	behavior := Smalltalk at: className asSymbol ifAbsent: [ nil ].
	(behavior isKindOf: Behavior)
		ifTrue: [ names add: behavior package name asString ]
]

{ #category : #capturing }
GtLPackageDependencyChanges >> addPackageOfMethodReference: aReference to: names [
	| delimiter classPart className behavior method package |
	self addPackageOfBehaviourNamed: aReference to: names.
	delimiter := aReference findString: '>>#' startingAt: 1.
	delimiter = 0 ifTrue: [ ^ self ].
	classPart := aReference copyFrom: 1 to: delimiter - 1.
	className := (classPart endsWith: ' class')
			ifTrue: [ classPart copyFrom: 1 to: classPart size - 6 ]
			ifFalse: [ classPart ].
	behavior := Smalltalk at: className asSymbol ifAbsent: [ ^ self ].
	(classPart endsWith: ' class') ifTrue: [ behavior := behavior class ].
	method := behavior
			compiledMethodAt: (aReference copyFrom: delimiter + 3 to: aReference size) asSymbol
			ifAbsent: [ ^ self ].
	package := method package.
	package ifNotNil: [ names add: package name asString ]
]

{ #category : #capturing }
GtLPackageDependencyChanges >> candidatePackageNamesFor: argumentsObject [
	| names |
	names := Set new.
	self
		addCandidatesFrom: argumentsObject
		key: ''
		to: names.
	^ names
]

{ #category : #capturing }
GtLPackageDependencyChanges >> captureBeforeForPackageNames: packageNames [
	packageNames
		do: [ :eachName | 
			beforeByPackageName
				at: eachName
				ifAbsentPut: [ self reportForPackageNamed: eachName ] ]
]

{ #category : #capturing }
GtLPackageDependencyChanges >> captureBeforeForRefactoringPreview: aPreview [
	| names |
	names := Set new.
	aPreview changes
		do: [ :each | 
			self addPackageOfBehaviourNamed: each target asString to: names.
			self addPackageNamedInSource: each newSource to: names ].
	self captureBeforeForPackageNames: names
]

{ #category : #accessing }
GtLPackageDependencyChanges >> changes [
	^ changes
]

{ #category : #capturing }
GtLPackageDependencyChanges >> complete [
	| summarizer packageNames |
	summarizer := GtLCodeChangesToolCallsSummarizer new
			initializeWithToolCalls: {toolCall};
			yourself.
	packageNames := (summarizer packageChangeHistories collect: #targetPackageName)
			asSet.
	packageNames
		do: [ :eachName | 
			(beforeByPackageName includesKey: eachName)
				ifTrue: [ | before after empty comparison |
					before := beforeByPackageName at: eachName.
					after := self reportForPackageNamed: eachName.
					(before isNotNil or: [ after isNotNil ])
						ifTrue: [ empty := GtPackageDependencyStatuses new
									package: (after ifNil: [ before ]) package;
									dependencies: #();
									yourself.
							comparison := GtPackageDependencyStatusesComparison
									before: (before ifNil: [ empty ])
									after: (after ifNil: [ empty ]).
							comparison differences
								ifNotEmpty: [ changes
										add: (GtLPackageDependencyChange new
												packageName: eachName;
												comparison: comparison;
												toolCall: toolCall;
												yourself) ] ] ] ]
]

{ #category : #initialization }
GtLPackageDependencyChanges >> initializeForToolCall: aToolCall [
	toolCall := aToolCall.
	beforeByPackageName := Dictionary new.
	changes := OrderedCollection new.
	self
		captureBeforeForPackageNames: (self candidatePackageNamesFor: aToolCall rawArgumentsJsonObject).
	^ self
]

{ #category : #capturing }
GtLPackageDependencyChanges >> reportForPackageNamed: aName [
	| package |
	package := PackageOrganizer default packageNamed: aName ifAbsent: [ ^ nil ].
	^ (GtPackageDependencyStatusAnalyzer package: package) analyze
]

{ #category : #accessing }
GtLPackageDependencyChanges >> toolCall [
	^ toolCall
]
