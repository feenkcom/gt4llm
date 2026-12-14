"
I track changes to a single method.

Instance variables:
- `methodReference` - the target method
- `changes` - a {{gtClass:GtLSummarizerCodeChangesGroup}} of changes
"
Class {
	#name : #GtLMethodChangeHistory,
	#superclass : #GtLEntityChangeHistory,
	#instVars : [
		'methodReference',
		'changes'
	],
	#category : #'Gt4LlmCore-Summaries'
}

{ #category : #accessing }
GtLMethodChangeHistory >> addChange: aCodeChange [
	self changes add: aCodeChange
]

{ #category : #accessing }
GtLMethodChangeHistory >> changes [
	^ changes ifNil: [ changes := GtLSummarizerCodeChangesGroup new ]
]

{ #category : #accessing }
GtLMethodChangeHistory >> changes: aCollection [
	changes := aCollection
]

{ #category : #accessing }
GtLMethodChangeHistory >> currentMethodSourceCode [
	^self methodReference existsInImage
		ifTrue: [ self methodReference  compiledMethod sourceCode ] 
		ifFalse: ['']
]

{ #category : #private }
GtLMethodChangeHistory >> diffFrom: beforeSource to: afterSource fromLabel: beforeLabel toLabel: afterLabel [
	^ self
		diffFrom: beforeSource
		to: afterSource
		fromLabel: beforeLabel
		toLabel: afterLabel
		beforeLookup: nil
		afterLookup: nil
]

{ #category : #private }
GtLMethodChangeHistory >> diffFrom: beforeSource to: afterSource fromLabel: beforeLabel toLabel: afterLabel beforeLookup: beforeLookup afterLookup: afterLookup [
	| behavior beforeCoder afterCoder |
	behavior := self methodReference
			ifNotNil: [ :reference | reference behaviorIfPresent: [ :aClass | aClass ] ifMissing: [ :error | nil ] ].
	beforeCoder := GtMethodDiffElement
			coderForClass: behavior
			source: beforeSource
			selfSendSource: beforeLookup.
	afterCoder := GtMethodDiffElement
			coderForClass: behavior
			source: afterSource
			selfSendSource: afterLookup.
	^ (GtMethodDiffElement
		onBeforeCoder: beforeCoder
		afterCoder: afterCoder
		using: GtCharacterGroupDiffSplitter words ignoreWhitespace)
		asScrollableDiffFromLabel: beforeLabel
		toLabel: afterLabel
]

{ #category : #'gt-extensions' }
GtLMethodChangeHistory >> gtActionBrowseEntryFor: anAction [
	<gtAction>
	
	self methodReference existsInImage ifFalse: [ ^ anAction noAction ].
	
	^ anAction button
			label: 'Browse';
			priority: 3;
			tooltip: 'Browse current version of this method';
			action: [ :aButton | 
				aButton phlow spawnTool: (GtMethodCoderTool compiledMethod:
						self methodReference compiledMethod)  ] 
]

{ #category : #'gt-extensions' }
GtLMethodChangeHistory >> gtClassCoderViewFor: aView [
	<gtView>
	<gtCodeChangeView>
	
	self methodReference existsInImage ifFalse: [ ^ aView empty ].
	
	^ aView forward
		title: 'Current coder';
		priority: 15;
		object: [ self methodReference ];
		view: #gtClassCoderViewFor:
]

{ #category : #'gt - extensions' }
GtLMethodChangeHistory >> gtDiffFor: aView [
	^ self gtDiffFor: aView context: aView ensureContext
]

{ #category : #'gt - extensions' }
GtLMethodChangeHistory >> gtDiffFor: aView context: aContext [
	<gtView>
	^ aView explicit
		title: 'Diff';
		priority: 5;
		stencil: [ self
				diffFrom: self initialChange changeResult oldStateMethodSourceCode
				to: self latestChange changeResult newStateMethodSourceCode
				fromLabel: 'Initial version'
				toLabel: 'Changed version'
				beforeLookup: (self selfSendSourceIn: aContext before: true)
				afterLookup: (self selfSendSourceIn: aContext before: false) ]
]

{ #category : #'gt - extensions' }
GtLMethodChangeHistory >> gtDiffWithCurrentVersionFor: aView [
	^ self gtDiffWithCurrentVersionFor: aView context: aView ensureContext
]

{ #category : #'gt - extensions' }
GtLMethodChangeHistory >> gtDiffWithCurrentVersionFor: aView context: aContext [
	<gtView>
	^ aView explicit
		title: 'Diff (with current)';
		priority: 10;
		stencil: [ self
				diffFrom: self currentMethodSourceCode
				to: self latestChange changeResult newStateMethodSourceCode
				fromLabel: 'Image content:'
				toLabel: 'Change content:'
				beforeLookup: nil
				afterLookup: (self selfSendSourceIn: aContext before: false) ]
]

{ #category : #printing }
GtLMethodChangeHistory >> gtDisplayOn: aStream [
	aStream nextPutAll: self methodReference signatureString
]

{ #category : #'gt-extensions' }
GtLMethodChangeHistory >> gtViewChangeDescriptionElement [
	^ self latestChange gtViewChangeDescriptionElement
]

{ #category : #'gt-extensions' }
GtLMethodChangeHistory >> gtViewChangeHistoryChildren [
	^ #()
]

{ #category : #printing }
GtLMethodChangeHistory >> gtViewChangeIcon [
	self hasNoEffect ifTrue: [
		^ Smalltalk ui icons iconNamed: #windowMinimizeInactive ].
		
	self isLatestChangeRemoval ifTrue: [
		^ Smalltalk ui icons iconNamed: #changeRemoveIcon ].
	
	self isInitialChangeAddition ifTrue: [
		^ Smalltalk ui icons iconNamed: #changeAddIcon ].
	
	^ self latestChange gtViewChangeIcon
]

{ #category : #printing }
GtLMethodChangeHistory >> gtViewChangesCount [
	^ self changes size
]

{ #category : #testing }
GtLMethodChangeHistory >> hasNoEffect [
	^ self isInitialChangeAddition and: [ 
		self isLatestChangeRemoval ] 
]

{ #category : #testing }
GtLMethodChangeHistory >> initialChange [
	^ self changes first
]

{ #category : #testing }
GtLMethodChangeHistory >> isInitialChangeAddition [
	^ self initialChange isMethodAdditionResult
]

{ #category : #testing }
GtLMethodChangeHistory >> isLatestChangeRemoval [
	^ self latestChange isMethodRemovalResult
]

{ #category : #accessing }
GtLMethodChangeHistory >> methodReference [
	^ methodReference
]

{ #category : #accessing }
GtLMethodChangeHistory >> methodReference: aMethodReference [
	methodReference := aMethodReference
]

{ #category : #private }
GtLMethodChangeHistory >> selfSendSourceIn: aContext before: isBefore [
	| histories reference methodsBySelector |
	histories := aContext at: #llmClassMethodHistories ifAbsent: [ ^ nil ].
	reference := self methodReference ifNil: [ ^ nil ].
	methodsBySelector := Dictionary new.
	histories
		do: [ :history | 
			| sibling |
			sibling := history methodReference.
			(sibling notNil
				and: [ sibling methodClassName = reference methodClassName
						and: [ sibling isClassSide = reference isClassSide and: [ history changes notEmpty ] ] ])
				ifTrue: [ methodsBySelector at: sibling methodName asSymbol put: history ] ].
	^ [ :selector | 
	methodsBySelector
		at: selector
		ifPresent: [ :history | 
			isBefore
				ifTrue: [ history initialChange changeResult oldStateMethodSourceCode ]
				ifFalse: [ history latestChange changeResult newStateMethodSourceCode ] ]
		ifAbsent: [ nil ] ]
]
