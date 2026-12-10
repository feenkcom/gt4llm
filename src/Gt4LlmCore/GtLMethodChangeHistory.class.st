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
	| behavior |
	behavior := self methodReference
			ifNil: [ UndefinedObject ]
			ifNotNil: [ :reference | 
				reference
					behaviorIfPresent: [ :aClass | aClass ]
					ifMissing: [ :error | UndefinedObject ] ].
	^ (GtMethodDiffElement
		forClass: behavior
		from: beforeSource
		to: afterSource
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
	<gtView>
	^ aView explicit
		title: 'Diff';
		priority: 5;
		stencil: [ self
				diffFrom: self initialChange changeResult oldStateMethodSourceCode
				to: self latestChange changeResult newStateMethodSourceCode
				fromLabel: 'Initial version'
				toLabel: 'Changed version' ]
]

{ #category : #'gt - extensions' }
GtLMethodChangeHistory >> gtDiffWithCurrentVersionFor: aView [
	<gtView>
	^ aView explicit
		title: 'Diff (with current)';
		priority: 10;
		stencil: [ self
				diffFrom: self currentMethodSourceCode
				to: self latestChange changeResult newStateMethodSourceCode
				fromLabel: 'Image content:'
				toLabel: 'Change content:' ]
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
